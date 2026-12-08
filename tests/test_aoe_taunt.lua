local now, module = 0, nil
local messages, chat = {}, {}
local secretValue = {}
local methods = {}
local function noop() end
for _, key in ipairs({ "ClearAllPoints", "SetAllPoints", "SetFrameStrata",
    "SetMovable", "SetClampedToScreen", "EnableMouse", "RegisterForDrag",
    "SetDrawSwipe", "SetSwipeColor", "SetReverse", "SetDrawEdge", "SetDrawBling",
    "SetHideCountdownNumbers", "SetFrameLevel" }) do methods[key] = noop end
function methods:GetFrameLevel() return 1 end
function methods:SetCooldown(start, duration)
    self.start, self.duration, self.starts = start, duration, (self.starts or 0) + 1
end
function methods:SetPoint(point, relative, relativePoint, x, y) self.x, self.y = x, y end
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetTexture(value) self.texture = value end
function methods:SetText(value) self.text = value end
function methods:GetFont() return "font", 20 end
function methods:SetFont(font, size, flags) self.font, self.fontSize, self.fontFlags = font, size, flags end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetScript(key, callback) self.scripts[key] = callback end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:CreateTexture() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function methods:CreateFontString() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function CreateFrame() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
UIParent = CreateFrame()
function GetTime() return now end
function issecretvalue(value) return value == secretValue end
function SendChatMessage(message, channel) chat[#chat + 1] = { message, channel } end
C_Spell = {
    GetSpellName = function(id) return ({ [1161] = "Challenging Shout", [5209] = "Challenging Roar" })[id] end,
    GetSpellTexture = function(id) return id + 100 end,
}
local addon = {
    Print = function(message) messages[#messages + 1] = message end,
    RegisterModule = function(name, value) assert(name == "aoetaunt") module = value end,
}
assert(loadfile("src/Support/Spells.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/AoETaunt.lua"))("SabotonEssentials", addon)
module:OnEnable()
local function option(key)
    for _, spec in ipairs(module:GetOptionsSchema().options) do if spec.key == key then return spec end end
    error("missing option " .. key)
end
local function cast(unit, id)
    module.frame.scripts.OnEvent(module.frame, "UNIT_SPELLCAST_SUCCEEDED", unit, "cast", id)
end
local function tick(value)
    now = value
    module.frame.scripts.OnUpdate(module.frame)
end
assert(module.frame.events.UNIT_SPELLCAST_SUCCEEDED and not module.icon.shown)
assert(module.icon.x == 360 and module.icon.y == 145, "the default position matches the Ka-Ching animation's landing point")
assert(not option("sayUsed").get() and not option("sayExpired").get())
cast("target", 1161)
cast("player", 999)
cast(secretValue, 1161)
cast("player", secretValue)
assert(not module.icon.shown and #chat == 0)
cast("player", 1161)
assert(module.icon.shown and module.icon.texture.texture == 1261 and module.icon.text.text == "6.0")
assert(module.icon.cooldown.shown and module.icon.cooldown.start == 0 and module.icon.cooldown.duration == 6)
tick(2.4)
assert(module.icon.text.text == "3.6")
assert(module.icon.cooldown.starts == 1, "rendering must not restart the radial animation")
tick(6)
assert(not module.icon.shown and #chat == 0)
assert(not module.icon.cooldown.shown)
option("sayUsed").set(true)
option("sayExpired").set(true)
cast("player", 5209)
assert(module.icon.texture.texture == 5309 and chat[1][1] == "Challenging Roar used. 6 seconds remaining (estimated)."
    and chat[1][2] == "SAY")
tick(11.9)
assert(#chat == 1 and module.icon.shown)
tick(12)
tick(13)
assert(#chat == 2 and chat[2][1] == "Challenging Roar: estimated taunt duration ended." and chat[2][2] == "SAY")
cast("player", 1161)
tick(14)
cast("player", 5209)
assert(module.icon.cooldown.start == 14 and module.icon.cooldown.duration == 6, "a new cast restarts the sweep")
tick(19)
assert(module.icon.shown and #chat == 4, "replacement must not announce an early expiry")
tick(20)
assert(not module.icon.shown and #chat == 5 and chat[5][1]:find("Challenging Roar", 1, true))
module:HandleCommand("move")
assert(module.icon.shown and module.icon.text.text == "Move")
cast("player", 1161)
tick(26)
assert(module.icon.shown and module.icon.text.text == "Move", "preview remains after timer expiry")
assert(not module.icon.cooldown.shown, "the preview must not retain an expired sweep")
module:HandleCommand("move")
assert(not module.icon.shown)
option("size").set(90)
option("size").set(0/0)
assert(option("size").get() == 90 and module.icon.width == 90 and module.icon.text.fontSize == 32
    and module.icon.text.fontFlags == "OUTLINE")
cast("player", 1161)
local before = #chat
option("enabled").set(false)
tick(40)
cast("player", 5209)
assert(not module.icon.shown and #chat == before, "disabling cancels without expiry announcement")
assert(not module.icon.cooldown.shown, "disabling removes the active sweep")
module:LoadPersistentState({ position = { x = math.huge, y = 0 } })
assert(module:GetPersistentState().position == nil)
module:LoadPersistentState({ position = { x = 20, y = -30 } })
assert(module:GetPersistentState().position.x == 20 and module:GetPersistentState().position.y == -30
    and module.icon.x == 20 and module.icon.y == -30)
option("enabled").set(true)
option("sayUsed").set(false)
option("sayExpired").set(true)
cast("player", 1161)
before = #chat
tick(46)
assert(#chat == before + 1 and chat[#chat][1]:find("duration ended", 1, true),
    "expiry can be announced independently of use")
option("sayUsed").set(true)
option("sayExpired").set(false)
cast("player", 5209)
before = #chat
tick(52)
assert(#chat == before, "use can be announced independently of expiry")

local function said(fragment)
    for _, message in ipairs(messages) do if message:find(fragment, 1, true) then return true end end
    return false
end
C_Spell.GetSpellTexture = nil
function methods:RegisterEvent() error("unsupported event") end
assert(loadfile("src/Modules/AoETaunt.lua"))("SabotonEssentials", addon)
module:OnEnable()
assert(said("could not register UNIT_SPELLCAST_SUCCEEDED"))
module:HandleCommand("move")
assert(said("spell icon unavailable") and module.icon.texture.texture == "Interface\\Icons\\INV_Misc_QuestionMark")
print("AoE taunt tests passed")
