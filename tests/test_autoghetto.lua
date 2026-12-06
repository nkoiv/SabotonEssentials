local now, current, queue, clients
local function setup()
    now, queue, clients = 100, {}, {}
end

local function client(name, inside)
    local c = { name = name, inside = inside, kind = inside and "party" or "none", messages = {},
        sent = {}, invites = {}, accepted = 0, promotions = 0, leaves = 0, who = {},
        whoEvents = { FriendsFrame = true, LFGWhoListFrame = true } }
    clients[name:lower()] = c
    local addon = { modules = {}, Print = function(message) c.messages[#c.messages + 1] = message end }
    function addon.RegisterModule(key, module) addon.modules[key] = module end
    function addon.SaveSettings() c.saves = (c.saves or 0) + 1 c.saved = c.module:GetPersistentState() end
    current = c
    assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
    assert(loadfile("src/Modules/AutoGhetto.lua"))("SabotonEssentials", addon)
    c.module = assert(addon.modules.autoghetto)
    current = c
    c.module:OnEnable()
    c.module:FinishRestore()
    c.initialGuildOnly = c.module:GetOptionsSchema().options[2].get()
    c.module:GetOptionsSchema().options[2].set(false)
    return c
end

function issecretvalue() return false end
function issecrettable() return false end
function GetTime() return now end
function IsInGroup() return current.group or false end
function IsInRaid() return current.raid or false end
function IsInInstance() return current.inside, current.kind end
function InCombatLockdown() return current.combat or nil end
function UnitName(unit)
    if unit == "player" then return current.name end
    if unit == "party1" then return current.peer, current.peerSecond end
end
function UnitIsGroupLeader(unit)
    if unit == "player" then return current.leader == "player" end
    if unit == "party1" then return current.leader == "peer" end
end
function GetNumSubgroupMembers() return current.members or 0 end
function GetGuildInfo(unit) assert(unit == "player") return current.guild end
function GetNormalizedRealmName() return "HomeRealm" end
WHO_TAG_GUILD = "g-"
local function whoWindow(name)
    return {
        IsVisible = function() return current.openWho == name end,
        IsEventRegistered = function() return current.whoEvents[name] end,
        UnregisterEvent = function() current.whoEvents[name] = false end,
        RegisterEvent = function() current.whoEvents[name] = true end,
    }
end
FriendsFrame, LFGWhoListFrame = whoWindow("FriendsFrame"), whoWindow("LFGWhoListFrame")
WhoFrame = whoWindow("WhoFrame")
UIParent = {
    GetWidth = function() return 1000 end,
    GetCenter = function() return 500, 400 end,
}
local methods = {}
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetPoint(_, _, _, x, y) self.x, self.y = x or 0, y or 0 end
function methods:ClearAllPoints() end
function methods:SetHeight(height) self.height = height end
function methods:SetMovable() end
function methods:SetClampedToScreen() end
function methods:EnableMouse(value) self.mouse = value end
function methods:RegisterForDrag() end
function methods:SetNormalTexture(texture) self.normal = texture end
function methods:SetHighlightTexture(texture) self.highlight = texture end
function methods:SetText(text) self.text = text end
function methods:SetAllPoints() end
function methods:SetColorTexture() end
function methods:Hide() self.shown = false end
function methods:SetShown(value) self.shown = value end
function methods:GetCenter() return 500 + self.x, 400 + self.y end
function methods:StartMoving() self.moving = true end
function methods:StopMovingOrSizing() self.moving = false end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:IsEventRegistered(event) return self.events[event] or false end
function methods:SetScript(name, fn) self.scripts[name] = fn end
function methods:CreateTexture()
    return setmetatable({ events = {}, scripts = {}, x = 0, y = 0 }, { __index = methods })
end
function methods:CreateFontString()
    return setmetatable({ events = {}, scripts = {}, x = 0, y = 0 }, { __index = methods })
end
function CreateFrame()
    local frame = { events = {}, scripts = {} }
    frame.x, frame.y = 0, 0
    setmetatable(frame, { __index = methods })
    current.frame = frame
    return frame
end
C_FriendList = {
    SetWhoToUi = function(value) current.whoToUi = value end,
    SendWho = function(query) current.query = query end,
    GetNumWhoResults = function() return #current.who end,
    GetWhoInfo = function(index)
        local info = current.who[index]
        return type(info) == "table" and info or { fullName = info }
    end,
}
C_ChatInfo = {
    RegisterAddonMessagePrefix = function() return 0 end,
    SendAddonMessage = function(prefix, packet, channel, target)
        local sender = current
        sender.sent[#sender.sent + 1] = { packet = packet, target = target }
        queue[#queue + 1] = { sender = sender.name, target = target, prefix = prefix, packet = packet, channel = channel }
        return 0
    end,
}
C_PartyInfo = {
    InviteUnit = function(name) current.invites[#current.invites + 1] = name end,
    PromoteToLeader = function(name) current.promotedName = name current.promotions = current.promotions + 1 end,
    LeaveParty = function() current.leaves = current.leaves + 1 end,
}
function AcceptGroup() current.accepted = current.accepted + 1 end
function StaticPopup_FindVisible(kind)
    if current.popup and current.popup.kind == kind then return current.popup end
end
function StaticPopup_Hide(kind)
    assert(current.popup and current.popup.kind == kind and current.popup.inviteAccepted == 1)
    current.hiddenPopup = current.popup
    current.popup = nil
end

local function event(c, name, ...)
    current = c
    assert(c.frame.events[name], name)
    c.frame.scripts.OnEvent(c.frame, name, ...)
end
local function tick(c, elapsed)
    now = now + (elapsed or 0)
    current = c
    c.frame.scripts.OnUpdate(c.frame, elapsed or 0)
end
local function deliver()
    while #queue > 0 do
        local item = table.remove(queue, 1)
        local target = clients[item.target:lower()]
        if target then event(target, "CHAT_MSG_ADDON", item.prefix, item.packet, item.channel, item.sender) end
    end
end
local function host(c, enabled)
    current = c
    c.module:GetOptionsSchema().options[1].set(enabled)
end
local function useGuild(c, enabled)
    current = c
    c.module:GetOptionsSchema().options[2].set(enabled)
end
local function start(c, names)
    c.who = names
    current = c
    c.module:GetOptionsSchema().action.run()
    event(c, "WHO_LIST_UPDATE")
    tick(c)
    deliver()
end
local function group(c, peer, leader, members)
    c.group, c.peer, c.leader, c.members = true, peer, leader, members or 1
    event(c, "GROUP_ROSTER_UPDATE")
end

local function hasMessage(c, text)
    for _, message in ipairs(c.messages) do
        if message:find(text, 1, true) then return true end
    end
    return false
end

-- Debug is opt-in and reports a missing Who event without claiming the
-- server accepted the request. Turning it off stops diagnostic output.
setup()
local debugGuest = client("DebugGuest", true)
debugGuest.guild = "The Guild"
useGuild(debugGuest, true)
current = debugGuest
debugGuest.module:HandleCommand("debug on")
debugGuest.module:Start()
tick(debugGuest, 10)
assert(hasMessage(debugGuest, "WHO_LIST_UPDATE registration=true"))
assert(hasMessage(debugGuest, 'SendWho query=g-"The Guild"'))
assert(hasMessage(debugGuest, "successful call does not confirm a server response"))
assert(hasMessage(debugGuest, "event received=false"))
assert(hasMessage(debugGuest, "player search did not return results"))
current = debugGuest
debugGuest.module:HandleCommand("debug off")
local messageCount = #debugGuest.messages
event(debugGuest, "WHO_LIST_UPDATE")
assert(#debugGuest.messages == messageCount, "debug off must suppress diagnostic events")

setup()
debugGuest = client("DebugGuest", true)
current = debugGuest
debugGuest.module:Start()
event(debugGuest, "WHO_LIST_UPDATE")
assert(not hasMessage(debugGuest, "AutoGhetto debug"), "a fresh module must not enable debugging")

setup()
debugGuest = client("DebugGuest", true)
current = debugGuest
debugGuest.module:HandleCommand("debug on")
local originalSendWho = C_FriendList.SendWho
C_FriendList.SendWho = function() error("blocked by client") end
debugGuest.module:Start()
C_FriendList.SendWho = originalSendWho
assert(hasMessage(debugGuest, "SendWho call=false"))
assert(hasMessage(debugGuest, "blocked by client"))
assert(debugGuest.whoEvents.FriendsFrame and debugGuest.whoEvents.LFGWhoListFrame)

-- Both clients can trace discovery and the helper's eligibility without
-- changing the matching handshake.
setup()
debugGuest = client("DebugGuest", true)
local debugHelper = client("DebugHelper", false)
host(debugHelper, true)
current = debugGuest
debugGuest.module:HandleCommand("debug on")
current = debugHelper
debugHelper.module:HandleCommand("debug on")
start(debugGuest, { "DebugHelper" })
assert(hasMessage(debugGuest, "WHO_LIST_UPDATE received"))
assert(hasMessage(debugGuest, "Who row 1: name=DebugHelper"))
assert(hasMessage(debugGuest, "Who candidates=1"))
assert(hasMessage(debugGuest, "send ASK to DebugHelper"))
assert(hasMessage(debugHelper, "received ASK from DebugGuest"))
assert(hasMessage(debugHelper, "helper state: opted-in=true, ready=true, solo=true"))
assert(hasMessage(debugGuest, "received READY from DebugHelper"))
assert(#debugHelper.invites == 1, "debugging must not change the handshake")

-- The compact button is visible only while solo in a dungeon and starts at
-- three quarters of the screen width. Its header saves and restores movement.
setup()
local guest, helper = client("Guest", true), client("Helper", false)
assert(guest.initialGuildOnly and helper.initialGuildOnly, "guild-only search must default on")
assert(guest.module.frame.shown and guest.module.frame.x == 250 and guest.module.frame.y == 0)
assert(not helper.module.frame.shown)
current = guest
guest.module.handle.scripts.OnDragStart()
assert(guest.module.frame.moving)
guest.module.frame.x, guest.module.frame.y = 125, -70
guest.module.handle.scripts.OnDragStop()
assert(guest.saved.position.x == 125 and guest.saved.position.y == -70 and guest.saves == 1)
guest.module.frame.x, guest.module.frame.y = 0, 0
guest.module:LoadPersistentState(guest.saved)
assert(guest.module.frame.x == 125 and guest.module.frame.y == -70)
guest.module:LoadPersistentState({ position = { x = math.huge, y = 0 } })
assert(guest.module.frame.x == 125 and guest.module.frame.y == -70)
guest.group = true
event(guest, "GROUP_ROSTER_UPDATE")
assert(not guest.module.frame.shown)
guest.group = false
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.module.frame.shown)
guest.kind = "raid"
event(guest, "ZONE_CHANGED_NEW_AREA")
assert(not guest.module.frame.shown)
guest.kind, guest.combat = "party", true
event(guest, "PLAYER_REGEN_DISABLED")
assert(guest.module.frame.shown)
current = guest
guest.module.handle.scripts.OnDragStart()
assert(not guest.module.frame.moving, "movement must be blocked in combat")

-- A completed search with no responses reports the timeout and can be retried.
setup()
guest = client("Guest", true)
guest.who = { "Other" }
current = guest
guest.module.button.scripts.OnClick()
assert(guest.module.status.text == "Searching")
event(guest, "WHO_LIST_UPDATE")
tick(guest)
tick(guest, 1.25)
tick(guest, 6.74)
assert(guest.module.status.text == "Searching")
tick(guest, 0.01)
assert(guest.module.status.text == "No helper")
tick(guest, 2)
current = guest
guest.module.button.scripts.OnClick()
assert(guest.module.status.text == "Searching")
guest.module.button.scripts.OnClick()
assert(guest.module.status.text == "Cancelled")

-- The first eight candidates are contacted together; subsequent probes are
-- paced, and the response window starts after the final successful probe.
setup()
guest = client("Guest", true)
for i = 1, 40 do guest.who[i] = "Other" .. i end
current = guest
guest.module.button.scripts.OnClick()
event(guest, "WHO_LIST_UPDATE")
tick(guest)
assert(#guest.sent == 8)
tick(guest, 1.24)
assert(#guest.sent == 8)
for i = 1, 32 do tick(guest, i == 1 and 0.01 or 1.25) end
assert(#guest.sent == 40 and guest.module.status.text == "Searching")
tick(guest, 1.25)
tick(guest, 6.74)
assert(guest.module.status.text == "Searching")
tick(guest, 0.01)
assert(guest.module.status.text == "No helper" and #guest.sent == 40)

-- A helper at the end of the initial burst is reached without waiting for
-- the seven earlier, nonresponding players.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Other1", "Other2", "Other3", "Other4", "Other5", "Other6", "Other7", "Helper" })
assert(#helper.invites == 1 and helper.invites[1] == "Guest" and #guest.invites == 0)
assert(#guest.sent == 10 and now == 100)

-- A throttled probe stays queued and cannot authorize an unsolicited offer.
setup()
guest = client("Guest", true)
guest.who = { "Other", "Helper" }
local originalSend = C_ChatInfo.SendAddonMessage
local throttled = false
C_ChatInfo.SendAddonMessage = function(prefix, packet, channel, target)
    if target == "Helper" and not throttled then throttled = true return 3 end
    return originalSend(prefix, packet, channel, target)
end
current = guest
guest.module:Start()
event(guest, "WHO_LIST_UPDATE")
tick(guest)
local probeToken = assert(guest.sent[1].packet:match("^ASK|(%d+)$"))
event(guest, "CHAT_MSG_ADDON", "SEGH2", "OFFER|" .. probeToken, "WHISPER", "Helper")
assert(#guest.sent == 1 and #guest.invites == 0)
tick(guest, 1.25)
C_ChatInfo.SendAddonMessage = originalSend
assert(#guest.sent == 2 and guest.sent[2].target == "Helper")

-- A throttle after an offer delays the reservation rather than abandoning
-- the selected helper; the existing handshake still completes.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
local reserveAttempts = 0
originalSend = C_ChatInfo.SendAddonMessage
C_ChatInfo.SendAddonMessage = function(prefix, packet, channel, target)
    if packet:match("^RESERVE|") then
        reserveAttempts = reserveAttempts + 1
        if reserveAttempts == 1 then return 3 end
    end
    return originalSend(prefix, packet, channel, target)
end
start(guest, { "Helper" })
assert(reserveAttempts == 1 and #guest.invites == 0)
tick(guest, 1.25)
deliver()
C_ChatInfo.SendAddonMessage = originalSend
assert(reserveAttempts == 2 and #helper.invites == 1 and #guest.invites == 0)

-- A reservation that remains throttled stops at its deadline without an
-- invite, and reports the cause rather than claiming the helper failed to join.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
originalSend = C_ChatInfo.SendAddonMessage
C_ChatInfo.SendAddonMessage = function(prefix, packet, channel, target)
    if packet:match("^RESERVE|") then return 8 end
    return originalSend(prefix, packet, channel, target)
end
start(guest, { "Helper" })
tick(guest, 11.99)
tick(guest, 0.01)
C_ChatInfo.SendAddonMessage = originalSend
assert(#guest.invites == 0 and guest.module.status.text == "Timed out")
assert(hasMessage(guest, "reservation was repeatedly throttled"))

-- A stalled search is bounded by the overall 75-second deadline.
setup()
guest = client("Guest", true)
guest.who = { "Other" }
current = guest
guest.module.button.scripts.OnClick()
event(guest, "WHO_LIST_UPDATE")
tick(guest, 74.99)
assert(guest.module.status.text == "Searching")
tick(guest, 0.01)
assert(guest.module.status.text == "Timed out")

-- The helper invites, and the requester accepts only the matching invite and
-- leaves only after observing the helper as leader of the correct group.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Guest", "Helper" })
assert(guest.query == "1-60" and #helper.invites == 1 and helper.invites[1] == "Guest" and #guest.invites == 0)
event(guest, "PARTY_INVITE_REQUEST", "SomeoneElse")
assert(guest.accepted == 0)
event(guest, "PARTY_INVITE_REQUEST", "Helper")
event(guest, "PARTY_INVITE_REQUEST", "Helper")
assert(guest.accepted == 1)
guest.popup = { kind = "PARTY_INVITE" }
group(guest, "Helper", "peer")
assert(guest.hiddenPopup and guest.hiddenPopup.inviteAccepted == 1 and not guest.popup,
    "the accepted invite popup should be dismissed before leaving the confirmed group")
assert(guest.promotions == 0 and guest.leaves == 1)
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.leaves == 1)

-- A helper must not invite until the requester has received READY and sent GO.
-- Duplicate or mismatched GO packets cannot cause another invite.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
assert(#helper.invites == 0)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Stranger")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|87654321", "WHISPER", "Guest")
assert(#helper.invites == 0)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
assert(#helper.invites == 1 and helper.invites[1] == "Guest")

-- Old-protocol clients must not participate in the reversed invite flow.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH1", "ASK|12345678", "WHISPER", "Guest")
assert(#helper.sent == 0 and #helper.invites == 0)

-- A blocked helper invite is reported to both players and ends the search.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
local inviteUnit = C_PartyInfo.InviteUnit
C_PartyInfo.InviteUnit = function() error("blocked") end
start(guest, { "Helper" })
C_PartyInfo.InviteUnit = inviteUnit
assert(hasMessage(helper, "inviting the requester failed or was blocked"))
assert(hasMessage(guest, "helper could not send the invite"))
event(guest, "PARTY_INVITE_REQUEST", "Helper")
assert(guest.accepted == 0 and guest.leaves == 0)

-- Cancellation before GO invalidates the helper reservation.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "CANCEL|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
assert(#helper.invites == 0)

-- Expired invitations must not be accepted even without an intervening tick.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
now = now + 20
event(guest, "PARTY_INVITE_REQUEST", "Helper")
assert(guest.accepted == 0 and guest.module.status.text == "Timed out")

-- Guild-only mode queries all guild levels and never probes similarly named
-- guilds, other realms, or rows whose guild is unavailable.
setup()
guest, helper = client("Guest", true), client("Helper", false)
guest.guild, helper.guild = "The Guild", "The Guild"
host(helper, true)
useGuild(guest, true)
start(guest, {
    { fullName = "Other", fullGuildName = "The Guild Friends" },
    { fullName = "Remote", fullGuildName = "The Guild-OtherRealm" },
    { fullName = "Unknown" },
    { fullName = "Helper", fullGuildName = "The Guild-HomeRealm" },
})
assert(guest.query == 'g-"The Guild"' and #helper.invites == 1 and helper.invites[1] == "Guest")
assert(#guest.sent == 3 and guest.sent[1].target == "Helper" and guest.sent[2].target == "Helper")
local warnedMissingGuild
for _, message in ipairs(guest.messages) do
    if message:find("no readable guild", 1, true) then warnedMissingGuild = true end
end
assert(warnedMissingGuild, "unreadable guild names must be reported")

-- A guild search requires a readable guild and respects localized Who tags.
setup()
guest = client("Guest", true)
useGuild(guest, true)
current = guest
guest.module:Start()
assert(not guest.query and guest.messages[#guest.messages]:find("join a guild", 1, true))
guest.guild = "The Guild"
WHO_TAG_GUILD = "custom-"
guest.module:Start()
assert(guest.query == 'custom-"The Guild"')
WHO_TAG_GUILD = "g-"

-- Changing the guild or its filter must cancel an in-flight guild search.
for _, change in ipairs({ "guild", "setting" }) do
    setup()
    guest = client("Guest", true)
    guest.guild = "The Guild"
    useGuild(guest, true)
    guest.who = { { fullName = "Helper", fullGuildName = "The Guild" } }
    current = guest
    guest.module:Start()
    if change == "guild" then guest.guild = "Another Guild" else useGuild(guest, false) end
    event(guest, "WHO_LIST_UPDATE")
    tick(guest)
    assert(#guest.sent == 0 and guest.module.status.text == "Cancelled", change)
end

-- A surname split across UnitName returns must still match the chosen helper.
setup()
guest, helper = client("Guest", true), client("Helper Axe", false)
host(helper, true)
start(guest, { "Helper Axe" })
guest.peerSecond = "Axe"
group(guest, "Helper", "peer")
assert(guest.leaves == 1 and guest.promotions == 0)

-- A background Who request must restore only registrations it changed, after
-- the event dispatch, including cancellation and a late response.
setup()
guest = client("Guest", true)
guest.whoEvents.LFGWhoListFrame = false
current = guest
guest.module:Start()
assert(guest.whoToUi and not guest.whoEvents.FriendsFrame and not guest.whoEvents.LFGWhoListFrame)
guest.module:HandleCommand("cancel")
assert(not guest.whoEvents.FriendsFrame)
event(guest, "WHO_LIST_UPDATE")
assert(not guest.whoEvents.FriendsFrame, "restore after Who event dispatch, not inside it")
tick(guest)
assert(not guest.whoToUi and guest.whoEvents.FriendsFrame and not guest.whoEvents.LFGWhoListFrame)

-- A failed or timed-out Who request must restore the client's event handlers.
for _, failure in ipairs({ "send", "timeout" }) do
    setup()
    guest = client("Guest", true)
    local sendWho = C_FriendList.SendWho
    if failure == "send" then C_FriendList.SendWho = function() error("blocked") end end
    current = guest
    guest.module:Start()
    C_FriendList.SendWho = sendWho
    if failure == "timeout" then tick(guest, 10) end
    assert(guest.whoEvents.FriendsFrame and guest.whoEvents.LFGWhoListFrame and not guest.whoToUi, failure)
end

-- A manually opened Who window keeps its routing and registration.
setup()
guest = client("Guest", true)
current = guest
guest.module:Start()
guest.openWho = "FriendsFrame"
tick(guest)
assert(guest.whoToUi and guest.whoEvents.FriendsFrame)

-- A newer invite invalidates the accepted-invite popup cleanup.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
event(guest, "PARTY_INVITE_REQUEST", "Helper")
event(guest, "PARTY_INVITE_REQUEST", "SomeoneElse")
guest.popup = { kind = "PARTY_INVITE" }
group(guest, "Helper", "peer")
tick(guest)
assert(guest.popup and not guest.hiddenPopup, "never hide a newer unrelated invite")

-- A failed acceptance must leave the invitation popup for the requester.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
local acceptGroup = AcceptGroup
AcceptGroup = function() return false end
event(guest, "PARTY_INVITE_REQUEST", "Helper")
AcceptGroup = acceptGroup
guest.popup = { kind = "PARTY_INVITE" }
group(guest, "Helper", "peer")
tick(guest)
assert(guest.popup and not guest.hiddenPopup)

-- Roster data can become readable after the group event; leadership can also
-- change without a subsequent roster event.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
group(guest, nil, nil)
assert(guest.promotions == 0 and guest.leaves == 0)
guest.peer = "Helper"
tick(guest)
assert(guest.promotions == 0 and guest.leaves == 0)
guest.leader = "peer"
tick(guest, 0.25)
assert(guest.leaves == 1)

-- Wait for the client's leader flag rather than acting on an incomplete roster.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
group(guest, "Helper", nil)
assert(guest.promotions == 0 and guest.leaves == 0)
guest.leader = "peer"
tick(guest)
assert(guest.leaves == 1 and guest.promotions == 0)

-- Offers that arrive after the final probe must still be usable.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
current = guest
guest.who = { "Helper" }
guest.module:Start()
event(guest, "WHO_LIST_UPDATE")
tick(guest)
tick(guest, 1.25)
deliver()
assert(#helper.invites == 1 and #guest.invites == 0)

-- A response from a player who was not probed cannot select a helper.
setup()
guest, helper = client("Guest", true), client("Helper", false)
current = guest
guest.who = { "Helper" }
guest.module:Start()
event(guest, "WHO_LIST_UPDATE")
tick(guest)
local token = assert(guest.sent[1].packet:match("^ASK|(%d+)$"))
event(guest, "CHAT_MSG_ADDON", "SEGH2", "OFFER|" .. token, "WHISPER", "Stranger")
event(guest, "CHAT_MSG_ADDON", "SEGH2", "READY|" .. token, "WHISPER", "Stranger")
assert(#guest.invites == 0 and #guest.sent == 1)

-- No opt-in or group membership prevents hosting.
for _, condition in ipairs({ "disabled", "group" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", false)
    if condition ~= "disabled" then host(helper, true) end
    if condition == "group" then helper.group = true end
    start(guest, { "Helper" })
    assert(#helper.sent == 0 and #helper.invites == 0, condition)
    event(guest, "PARTY_INVITE_REQUEST", "Helper")
    assert(guest.accepted == 0, condition)
end

-- A solo helper can assist from another instance type or in combat, but the requester
-- must still observe the helper as leader before leaving.
for _, condition in ipairs({ "outside", "raid", "combat" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", condition == "raid")
    if condition == "raid" then helper.kind = "raid" end
    helper.combat = condition == "combat"
    host(helper, true)
    start(guest, { "Helper" })
    assert(#helper.invites == 1 and #guest.invites == 0, condition .. ": helper should invite")
    event(guest, "PARTY_INVITE_REQUEST", "Helper")
    assert(guest.accepted == 1, condition .. ": requester should accept")
    group(guest, "Helper", "peer")
    assert(guest.promotions == 0 and guest.leaves == 1, condition .. ": leave helper's group")
end

-- An unsolicited or expired reservation cannot authorize inviting.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
assert(#helper.sent == 0 and #helper.invites == 0)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
tick(helper, 21)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
assert(#helper.invites == 0)

-- Cancelling revokes an outstanding reservation, but never changes a group.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
current = guest
guest.module:HandleCommand("cancel")
deliver()
event(guest, "PARTY_INVITE_REQUEST", "Helper")
assert(guest.accepted == 0 and guest.leaves == 0)

-- A requester entering combat before the group forms revokes the reservation.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
guest.combat = true
event(guest, "PLAYER_REGEN_DISABLED")
deliver()
event(guest, "PARTY_INVITE_REQUEST", "Helper")
assert(guest.accepted == 0)

-- Opting out or changing circumstances after an offer revokes it.
for _, condition in ipairs({ "off", "group" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", false)
    host(helper, true)
    event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
    if condition == "off" then host(helper, false)
    elseif condition == "group" then helper.group = true end
    tick(helper)
    helper.group, helper.inside, helper.combat = false, false, false
    event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
    event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
    assert(#helper.invites == 0, condition)
end

-- A helper in a dungeon cannot offer or keep an offer after entering one.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
assert(#helper.sent == 1, "an outdoor helper should offer")
helper.inside, helper.kind = true, "party"
event(helper, "ZONE_CHANGED_NEW_AREA")
tick(helper)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "RESERVE|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH2", "GO|12345678", "WHISPER", "Guest")
assert(#helper.sent == 1 and #helper.invites == 0,
    "entering a dungeon must revoke the offer and prevent inviting")

-- A request received while already in a dungeon must not produce an offer.
setup()
guest, helper = client("Guest", true), client("Helper", true)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH2", "ASK|12345678", "WHISPER", "Guest")
assert(#helper.sent == 0, "a solo helper in a dungeon must not offer")

-- Never promote or leave an unrelated or larger group.
for _, condition in ipairs({ "wrong-peer", "extra-member", "raid", "combat", "outside" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", false)
    host(helper, true)
    start(guest, { "Helper" })
    if condition == "raid" then guest.raid = true end
    if condition == "combat" then guest.combat = true end
    if condition == "outside" then guest.inside = false end
    group(guest, condition == "wrong-peer" and "Other" or "Helper", "player",
        condition == "extra-member" and 2 or 1)
    assert(guest.promotions == 0 and guest.leaves == 0, condition)
end

-- Group changes before leadership becomes readable must not trigger leaving.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
group(guest, "Helper", nil)
guest.leader, guest.members = "peer", 2
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.promotions == 0 and guest.leaves == 0)

-- A group led by the requester must not be changed.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
group(guest, "Helper", "player")
guest.leader = "peer"
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.leaves == 0 and hasMessage(guest, "helper is not group leader"))

-- A late roster event must not perform group actions after the deadline.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
now = now + 21
group(guest, "Helper", "player")
assert(guest.promotions == 0 and guest.leaves == 0)

-- Requesters must be alone in a dungeon and outside combat.
for _, condition in ipairs({ "outside", "group", "combat", "raid" }) do
    setup()
    guest = client("Guest", true)
    if condition == "outside" then guest.inside = false end
    if condition == "group" then guest.group = true end
    if condition == "combat" then guest.combat = true end
    if condition == "raid" then guest.raid = true end
    current = guest
    guest.module:Start()
    assert(guest.query == nil, condition)
end

-- Late Who results are discarded even if no update tick ran first.
setup()
guest = client("Guest", true)
guest.who = { "Helper" }
current = guest
guest.module:Start()
now = now + 10
event(guest, "WHO_LIST_UPDATE")
tick(guest)
assert(#guest.sent == 0)

print("AutoGhetto tests passed")
