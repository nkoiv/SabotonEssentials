local now, current, queue, clients
local function setup()
    now, queue, clients = 100, {}, {}
end

local function client(name, inside)
    local c = { name = name, inside = inside, kind = inside and "party" or "none", messages = {},
        sent = {}, invites = {}, accepted = 0, promotions = 0, leaves = 0, who = {} }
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
    if unit == "party1" then return current.peer end
end
function UnitIsGroupLeader(unit)
    if unit == "player" then return current.leader == "player" end
    if unit == "party1" then return current.leader == "peer" end
end
function GetNumSubgroupMembers() return current.members or 0 end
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
    SendWho = function(query) current.query = query end,
    GetNumWhoResults = function() return #current.who end,
    GetWhoInfo = function(index) return { fullName = current.who[index] } end,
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
    PromoteToLeader = function(unit) assert(unit == "party1") current.promotions = current.promotions + 1 end,
    LeaveParty = function() current.leaves = current.leaves + 1 end,
}
function AcceptGroup() current.accepted = current.accepted + 1 end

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

-- The compact button is visible only while solo in a dungeon and starts at
-- three quarters of the screen width. Its header saves and restores movement.
setup()
local guest, helper = client("Guest", true), client("Helper", false)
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

-- A full Who sample is probed at the existing rate and terminates eight
-- seconds after the final probe when no helper responds.
setup()
guest = client("Guest", true)
for i = 1, 40 do guest.who[i] = "Other" .. i end
current = guest
guest.module.button.scripts.OnClick()
event(guest, "WHO_LIST_UPDATE")
for i = 1, 40 do tick(guest, i == 1 and 0 or 1.25) end
assert(#guest.sent == 40 and guest.module.status.text == "Searching")
tick(guest, 1.25)
tick(guest, 6.74)
assert(guest.module.status.text == "Searching")
tick(guest, 0.01)
assert(guest.module.status.text == "No helper" and #guest.sent == 40)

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

-- A matching opt-in handshake reaches an invite, then promotes and leaves only
-- after the actual group and new leader are observed.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Guest", "Helper" })
assert(guest.query == "1-60" and #guest.invites == 1 and guest.invites[1] == "Helper")
event(helper, "PARTY_INVITE_REQUEST", "SomeoneElse")
assert(helper.accepted == 0)
event(helper, "PARTY_INVITE_REQUEST", "Guest")
assert(helper.accepted == 1)
group(guest, "Helper", "player")
assert(guest.promotions == 1 and guest.leaves == 0)
guest.leader = "peer"
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.leaves == 1)
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.leaves == 1)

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
assert(#guest.invites == 1)

-- A response from a player who was not probed cannot select a helper.
setup()
guest, helper = client("Guest", true), client("Helper", false)
current = guest
guest.who = { "Helper" }
guest.module:Start()
event(guest, "WHO_LIST_UPDATE")
tick(guest)
local token = assert(guest.sent[1].packet:match("^ASK|(%d+)$"))
event(guest, "CHAT_MSG_ADDON", "SEGH1", "OFFER|" .. token, "WHISPER", "Stranger")
event(guest, "CHAT_MSG_ADDON", "SEGH1", "READY|" .. token, "WHISPER", "Stranger")
assert(#guest.invites == 0 and #guest.sent == 1)

-- No opt-in, group membership, combat, or an instance prevents hosting.
for _, condition in ipairs({ "disabled", "group", "combat", "instance" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", false)
    if condition ~= "disabled" then host(helper, true) end
    if condition == "group" then helper.group = true end
    if condition == "combat" then helper.combat = true end
    if condition == "instance" then helper.inside, helper.kind = true, "party" end
    start(guest, { "Helper" })
    assert(#helper.sent == 0 and #guest.invites == 0, condition)
    event(helper, "PARTY_INVITE_REQUEST", "Guest")
    assert(helper.accepted == 0, condition)
end

-- An unsolicited or expired reservation cannot authorize auto-accepting.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
event(helper, "CHAT_MSG_ADDON", "SEGH1", "RESERVE|12345678", "WHISPER", "Guest")
event(helper, "PARTY_INVITE_REQUEST", "Guest")
assert(#helper.sent == 0 and helper.accepted == 0)
event(helper, "CHAT_MSG_ADDON", "SEGH1", "ASK|12345678", "WHISPER", "Guest")
event(helper, "CHAT_MSG_ADDON", "SEGH1", "RESERVE|12345678", "WHISPER", "Guest")
tick(helper, 21)
event(helper, "PARTY_INVITE_REQUEST", "Guest")
assert(helper.accepted == 0)

-- Cancelling revokes an outstanding reservation, but never changes a group.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
current = guest
guest.module:HandleCommand("cancel")
deliver()
event(helper, "PARTY_INVITE_REQUEST", "Guest")
assert(helper.accepted == 0 and guest.leaves == 0)

-- A requester entering combat before the group forms revokes the reservation.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
guest.combat = true
event(guest, "PLAYER_REGEN_DISABLED")
deliver()
event(helper, "PARTY_INVITE_REQUEST", "Guest")
assert(helper.accepted == 0)

-- Opting out or changing circumstances after an offer revokes it.
for _, condition in ipairs({ "off", "group", "instance", "combat" }) do
    setup()
    guest, helper = client("Guest", true), client("Helper", false)
    host(helper, true)
    event(helper, "CHAT_MSG_ADDON", "SEGH1", "ASK|12345678", "WHISPER", "Guest")
    if condition == "off" then host(helper, false)
    elseif condition == "group" then helper.group = true
    elseif condition == "instance" then helper.inside = true
    else helper.combat = true end
    tick(helper)
    helper.group, helper.inside, helper.combat = false, false, false
    event(helper, "CHAT_MSG_ADDON", "SEGH1", "RESERVE|12345678", "WHISPER", "Guest")
    event(helper, "PARTY_INVITE_REQUEST", "Guest")
    assert(helper.accepted == 0, condition)
end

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

-- Group changes after promotion must not trigger leaving.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
group(guest, "Helper", "player")
guest.leader, guest.members = "peer", 2
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.promotions == 1 and guest.leaves == 0)

-- Blocked promotion must be reported and must not lead to an automatic leave.
setup()
guest, helper = client("Guest", true), client("Helper", false)
host(helper, true)
start(guest, { "Helper" })
local promote = C_PartyInfo.PromoteToLeader
C_PartyInfo.PromoteToLeader = function() error("blocked") end
group(guest, "Helper", "player")
C_PartyInfo.PromoteToLeader = promote
guest.leader = "peer"
event(guest, "GROUP_ROSTER_UPDATE")
assert(guest.leaves == 0 and guest.messages[#guest.messages]:find("failed or was blocked", 1, true))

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
