local _, addon = ...

local AutoGhetto = {}
local PREFIX = "SEGH2"
local HOST_DESCRIPTION = "Help another player leave a dungeon: AutoGhetto can invite them after a matching request. "
    .. "You must be solo and outside a dungeon; you may be in other instances or in combat. They accept your invite and leave after confirming you are leader. "
    .. "This opt-in is saved account-wide; turn it off to stop offering."
local SEARCH_TIMEOUT, RESERVE_TIMEOUT, JOIN_TIMEOUT = 75, 12, 20
local MAX_RESULTS, SEND_INTERVAL, FIRST_BURST = 40, 1.25, 8
local hosting, guildOnly, ready = false, true, false
local search, reservation, nextReply, lastSearch = nil, nil, 0, -math.huge
local offers = {}
local searchBand = 0
local position, status = nil, "Ready"
local pendingWho, acceptedInvite
local debugEnabled = false

local function secret(value)
    return issecretvalue and issecretvalue(value)
end

local function debugValue(value)
    if secret(value) then return "<secret>" end
    local kind = type(value)
    if kind == "string" or kind == "number" or kind == "boolean" or kind == "nil" then return tostring(value) end
    return "<" .. kind .. ">"
end

local function trace(message)
    if debugEnabled then addon.Print(("AutoGhetto debug [%.2f]: %s"):format(GetTime(), message)) end
end

local function nameKey(name)
    if secret(name) or type(name) ~= "string" or #name == 0 or #name > 100 or name:find("[%c|]") then return nil end
    return name:lower():gsub(" ", "-")
end

local function unitName(unit)
    if type(UnitName) ~= "function" then return nil end
    local ok, first, second = pcall(UnitName, unit)
    if not ok or not nameKey(first) then return nil end
    if nameKey(second) and not first:find("[- ]") then first = first .. "-" .. second end
    return nameKey(first)
end

local function readBoolean(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, result = pcall(fn, ...)
    if not ok or secret(result) then return nil end
    if result == nil or result == 0 then return false end
    if result == 1 then return true end
    if type(result) ~= "boolean" then return nil end
    return result
end

local function solo()
    local grouped, raid = readBoolean(IsInGroup), readBoolean(IsInRaid)
    if grouped ~= false or raid ~= false then return false end
    if LE_PARTY_CATEGORY_INSTANCE and readBoolean(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) ~= false then return false end
    return true
end

local function instance()
    if type(IsInInstance) ~= "function" then return nil, nil end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or secret(inside) or secret(kind) or type(inside) ~= "boolean" then return nil, nil end
    return inside, kind
end

local function outOfCombat()
    return readBoolean(InCombatLockdown) == false
end

local function canHost()
    local inside, kind = instance()
    return ready and hosting and solo()
        and (inside == false or (inside == true and type(kind) == "string" and kind ~= "party"))
end

local function canStart()
    local inside, kind = instance()
    return solo() and inside == true and kind == "party" and outOfCombat()
end

local function playerGuild()
    if type(GetGuildInfo) ~= "function" then return nil end
    local ok, guild = pcall(GetGuildInfo, "player")
    if not ok or secret(guild) or type(guild) ~= "string" or guild == ""
        or guild:find('[%c|"]') then return nil end
    return guild
end

local function sameGuild(guild, candidate)
    if secret(candidate) or type(candidate) ~= "string" or candidate == "" then return false end
    local expected, actual = guild:lower(), candidate:lower()
    if actual == expected then return true end
    if type(GetNormalizedRealmName) ~= "function" then return false end
    local ok, realm = pcall(GetNormalizedRealmName)
    return ok and not secret(realm) and type(realm) == "string" and realm ~= ""
        and actual == expected .. "-" .. realm:lower()
end

local function updateVisibility()
    if not AutoGhetto.frame then return end
    local inside, kind = instance()
    AutoGhetto.frame:SetShown(ready and solo() and inside == true and kind == "party")
end

local function setStatus(value)
    status = value
    if AutoGhetto.status then AutoGhetto.status:SetText(status) end
end

local function expireOffers(now)
    for key, offer in pairs(offers) do
        if now >= offer.expires then offers[key] = nil end
    end
end

local function send(name, packet, retryThrottle)
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        addon.Print("AutoGhetto: addon messaging is unavailable.")
        return false
    end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, PREFIX, packet, "WHISPER", name)
    if debugEnabled then
        trace("send " .. (packet:match("^[A-Z]+") or "?") .. " to " .. debugValue(name)
            .. ": call=" .. tostring(ok) .. ", result=" .. debugValue(result))
    end
    local results = Enum and Enum.SendAddonMessageResult or {}
    if retryThrottle and ok and not secret(result)
        and (result == (results.AddonMessageThrottle or 3) or result == (results.ChannelThrottle or 8)) then
        trace("message throttled; retrying")
        return false, true
    end
    if not ok or secret(result) or (result ~= 0 and result ~= true) then
        addon.Print("AutoGhetto: could not send an addon message; check chat restrictions.")
        return false
    end
    return true
end

local function register()
    if AutoGhetto.registered then return true end
    if not C_ChatInfo or type(C_ChatInfo.RegisterAddonMessagePrefix) ~= "function" then
        addon.Print("AutoGhetto: addon messaging is unavailable.")
        return false
    end
    local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
    if not ok or secret(result) or (result ~= true and result ~= 0 and result ~= 1) then
        addon.Print("AutoGhetto: could not register its message prefix.")
        return false
    end
    AutoGhetto.registered = true
    return true
end

local function releaseWho()
    if not pendingWho then return end
    trace("restoring Who handlers; event received=" .. tostring(pendingWho.done == true))
    for _, frame in ipairs(pendingWho.muted) do
        local ok = pcall(frame.RegisterEvent, frame, "WHO_LIST_UPDATE")
        if not ok then addon.Print("AutoGhetto: could not restore a Who window's updates.") end
    end
    pendingWho = nil
    local visible = false
    for _, name in ipairs({ "LFGWhoListFrame", "WhoFrame", "FriendsFrame" }) do
        local frame = _G[name]
        if frame and type(frame.IsVisible) == "function" and frame:IsVisible() then visible = true end
    end
    if not visible and C_FriendList and type(C_FriendList.SetWhoToUi) == "function" then
        local ok = pcall(C_FriendList.SetWhoToUi, false)
        if not ok then addon.Print("AutoGhetto: could not restore Who result routing.") end
    end
end

local function prepareWho(now)
    if pendingWho then
        if pendingWho.done or now >= pendingWho.expires then releaseWho()
        else addon.Print("AutoGhetto: wait for the previous player search to finish.") return false end
    end
    if type(C_FriendList.SetWhoToUi) ~= "function" then
        addon.Print("AutoGhetto: background player search is unavailable.")
        return false
    end
    pendingWho = { muted = {}, expires = now + 10 }
    for _, name in ipairs({ "LFGWhoListFrame", "FriendsFrame" }) do
        local frame = _G[name]
        if frame and type(frame.IsEventRegistered) == "function"
            and type(frame.UnregisterEvent) == "function" and type(frame.RegisterEvent) == "function" then
            local ok, registered = pcall(frame.IsEventRegistered, frame, "WHO_LIST_UPDATE")
            if not ok then releaseWho() addon.Print("AutoGhetto: could not check Who window updates.") return false end
            trace(name .. " WHO_LIST_UPDATE registered=" .. debugValue(registered))
            if registered then
                local muted = pcall(frame.UnregisterEvent, frame, "WHO_LIST_UPDATE")
                if not muted then releaseWho() addon.Print("AutoGhetto: could not suppress the Who window.") return false end
                pendingWho.muted[#pendingWho.muted + 1] = frame
            end
        end
    end
    local ok = pcall(C_FriendList.SetWhoToUi, true)
    if not ok then releaseWho() addon.Print("AutoGhetto: could not route player search results.") return false end
    trace("Who routing set to UI; muted handlers=" .. #pendingWho.muted)
    return true
end

local function stop(message, result)
    local old = search
    if old then trace("stopping phase=" .. old.phase .. ", elapsed=" .. ("%.2f"):format(GetTime() - old.started)
        .. ", reason=" .. (message or result or "unspecified")) end
    search = nil
    if old and old.peer and (old.phase == "reserving" or old.phase == "joining") then
        send(old.peer, "CANCEL|" .. old.token)
    end
    if old then setStatus(result or "Stopped") end
    if message then addon.Print("AutoGhetto: " .. message) end
end

local function searchGuildValid()
    if not search or not search.guild then return true end
    local current = playerGuild()
    if current and current == search.guild then return true end
    stop("your guild changed or is unavailable; search cancelled.", "Cancelled")
    return false
end

local function searchExpired(now)
    if not search then return false end
    if now - search.started >= SEARCH_TIMEOUT then
        stop("search timed out; check your group before trying again.", "Timed out")
    elseif search.phase == "who" and now - search.started >= 10 then
        stop("player search did not return results.", "No results")
    elseif search.deadline and now >= search.deadline then
        local message = search.phase == "waiting" and "no opted-in helper answered this sample; try again."
            or search.phase == "reserving" and search.reserveRetry and "the helper reservation was repeatedly throttled; try again."
            or "the helper's invite or group did not arrive in time; check your group."
        stop(message,
            search.phase == "waiting" and "No helper" or "Timed out")
    else
        return false
    end
    return true
end

local function callAction(fn, label, ...)
    if type(fn) ~= "function" then
        stop(label .. " is unavailable; the group was left unchanged.")
        return false
    end
    local ok, result = pcall(fn, ...)
    trace(label .. " call=" .. tostring(ok) .. ", result=" .. debugValue(result))
    if not ok or secret(result) or result == false then
        stop(label .. " failed or was blocked; check your group.")
        return false
    end
    return true
end

local function partyAction(name)
    return C_PartyInfo and C_PartyInfo[name] or nil
end

function AutoGhetto:Start()
    if search then
        addon.Print("AutoGhetto: a search is already in progress; use /saboton autoghetto cancel to stop it.")
        return
    end
    if not canStart() then
        addon.Print("AutoGhetto: enter a normal dungeon alone and leave combat before starting.")
        return
    end
    if not register() then return end
    if not C_FriendList or type(C_FriendList.SendWho) ~= "function"
        or type(C_FriendList.GetNumWhoResults) ~= "function" or type(C_FriendList.GetWhoInfo) ~= "function" then
        addon.Print("AutoGhetto: player search is unavailable.")
        return
    end
    local guild
    if guildOnly then
        guild = playerGuild()
        if not guild then
            addon.Print("AutoGhetto: join a guild and make sure its name is available before using guild-only search.")
            return
        end
    end
    local now = GetTime()
    if now - lastSearch < 10 then
        addon.Print("AutoGhetto: wait a few seconds before searching again.")
        return
    end
    for _, name in ipairs({ "WhoFrame", "LFGWhoListFrame", "FriendsFrame" }) do
        local frame = _G[name]
        if frame and type(frame.IsVisible) == "function" and frame:IsVisible() then
            addon.Print("AutoGhetto: close the Who and Friends windows before searching.")
            return
        end
    end
    if not prepareWho(now) then return end
    local query
    if guild then
        local tag = WHO_TAG_GUILD
        if secret(tag) or type(tag) ~= "string" or tag == "" then tag = "g-" end
        query = tag .. '"' .. guild .. '"'
    else
        searchBand = (searchBand + 1) % 7
        query = searchBand == 1 and "1-60" or
            (searchBand == 0 and "51-60" or ((searchBand - 2) * 10 + 1) .. "-" .. ((searchBand - 1) * 10))
    end
    local token = tostring(math.random(10000000, 99999999))
    search = { token = token, started = now, phase = "who", candidates = {}, sent = {}, nextSend = now, guild = guild }
    setStatus("Searching")
    lastSearch = now
    local origin = Enum and Enum.SocialWhoOrigin and Enum.SocialWhoOrigin.Social or 1
    trace("SendWho query=" .. query .. ", origin=" .. debugValue(origin))
    local ok, result = pcall(C_FriendList.SendWho, query, origin)
    trace("SendWho call=" .. tostring(ok) .. ", result=" .. debugValue(result)
        .. " (successful call does not confirm a server response)")
    if not ok or secret(result) or result == false then
        releaseWho()
        stop("player search was blocked or failed.")
        return
    end
    addon.Print("AutoGhetto: searching for an opted-in helper. This replaces the Who results.")
end

local function whoResults()
    if searchExpired(GetTime()) then return end
    if not search or search.phase ~= "who" then return end
    if not searchGuildValid() then return end
    if not canStart() then stop("search cancelled because your situation changed.") return end
    local ok, count, total = pcall(C_FriendList.GetNumWhoResults)
    trace("Who result count=" .. debugValue(count) .. ", total=" .. debugValue(total) .. ", call=" .. tostring(ok))
    if not ok or secret(count) or type(count) ~= "number" or count < 0 or count ~= count then
        stop("could not read player search results.")
        return
    end
    local seen, selfName, missingGuild = {}, unitName("player"), false
    if not selfName then stop("could not identify your character.") return end
    for i = 1, math.min(math.floor(count), MAX_RESULTS) do
        local got, info = pcall(C_FriendList.GetWhoInfo, i)
        if not got then stop("could not read player search results.") return end
        if not secret(info) and type(info) == "table" and not (issecrettable and issecrettable(info)) then
            local name = info.fullName
            local key = nameKey(name)
            local guild = info.fullGuildName
            if debugEnabled then
                trace("Who row " .. i .. ": name=" .. debugValue(name) .. ", guild=" .. debugValue(guild)
                    .. ", eligible=" .. tostring(key ~= nil and key ~= selfName and not seen[key]
                        and (not search.guild or sameGuild(search.guild, guild))))
            end
            if search.guild and (secret(guild) or type(guild) ~= "string" or guild == "") then missingGuild = true end
            if key and key ~= selfName and not seen[key] and (not search.guild or sameGuild(search.guild, guild)) then
                seen[key] = true
                search.candidates[#search.candidates + 1] = { name = name, key = key }
            end
        end
    end
    if missingGuild then addon.Print("AutoGhetto: some Who results had no readable guild; those players were not contacted.") end
    trace("Who candidates=" .. #search.candidates)
    search.phase, search.firstBurst = "probing", true
    if #search.candidates == 0 then
        stop(search.guild and "no guild members found in this Who sample; try again later."
            or "no players found in this Who sample; try again later.", "No players")
    end
end

local function receive(packet, sender)
    if secret(packet) or type(packet) ~= "string" or #packet > 32 then return end
    local key = nameKey(sender)
    if not key then return end
    local kind, token = packet:match("^([A-Z]+)|(%d%d%d%d%d%d%d%d)$")
    if not kind then return end
    local now = GetTime()
    trace("received " .. kind .. " from " .. debugValue(sender) .. ", search phase=" .. (search and search.phase or "none"))
    searchExpired(now)
    if search and not searchGuildValid() then return end
    if reservation and now >= reservation.expires then reservation = nil end
    expireOffers(now)
    if debugEnabled and kind == "ASK" then
        local inside, instanceKind = instance()
        trace("helper state: opted-in=" .. tostring(hosting) .. ", ready=" .. tostring(ready)
            .. ", solo=" .. tostring(solo()) .. ", out-of-combat=" .. tostring(outOfCombat())
            .. ", inside=" .. debugValue(inside) .. ", instance type=" .. debugValue(instanceKind)
            .. ", reserved=" .. tostring(reservation ~= nil) .. ", reply cooldown=" .. tostring(now < nextReply))
    end
    if kind == "ASK" and canHost() and not reservation and now >= nextReply then
        nextReply = now + SEND_INTERVAL
        if send(sender, "OFFER|" .. token) then
            offers[key] = { token = token, expires = now + RESERVE_TIMEOUT }
        end
    elseif kind == "RESERVE" and canHost() and not reservation and offers[key]
        and offers[key].token == token then
        offers = {}
        reservation = { key = key, token = token, expires = now + JOIN_TIMEOUT }
        if not send(sender, "READY|" .. token) then reservation = nil end
    elseif kind == "CANCEL" and reservation and reservation.key == key and reservation.token == token then
        reservation = nil
    elseif kind == "GO" and reservation and reservation.key == key and reservation.token == token
        and not reservation.invited and canHost() then
        reservation.invited = true
        local invite = partyAction("InviteUnit") or InviteUnit
        local ok, result = false, nil
        if type(invite) == "function" then ok, result = pcall(invite, sender) end
        trace("Inviting the requester call=" .. tostring(ok) .. ", result=" .. debugValue(result))
        if not ok or secret(result) or result == false then
            reservation = nil
            addon.Print("AutoGhetto: inviting the requester failed or was blocked.")
            send(sender, "FAIL|" .. token)
        else
            addon.Print("AutoGhetto: inviting " .. sender .. ".")
        end
    elseif kind == "OFFER" and search and (search.phase == "probing" or search.phase == "waiting") and token == search.token
        and search.sent[key] and canStart() then
        search.phase, search.peer, search.peerKey, search.deadline = "reserving", sender, key, now + RESERVE_TIMEOUT
        local sent, throttled = send(sender, "RESERVE|" .. token, true)
        if throttled then search.reserveRetry = now + SEND_INTERVAL
        elseif not sent then stop() end
    elseif kind == "READY" and search and search.phase == "reserving" and token == search.token
        and key == search.peerKey and now < search.deadline then
        if not canStart() then stop("your situation changed before the helper could invite you.") return end
        search.phase, search.deadline = "joining", now + JOIN_TIMEOUT
        if send(sender, "GO|" .. token) then
            addon.Print("AutoGhetto: waiting for an invite from " .. search.peer .. ".")
        else stop() end
    elseif kind == "FAIL" and search and search.phase == "joining" and token == search.token
        and key == search.peerKey then
        stop("the helper could not send the invite; check client restrictions.")
    end
end

local function onInvite(name)
    trace("invite from " .. debugValue(name) .. ", matching search="
        .. tostring(search ~= nil and nameKey(name) == search.peerKey))
    local now = GetTime()
    if acceptedInvite and now < acceptedInvite.expires and nameKey(name) == acceptedInvite.key then return end
    acceptedInvite = nil
    if searchExpired(now) or not search or search.phase ~= "joining" or search.inviteAccepted
        or nameKey(name) ~= search.peerKey or not searchGuildValid() or not canStart() then return end
    search.inviteAccepted = true
    if type(AcceptGroup) ~= "function" then
        addon.Print("AutoGhetto: automatic invite acceptance is unavailable; accept the invite manually.")
        return
    end
    local ok, result = pcall(AcceptGroup)
    if not ok or secret(result) or result == false then
        addon.Print("AutoGhetto: invite acceptance failed or was blocked; accept the invite manually.")
    else
        acceptedInvite = { key = nameKey(name), expires = now + JOIN_TIMEOUT }
        addon.Print("AutoGhetto: requested acceptance of the invite from " .. name .. ".")
    end
end

local function clearAcceptedPopup()
    if not acceptedInvite then return end
    if GetTime() >= acceptedInvite.expires then acceptedInvite = nil return end
    if readBoolean(IsInGroup) ~= true or readBoolean(IsInRaid) ~= false
        or unitName("party1") ~= acceptedInvite.key then return end
    if type(StaticPopup_FindVisible) ~= "function" or type(StaticPopup_Hide) ~= "function" then
        acceptedInvite = nil
        addon.Print("AutoGhetto: could not dismiss the accepted invite popup.")
        return
    end
    for _, kind in ipairs({ "PARTY_INVITE", "PARTY_INVITE_XREALM" }) do
        local ok, popup = pcall(StaticPopup_FindVisible, kind)
        if not ok then
            acceptedInvite = nil
            addon.Print("AutoGhetto: could not inspect the accepted invite popup.")
            return
        end
        if popup then
            popup.inviteAccepted = 1
            local hidden = pcall(StaticPopup_Hide, kind)
            if not hidden then addon.Print("AutoGhetto: could not dismiss the accepted invite popup.") end
            acceptedInvite = nil
            return
        end
    end
end

local function onRoster()
    if not canHost() then reservation, offers = nil, {} end
    if searchExpired(GetTime()) then return end
    if search and not searchGuildValid() then return end
    if not search or search.phase ~= "joining" then return end
    if readBoolean(IsInGroup) == false then
        return
    end
    local inside, kind = instance()
    local countOK, count = false, nil
    if type(GetNumSubgroupMembers) == "function" then countOK, count = pcall(GetNumSubgroupMembers) end
    if inside ~= true or kind ~= "party" or not outOfCombat() or readBoolean(IsInRaid) == true then
        stop("group or dungeon changed; no further group actions taken.")
        return
    end
    if not countOK or secret(count) or type(count) ~= "number" or readBoolean(IsInRaid) == nil then return end
    if count == 0 then return end
    if count ~= 1 then
        stop("group size changed; no further group actions taken.")
        return
    end
    local peer = unitName("party1")
    if not peer then return end
    if peer ~= search.peerKey then
        stop("the joined player does not match the chosen helper; no group actions taken.")
        return
    end
    if readBoolean(UnitIsGroupLeader, "party1") == true then
        clearAcceptedPopup()
        search.phase = "leaving"
        if callAction(partyAction("LeaveParty") or LeaveParty, "Leaving the group") then
            stop("leave requested; the game controls when and where you are moved.")
        end
    elseif readBoolean(UnitIsGroupLeader, "player") == true then
        stop("the helper is not group leader; no further group actions taken.")
    end
end

local function tick()
    local now = GetTime()
    if pendingWho then
        local opened = false
        for _, name in ipairs({ "LFGWhoListFrame", "WhoFrame", "FriendsFrame" }) do
            local frame = _G[name]
            if frame and type(frame.IsVisible) == "function" and frame:IsVisible() then opened = true end
        end
        if pendingWho.done or now >= pendingWho.expires or opened then releaseWho() end
    end
    clearAcceptedPopup()
    if not search and not reservation and not next(offers) then return end
    if reservation or next(offers) then
        if not canHost() then reservation, offers = nil, {}
        else
            if reservation and now >= reservation.expires then reservation = nil end
            expireOffers(now)
        end
    end
    if not search then return end
    if searchExpired(now) then return end
    if not searchGuildValid() then return end
    if search.phase == "reserving" and search.reserveRetry and now >= search.reserveRetry then
        if not canStart() then stop("search cancelled because your situation changed.") return end
        local sent, throttled = send(search.peer, "RESERVE|" .. search.token, true)
        if throttled then search.reserveRetry = now + SEND_INTERVAL
        elseif sent then search.reserveRetry = nil
        else stop() return end
    end
    if search.phase == "joining"
        and now >= (search.nextRosterCheck or 0) then
        search.nextRosterCheck = now + 0.25
        onRoster()
        if not search then return end
    end
    if search.phase == "probing" then
        if not canStart() then stop("search cancelled because your situation changed.") return end
        if now >= search.nextSend then
            local limit = search.firstBurst and FIRST_BURST or 1
            search.firstBurst = false
            search.nextSend = now + SEND_INTERVAL
            for _ = 1, limit do
                local candidate = search.candidates[1]
                if not candidate then break end
                search.sent[candidate.key] = true
                local sent, throttled = send(candidate.name, "ASK|" .. search.token, true)
                if not sent then
                    search.sent[candidate.key] = nil
                    if not throttled then stop() return end
                    break
                end
                table.remove(search.candidates, 1)
            end
            if #search.candidates == 0 then
                search.phase, search.deadline = "waiting", now + 8
            end
        end
    end
end

function AutoGhetto:GetOptionsSchema()
    return {
        name = "AutoGhetto",
        description = HOST_DESCRIPTION,
        options = {
            { type = "checkbox", key = "hosting", label = "Offer to help with dungeon exits",
              tooltip = HOST_DESCRIPTION,
              default = false, get = function() return hosting end,
              set = function(value)
                  if type(value) ~= "boolean" then return end
                  hosting = value
                  if not hosting then reservation, offers = nil, {} end
                  if ready and hosting then register() end
              end },
            { type = "checkbox", key = "guildOnly", label = "Use guild members only",
              tooltip = "Search only your guild for helpers. You must be in a guild; this does not change who you offer to help.",
              default = true, get = function() return guildOnly end,
              set = function(value)
                  if type(value) ~= "boolean" then return end
                  if guildOnly ~= value and search then stop("search setting changed; search cancelled.", "Cancelled") end
                  guildOnly = value
              end },
        },
        action = { label = "Dungeon exit", button = "Find a helper",
            tooltip = "Find a willing helper to invite you, then leave their group.",
            run = function() AutoGhetto:Start() end },
    }
end

function AutoGhetto:HandleCommand(message)
    local command = (message or ""):lower():match("^%s*(.-)%s*$")
    if command == "go" then self:Start()
    elseif command == "debug on" or command == "debug off" then
        debugEnabled = command == "debug on"
        addon.Print("AutoGhetto: debug " .. (debugEnabled and "on" or "off") .. " (resets on reload).")
        if debugEnabled then
            local registered
            if self.eventFrame and type(self.eventFrame.IsEventRegistered) == "function" then
                registered = readBoolean(self.eventFrame.IsEventRegistered, self.eventFrame, "WHO_LIST_UPDATE")
            end
            trace("WHO_LIST_UPDATE registration=" .. debugValue(registered)
                .. ", helper opt-in=" .. tostring(hosting) .. ", guild-only=" .. tostring(guildOnly))
        end
    elseif command == "cancel" then
        stop("search cancelled; check your group, as a pending invite may still be accepted.", "Cancelled")
    elseif command == "on" or command == "off" then
        self:GetOptionsSchema().options[1].set(command == "on")
        addon.Print("AutoGhetto: helper opt-in " .. (hosting and "on" or "off") .. ".")
    else
        addon.Print("AutoGhetto: /saboton autoghetto go | cancel | on | off | debug on | debug off")
    end
end

function AutoGhetto:GetPersistentState()
    return { position = position and { x = position.x, y = position.y } or nil }
end

function AutoGhetto:LoadPersistentState(state)
    if type(state) ~= "table" or type(state.position) ~= "table" then return end
    local x, y = state.position.x, state.position.y
    if secret(x) or secret(y) or type(x) ~= "number" or type(y) ~= "number"
        or x ~= x or y ~= y or math.abs(x) > 10000 or math.abs(y) > 10000 then return end
    position = { x = x, y = y }
    self.frame:ClearAllPoints()
    self.frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

function AutoGhetto:OnEnable()
    self.frame = CreateFrame("Frame", "SabotonAutoGhettoFrame", UIParent)
    self.frame:SetSize(76, 80)
    self.frame:SetPoint("CENTER", UIParent, "CENTER", UIParent:GetWidth() / 4, 0)
    self.frame:Hide()

    self.handle = CreateFrame("Frame", nil, self.frame)
    self.handle:SetSize(76, 16)
    self.handle:SetPoint("TOP", self.frame, "TOP")
    local background = self.handle:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0.1, 0.1, 0.1, 0.75)
    local title = self.handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("CENTER")
    title:SetText("GHETTO")
    addon.TimerBars.MakeMovable(self.frame, function() return false end,
        function(x, y) position = { x = x, y = y } end, self.handle)

    self.button = CreateFrame("Button", nil, self.frame)
    self.button:SetSize(36, 36)
    self.button:SetPoint("TOP", self.handle, "BOTTOM", 0, -2)
    self.button:SetNormalTexture("Interface\\Icons\\INV_Misc_Rune_01")
    self.button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    self.button:SetScript("OnClick", function()
        if search then self:HandleCommand("cancel") else self:Start() end
    end)
    self.button:SetScript("OnEnter", function(button)
        if not GameTooltip then return end
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText("AutoGhetto", 1, 1, 1)
        GameTooltip:AddLine(search and "Click to cancel the search." or "Click to find a dungeon-exit helper.", nil, nil, nil, true)
        GameTooltip:AddLine("Drag the header to move. Group actions require leaving combat.", nil, nil, nil, true)
        GameTooltip:Show()
    end)
    self.button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    self.status = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    self.status:SetPoint("TOP", self.button, "BOTTOM", 0, -2)
    self.status:SetText(status)

    local frame = CreateFrame("Frame")
    self.eventFrame = frame
    frame:SetScript("OnEvent", function(_, event, a, b, c, d)
        if event == "CHAT_MSG_ADDON" then
            if not secret(a) and a == PREFIX and not secret(c) and c == "WHISPER" then receive(b, d) end
        elseif event == "PARTY_INVITE_REQUEST" then onInvite(a)
        elseif event == "WHO_LIST_UPDATE" then
            trace("WHO_LIST_UPDATE received; search phase=" .. (search and search.phase or "none")
                .. ", elapsed=" .. (search and ("%.2f"):format(GetTime() - search.started) or "n/a")
                .. " (event may be from another Who query)")
            if pendingWho then pendingWho.done = true end
            whoResults()
        elseif event == "GROUP_ROSTER_UPDATE" or event == "GROUP_JOINED" or event == "PARTY_LEADER_CHANGED" then
            onRoster() updateVisibility()
        elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_REGEN_DISABLED" then
            if not canHost() then reservation, offers = nil, {} end
            if search then
                if search.phase == "joining" then
                    local inside, kind = instance()
                    if inside ~= true or kind ~= "party" or not outOfCombat() then
                        stop("handoff cancelled because your situation changed; check your group.")
                    end
                elseif not canStart() then
                    stop("search cancelled because your situation changed.")
                end
            end
            updateVisibility()
        end
    end)
    frame:SetScript("OnUpdate", tick)
    for _, event in ipairs({ "CHAT_MSG_ADDON", "PARTY_INVITE_REQUEST", "WHO_LIST_UPDATE", "GROUP_ROSTER_UPDATE",
        "GROUP_JOINED", "PARTY_LEADER_CHANGED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_DISABLED" }) do
        local ok = pcall(frame.RegisterEvent, frame, event)
        if not ok then addon.Print("AutoGhetto: could not register " .. event .. ".") end
    end
end

function AutoGhetto:FinishRestore()
    ready = true
    if hosting then register() end
    updateVisibility()
end

addon.RegisterModule("autoghetto", AutoGhetto)
