local now, inCombat, group, raid, secureExecution, alt = 100, false, false, false, false, false
local instanceType = "none"
local auras, counts, enchants, frames, messages, tickers = {}, {}, {}, {}, {}, {}
local secretValue = {}
function issecretvalue(value) return value == secretValue end
function issecrettable(value) return value == secretValue end
function InCombatLockdown() return inCombat and true or nil end
function IsInGroup() return group end
function IsInRaid() return raid end
function IsInInstance() return instanceType ~= "none", instanceType end
function IsAltKeyDown() return alt end
function GetTime() return now end

local methods = {}
local function protected(self)
    if inCombat and self.protected and not secureExecution then error("protected frame changed during combat") end
end
function methods:SetPoint(...) protected(self) self.point = { ... } end
function methods:ClearAllPoints() protected(self) end
function methods:SetSize(w, h) protected(self) self.width, self.height = w, h end
function methods:SetHeight(value) self.height = value end
function methods:SetWidth(value) self.width = value end
function methods:SetAllPoints() end
function methods:SetMovable() end
function methods:SetClampedToScreen() end
function methods:SetClampRectInsets(...) protected(self) self.clampInsets = { ... } end
function methods:StartMoving() self.moving = true end
function methods:StopMovingOrSizing() self.moving = false end
function methods:SetFrameLevel(value) self.frameLevel = value end
function methods:GetFrameLevel() return self.frameLevel or 1 end
function methods:GetCenter()
    return 500 + (self.dragX or 0), 400 + (self.dragY or 0)
end
function methods:SetFrameStrata() end
function methods:SetBackdrop() end
function methods:SetBackdropColor(...) self.backdropColor = { ... } end
function methods:SetAutoFocus() end
function methods:SetNumeric() end
function methods:ClearFocus() end
function methods:SetJustifyH() end
function methods:SetEnabled(value) self.enabled = value end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:SetColorTexture(...) self.color = { ... } end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetVerticalScroll(value) self.scroll = value end
function methods:GetVerticalScroll() return self.scroll or 0 end
function methods:EnableMouse(value) self.mouse = value end
function methods:RegisterForDrag(...) self.dragButtons = { ... } end
function methods:RegisterForClicks(...) self.clicks = { ... } end
function methods:SetAttribute(key, value)
    protected(self)
    self.attributes[key] = value
    if self.scripts.OnAttributeChanged then self.scripts.OnAttributeChanged(self, key, value) end
end
function methods:GetAttribute(key) return self.attributes[key] end
function methods:SetScript(key, fn) self.scripts[key] = fn end
function methods:GetScript(key) return self.scripts[key] end
function methods:HookScript(key, fn) self.hooks = self.hooks or {} self.hooks[key] = fn end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:SetTexture(value) self.texture = value end
function methods:SetVertexColor(...) self.color = { ... } end
function methods:SetAlpha(value) self.alpha = value end
function methods:SetBlendMode(value) self.blendMode = value end
function methods:SetDesaturated(value) self.desaturated = value end
function methods:SetText(value) self.text = value end
function methods:GetText() return self.text end
function methods:Show()
    protected(self)
    local wasShown = self.shown
    self.shown = true
    if not wasShown and self.scripts and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:Hide() protected(self) self.shown = false end
function methods:IsShown() return self.shown end
function methods:SetShown(value) protected(self) self.shown = value end
function methods:CreateTexture() return setmetatable({}, { __index = methods }) end
function methods:CreateFontString() return setmetatable({}, { __index = methods }) end
function CreateFrame(_, name, parent, template)
    local f = setmetatable({ name = name, parent = parent, template = template, scripts = {}, events = {}, attributes = {} },
        { __index = methods })
    if template and template:find("SecureActionButtonTemplate", 1, true) then
        f.protected = true
        parent.protected = true
    end
    function SecureHandlerWrapScript(frame, script, _, pre, post)
        frame.wrappers = frame.wrappers or {}
        frame.wrappers[script] = {
            pre = assert(loadstring("return function(self, button, down) " .. pre .. " end"))(),
            post = post and assert(loadstring("return function(self, message, button, down) " .. post .. " end"))(),
        }
    end
    frames[#frames + 1] = f
    return f
end
UIParent = CreateFrame("Frame")
C_Timer = { NewTicker = function(_, callback)
    local timer = { callback = callback }
    function timer:Cancel() self.cancelled = true end
    tickers[#tickers + 1] = timer
    return timer
end }
C_UnitAuras = { GetPlayerAuraBySpellID = function(id) return auras[id] end }
C_Item = {
    GetItemCount = function(id) return counts[id] or 0 end,
    GetItemIconByID = function(id) return id + 100000 end,
    GetWeaponEnchantInfo = function(slot) return enchants[slot] or {} end,
}
Enum = { WeaponSlot = { MainHand = 1, OffHand = 2 }, ItemEnchantType = { Temporary = 1, Imbue = 2, Permanent = 3 } }
local saved = 0
local addon = { modules = {}, Print = function(message) messages[#messages + 1] = message end,
    SaveSettings = function() saved = saved + 1 end }
addon.RegisterModule = function(name, module) addon.modules[name] = module end
assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/Consumables.lua"))("SabotonEssentials", addon)
local module = assert(addon.modules.consumables)
local specs = {}
for _, spec in ipairs(module:GetOptionsSchema().options) do specs[spec.key] = spec end
local function fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end
local function button(key)
    for _, f in ipairs(frames) do if f.protected and f.entry and f.entry.key == key then return f end end
end
local function tick()
    for _, timer in ipairs(tickers) do if not timer.cancelled then timer.callback() end end
end
local function wrapped(frame, script, buttonName, down)
    local wrapper = frame.wrappers[script]
    secureExecution = true
    local newButton, message = wrapper.pre(frame, buttonName, down)
    local action = script == "OnClick" and not down and frame.attributes.type1 == "item" and frame.attributes.item
    if message ~= nil and wrapper.post then wrapper.post(frame, message, newButton or buttonName, down) end
    secureExecution = false
    if script ~= "OnClick" and frame.scripts[script] then frame.scripts[script](frame) end
    return action
end
local function click(frame)
    wrapped(frame, "OnClick", "LeftButton", true)
    return wrapped(frame, "OnClick", "LeftButton", false)
end

module:OnEnable()
module:FinishRestore()
assert(specs.visibility.get() == "group" and not specs.giants.get() and not module.frame,
    "defaults must not display unselected consumables")
assert(specs.instanceVisibility.get() == "always", "location filtering must default to always")
assert(specs.hideBattlegrounds.get(), "battlegrounds must be hidden by default")
assert(not specs.showInCities.get(), "capital city override must default off")
specs.hideUnavailable.set(true)
specs.giants.set(true)
assert(not module.frame, "an empty hidden-only selection must not create a bar")
auras[11405] = { expirationTime = 101 }
fire("UNIT_AURA", "player")
assert(button("giants").shown and button("giants").state == "active",
    "an active buff must create a visible button even without an item")
now = 102
tick()
assert(not button("giants").shown, "a buff expiring must hide its out-of-stock button")
now, auras[11405] = 100, nil
counts[9206] = 3
fire("BAG_UPDATE_DELAYED")
assert(module.frame, "acquiring a hidden selection must create the bar")
specs.hideUnavailable.set(false)
local giants = assert(button("giants"))
assert(giants.attributes.type1 == "item" and giants.attributes.item == "item:9206"
    and giants.attributes.useOnKeyDown == false and giants.clicks[2] == "LeftButtonUp")
assert(giants.icon.texture == 109206 and giants.border.blendMode == "ADD",
    "the status border must not obscure the item icon")
assert(not module.frame.shown and giants.state == "missing" and giants.count.text == "3")
group = true fire("GROUP_ROSTER_UPDATE")
assert(module.frame.shown, "party must show the default group bar")
instanceType = "pvp" fire("PLAYER_ENTERING_WORLD")
assert(not module.frame.shown, "the default must hide the bar in battlegrounds")
specs.locked.set(false)
assert(not module.frame.shown, "unlocking must not override battleground hiding")
specs.hideBattlegrounds.set(false)
assert(module.frame.shown, "turning off battleground hiding must show the unlocked bar")
specs.locked.set(true)
assert(module.frame.shown, "turning off battleground hiding must respect normal group visibility")
specs.hideBattlegrounds.set(true)
assert(not module.frame.shown)
instanceType = "party" fire("ZONE_CHANGED_NEW_AREA")
assert(module.frame.shown, "leaving a battleground must restore normal visibility")
instanceType = "arena" fire("PLAYER_ENTERING_WORLD")
assert(module.frame.shown, "arena instances must not be treated as battlegrounds")
inCombat = true
instanceType = "pvp" fire("ZONE_CHANGED_NEW_AREA")
assert(module.frame.shown, "entering a battleground in combat must defer protected visibility")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not module.frame.shown, "the bar must hide after combat ends in a battleground")
inCombat = true
specs.hideBattlegrounds.set(false)
assert(not module.frame.shown, "changing battleground visibility in combat must be deferred")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(module.frame.shown, "disabling battleground hiding must apply after combat")
specs.hideBattlegrounds.set("invalid")
assert(not specs.hideBattlegrounds.get(), "invalid battleground visibility values must be rejected")
specs.hideBattlegrounds.set(true)
inCombat = true
instanceType = "none" fire("PLAYER_ENTERING_WORLD")
assert(not module.frame.shown, "leaving a battleground in combat must defer showing the bar")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(module.frame.shown, "leaving a battleground must show the bar after combat")
IsInInstance = function() return true, secretValue end
fire("ZONE_CHANGED_NEW_AREA")
assert(module.frame.shown and messages[#messages]:find("battleground status unavailable", 1, true),
    "unreadable battleground status must warn and retain normal visibility")
IsInInstance = function() return instanceType ~= "none", instanceType end
auras[11405] = { expirationTime = 190 }
fire("UNIT_AURA", "player")
assert(giants.state == "active" and giants.timer.text == "1:30" and giants.icon.alpha == 0.5)
auras[11405] = nil counts[9206] = 0 tick()
assert(giants.state == "missing" and giants.count.text == "0" and giants.border.color[1] == 1
    and giants.border.color[2] == 0.15 and giants.icon.desaturated,
    "missing item must have a distinct red state and gray icon")
auras[11405] = { expirationTime = 190 }
tick()
assert(giants.state == "active" and giants.icon.desaturated,
    "an active buff remains active when its item is out of stock")
assert(not specs.hideUnavailable.get(), "unavailable items are shown by default")
specs.hideUnavailable.set(true)
assert(giants.shown and module.frame.shown and giants.state == "active",
    "hide mode must retain active buffs with no item in bags")
auras[11405] = nil
fire("UNIT_AURA", "player")
assert(not giants.shown and not module.frame.shown, "missing buffs with no item must be hidden")
auras[11405] = { expirationTime = 190 }
fire("UNIT_AURA", "player")
assert(giants.shown and giants.state == "active", "an active buff must restore its hidden icon")
counts[9206] = 2
fire("BAG_UPDATE_DELAYED")
assert(giants.shown and module.frame.shown and not giants.icon.desaturated,
    "acquiring an item must reveal its button")
inCombat = true
counts[9206] = 0
auras[11405] = nil
fire("BAG_UPDATE_DELAYED")
assert(giants.shown and giants.icon.desaturated, "hiding must wait until combat ends")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not giants.shown and not module.frame.shown, "missing buffs with no item must hide after combat")
inCombat = true
auras[11405] = { expirationTime = 190 }
fire("UNIT_AURA", "player")
assert(not giants.shown, "a newly active hidden buff cannot change protected visibility during combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(giants.shown and giants.state == "active", "an active buff must reappear after combat")
auras[11405] = nil
fire("UNIT_AURA", "player")
assert(not giants.shown)
auras[11405] = secretValue
fire("UNIT_AURA", "player")
assert(giants.shown and giants.state == "unknown", "unknown buffs must not be hidden with zero stock")
auras[11405] = nil
fire("UNIT_AURA", "player")
assert(not giants.shown, "a confirmed missing buff with zero stock must hide")
counts[9206] = secretValue
fire("BAG_UPDATE_DELAYED")
assert(giants.shown and giants.count.text == "?" and not giants.icon.desaturated,
    "unreadable item counts must not be hidden or shown as unavailable")
counts[9206] = 0
fire("BAG_UPDATE_DELAYED")
assert(not giants.shown, "a known zero count must hide the button again")
inCombat = true
counts[9206] = 2
fire("BAG_UPDATE_DELAYED")
specs.hideUnavailable.set(false)
assert(not giants.shown, "replenishment and visibility option changes must wait until combat ends")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(giants.shown and not giants.icon.desaturated, "show mode must restore buttons after combat")
counts[9206] = 0
fire("BAG_UPDATE_DELAYED")
assert(giants.shown and giants.icon.desaturated, "show mode must retain unavailable buttons")
specs.hideUnavailable.set("invalid")
assert(not specs.hideUnavailable.get(), "invalid unavailable-item settings must be rejected")
auras[11405] = secretValue tick()
assert(giants.state == "unknown" and giants.timer.text == "?", "secret auras are not missing")

specs.visibility.set("raid")
assert(not module.frame.shown)
raid = true fire("GROUP_ROSTER_UPDATE")
assert(module.frame.shown)
raid, group = false, false
specs.visibility.set("always")
assert(module.frame.shown)
specs.visibility.set("invalid")
assert(specs.visibility.get() == "always")
specs.visibility.set("raid")
specs.instanceVisibility.set("instances")
assert(not module.frame.shown, "instance-only must hide the bar outside instances")
instanceType = "party" fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown, "instance-only must still require the selected raid group")
raid = true fire("GROUP_ROSTER_UPDATE")
assert(module.frame.shown, "a raid inside an instance must satisfy both filters")
raid, group = false, true
specs.visibility.set("group")
assert(module.frame.shown, "a party inside an instance must satisfy group visibility")
group = false fire("GROUP_ROSTER_UPDATE")
assert(not module.frame.shown, "group visibility must hide the bar when solo in an instance")
specs.visibility.set("always")
assert(module.frame.shown, "always group visibility must allow solo players in instances")
raid = true
specs.visibility.set("raid")
instanceType = "none" fire("PLAYER_ENTERING_WORLD")
assert(not module.frame.shown, "a raid outside an instance must not satisfy both filters")
specs.locked.set(false)
assert(module.frame.shown, "unlocking must allow positioning outside the selected location")
specs.locked.set(true)
assert(not module.frame.shown)
specs.instanceVisibility.set("invalid")
assert(specs.instanceVisibility.get() == "instances", "invalid instance visibility must be rejected")
IsInInstance = function() return secretValue, "party" end
fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown and messages[#messages]:find("instance status unavailable; bar hidden", 1, true),
    "unreadable instance status must warn and hide the instance-only bar")
IsInInstance = nil
fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown, "a missing instance API must not show the instance-only bar")
IsInInstance = function() error("instance unavailable") end
fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown, "a failing instance API must not show the instance-only bar")
IsInInstance = function() return instanceType ~= "none", instanceType end
inCombat = true
instanceType = "raid" fire("PLAYER_ENTERING_WORLD")
assert(not module.frame.shown, "entering an instance in combat must defer showing the bar")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(module.frame.shown, "instance visibility must update after combat")
inCombat = true
instanceType = "none" fire("ZONE_CHANGED_NEW_AREA")
assert(module.frame.shown, "leaving an instance in combat must defer hiding the bar")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not module.frame.shown, "leaving an instance must hide the bar after combat")
inCombat = true
specs.instanceVisibility.set("always")
assert(not module.frame.shown, "location option changes in combat must defer protected visibility")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(module.frame.shown, "location option changes must apply after combat")
specs.instanceVisibility.set("instances")
instanceType = "pvp" fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown, "battleground hiding must take precedence over instance visibility")
specs.hideBattlegrounds.set(false)
assert(module.frame.shown, "battlegrounds count as instances when battleground hiding is disabled")
specs.hideBattlegrounds.set(true)
instanceType = "none"
raid, group = false, false
specs.visibility.set("always")
specs.instanceVisibility.set("always")
assert(module.frame.shown, "always location mode must preserve the original visibility behavior")

local mapID, subzone = 1453, "Trade District"
local cityMaps = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }
C_Map = {
    GetBestMapForUnit = function() return mapID end,
    IsCityMap = function(id) return cityMaps[id] == true end,
    GetAreaInfo = function(id) return ({ [976] = "Gadgetzan local", [2255] = "Everlook local" })[id] end,
}
GetSubZoneText = function() return subzone end
specs.visibility.set("raid")
specs.instanceVisibility.set("instances")
assert(not module.frame.shown, "cities must not override filters by default")
specs.showInCities.set(true)
for _, city in ipairs({ 1453, 1454, 1455, 1456, 1457, 1458 }) do
    mapID = city
    fire("ZONE_CHANGED_NEW_AREA")
    assert(module.frame.shown, "a capital city must bypass group and instance filters")
end
mapID = 1452
for _, name in ipairs({ "Everlook local", "Gadgetzan local", "Powerfuse Port" }) do
    subzone = name
    fire("ZONE_CHANGED")
    assert(module.frame.shown, name .. " must bypass group and instance filters")
end
subzone = "Nearby inn"
fire("ZONE_CHANGED_INDOORS")
assert(not module.frame.shown, "ordinary subzones must not count as cities")
inCombat = true
subzone = "Everlook local"
fire("ZONE_CHANGED")
assert(not module.frame.shown, "entering a city in combat must defer showing the bar")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(module.frame.shown, "city visibility must apply after combat")
inCombat = true
subzone = "Nearby inn"
fire("ZONE_CHANGED")
assert(module.frame.shown, "leaving a city in combat must defer hiding the bar")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not module.frame.shown, "leaving a city must hide the bar after combat")
subzone, instanceType = "Powerfuse Port", "pvp"
fire("ZONE_CHANGED_NEW_AREA")
assert(not module.frame.shown, "battleground hiding must override the city setting")
instanceType = "none"
C_Map.GetBestMapForUnit = function() return secretValue end
GetSubZoneText = function() return secretValue end
fire("ZONE_CHANGED")
assert(not module.frame.shown and messages[#messages]:find("city map unavailable", 1, true),
    "unreadable location data must not incorrectly show the bar")
specs.showInCities.set("invalid")
assert(specs.showInCities.get(), "invalid city settings must be rejected")
specs.showInCities.set(false)
specs.visibility.set("always")
specs.instanceVisibility.set("always")
specs.mainhand.set(true)
local main = assert(button("mainhand"))
assert(main.attributes.item == "item:20749" and main.state == "missing")
enchants[1] = {
    { hasEnchant = true, enchantType = 3, timeLeft = 100000 },
    { hasEnchant = true, enchantType = 1, timeLeft = 120000 },
}
tick()
assert(main.state == "active" and main.timer.text == "2:00")
specs.mainItem.set("12404")
assert(main.attributes.item == "item:12404")

inCombat = true
auras[11405] = nil
specs.mainItem.set("20748")
specs.giants.set(false)
specs.visibility.set("raid")
tick()
assert(main.attributes.item == "item:12404" and main.itemID == 12404 and giants.shown,
    "in-combat changes must not change secure actions or their displayed item")
assert(giants.state == "unknown", "combat aura absence is not confirmed missing")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(main.attributes.item == "item:20748" and not giants.shown and not module.frame.shown,
    "deferred selections, item and visibility must apply after combat")

specs.visibility.set("always")
enchants[1] = { { hasEnchant = true, enchantType = 1, timeLeft = secretValue } }
tick()
assert(main.state == "unknown", "secret enchant time must not be interpreted")
C_Item.GetWeaponEnchantInfo = nil
GetWeaponEnchantInfo = function() return true, 60000, 0, 0, false, nil end
tick()
assert(main.state == "active" and main.timer.text == "1:00", "legacy weapon enchant results must be supported")
specs.offhand.set(true)
assert(button("offhand").state == "missing")

for _, key in ipairs({ "giants", "mongoose", "agility", "intellect", "sages", "bruteforce",
    "arcane", "firepower", "shadowpower", "frostpower", "firewater" }) do specs[key].set(true) end
specs.fire_protection.set(true)
local fireProtection = assert(button("fire_protection"))
assert(fireProtection.point[5] == -110, "protection row must follow all normal rows")
specs.offhand.set(false)
assert(fireProtection.point[5] == -55, "protection row must move when normal items fit in one row")

specs.squid.set(true)
auras[18192] = { expirationTime = 200 }
tick()
assert(button("squid").state == "missing", "old Grilled Squid aura must not count in Forever")
auras[1249523] = { expirationTime = 200 }
auras[1310077] = { expirationTime = 200 }
specs.cunning.set(true)
auras[1250918] = { expirationTime = 200 }
tick()
assert(button("squid").state == "active" and button("firepower").state == "active",
    "Forever food and Holy Power buffs must use their current aura IDs")
assert(button("cunning").attributes.item == "item:250328" and button("cunning").state == "active",
    "Forever elixirs must be selectable, clickable and tracked")

assert(specs.confirmation.get() == "flasks", "confirmation defaults to flasks")
specs.titans.set(true)
specs.natural_accuracy.set(true)
local flask, naturalFlask = button("titans"), button("natural_accuracy")
assert(not click(flask) and flask.confirm.text == "Confirm")
alt = true
flask.scripts.OnDragStart(flask)
assert(flask.parent.moving and flask.confirm.text == "", "dragging cancels an armed confirmation")
flask.scripts.OnDragStop(flask)
alt = false
assert(not click(flask) and flask.confirm.text == "Confirm", "first flask click must only request confirmation")
assert(click(flask) == "item:13510" and flask.confirm.text == "", "second flask click must use the item and reset")
assert(not click(flask))
wrapped(flask, "OnLeave")
assert(flask.confirm.text == "" and not click(flask), "moving away must cancel confirmation")
wrapped(flask, "OnHide")
assert(not click(flask), "hiding the button must cancel confirmation")
assert(not click(naturalFlask) and click(naturalFlask) == "item:274273",
    "Forever flasks must also require confirmation")
assert(click(giants) == "item:9206", "non-flasks must remain single-click in flask mode")
specs.confirmation.set("all")
assert(not click(giants) and click(giants) == "item:9206", "all mode must confirm elixirs")
assert(not click(main) and click(main) == "item:20748", "all mode must confirm weapon items")
assert(not click(giants))
inCombat = true
specs.confirmation.set("never")
assert(click(giants) == "item:9206" and not click(giants),
    "in-combat changes must preserve the previous secure confirmation mode")
assert(click(giants) == "item:9206" and not click(flask) and click(flask) == "item:13510",
    "confirmation must work for new click pairs during combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(click(flask) == "item:13510" and click(giants) == "item:9206",
    "never mode must use items on the first click after combat")
specs.confirmation.set("invalid")
assert(specs.confirmation.get() == "never", "invalid confirmation modes must be rejected")

specs.dumplings.set(true)
specs.stag_steak.set(true)
auras[1248422] = { expirationTime = 200 }
tick()
assert(button("dumplings").state == "active" and button("stag_steak").state == "active",
    "items sharing an aura cannot be distinguished")
local tooltipLines = {}
GameTooltip = {
    SetOwner = function() end, SetHyperlink = function() end, Show = function() end,
    AddLine = function(_, text) tooltipLines[#tooltipLines + 1] = text end,
}
button("stag_steak").scripts.OnEnter(button("stag_steak"))
assert(tooltipLines[2] and tooltipLines[2]:find("different strengths", 1, true)
    and specs.stag_steak.tooltip:find("different strengths", 1, true),
    "shared-effect limitations must be explained in both tooltips")

auras[1249523], auras[1310077], auras[1250918], auras[1248422] = nil, nil, nil, nil
GetWeaponEnchantInfo = function() return true, 60000, 0, 0, false, nil end
specs.hideUnavailable.set(true)
assert(main.shown and main.state == "active", "active weapon enchants must remain visible without their item")
GetWeaponEnchantInfo = function() return false, nil, nil, nil, false, nil end
fire("PLAYER_EQUIPMENT_CHANGED")
assert(not main.shown, "missing weapon enchants with no application item must hide")
counts[13452], counts[13457] = 1, 1
fire("BAG_UPDATE_DELAYED")
assert(button("mongoose").shown and fireProtection.shown and fireProtection.point[5] == -55,
    "available items and protections must be laid out without gaps")
counts[13452] = 0
fire("BAG_UPDATE_DELAYED")
assert(not button("mongoose").shown and fireProtection.point[5] == 0,
    "the protection row must move up when all normal items are hidden")
counts[20748] = 1
fire("BAG_UPDATE_DELAYED")
assert(main.shown, "weapon reminders must use the chosen application's bag count")
specs.mainItem.set("12404")
assert(not main.shown, "changing to an unavailable weapon item must hide its reminder")

module:LoadPersistentState({ position = { x = 25, y = -75 } })
local state = module:GetPersistentState()
assert(state.position.x == 25 and state.position.y == -75 and module.frame.point[4] == 25)
module:LoadPersistentState({ position = { x = 0 / 0, y = 0 } })
assert(module:GetPersistentState().position.x == 25)
specs.enabled.set(false)
assert(tickers[#tickers].cancelled and not module.frame.shown)
specs.hideUnavailable.set(false)
specs.enabled.set(true)

counts[9206], counts[13452], counts[13510] = 2, 1, secretValue
local savesBefore = saved
module:ToggleEditor()
local editor = assert(module.editor)
assert(editor:IsShown() and saved == savesBefore, "opening the manager must not alter selections")
assert(editor.backdropColor[4] == 1, "the manager background must be opaque")
local rows = {}
for _, row in ipairs(editor.rows) do rows[row.entry.key] = row end
assert(rows.giants.point[5] > rows.mongoose.point[5] and rows.mongoose.point[5] > rows.titans.point[5],
    "owned items must sort alphabetically before unavailable and unreadable counts")
assert(rows.nightfin.point[5] > rows.titans.point[5], "known empty counts sort before unknown counts")
assert(rows.giants.background.color[2] > rows.titans.background.color[2] and rows.titans.count.text == "Bags: ?",
    "owned items are highlighted and unknown counts remain distinct")
editor.viewButtons["In bags"].scripts.OnClick()
assert(rows.giants.shown and rows.mongoose.shown and not rows.titans.shown and not rows.cunning.shown,
    "in-bags view includes only known positive counts")
assert(editor.viewButtons["In bags"].text == "[In bags]" and editor.viewButtons.All.text == "All",
    "the selected view must remain visibly distinct")
editor.viewButtons.All.scripts.OnClick()
editor.categoryButtons.Flasks.scripts.OnClick()
assert(rows.titans.shown and not rows.giants.shown, "category filters must limit the list")
assert(editor.categoryButtons.Flasks.text == "[Flasks]", "the selected category must be visible")
editor.categoryButtons.All.scripts.OnClick()
editor.search:SetText("cUNnING")
editor.search.scripts.OnTextChanged()
assert(rows.cunning.shown and not rows.giants.shown, "search must be case insensitive")
editor.search:SetText("brilliant mana oil")
editor.search.scripts.OnTextChanged()
assert(not rows.mainhand.shown, "weapon search reflects the selected application item")
editor.search:SetText("no such consumable")
editor.search.scripts.OnTextChanged()
assert(editor.empty.shown, "empty results explain why no rows are visible")
editor.clearFilters.scripts.OnClick()
assert(editor.search:GetText() == "" and editor.view == "All" and editor.category == "All"
    and not editor.empty.shown and editor.viewButtons.All.text == "[All]",
    "clearing filters restores all results and selected filter indicators")
editor.search:SetText("brilliant mana oil")
editor.search.scripts.OnTextChanged()
specs.mainItem.set("20748")
assert(rows.mainhand.shown and rows.mainhand.name.text:find("Brilliant Mana Oil", 1, true),
    "changing the weapon item refreshes its label and search")
editor.search:SetText("")
editor.search.scripts.OnTextChanged()
editor.viewButtons.Tracked.scripts.OnClick()
assert(rows.cunning.shown and rows.titans.shown and not rows.nightfin.shown,
    "tracked view shows selected items regardless of stock")
local before = saved
inCombat = true
local oldItem = main.attributes.item
assert(button("cunning").shown)
rows.cunning.scripts.OnClick()
assert(not specs.cunning.get() and saved == before + 1 and not rows.cunning.shown
    and main.attributes.item == oldItem and button("cunning").shown,
    "manager selection saves immediately and defers protected changes in combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not button("cunning").shown, "deferred manager selection applies after combat")
editor.viewButtons.All.scripts.OnClick()
counts[250328] = 4
fire("BAG_UPDATE_DELAYED")
assert(rows.cunning.count.text == "Bags: 4" and rows.cunning.point[5] > rows.giants.point[5],
    "bag updates refresh counts and owned-first alphabetical order")
tooltipLines = {}
rows.stag_steak.scripts.OnEnter(rows.stag_steak)
assert(tooltipLines[1] and tooltipLines[1]:find("different strengths", 1, true),
    "manager tooltips explain shared effects")
editor.scroll:SetVerticalScroll(200)
editor.categoryButtons.Weapons.scripts.OnClick()
assert(editor.scroll:GetVerticalScroll() == 0 and rows.mainhand.shown and not rows.giants.shown,
    "changing filters resets scrolling")
editor.categoryButtons.Drinks.scripts.OnClick()
local drinks = {
    { "rumsey_rum", 17048, 20875 }, { "rumsey_light", 20709, 25037 },
    { "rumsey_dark", 21114, 25722 }, { "rumsey_black", 21151, 25804 },
    { "gordok_grog", 18269, 22789 },
}
local drinksBefore = saved
for _, drink in ipairs(drinks) do
    local key, item = drink[1], drink[2]
    assert(rows[key].shown and not specs[key].get(), "stamina drinks must appear unselected in the Drinks category")
    rows[key].scripts.OnClick()
    assert(specs[key].get() and button(key).attributes.item == "item:" .. item
        and click(button(key)) == "item:" .. item, "selecting a drink must bind its own item")
end
assert(saved == drinksBefore + #drinks and not rows.giants.shown,
    "drink selections must save and the filter must exclude other categories")
for _, active in ipairs(drinks) do
    auras[active[3]] = { expirationTime = 200 }
    fire("UNIT_AURA", "player")
    for _, drink in ipairs(drinks) do
        assert(button(drink[1]).state == (drink == active and "active" or "missing"),
            "drink reminders must recognize their own buff, not another drink's")
    end
    auras[active[3]] = nil
end
editor.categoryButtons.Potions.scripts.OnClick()
for _, potion in ipairs({ { "demon_slaying", 9224, 11406 }, { "beast_slaying", 250955, 1252559 } }) do
    local key, item, aura = potion[1], potion[2], potion[3]
    assert(rows[key].shown and not specs[key].get(), "slaying potions must be available in the Potions filter")
    rows[key].scripts.OnClick()
    local reminder = assert(button(key))
    assert(reminder.attributes.item == "item:" .. item and click(reminder) == "item:" .. item,
        "slaying potion reminders must use the correct item")
    auras[aura] = { expirationTime = 200 }
    fire("UNIT_AURA", "player")
    assert(reminder.state == "active", "slaying potion reminders must detect their own buff")
    auras[aura] = nil
    rows[key].scripts.OnClick()
end
editor.categoryButtons.Food.scripts.OnClick()
assert(rows.flank_au_poivre.shown and not specs.flank_au_poivre.get(), "Flank au Poivre must appear in Food")
rows.flank_au_poivre.scripts.OnClick()
local flank = assert(button("flank_au_poivre"))
assert(click(flank) == "item:250069", "Flank au Poivre must use the food item, not the cooking spell")
auras[1248420] = { expirationTime = 200 }
fire("UNIT_AURA", "player")
assert(flank.state == "active", "Flank au Poivre must track its shared agility buff")
auras[1248420] = nil
rows.flank_au_poivre.scripts.OnClick()

editor.categoryButtons.Recovery.scripts.OnClick()
for _, recovery in ipairs({ { "major_mana", 13444 }, { "major_healing", 13446 }, { "major_healthstone", 9421 }, { "thistle_tea", 7676 } }) do
    local key, id = recovery[1], recovery[2]
    assert(rows[key].shown and not specs[key].get(), "recovery items must appear unselected in Recovery")
    counts[id] = 2
    rows[key].scripts.OnClick()
    local reminder = assert(button(key))
    assert(click(reminder) == "item:" .. id and reminder.state == "available"
        and reminder.count.text == "2" and reminder.timer.text == "", "recovery items must use and count their item without a buff")
end
local stone = assert(button("major_healthstone"))
counts[9421], counts[19012] = 0, 1
fire("BAG_UPDATE_DELAYED")
assert(stone.attributes.item == "item:19012" and stone.count.text == "1"
    and click(stone) == "item:19012", "healthstone must use an available improved variant")
inCombat = true
counts[19012], counts[19013] = 0, 1
fire("BAG_UPDATE_DELAYED")
assert(stone.attributes.item == "item:19012", "healthstone changes must not modify secure actions in combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(stone.attributes.item == "item:19013" and click(stone) == "item:19013",
    "healthstone variant changes must apply after combat")
counts[19013] = 0
fire("BAG_UPDATE_DELAYED")
assert(stone.state == "missing" and stone.count.text == "0", "out-of-stock recovery items must be marked missing")
counts[19012] = secretValue
fire("BAG_UPDATE_DELAYED")
assert(stone.state == "unknown" and stone.count.text == "?", "unreadable healthstone counts must stay unknown")
specs.hideUnavailable.set(true)
assert(stone.shown, "unknown recovery stock must remain visible")
counts[19012] = 0
fire("BAG_UPDATE_DELAYED")
assert(not stone.shown, "hide unavailable must hide out-of-stock recovery items")
specs.hideUnavailable.set(false)
for _, key in ipairs({ "major_mana", "major_healing", "major_healthstone", "thistle_tea" }) do rows[key].scripts.OnClick() end
module:ToggleEditor()
assert(not editor:IsShown(), "manager action toggles its window")

for _, spec in pairs(specs) do if spec.hidden and spec.key ~= "locked" then spec.set(false) end end
for _, key in ipairs({ "fire_protection", "free_action", "major_frenzy", "rumsey_dark",
    "squid", "mainhand", "firewater", "cunning", "giants", "natural_accuracy", "titans" }) do
    specs[key].set(true)
end
local function assertOrder(expected)
    for index, key in ipairs(expected) do
        local item = assert(button(key))
        assert(item.shown and item.point[4] == ((index - 1) % 12) * 42
            and item.point[5] == -math.floor((index - 1) / 12) * 55,
            key .. " must be in its category's expected bar position")
    end
end
assertOrder({ "titans", "natural_accuracy", "giants", "cunning", "firewater", "mainhand",
    "squid", "rumsey_dark", "major_frenzy", "free_action" })
assert(fireProtection.point[4] == 0 and fireProtection.point[5] == -55,
    "protection potions remain on a separate row")
specs.titans.set(false)
inCombat = true
specs.titans.set(true)
assert(not flask.shown and naturalFlask.point[4] == 0, "bar reordering must be deferred during combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(flask.shown and flask.point[4] == 0 and naturalFlask.point[4] == 42,
    "deferred selections must restore the category order after combat")
for _, key in ipairs({ "mongoose", "agility", "intellect", "sages", "bruteforce" }) do specs[key].set(true) end
assertOrder({ "titans", "natural_accuracy", "giants", "mongoose", "agility", "intellect", "sages",
    "bruteforce", "cunning", "firewater", "mainhand", "squid", "rumsey_dark", "major_frenzy", "free_action" })
assert(fireProtection.point[5] == -110, "protection row must follow wrapped normal rows")
for _, spec in pairs(specs) do if spec.hidden and spec.key ~= "locked" then spec.set(false) end end
counts[13510], counts[9206], counts[13928], counts[21114], counts[250943] = 0, 1, 1, 1, 1
auras[17626] = nil
specs.hideUnavailable.set(true)
for _, key in ipairs({ "titans", "giants", "squid", "rumsey_dark", "major_frenzy" }) do specs[key].set(true) end
assert(not flask.shown)
assertOrder({ "giants", "squid", "rumsey_dark", "major_frenzy" })
auras[17626] = { expirationTime = 200 }
fire("UNIT_AURA", "player")
assertOrder({ "titans", "giants", "squid", "rumsey_dark", "major_frenzy" })

local function defaultForClass(class)
    UnitClass = function() return "class", class end
    local otherModule
    local other = { modules = {}, RegisterModule = function(name, value) otherModule = value end }
    assert(loadfile("src/Modules/Consumables.lua"))("SabotonEssentials", other)
    for _, spec in ipairs(otherModule:GetOptionsSchema().options) do
        if spec.key == "poisonEnabled" then return spec.get(), spec.default end
    end
end
local rogue, rogueDefault = defaultForClass("ROGUE")
local warrior, warriorDefault = defaultForClass("WARRIOR")
assert(rogue and rogueDefault and not warrior and not warriorDefault, "only rogues enable poisons by default")
UnitClass = nil
assert(not specs.poisonEnabled.get())
specs.enabled.set(false)
specs.poisonEnabled.set(true)
specs.poison_instant_1.set(true)
local poison = assert(button("poison_instant_1"))
assert(module.poisonFrame.shown and poison.attributes.item == "item:6947"
    and poison.attributes.type1 == "item" and poison.attributes["shift-type1"] == "",
    "poisons must have a separate secure item bar with shift-click item use suppressed")
counts[6947] = 7
fire("BAG_UPDATE_DELAYED")
assert(poison.count.text == "7" and not poison.icon.desaturated, "poison bag counts refresh independently")
inCombat = true
specs.poison_instant_1.set(false)
assert(poison.shown, "poison selection must defer protected layout in combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(not poison.shown, "deferred poison selection applies after combat")
module:ToggleEditor(true)
local poisonEditor = assert(module.poisonEditor)
local poisonRow, groupRow
for _, row in ipairs(poisonEditor.rows) do
    if row.entry.key == "poison_instant_1" then poisonRow = row end
    if row.entry.key == "poison_group_instant" then groupRow = row end
end
assert(groupRow.shown and not poisonRow.shown and not specs.showPoisonRanks.get(),
    "the manager defaults to automatic poison families")
poisonEditor.showRanks:SetChecked(true)
poisonEditor.showRanks.scripts.OnClick(poisonEditor.showRanks)
assert(poisonRow.shown and groupRow.shown and specs.showPoisonRanks.get(),
    "show all ranks reveals manual rank rows without hiding families")
local savedBeforePoison = saved
poisonRow.scripts.OnClick()
assert(specs.poison_instant_1.get() and saved == savedBeforePoison + 1 and poison.shown,
    "poison manager selection saves and updates the bar")
module:LoadPersistentState({ poisonPosition = { x = 33, y = -44 } })
assert(module:GetPersistentState().poisonPosition.x == 33 and module.poisonFrame.point[4] == 33)
module:LoadPersistentState({ poisonPosition = { x = math.huge, y = 0 } })
assert(module:GetPersistentState().poisonPosition.x == 33, "invalid poison positions must be rejected")

local shift = true
function IsShiftKeyDown() return shift end
poison.hooks.OnClick(poison, "LeftButton", false)
local popup = assert(module.poisonCraft)
local craftButton
for _, f in ipairs(frames) do if f.parent == popup and f.text == "Craft" then craftButton = f end end
assert(popup:IsShown() and craftButton, "shift-click opens a quantity dialog")
local crafted
C_TradeSkillUI = {
    IsTradeSkillReady = function() return true end,
    GetAllRecipeIDs = function() return { 12, 34 } end,
    GetRecipeItemLink = function(id) return id == 34 and "|Hitem:6947:0|h[Instant Poison]|h" or "|Hitem:2892:0|h" end,
    GetRecipeInfo = function() return { learned = true } end,
    GetCraftableCount = function() return 5 end,
    CraftRecipe = function(id, quantity) crafted = { id, quantity } end,
}
popup.quantity:SetText("6")
craftButton.scripts.OnClick()
assert(not crafted and popup.shown and messages[#messages]:find("not enough reagents", 1, true))
popup.quantity:SetText("0")
craftButton.scripts.OnClick()
assert(not crafted and messages[#messages]:find("whole number", 1, true))
popup.quantity:SetText("3")
inCombat = true
craftButton.scripts.OnClick()
assert(not crafted and messages[#messages]:find("combat", 1, true))
inCombat = false
C_TradeSkillUI.GetRecipeInfo = function() return { learned = false } end
craftButton.scripts.OnClick()
assert(not crafted and messages[#messages]:find("not learned", 1, true))
C_TradeSkillUI.GetRecipeInfo = function() return { learned = true } end
craftButton.scripts.OnClick()
assert(crafted[1] == 34 and crafted[2] == 3 and not popup.shown, "Craft starts the requested batch")
poison.hooks.OnClick(poison, "LeftButton", false)
crafted = nil
C_TradeSkillUI.GetRecipeInfo = function() return { learned = true, disabled = true } end
craftButton.scripts.OnClick()
assert(not crafted and popup.shown and messages[#messages]:find("disabled", 1, true))
C_TradeSkillUI.GetRecipeInfo = function() return { learned = true } end
C_TradeSkillUI.CraftRecipe = function() error("blocked") end
craftButton.scripts.OnClick()
assert(popup.shown and messages[#messages]:find("crafting failed", 1, true))
C_TradeSkillUI.IsTradeSkillReady = function() return false end
craftButton.scripts.OnClick()
assert(popup.shown and messages[#messages]:find("open your Poisons", 1, true))
shift = false
popup:Hide()
poison.hooks.OnClick(poison, "LeftButton", false)
assert(not popup.shown, "ordinary clicks must not open the craft dialog")

specs.poison_group_instant.set(true)
local automatic = assert(button("poison_group_instant"))
assert(automatic.shown and not automatic.itemID and automatic.attributes.type1 == ""
    and automatic.count.text == "?", "unknown learned rank must not use a guessed item")
local learned = { [8681] = true, [8687] = true, [8691] = false }
C_TradeSkillUI.IsTradeSkillReady = function() return true end
C_TradeSkillUI.GetAllRecipeIDs = function() return { 8681, 8687, 8691, 12345 } end
C_TradeSkillUI.GetRecipeInfo = function(id) return { learned = learned[id] } end
counts[6949] = 0
fire("TRADE_SKILL_LIST_UPDATE")
assert(automatic.itemID == 6949 and automatic.attributes.item == "item:6949"
    and automatic.count.text == "0", "automatic selection uses the highest learned rank, not stocked lower ranks")
C_TradeSkillUI.GetAllRecipeIDs = function() return { 12345 } end
fire("TRADE_SKILL_LIST_UPDATE")
assert(automatic.itemID == 6949, "opening another profession must not erase the cached poison rank")
C_TradeSkillUI.GetAllRecipeIDs = function() return { 8681, 8687, 8691, 12345 } end
assert(module:GetPersistentState().poisonRanks.poison_group_instant == 6949)
local savedRanks = module:GetPersistentState()
module:LoadPersistentState({ poisonRanks = { poison_group_instant = 999 } })
assert(not module:GetPersistentState().poisonRanks.poison_group_instant,
    "invalid cached ranks must be discarded")
module:LoadPersistentState(savedRanks)
assert(automatic.itemID == 6949, "a validated cached rank restores its item")
learned[8691] = true
inCombat = true
fire("TRADE_SKILL_LIST_UPDATE")
assert(automatic.itemID == 6949 and automatic.attributes.item == "item:6949",
    "learned-rank changes do not mutate protected buttons in combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(automatic.itemID == 6950 and automatic.attributes.item == "item:6950",
    "the new highest rank applies after combat")
fire("NEW_RECIPE_LEARNED", 11341)
assert(not automatic.itemID and automatic.attributes.type1 == "" and automatic.count.text == "?",
    "learning a new rank invalidates the cached choice until the profession is rescanned")
learned[8691] = secretValue
fire("TRADE_SKILL_LIST_UPDATE")
assert(not automatic.itemID, "unreadable learning data must not guess a rank")
learned[8691] = true
fire("TRADE_SKILL_LIST_UPDATE")
shift = true
automatic.hooks.OnClick(automatic, "LeftButton", false)
assert(popup.itemID == 6950, "automatic crafting uses the same resolved rank")
C_TradeSkillUI.GetRecipeItemLink = function(id)
    if id == 8691 then return "|Hitem:6950:0|h[Instant Poison III]|h" end
end
C_TradeSkillUI.CraftRecipe = function(id, quantity) crafted = { id, quantity } end
popup.quantity:SetText("3")
craftButton.scripts.OnClick()
assert(crafted[1] == 8691 and crafted[2] == 3 and not popup.shown,
    "automatic crafting starts the resolved rank's recipe")
automatic.hooks.OnClick(automatic, "LeftButton", false)
fire("NEW_RECIPE_LEARNED", 11341)
craftButton.scripts.OnClick()
assert(popup.shown and messages[#messages]:find("rank changed", 1, true),
    "a stale crafting dialog must not craft a different rank")
poisonEditor.showRanks:SetChecked(false)
poisonEditor.showRanks.scripts.OnClick(poisonEditor.showRanks)
assert(not poisonRow.shown and poison.shown and specs.poison_instant_1.get(),
    "hiding rank rows must not clear existing manual selections")

specs.enabled.set(true)
module:ToggleEditor()
local multiBarEditor = assert(module.editor)
multiBarEditor.search:SetText("")
multiBarEditor.categoryButtons.All.scripts.OnClick()
multiBarEditor.barAdd.scripts.OnClick()
assert(multiBarEditor.barLabel.text == "Bar 2 of 2" and multiBarEditor.barLock:GetChecked(),
    "adding a bar selects a new, independently locked bar")
local giantsRow
for _, row in ipairs(multiBarEditor.rows) do
    if row.entry.key == "giants" then giantsRow = row end
end
assert(giantsRow and giantsRow.shown)
giantsRow.scripts.OnClick(giantsRow)
local firstBarGiants, secondBarGiants
for _, candidate in ipairs(frames) do
    if candidate.protected and candidate.entry and candidate.entry.key == "giants" then
        if candidate.parent == module.frame then firstBarGiants = candidate
        else secondBarGiants = candidate end
    end
end
assert(firstBarGiants and secondBarGiants and firstBarGiants.active and secondBarGiants.active,
    "the new bar selection is independent of bar one's existing selection")
assert(secondBarGiants.parent.point[4] == 25 and secondBarGiants.parent.point[5] == 5,
    "an unpositioned second bar starts offset from bar one's saved position")
assert(secondBarGiants.parent.clampInsets[3] == 16 and secondBarGiants.dragButtons[1] == "LeftButton",
    "bar clamping includes the handle and icons register for dragging")
secondBarGiants.scripts.OnDragStart(secondBarGiants)
assert(not secondBarGiants.parent.moving, "a locked bar icon cannot drag without Alt")
alt = true
secondBarGiants.scripts.OnDragStart(secondBarGiants)
assert(secondBarGiants.parent.moving and multiBarEditor.barLock:GetChecked(),
    "Alt-dragging an icon moves its locked bar without unlocking it")
secondBarGiants.parent.dragX, secondBarGiants.parent.dragY = 60, -80
secondBarGiants.scripts.OnDragStop()
alt = false
assert(module:GetPersistentState().bars[2].position.x == 60 and click(secondBarGiants) == "item:9206",
    "icon dragging saves the correct bar and leaves normal clicks usable")
multiBarEditor.barPrevious.scripts.OnClick()
assert(multiBarEditor.barLabel.text == "Bar 1 of 2")
giantsRow.scripts.OnClick(giantsRow)
assert(not firstBarGiants.active and secondBarGiants.active,
    "untracking from bar one leaves bar two unchanged")
giantsRow.scripts.OnClick(giantsRow)
assert(firstBarGiants.active and secondBarGiants.active,
    "the same consumable can be tracked independently on both bars")
giantsRow.scripts.OnClick(giantsRow)
assert(not firstBarGiants.active and secondBarGiants.active)
multiBarEditor.barNext.scripts.OnClick()
multiBarEditor.barLock:SetChecked(false)
multiBarEditor.barLock.scripts.OnClick(multiBarEditor.barLock)
assert(not multiBarEditor.barLock:GetChecked() and secondBarGiants.parent.handle.shown,
    "each new bar has its own movable lock")
assert(secondBarGiants.parent.handle.mouse and specs.locked.get() == true,
    "unlocking bar two enables its handle without unlocking bar one")
secondBarGiants.scripts.OnDragStart(secondBarGiants)
assert(secondBarGiants.parent.moving and not module.frame.moving,
    "dragging an unlocked icon moves its own bar independently")
secondBarGiants.parent.dragX, secondBarGiants.parent.dragY = 81, -92
secondBarGiants.scripts.OnDragStop()
assert(not secondBarGiants.parent.moving, "the second bar must stop moving on release")
local multiBarState = module:GetPersistentState()
assert(multiBarState.position.x == 25 and multiBarState.bars[2].selected.giants
    and multiBarState.bars[2].locked == false and multiBarState.bars[2].position.x == 81
    and multiBarState.bars[2].position.y == -92,
    "new bar selection, lock and dragged position persist without changing bar one")
multiBarEditor.barLock:SetChecked(true)
multiBarEditor.barLock.scripts.OnClick(multiBarEditor.barLock)
assert(not secondBarGiants.parent.handle.shown and not secondBarGiants.parent.handle.mouse,
    "locking bar two hides and disables its handle")
secondBarGiants.parent.handle.scripts.OnDragStart()
assert(not secondBarGiants.parent.moving, "a locked bar cannot be dragged")
inCombat = true
alt = true
secondBarGiants.scripts.OnDragStart(secondBarGiants)
assert(not secondBarGiants.parent.moving, "icons cannot move protected bars during combat")
alt = false
multiBarEditor.barLock:SetChecked(false)
multiBarEditor.barLock.scripts.OnClick(multiBarEditor.barLock)
assert(not secondBarGiants.parent.handle.shown, "unlocking a protected bar waits until combat ends")
inCombat = false fire("PLAYER_REGEN_ENABLED")
assert(secondBarGiants.parent.handle.shown and secondBarGiants.parent.handle.mouse,
    "bar two becomes movable after combat")
inCombat = true fire("PLAYER_REGEN_DISABLED")
assert(not multiBarEditor.barReset.enabled, "position reset must be disabled in combat")
multiBarEditor.barReset.scripts.OnClick()
assert(module:GetPersistentState().bars[2].position.x == 81, "combat reset must not change a position")
inCombat = false fire("PLAYER_REGEN_ENABLED")
local resetSaves = saved
multiBarEditor.barReset.scripts.OnClick()
local resetState = module:GetPersistentState()
assert(resetState.bars[2].position.x == 0 and resetState.bars[2].position.y == -160
    and resetState.position.x == 25 and resetState.bars[2].selected.giants
    and secondBarGiants.parent.point[4] == 0 and secondBarGiants.parent.point[5] == -160
    and saved == resetSaves + 1,
    "reset recovers only the selected bar and persists its position")
module:LoadPersistentState(multiBarState)
assert(secondBarGiants.parent.point[4] == 81 and secondBarGiants.parent.point[5] == -92,
    "each bar restores its own position")
module:ToggleEditor()

local restoredModule
local restoredAddon = {
    modules = {},
    TimerBars = addon.TimerBars,
    Print = function() end,
    SaveSettings = function() end,
}
restoredAddon.RegisterModule = function(name, value) restoredAddon.modules[name] = value end
assert(loadfile("src/Modules/Consumables.lua"))("SabotonEssentials", restoredAddon)
restoredModule = assert(restoredAddon.modules.consumables)
restoredModule:OnEnable()
restoredModule:LoadPersistentState(multiBarState)
restoredModule:FinishRestore()
local restoredGiants
for _, candidate in ipairs(frames) do
    if candidate.protected and candidate.entry and candidate.entry.key == "giants"
        and candidate.parent.point[4] == 81 and candidate.parent.point[5] == -92 then
        restoredGiants = candidate
    end
end
assert(restoredGiants and restoredGiants.active and restoredGiants.parent:IsShown()
    and restoredGiants.parent.handle.shown and restoredGiants.parent.handle.mouse
    and #restoredModule:GetPersistentState().bars == 2,
    "saved additional bars restore their selections, positions and unlocked handles after reload")

module:ToggleEditor()
multiBarEditor.barAdd.scripts.OnClick()
local thirdBarState = module:GetPersistentState()
assert(#thirdBarState.bars == 3 and multiBarEditor.activeBar == 3)
local cunningRow
for _, row in ipairs(multiBarEditor.rows) do
    if row.entry.key == "cunning" then cunningRow = row end
end
cunningRow.scripts.OnClick(cunningRow)
multiBarEditor.barPrevious.scripts.OnClick()
assert(multiBarEditor.activeBar == 2 and multiBarEditor.barRemove.enabled)
local beforeRemoval = saved
multiBarEditor.barRemove.scripts.OnClick()
assert(multiBarEditor.confirmRemove:IsShown() and #module:GetPersistentState().bars == 3,
    "removing a bar requires confirmation")
multiBarEditor.confirmRemove.cancel.scripts.OnClick()
assert(not multiBarEditor.confirmRemove:IsShown() and #module:GetPersistentState().bars == 3
    and saved == beforeRemoval, "cancelling removal must leave bars unchanged")
multiBarEditor.barRemove.scripts.OnClick()
inCombat = true fire("PLAYER_REGEN_DISABLED")
assert(not multiBarEditor.barRemove.enabled)
multiBarEditor.confirmRemove.remove.scripts.OnClick()
assert(#module:GetPersistentState().bars == 3 and multiBarEditor.confirmRemove:IsShown(),
    "confirmation cannot remove a bar during combat")
inCombat = false fire("PLAYER_REGEN_ENABLED")
multiBarEditor.confirmRemove.remove.scripts.OnClick()
local afterRemoval = module:GetPersistentState()
assert(#afterRemoval.bars == 2 and afterRemoval.position.x == 25
    and afterRemoval.bars[2].selected.cunning and not afterRemoval.bars[2].selected.giants
    and not secondBarGiants.parent.shown and not secondBarGiants.active and saved == beforeRemoval + 1,
    "removal hides only the chosen bar and preserves the other bars and saved state")
local afterRemovalAddon = { modules = {}, TimerBars = addon.TimerBars, Print = function() end, SaveSettings = function() end }
afterRemovalAddon.RegisterModule = function(name, value) afterRemovalAddon.modules[name] = value end
assert(loadfile("src/Modules/Consumables.lua"))("SabotonEssentials", afterRemovalAddon)
local afterRemovalModule = assert(afterRemovalAddon.modules.consumables)
afterRemovalModule:OnEnable()
afterRemovalModule:LoadPersistentState(afterRemoval)
afterRemovalModule:FinishRestore()
local reloadedState = afterRemovalModule:GetPersistentState()
assert(#reloadedState.bars == 2 and reloadedState.bars[2].selected.cunning
    and not reloadedState.bars[2].selected.giants,
    "removing a bar persists across a fresh module reload")
multiBarEditor.barPrevious.scripts.OnClick()
assert(not multiBarEditor.barRemove.enabled)
multiBarEditor.barRemove.scripts.OnClick()
assert(not multiBarEditor.confirmRemove:IsShown() and #module:GetPersistentState().bars == 2,
    "bar one cannot be removed")
multiBarEditor.barAdd.scripts.OnClick()
assert(not module:GetPersistentState().bars[3].selected.giants
    and not secondBarGiants.parent.shown, "a reused bar starts empty rather than restoring removed selections")
giantsRow.scripts.OnClick(giantsRow)
assert(secondBarGiants.parent.shown and secondBarGiants.active
    and secondBarGiants.parent.point[4] == 25 and secondBarGiants.parent.point[5] == 85,
    "reusing a removed bar resets its position and renders the new selection")
multiBarEditor.barAdd.scripts.OnClick()
multiBarEditor.barReset.scripts.OnClick()
local emptyBarState = module:GetPersistentState()
assert(emptyBarState.bars[4].position.x == 0 and emptyBarState.bars[4].position.y == -160,
    "reset also saves the position of an empty bar that has no frame yet")
print("Consumables tests passed")
