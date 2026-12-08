local now, module = 0, nil
local messages, chat = {}, {}
local restricted = {}
local unavailable
local methods = {}
local function noop() end
for _, key in ipairs({ "ClearAllPoints", "SetAllPoints", "SetFrameStrata",
    "SetMovable", "SetClampedToScreen", "EnableMouse", "RegisterForDrag",
    "SetDrawSwipe", "SetSwipeColor", "SetReverse", "SetDrawEdge", "SetDrawBling",
    "SetHideCountdownNumbers", "SetFrameLevel" }) do methods[key] = noop end
function methods:GetFrameLevel() return 1 end
function methods:SetCooldown(start, duration) self.start, self.duration = start, duration end
function methods:SetPoint(_, _, _, x, y) self.x, self.y = x, y end
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetTexture(value) self.texture = value end
function methods:SetText(value) self.text = value end
function methods:GetFont() return "font", 20 end
function methods:SetFont(font, size, flags) self.font, self.fontSize, self.fontFlags = font, size, flags end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetScript(key, callback) self.scripts[key] = callback end
function methods:RegisterEvent(event)
    if event == unavailable then error("event unavailable") end
    self.events[event] = true
end
function methods:CreateTexture() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function methods:CreateFontString() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function CreateFrame() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
UIParent = CreateFrame()
function GetTime() return now end
function issecretvalue(value) return value == restricted end
function SendChatMessage(message, channel) chat[#chat + 1] = { message, channel } end
C_Spell = { GetSpellName = function() return "Disarm" end, GetSpellTexture = function() return 777 end }
local addon = {
    Print = function(message) messages[#messages + 1] = message end,
    RegisterModule = function(name, value) assert(name == "disarm") module = value end,
}
assert(loadfile("src/Support/Spells.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/Disarm.lua"))("SabotonEssentials", addon)
module:OnEnable()
local function option(key)
    for _, spec in ipairs(module:GetOptionsSchema().options) do if spec.key == key then return spec end end
    error("missing option " .. key)
end
local function event(eventName, ...)
    if module.frame.events[eventName] then module.frame.scripts.OnEvent(module.frame, eventName, ...) end
end
local function cast(unit, id) event("UNIT_SPELLCAST_SUCCEEDED", unit or "player", "cast", id or 676) end
local function tick(value)
    now = value
    module.frame.scripts.OnUpdate(module.frame)
end
local function said(fragment)
    for _, message in ipairs(messages) do if message:find(fragment, 1, true) then return true end end
    return false
end
assert(module:GetOptionsSchema().name:find("experimental", 1, true))
assert(module.icon.x == 440 and module.icon.y == 145 and not module.icon.shown)
assert(not option("sayUsed").get() and not option("sayExpired").get())
cast("target", 676)
cast("player", 123)
cast(restricted, 676)
cast("player", restricted)
tick(1)
assert(not module.icon.shown and said("restricted"))
cast()
tick(1.05)
assert(not module.icon.shown, "the timer waits briefly for failure events")
assert(not module.icon.cooldown.shown, "a pending cast must not show a sweep")
tick(1.11)
assert(module.icon.shown and module.icon.texture.texture == 777 and module.icon.text.text == "9.9")
assert(module.icon.cooldown.shown and module.icon.cooldown.start == 1 and module.icon.cooldown.duration == 10,
    "the sweep must use cast time, not the end of the failure window")
tick(11)
assert(not module.icon.shown and #chat == 0)
assert(not module.icon.cooldown.shown)
for _, outcome in ipairs({ "MISS", "DODGE", "PARRY", "RESIST", "IMMUNE", "EVADE", "DEFLECT" }) do
    now = now + 1
    cast()
    event("UNIT_COMBAT", "target", outcome)
    tick(now + 0.11)
    assert(not module.icon.shown and said("possible " .. outcome))
    assert(not module.icon.cooldown.shown, "suppressed casts must not show a sweep")
end
now = now + 1
cast()
event("UNIT_COMBAT", "player", "MISS")
event("UNIT_COMBAT", "target", restricted)
tick(now + 0.11)
assert(module.icon.shown and said("outcome is restricted"), "unrelated or restricted outcomes cannot be attributed")
tick(now + 10)
now = now + 1
cast()
event("UI_ERROR_MESSAGE", 57, "Target has no weapons equipped")
tick(now + 0.11)
assert(not module.icon.shown and said("no-weapons error"))
now = now + 1
event("UI_ERROR_MESSAGE", 57, "Target has no weapons equipped")
cast()
tick(now + 0.11)
assert(not module.icon.shown, "the observed error may precede the cast event")
now = now + 1
cast()
event("PLAYER_TARGET_CHANGED")
tick(now + 0.11)
assert(not module.icon.shown)
now = now + 1
option("sayUsed").set(true)
option("sayExpired").set(true)
cast()
tick(now + 0.11)
assert(#chat == 1 and chat[1][2] == "SAY" and chat[1][1]:find("hit not confirmed", 1, true))
tick(now + 10)
assert(#chat == 2 and chat[2][1]:find("estimated duration ended", 1, true))
module:HandleCommand("move")
assert(module.icon.shown and module.icon.text.text == "Move")
module:HandleCommand("move")
assert(not module.icon.shown)
option("size").set(90)
assert(module.icon.width == 90)
module:LoadPersistentState({ position = { x = 20, y = -30 } })
assert(module.icon.x == 20 and module.icon.y == -30)
now = now + 1
cast()
option("enabled").set(false)
local before = #chat
tick(now + 11)
assert(not module.icon.shown and #chat == before)
unavailable = "UNIT_COMBAT"
assert(loadfile("src/Modules/Disarm.lua"))("SabotonEssentials", addon)
module:OnEnable()
assert(said("could not register UNIT_COMBAT") and said("less reliable"))
print("Disarm tests passed")
