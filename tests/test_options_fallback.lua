UIParent = {}
Settings = nil
local frames = {}
local fontStrings = {}
local module
local horizontal, vertical = 0, 0
local movement, fade = 0.9, 0.5
local mobOpened = false
local spellOpened = false
local extraAnchorOpened, missAnchorOpened = false, false
local minimapShown, wowheadEnabled, chatTabsEnabled, chatInputHidden, chatCustomSize = true, false, false, false, false
local chatButtonsHidden = false
local discordLabel = ""
local saves = 0
local ghettoStarted = false

function CreateFrame(kind, name, parent, ...)
    local frame = { kind = kind, parent = parent, scripts = {} }
    function frame:SetSize(width, height) self.width, self.height = width, height end
    function frame:SetHeight(...) end
    function frame:SetHitRectInsets(...) end
    function frame:SetClampedToScreen(...) end
    function frame:SetEnabled(value) self.enabled = value end
    function frame:SetPoint(...) self.point = { ... } end
    function frame:SetFrameStrata(...) end
    function frame:SetBackdrop(...) end
    function frame:SetText(value) self.text = value end
    function frame:GetText() return self.text end
    function frame:SetAutoFocus(...) end
    function frame:ClearFocus() end
    function frame:SetChecked(value) self.checked = value end
    function frame:GetChecked() return self.checked end
    function frame:EnableMouse(...) end
    function frame:Hide() self.shown = false end
    function frame:Show()
        self.shown = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function frame:SetShown(value) self.shown = value end
    function frame:IsShown() return self.shown end
    function frame:SetOrientation(...) end
    function frame:SetMinMaxValues(...) end
    function frame:SetValueStep(...) end
    function frame:SetObeyStepOnDrag(...) end
    function frame:SetThumbTexture(...) end
    function frame:SetScript(name, callback) self.scripts[name] = callback end
    function frame:SetValue(value)
        self.value = value
        if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
    end
    function frame:CreateFontString(...)
        local text = { owner = frame }
        function text:SetPoint(...) self.point = { ... } end
        function text:SetWidth(value) self.width = value end
        function text:SetHeight(value) self.height = value end
        function text:SetJustifyH(value) self.justifyH = value end
        function text:SetJustifyV(value) self.justifyV = value end
        function text:SetShown(value) self.shown = value end
        function text:SetText(value) self.value = value frame.label = value end
        fontStrings[#fontStrings + 1] = text
        return text
    end
    function frame:CreateTexture(...)
        local texture = {}
        function texture:SetPoint(...) end
        function texture:SetHeight(...) end
        function texture:SetColorTexture(...) end
        return texture
    end
    frames[#frames + 1] = frame
    return frame
end

local addon = {
    modules = {
        chattabs = { GetOptionsSchema = function() return { name = "Chat Tabs", options = {
            { type = "checkbox", key = "enabled", label = "Hide chat tabs until hovered", get = function() return chatTabsEnabled end, set = function(v) chatTabsEnabled = v end },
            { type = "checkbox", key = "hideInput", label = "Hide chat input box until typing", get = function() return chatInputHidden end, set = function(v) chatInputHidden = v end },
            { type = "checkbox", key = "hideButtons", label = "Hide chat buttons", get = function() return chatButtonsHidden end, set = function(v) chatButtonsHidden = v end },
            { type = "checkbox", key = "customFontSize", label = "Use custom chat message font size", get = function() return chatCustomSize end, set = function(v) chatCustomSize = v end },
            { type = "text", key = "discordLabel", label = "Guild Discord label", get = function() return discordLabel end, set = function(v) discordLabel = v end },
        } } end },
        minimap = { GetOptionsSchema = function() return { options = {
            { type = "checkbox", label = "Show minimap button", get = function() return minimapShown end, set = function(v) minimapShown = v end },
        } } end },
        wowhead = { GetOptionsSchema = function() return { options = {
            { type = "checkbox", label = "Show Wowhead link in creature menus", get = function() return wowheadEnabled end, set = function(v) wowheadEnabled = v end },
        } } end },
        mobtimer = { ToggleEditor = function() mobOpened = true end },
        tankhelper = {
            ToggleSpellEditor = function() spellOpened = true end,
            HandleCommand = function(_, command) assert(command == "move") missAnchorOpened = true end,
            GetOptionsSchema = function() return { name = "Miss Alerts", options = {
                { type = "checkbox", key = "enabled", section = "General", label = "Enable Miss Alerts",
                    get = function() return true end, set = function() end },
            }, action = { section = "General", label = "Tracked spells", button = "Manage spells...",
                run = function() spellOpened = true end } } end,
        },
        extraattack = {
            HandleCommand = function(_, command) assert(command == "move") extraAnchorOpened = true end,
            GetOptionsSchema = function()
                return { options = {
                    { key = "textOffsetX", label = "Horizontal", min = -600, max = 600, step = 10, format = "%d", get = function() return horizontal end, set = function(value) horizontal = value end },
                    { key = "textOffsetY", label = "Vertical", min = -400, max = 400, step = 10, format = "%d", get = function() return vertical end, set = function(value) vertical = value end },
                    { key = "textArcDuration", label = "Movement", min = 0.2, max = 3, step = 0.1, format = "%.1fs", get = function() return movement end, set = function(value) movement = value end },
                    { key = "textFadeDuration", label = "Fade", min = 0.1, max = 3, step = 0.1, format = "%.1fs", get = function() return fade end, set = function(value) fade = value end },
                } }
            end,
        },
    },
    SaveSettings = function() saves = saves + 1 end,
    Print = function() end,
    moduleParents = { aoetaunt = "tankhelper", disarm = "tankhelper" },
}
function addon.RegisterModule(key, value)
    addon.modules[key] = value
    if key == "options" then module = value end
end
local disabledModules, inactiveModules = {}, {}
function addon.IsModuleActive(key) return not inactiveModules[key] end
function addon.IsModuleEnabled(key) return not disabledModules[key] end
function addon.SetModuleEnabled(key, value) disabledModules[key] = not value or nil end
addon.TimerBars = { MakeMovable = function() end }
assert(loadfile("src/Modules/AutoGhetto.lua"))("SabotonEssentials", addon)
addon.modules.autoghetto.Start = function() ghettoStarted = true end
assert(loadfile("src/Modules/LavaSwim.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/Consumables.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Modules/Disarm.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Options.lua"))("SabotonEssentials", addon)
module:OnEnable()
module:HandleCommand()
local panel = frames[1]
local sliders = {}
for _, frame in ipairs(frames) do
    if frame.kind == "Slider" then sliders[#sliders + 1] = frame end
end
assert(panel:IsShown() and #sliders == 4)
module:HandleCommand("disarm")
assert(module.moduleWindows.tankhelper and module.moduleWindows.tankhelper:IsShown(),
    "Disarm options must open the combined fallback UI")
local tankPage, nextSection, disarmCheck = module.moduleWindows.tankhelper
for _, frame in ipairs(frames) do
    if frame.parent == tankPage and frame.text == ">" then nextSection = frame end
    if frame.label == "Enable experimental Disarm timer" then disarmCheck = frame end
end
assert(nextSection and disarmCheck and not disarmCheck.shown)
for _ = 1, 3 do nextSection.scripts.OnClick(nextSection) end
assert(disarmCheck.shown, "the fallback Tank Helper page must expose its Disarm section")
for _ = 1, 3 do
    for _, frame in ipairs(frames) do
        if frame.parent == tankPage and frame.text == "<" then frame.scripts.OnClick(frame) break end
    end
end
for _, frame in ipairs(frames) do
    if frame.text == "Manage spells..." then frame.scripts.OnClick(frame) end
end
module:HandleCommand("disarm")
local checkboxes = {}
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" then checkboxes[frame.label] = frame end
end
local minimapCheck = assert(checkboxes["Show minimap button"])
local wowheadCheck = assert(checkboxes["Show Wowhead link in creature menus"])
local chatTabsCheck = assert(checkboxes["Hide chat tabs until hovered"])
local chatInputCheck = assert(checkboxes["Hide chat input box until typing"])
local chatButtonsCheck = assert(checkboxes["Hide chat buttons"])
local sizeCheck = assert(checkboxes["Use custom chat message font size"])
assert(minimapCheck.checked and not wowheadCheck.checked and not chatTabsCheck.checked and not chatInputCheck.checked and not sizeCheck.checked)
assert(not chatButtonsCheck.checked)
minimapCheck:SetChecked(false)
minimapCheck.scripts.OnClick(minimapCheck)
wowheadCheck:SetChecked(true)
wowheadCheck.scripts.OnClick(wowheadCheck)
chatTabsCheck:SetChecked(false)
chatTabsCheck.scripts.OnClick(chatTabsCheck)
chatInputCheck:SetChecked(true)
chatInputCheck.scripts.OnClick(chatInputCheck)
chatButtonsCheck:SetChecked(true)
chatButtonsCheck.scripts.OnClick(chatButtonsCheck)
sizeCheck:SetChecked(true)
sizeCheck.scripts.OnClick(sizeCheck)
assert(not minimapShown and wowheadEnabled and not chatTabsEnabled and chatInputHidden and chatButtonsHidden and chatCustomSize and saves >= 6)
for _, frame in ipairs(frames) do
    if frame.text == "Mob Spawn Timer: manage mobs" then frame.scripts.OnClick(frame) end
    if frame.text == "Tank Helper: options" then frame.scripts.OnClick(frame) end
    if frame.text == "Extra Attack: position text" then frame.scripts.OnClick(frame) end
    if frame.text == "Miss Alerts: position text" then frame.scripts.OnClick(frame) end
end
assert(mobOpened, "fallback options must open the mob editor")
assert(spellOpened, "fallback options must open the spell editor")
assert(extraAnchorOpened and missAnchorOpened, "fallback options must provide both text-positioning anchors")
sliders[1]:SetValue(200)
sliders[2]:SetValue(-100)
assert(horizontal == 200 and vertical == -100)
sliders[3]:SetValue(1.5)
sliders[4]:SetValue(0.8)
assert(movement == 1.5 and fade == 0.8)
module:HandleCommand()
assert(not panel:IsShown())
horizontal, vertical = -150, 80
module:HandleCommand()
assert(panel:IsShown() and sliders[1].value == -150 and sliders[2].value == 80)
assert(sliders[3].value == 1.5 and sliders[4].value == 0.8)
assert(not minimapCheck.checked and wowheadCheck.checked and not chatTabsCheck.checked and chatInputCheck.checked and sizeCheck.checked)
assert(chatButtonsCheck.checked)
local modulesLauncher, modulesLaunchers
modulesLaunchers = 0
for _, frame in ipairs(frames) do
    if frame.text == "Enable or disable modules" then
        modulesLauncher = frame
        modulesLaunchers = modulesLaunchers + 1
    end
end
assert(modulesLauncher and modulesLaunchers == 1, "fallback options must provide one module-switch launcher")
modulesLauncher.scripts.OnClick(modulesLauncher)
local chatModuleCheck
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" and frame.label == "Enable Chat Tabs module (reload required)" then chatModuleCheck = frame end
end
assert(chatModuleCheck and chatModuleCheck.checked, "fallback module switches show their reload requirement in the same row")
chatModuleCheck:SetChecked(false)
chatModuleCheck.scripts.OnClick(chatModuleCheck)
assert(disabledModules.chattabs and not disabledModules.minimap,
    "the fallback switch changes only the selected module")
local chatLauncher
for _, frame in ipairs(frames) do if frame.text == "Chat Tabs: options" then chatLauncher = frame end end
assert(chatLauncher, "fallback options must link to the Chat Tabs page")
chatLauncher.scripts.OnClick(chatLauncher)
local chatPage = module.moduleWindows.chattabs
local discordInput
for _, frame in ipairs(frames) do
    if frame.kind == "EditBox" and frame.scripts.OnEnterPressed then discordInput = frame end
end
assert(discordInput, "fallback chat options provide the abbreviation input")
discordInput:SetText("GD")
discordInput.scripts.OnEnterPressed(discordInput)
assert(discordLabel == "GD", "fallback text input applies and saves on Enter")
discordInput:SetText("discarded")
discordInput.scripts.OnEscapePressed(discordInput)
assert(discordInput:GetText() == "GD", "Escape restores the saved value")
local pageSwitch
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" and frame.label == "Enable Chat Tabs module (reload required)"
        and frame.point and frame.point[3] == -55 then pageSwitch = frame end
end
assert(pageSwitch and not pageSwitch.checked and chatPage:IsShown(), "module switch appears at the top of the fallback page")
pageSwitch:SetChecked(true)
pageSwitch.scripts.OnClick(pageSwitch)
assert(not disabledModules.chattabs, "the page switch uses the same module state")
inactiveModules.chattabs, disabledModules.chattabs = true, true
module.moduleWindows.chattabs = nil
module:HandleCommand("chattabs")
assert(module.moduleWindows.chattabs:IsShown(), "disabled module page remains accessible")
assert(not inactiveModules.chattabs or disabledModules.chattabs, "the disabled module stays stopped until reload")
inactiveModules.chattabs = nil
local launcher
for _, frame in ipairs(frames) do
    if frame.text == "AutoGhetto: options" then launcher = frame end
end
assert(launcher, "fallback options must provide an AutoGhetto launcher")
launcher.scripts.OnClick(launcher)
local description
for _, text in ipairs(fontStrings) do
    if text.value == addon.modules.autoghetto:GetOptionsSchema().description then description = text end
end
assert(description and description.width == 350 and description.height == 88
    and description.justifyH == "LEFT", "fallback options must show the helper explanation")
local helperCheckbox, guildCheckbox
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" and frame.label == "Offer to help with dungeon exits" then helperCheckbox = frame end
    if frame.kind == "CheckButton" and frame.label == "Use guild members only" then guildCheckbox = frame end
end
assert(helperCheckbox and description.point[3] - description.height > helperCheckbox.point[3],
    "fallback explanation must not overlap the opt-in checkbox")
assert(guildCheckbox and guildCheckbox.checked, "guild-only search must be available and on by default")
guildCheckbox:SetChecked(false)
guildCheckbox.scripts.OnClick(guildCheckbox)
assert(not addon.modules.autoghetto:GetOptionsSchema().options[2].get(), "fallback checkbox must update guild-only search")
local findHelper
for _, frame in ipairs(frames) do
    if frame.text == "Find a helper" then findHelper = frame end
end
assert(findHelper, "fallback AutoGhetto options must provide the search button")
findHelper.scripts.OnClick(findHelper)
assert(ghettoStarted, "fallback search button must invoke AutoGhetto")
local lavaLauncher
for _, frame in ipairs(frames) do
    if frame.text == "Lava Swim: options" then lavaLauncher = frame end
end
assert(lavaLauncher, "fallback options must provide a Lava Swim launcher")
lavaLauncher.scripts.OnClick(lavaLauncher)
local lavaSchema = addon.modules.lavaswim:GetOptionsSchema()
local lavaCheck, lavaHint, markerLabel, lavaColor
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" and frame.label == "Show lava swim timer" then lavaCheck = frame end
    if frame.kind == "Button" and frame.text == "Dark red (original)" then lavaColor = frame end
end
for _, text in ipairs(fontStrings) do
    if text.value == lavaSchema.options[1].description then lavaHint = text end
    if text.value == "Jump marker (seconds remaining): 0.7s" then markerLabel = text end
end
assert(lavaCheck and not lavaCheck.checked and lavaHint and markerLabel,
    "fallback Lava Swim page must show the toggle, instructions, and fractional marker")
assert(lavaHint.value:find("/macro", 1, true) and lavaHint.value:find("/saboton lavaswim", 1, true)
    and lavaHint.value:find("action bar", 1, true), "fallback options must explain macro setup")
assert(lavaColor, "fallback Lava Swim page must expose bar color")
local savesBeforeColor = saves
for _, label in ipairs({ "Bright red", "White", "Green", "Dark red (original)" }) do
    lavaColor.scripts.OnClick(lavaColor)
    assert(lavaColor.text == label, "fallback color button must cycle through all presets")
end
assert(saves == savesBeforeColor + 4, "fallback color selections must save immediately")
lavaCheck:SetChecked(true)
lavaCheck.scripts.OnClick(lavaCheck)
assert(lavaSchema.options[1].get(), "fallback checkbox must enable the timer")
lavaCheck:SetChecked(false)
lavaCheck.scripts.OnClick(lavaCheck)
assert(not lavaSchema.options[1].get(), "fallback checkbox must disable the timer")
addon.modules.lavaswim:HandleCommand("on")
lavaLauncher.scripts.OnClick(lavaLauncher)
lavaLauncher.scripts.OnClick(lavaLauncher)
assert(lavaCheck.checked, "reopening the fallback page must reflect slash-command changes")
local consumablesLauncher
for _, frame in ipairs(frames) do
    if frame.text == "Consumables: options" then consumablesLauncher = frame end
end
assert(consumablesLauncher, "fallback options must provide a consumables launcher")
consumablesLauncher.scripts.OnClick(consumablesLauncher)
assert(module.moduleWindows.consumables:IsShown(), "consumables fallback page must open")
local managerAction, giantCheck, nextConsumablesSection
local consumablesPage = module.moduleWindows.consumables
local confirmationButton, unavailableCheck, battlegroundCheck
for _, frame in ipairs(frames) do
    if frame.kind == "CheckButton" and frame.label == "Elixir of Greater Strength" then giantCheck = frame end
    if frame.parent == consumablesPage and frame.text == "Manage consumables..." then managerAction = frame end
    if frame.parent == consumablesPage and frame.text == "For flasks" then confirmationButton = frame end
    if frame.parent == consumablesPage and frame.label == "Hide unavailable items" then unavailableCheck = frame end
    if frame.parent == consumablesPage and frame.label == "Hide in battlegrounds" then battlegroundCheck = frame end
    if frame.parent == consumablesPage and frame.text == ">" then nextConsumablesSection = frame end
end
assert(not giantCheck and managerAction and confirmationButton and unavailableCheck and battlegroundCheck,
    "fallback page must expose the manager without rendering catalogue checkboxes")
assert(managerAction.shown and not battlegroundCheck.shown and not unavailableCheck.shown,
    "fallback consumables options must open on the bar management page")
nextConsumablesSection.scripts.OnClick()
assert(not managerAction.shown and battlegroundCheck.shown and not unavailableCheck.shown,
    "shared visibility controls must have their own fallback page")
nextConsumablesSection.scripts.OnClick()
assert(not battlegroundCheck.shown and unavailableCheck.shown,
    "shared behavior controls must have their own fallback page")
local managerOpened = false
addon.modules.consumables.ToggleEditor = function() managerOpened = true end
managerAction.scripts.OnClick(managerAction)
assert(managerOpened, "fallback action opens the manager")
unavailableCheck:SetChecked(true)
unavailableCheck.scripts.OnClick(unavailableCheck)
assert(unavailableCheck.checked, "fallback options must allow hiding unavailable consumables")
battlegroundCheck:SetChecked(false)
battlegroundCheck.scripts.OnClick(battlegroundCheck)
assert(not battlegroundCheck.checked, "fallback options must allow showing the bar in battlegrounds")
confirmationButton.scripts.OnClick(confirmationButton)
assert(confirmationButton.text == "For all consumables", "fallback confirmation mode must be selectable")
confirmationButton.scripts.OnClick(confirmationButton)
assert(confirmationButton.text == "Never", "fallback confirmation mode must cycle through all choices")
assert(loadfile("src/Modules/ExtraAttack.lua"))("SabotonEssentials", addon)
local extraLauncher
for _, frame in ipairs(frames) do
    if frame.text == "Extra Attack: options" then extraLauncher = frame end
end
assert(extraLauncher, "fallback options must provide an Extra Attack launcher")
extraLauncher.scripts.OnClick(extraLauncher)
local extraPage = module.moduleWindows.extraattack
local nextExtraSection, yellCheck, yellInput
for _, frame in ipairs(frames) do
    if frame.parent == extraPage and frame.text == ">" then nextExtraSection = frame end
    if frame.parent == extraPage and frame.label == "Yell on extra attack bursts" then yellCheck = frame end
    if frame.parent == extraPage and frame.kind == "EditBox" and frame.text == "Extra attack!" then yellInput = frame end
end
assert(nextExtraSection and yellCheck and yellInput and not yellCheck.shown and not yellInput.enabled)
for _ = 1, 3 do nextExtraSection.scripts.OnClick() end
assert(yellCheck.shown and yellInput.shown, "the yell controls must be reachable on their fallback page")
yellCheck:SetChecked(true)
yellCheck.scripts.OnClick(yellCheck)
assert(yellInput.enabled, "enabling yells must enable the fallback message input")
yellInput:SetText("Windfury!")
yellInput.scripts.OnEnterPressed(yellInput)
assert(yellInput:GetText() == "Windfury!", "the fallback message must be saved on Enter")
print("Fallback options tests passed")