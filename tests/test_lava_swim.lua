local now, jumpHook, module, falling = 0, nil, nil, false
local messages = {}
local secretValue = {}
local methods = {}
local function noop() end
for _, key in ipairs({ "SetSize", "SetPoint", "ClearAllPoints", "SetAllPoints", "SetFrameLevel", "SetFrameStrata",
    "SetMinMaxValues", "SetStatusBarTexture", "SetOrientation", "SetColorTexture", "SetHeight", "SetWidth",
    "SetStatusBarColor", "SetMovable", "SetClampedToScreen", "EnableMouse", "RegisterForDrag", "SetDrawLayer" }) do
    methods[key] = noop
end
function methods:GetFrameLevel() return 1 end
function methods:GetStatusBarTexture() return self end
function methods:SetStatusBarTexture(texture) self.texture = texture end
function methods:SetStatusBarColor(...) self.color = { ... } end
function methods:SetColorTexture(...) self.color = { ... } end
function methods:GetFont() return "test-font", 12, "" end
function methods:SetFont(font, size, flags) self.font, self.fontSize, self.fontFlags = font, size, flags end
function methods:SetValue(value) self.value = value end
function methods:SetText(text) self.text = text end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(value) self.shown = value end
function methods:SetScript(key, callback) self.scripts[key] = callback end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:CreateTexture() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function methods:CreateFontString() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
function CreateFrame() return setmetatable({ scripts = {}, events = {} }, { __index = methods }) end
UIParent = CreateFrame()
function GetTime() return now end
function issecretvalue(value) return value == secretValue end
function JumpOrAscendStart() end
function IsFalling() return falling end
function hooksecurefunc(name, callback) assert(name == "JumpOrAscendStart") jumpHook = callback end
local addon = {
    Print = function(message) messages[#messages + 1] = message end,
    RegisterModule = function(name, value) assert(name == "lavaswim") module = value end,
}
local function said(text)
    for _, message in ipairs(messages) do if message:find(text, 1, true) then return true end end
    return false
end
assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/LavaSwim.lua"))("SabotonEssentials", addon)
module:OnEnable()
local colorOption
for _, spec in ipairs(module:GetOptionsSchema().options) do
    if spec.key == "barColor" then colorOption = spec end
end
local function assertColor(object, r, g, b)
    assert(object.color[1] == r and object.color[2] == g and object.color[3] == b)
end
assert(colorOption.get() == "red")
assert(module.holder.bar.texture == "Interface\\TargetingFrame\\UI-StatusBar")
assertColor(module.holder.bar, 1, 0, 0)
assert(module.holder.text.fontFlags == "OUTLINE", "text must remain readable on bright fills and the empty background")
local function event(unit, action, school)
    module.frame.scripts.OnEvent(module.frame, "UNIT_COMBAT", unit, action, "", secretValue, school)
end
local function tick(time)
    now = time
    module.frame.scripts.OnUpdate(module.frame)
end
local function text() return module.holder.text.text end
assert(not module.frame.shown)
event("player", "WOUND", 4)
module:HandleCommand("")
assert(module.frame.shown and text() == "Waiting for fire damage")
event("target", "WOUND", 4)
event("player", "HEAL", 4)
event("player", "WOUND", 1)
assert(text() == "Waiting for fire damage")
event("player", "WOUND", secretValue)
assert(said("secret") and text() == "Waiting for fire damage")
event("player", "WOUND", 4)
assert(text() == "2.0")
tick(1.3)
assert(text() == "0.7" and math.abs(module.holder.bar.value - 0.35) < 0.0001)
for _, preset in ipairs({
    { "brightRed", 1, 0.15, 0.15 },
    { "white", 1, 1, 1 },
    { "green", 0.2, 1, 0.2 },
}) do
    colorOption.set(preset[1])
    assertColor(module.holder.bar, preset[2], preset[3], preset[4])
    assert(module.holder.bar.texture == "Interface\\Buttons\\WHITE8X8", "bright fills must not use the dark status-bar texture")
    assertColor(module.holder.marker, 0, preset[1] == "green" and 0 or 1, 0)
    assert(text() == "0.7" and module.frame.shown and math.abs(module.holder.bar.value - 0.35) < 0.0001,
        "changing color must preserve the running timer")
end
colorOption.set("red")
assert(module.holder.bar.texture == "Interface\\TargetingFrame\\UI-StatusBar")
assertColor(module.holder.marker, 0, 1, 0)
colorOption.set("invalid")
colorOption.set({})
assert(colorOption.get() == "red" and said("invalid bar color"), "invalid colors must be rejected with feedback")
jumpHook()
tick(2)
assert(text() == "2.0", "a jump continues the cycle at the original deadline")
tick(4)
assert(text() == "Waiting for fire damage", "do not invent further cycles without a jump")
event("player", "WOUND", 4)
falling = true
jumpHook()
tick(6)
assert(text() == "Waiting for fire damage", "jump attempts while falling must not continue the cycle")
falling = secretValue
event("player", "WOUND", 4)
jumpHook()
tick(8)
assert(text() == "Waiting for fire damage" and said("falling state is unavailable or secret"))
falling = false
event("player", "WOUND", 4)
tick(8.5)
event("player", "WOUND", 4)
tick(10)
assert(text() == "0.5", "new damage resynchronizes the cycle")
module:HandleCommand("off")
assert(not module.frame.shown)
module:HandleCommand("on")
assert(text() == "Waiting for fire damage", "restarting must discard old timing")
module:HandleCommand("toggle")
assert(not module.frame.shown)
module:HandleCommand("bad")
assert(said("Commands:"))
local schema = module:GetOptionsSchema()
assert(schema.options[1].transient)
schema.options[1].set(true)
assert(schema.options[1].get() and module.frame.shown and text() == "Waiting for fire damage")
schema.options[1].set(false)
assert(not schema.options[1].get() and not module.frame.shown)
schema.options[3].set(1.1)
schema.options[3].set(0/0)
assert(schema.options[3].get() == 1.1)
module:LoadPersistentState({ position = { x = math.huge, y = 0 } })
assert(module:GetPersistentState().position == nil)
module:LoadPersistentState({ position = { x = 20, y = -30 } })
assert(module:GetPersistentState().position.x == 20 and module:GetPersistentState().position.y == -30)
function methods:RegisterEvent() error("unsupported event") end
hooksecurefunc = nil
assert(loadfile("src/Modules/LavaSwim.lua"))("SabotonEssentials", addon)
for _, spec in ipairs(module:GetOptionsSchema().options) do
    if spec.key == "barColor" then spec.set("white") end
end
module:OnEnable()
assertColor(module.holder.bar, 1, 1, 1)
assert(module.holder.bar.texture == "Interface\\Buttons\\WHITE8X8", "color set before frame creation must apply on enable")
module:HandleCommand("on")
assert(said("UNIT_COMBAT unavailable") and said("jump detection unavailable"))
print("Lava swim tests passed")
