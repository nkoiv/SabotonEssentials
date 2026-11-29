local _, addon = ...

local AutoGhetto = {}
local PREFIX = "SEGH1"
local HOST_DESCRIPTION = "Help another player leave a dungeon: AutoGhetto can automatically accept their matching group invite. "
    .. "You must be solo, outside instances, and out of combat. They promote you to leader and leave. "
    .. "This opt-in is saved account-wide; turn it off to stop offering."
local SEARCH_TIMEOUT, RESERVE_TIMEOUT, JOIN_TIMEOUT = 75, 12, 20
local MAX_RESULTS, SEND_INTERVAL = 40, 1.25
local hosting, ready = false, false
local search, reservation, nextReply, lastSearch = nil, nil, 0, -math.huge
local offers = {}
local searchBand = 0
local position, status = nil, "Ready"

local function secret(value)
    return issecretvalue and issecretvalue(value)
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
    if not ready or not hosting or not solo() or not outOfCombat() then return false end
    local inside = instance()
    return inside == false
end

local function canStart()
    local inside, kind = instance()
    return solo() and inside == true and kind == "party" and outOfCombat()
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

local function send(name, packet)
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        addon.Print("AutoGhetto: addon messaging is unavailable.")
        return false
    end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, PREFIX, packet, "WHISPER", name)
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

local function stop(message, result)
    local old = search
    search = nil
    if old and old.peer and (old.phase == "reserving" or old.phase == "joining") then
        send(old.peer, "CANCEL|" .. old.token)
    end
    if old then setStatus(result or "Stopped") end
    if message then addon.Print("AutoGhetto: " .. message) end
end

local function searchExpired(now)
    if not search then return false end
    if now - search.started >= SEARCH_TIMEOUT then
        stop("search timed out; check your group before trying again.", "Timed out")
    elseif search.phase == "who" and now - search.started >= 10 then
        stop("player search did not return results.", "No results")
    elseif search.deadline and now >= search.deadline then
        stop(search.phase == "waiting" and "no opted-in helper answered this sample; try again."
            or "the helper did not complete the handoff; check your group.",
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
    local now = GetTime()
    if now - lastSearch < 10 then
        addon.Print("AutoGhetto: wait a few seconds before searching again.")
        return
    end
    if (WhoFrame and WhoFrame.IsShown and WhoFrame:IsShown())
        or (LFGWhoListFrame and LFGWhoListFrame.IsShown and LFGWhoListFrame:IsShown()) then
        addon.Print("AutoGhetto: close the Who list before searching.")
        return
    end
    searchBand = (searchBand + 1) % 7
    local query = searchBand == 1 and "1-60" or
        (searchBand == 0 and "51-60" or ((searchBand - 2) * 10 + 1) .. "-" .. ((searchBand - 1) * 10))
    local token = tostring(math.random(10000000, 99999999))
    search = { token = token, started = now, phase = "who", candidates = {}, sent = {}, nextSend = now }
    setStatus("Searching")
    lastSearch = now
    local origin = Enum and Enum.SocialWhoOrigin and Enum.SocialWhoOrigin.Social or 1
    local ok, result = pcall(C_FriendList.SendWho, query, origin)
    if not ok or secret(result) or result == false then
        stop("player search was blocked or failed.")
        return
    end
    addon.Print("AutoGhetto: searching for an opted-in helper. This replaces the Who results.")
end

local function whoResults()
    if searchExpired(GetTime()) then return end
    if not search or search.phase ~= "who" then return end
    if not canStart() then stop("search cancelled because your situation changed.") return end
    local ok, count = pcall(C_FriendList.GetNumWhoResults)
    if not ok or secret(count) or type(count) ~= "number" or count < 0 or count ~= count then
        stop("could not read player search results.")
        return
    end
    local seen, selfName = {}, unitName("player")
    if not selfName then stop("could not identify your character.") return end
    for i = 1, math.min(math.floor(count), MAX_RESULTS) do
        local got, info = pcall(C_FriendList.GetWhoInfo, i)
        if not got then stop("could not read player search results.") return end
        if not secret(info) and type(info) == "table" and not (issecrettable and issecrettable(info)) then
            local name = info.fullName
            local key = nameKey(name)
            if key and key ~= selfName and not seen[key] then
                seen[key] = true
                search.candidates[#search.candidates + 1] = { name = name, key = key }
            end
        end
    end
    search.phase = "probing"
    if #search.candidates == 0 then stop("no players found in this Who sample; try again later.", "No players") end
end

local function receive(packet, sender)
    if secret(packet) or type(packet) ~= "string" or #packet > 32 then return end
    local key = nameKey(sender)
    if not key then return end
    local kind, token = packet:match("^([A-Z]+)|(%d%d%d%d%d%d%d%d)$")
    if not kind then return end
    local now = GetTime()
    searchExpired(now)
    if reservation and now >= reservation.expires then reservation = nil end
    expireOffers(now)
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
    elseif kind == "OFFER" and search and (search.phase == "probing" or search.phase == "waiting") and token == search.token
        and search.sent[key] and canStart() then
        search.phase, search.peer, search.peerKey, search.deadline = "reserving", sender, key, now + RESERVE_TIMEOUT
        if not send(sender, "RESERVE|" .. token) then stop() end
    elseif kind == "READY" and search and search.phase == "reserving" and token == search.token
        and key == search.peerKey and now < search.deadline then
        if not canStart() then stop("your situation changed before inviting the helper.") return end
        search.phase, search.deadline = "joining", now + JOIN_TIMEOUT
        if callAction(partyAction("InviteUnit") or InviteUnit, "Inviting the helper", search.peer) then
            addon.Print("AutoGhetto: inviting " .. search.peer .. ".")
        end
    end
end

local function onInvite(name)
    local now = GetTime()
    if not reservation or now >= reservation.expires or nameKey(name) ~= reservation.key or not canHost() then return end
    reservation = nil
    if type(AcceptGroup) ~= "function" then
        addon.Print("AutoGhetto: automatic invite acceptance is unavailable; accept the invite manually.")
        return
    end
    local ok, result = pcall(AcceptGroup)
    if not ok or secret(result) or result == false then
        addon.Print("AutoGhetto: invite acceptance failed or was blocked; accept the invite manually.")
    else
        addon.Print("AutoGhetto: requested acceptance of the invite from " .. name .. ".")
    end
end

local function onRoster()
    if not canHost() then reservation, offers = nil, {} end
    if searchExpired(GetTime()) then return end
    if not search or (search.phase ~= "joining" and search.phase ~= "promoting") then return end
    if readBoolean(IsInGroup) == false then
        if search.phase == "promoting" then stop("group changed before the handoff completed.") end
        return
    end
    local inside, kind = instance()
    local countOK, count = false, nil
    if type(GetNumSubgroupMembers) == "function" then countOK, count = pcall(GetNumSubgroupMembers) end
    if not countOK or secret(count) or count ~= 1 or readBoolean(IsInRaid) ~= false
        or unitName("party1") ~= search.peerKey or inside ~= true or kind ~= "party" or not outOfCombat() then
        stop("group or dungeon changed; no further group actions taken.")
        return
    end
    if search.phase == "joining" then
        if readBoolean(UnitIsGroupLeader, "player") ~= true then
            stop("you are not group leader; no further group actions taken.")
            return
        end
        search.phase = "promoting"
        if callAction(partyAction("PromoteToLeader") or PromoteToLeader, "Promoting the helper", "party1") then
            addon.Print("AutoGhetto: waiting for the helper to become leader.")
        end
    elseif readBoolean(UnitIsGroupLeader, "party1") == true then
        search.phase = "leaving"
        if callAction(partyAction("LeaveParty") or LeaveParty, "Leaving the group") then
            stop("leave requested; the game controls when and where you are moved.")
        end
    end
end

local function tick()
    if not search and not reservation and not next(offers) then return end
    local now = GetTime()
    if reservation or next(offers) then
        if not canHost() then reservation, offers = nil, {}
        else
            if reservation and now >= reservation.expires then reservation = nil end
            expireOffers(now)
        end
    end
    if not search then return end
    if searchExpired(now) then return end
    if search.phase == "probing" then
        if not canStart() then stop("search cancelled because your situation changed.") return end
        if now >= search.nextSend then
            local candidate = table.remove(search.candidates, 1)
            if candidate then
                search.sent[candidate.key] = true
                search.nextSend = now + SEND_INTERVAL
                if #search.candidates == 0 then
                    search.phase, search.deadline = "waiting", now + 8
                end
                if not send(candidate.name, "ASK|" .. search.token) then stop() end
            else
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
        },
        action = { label = "Dungeon exit", button = "Find a helper",
            tooltip = "Search for a willing helper and leave a solo dungeon group after handing them leadership.",
            run = function() AutoGhetto:Start() end },
    }
end

function AutoGhetto:HandleCommand(message)
    local command = (message or ""):lower():match("^%s*(.-)%s*$")
    if command == "go" then self:Start()
    elseif command == "cancel" then
        stop("search cancelled; check your group, as a pending invite may still be accepted.", "Cancelled")
    elseif command == "on" or command == "off" then
        self:GetOptionsSchema().options[1].set(command == "on")
        addon.Print("AutoGhetto: helper opt-in " .. (hosting and "on" or "off") .. ".")
    else
        addon.Print("AutoGhetto: /saboton autoghetto go | cancel | on | off")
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
    frame:SetScript("OnEvent", function(_, event, a, b, c, d)
        if event == "CHAT_MSG_ADDON" then
            if not secret(a) and a == PREFIX and not secret(c) and c == "WHISPER" then receive(b, d) end
        elseif event == "PARTY_INVITE_REQUEST" then onInvite(a)
        elseif event == "WHO_LIST_UPDATE" then whoResults()
        elseif event == "GROUP_ROSTER_UPDATE" then onRoster() updateVisibility()
        elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_REGEN_DISABLED" then
            if not canHost() then reservation, offers = nil, {} end
            if search then
                if search.phase == "joining" or search.phase == "promoting" then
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
        "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_DISABLED" }) do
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
