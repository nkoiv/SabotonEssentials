local function noop() end
local addon = { modules = {}, moduleParents = { aoetaunt = "tankhelper", disarm = "tankhelper" },
    SaveSettings = noop, Print = function(message) error(message) end }
function addon.RegisterModule(key, module) addon.modules[key] = module end
assert(loadfile("src/Support/Spells.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/TimerBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/NameplateBars.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/PartyCooldowns.lua"))("SabotonEssentials", addon)
assert(loadfile("src/Support/CooldownSync.lua"))("SabotonEssentials", addon)
C_Spell = { GetSpellName = function(id) return tostring(id) end }
LOCALIZED_CLASS_NAMES_MALE = {}
for _, name in ipairs({ "AoETaunt", "AutoGhetto", "ChatTabs", "Consumables", "Disarm", "ExtraAttack", "GatheringTimer", "LavaSwim", "MobTimer", "PartyCooldownTracker", "TankTarget", "TankHelper", "SqueakyToy", "SpyEnhancement", "MinimapButton", "WowheadLink" }) do
    assert(loadfile("src/Modules/" .. name .. ".lua"))("SabotonEssentials", addon)
end

local schemas, values, controls, categories, categoryOrder = {}, {}, {}, {}, {}
local rootCategory = { rows = {} }
local writes = 0
for key, module in pairs(addon.modules) do
    local schema = module:GetOptionsSchema()
    schemas[key], values[key] = schema, {}
    for _, spec in ipairs(schema.options) do
        local optionKey = spec.key
        values[key][optionKey] = spec.get()
        spec.get = function() return values[key][optionKey] end
        spec.set = function(value) writes = writes + 1 values[key][optionKey] = value end
    end
    module.GetOptionsSchema = function() return schema end
end
for _, spec in ipairs(schemas.tankhelper.options) do
    if spec.key == "spellList" then spec.description = "Hidden option description" end
end

local function initializer(template, data)
    local item = { template = template, data = data, predicates = {}, watched = {} }
    function item:AddModifyPredicate(predicate) table.insert(self.predicates, predicate) end
    function item:AddEvaluateStateCVar(key) self.watched[key] = true end
    function item:IsEnabled()
        for _, predicate in ipairs(self.predicates) do if not predicate() then return false end end
        return true
    end
    return item
end
local function register(category, item)
    table.insert(category.rows, item)
    if item.data.setting then controls[item.data.setting.key] = item end
    return item
end
Settings = {
    VarType = { Boolean = "boolean", Number = "number", String = "string" },
    RegisterVerticalLayoutCategory = function() return rootCategory end,
    RegisterVerticalLayoutSubcategory = function(_, name)
        local category = { name = name, rows = {} }
        categories[name] = category
        categoryOrder[#categoryOrder + 1] = name
        return category
    end,
    RegisterAddOnCategory = noop,
    RegisterProxySetting = function(_, key, kind, label, default, get, set)
        return { key = key, kind = kind, label = label, default = default, get = get, set = set }
    end,
    CreateElementInitializer = initializer,
    RegisterInitializer = register,
    CreateCheckbox = function(category, setting)
        return register(category, initializer("checkbox", { setting = setting }))
    end,
    CreateSlider = function(category, setting, sliderOptions)
        return register(category, initializer("slider", { setting = setting, sliderOptions = sliderOptions }))
    end,
    CreateDropdown = function(category, setting, options)
        return register(category, initializer("dropdown", { setting = setting, options = options }))
    end,
    CreateControlTextContainer = function()
        local entries = {}
        return { Add = function(_, value, label) entries[#entries + 1] = { value, label } end,
            GetData = function() return entries end }
    end,
    CreateSliderOptions = function()
        return { SetLabelFormatter = function(self, _, formatter) self.formatter = formatter end }
    end,
    CreateSettingInitializerData = function(setting) return { setting = setting } end,
}
function CreateSettingsButtonInitializer(_, text, callback)
    return initializer("button", { buttonText = text, buttonClick = callback })
end
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }
SettingsControlMixin = { EvaluateState = noop }
function CreateFromMixins() return {} end
local disabledModules, inactiveModules = {}, {}
function addon.IsModuleActive(key) return not inactiveModules[key] end
function addon.IsModuleEnabled(key) return not disabledModules[key] end
function addon.SetModuleEnabled(key, value) disabledModules[key] = not value or nil end
assert(loadfile("src/Options.lua"))("SabotonEssentials", addon)
addon.modules.options:OnEnable()
assert(writes == 0, "building the UI must not change any saved preferences")
for _, name in ipairs({ "Extra Attack", "Tank Helper" }) do
    local found = false
    for _, row in ipairs(categories[name].rows) do
        if row.data.buttonText == "Show / hide text anchor" then found = true end
    end
    assert(found, name .. " must provide text positioning in native options")
end
assert(table.concat(categoryOrder, ",") == "Modules,AutoGhetto,Chat Tabs,Consumables,Extra Attack,Gathering Timer,Lava Swim,Mob Spawn Timer,Party Cooldowns (beta),Spy Enhancement,Squeaky Toy,Tank Helper,Tank Target",
    "module categories must have a stable order")
local consumablesOpened, managerIndex, visibilityIndex = false, nil, nil
addon.modules.consumables.ToggleEditor = function() consumablesOpened = true end
for index, row in ipairs(categories.Consumables.rows) do
    if row.data.buttonText == "Manage consumables..." then managerIndex = index row.data.buttonClick() end
    if row.data.setting and row.data.setting.key == "SABOTONESSENTIALS_CONSUMABLES_VISIBILITY" then visibilityIndex = index end
end
assert(consumablesOpened and managerIndex and visibilityIndex and managerIndex < visibilityIndex
    and not controls.SABOTONESSENTIALS_CONSUMABLES_GIANTS and not controls.SABOTONESSENTIALS_CONSUMABLES_LOCKED,
    "native settings must put the manager before shared settings without exposing legacy item or bar-one controls")
local chatModuleSwitch = categories["Chat Tabs"].rows[1].data.setting
assert(chatModuleSwitch.key == "SABOTONESSENTIALS_MODULES_CHATTABS"
    and chatModuleSwitch.label == "Enable Chat Tabs module (reload required)"
    and categories["Chat Tabs"].rows[2].template == "SabotonModuleDividerTemplate",
    "the module switch and divider must lead the module page")
assert(categories.Modules.rows[2].data.setting == chatModuleSwitch,
    "the overview and module page must share one setting")
assert(chatModuleSwitch == assert(controls.SABOTONESSENTIALS_MODULES_CHATTABS).data.setting)
assert(chatModuleSwitch.get(), "modules default to enabled")
chatModuleSwitch.set(false)
assert(disabledModules.chattabs and not disabledModules.minimap, "native switches change only the selected module")
chatModuleSwitch.set(true)
local lavaToggle = assert(controls.SABOTONESSENTIALS_LAVASWIM_ACTIVE)
assert(lavaToggle.data.setting.default == false)
lavaToggle.data.setting.set(true)
assert(lavaToggle.data.setting.get(), "native toggle must update the lava swim setting")
lavaToggle.data.setting.set(false)
local lavaColor = assert(controls.SABOTONESSENTIALS_LAVASWIM_BARCOLOR)
local colorChoices = lavaColor.data.options()
for index, value in ipairs({ "red", "brightRed", "white", "green" }) do
    assert(colorChoices[index][1] == value, "native options must expose every lava bar preset")
end
lavaColor.data.setting.set("green")
assert(lavaColor.data.setting.get() == "green", "native color selection must update the setting")
writes = 0
local lavaHint
for _, row in ipairs(categories["Lava Swim"].rows) do
    if row.template == "SabotonOptionInfoTextTemplate" and row.data.text:find("/macro", 1, true) then
        lavaHint = row.data.text
    end
end
assert(lavaHint and lavaHint:find("/macro", 1, true) and lavaHint:find("/saboton lavaswim", 1, true)
    and lavaHint:find("action bar", 1, true), "native options must show the macro instructions")
assert(controls.SABOTONESSENTIALS_AUTOGHETTO_HOSTING.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_AUTOGHETTO_GUILDONLY.data.setting.default == true)
local foundGhettoAction, description, descriptionIndex, checkboxIndex = false, nil, nil, nil
for index, row in ipairs(categories.AutoGhetto.rows) do
    if row.template == "button" and row.data.buttonText == "Find a helper" then foundGhettoAction = true end
    if row.template == "SabotonInfoTextTemplate" then description, descriptionIndex = row.data.text, index end
    if row.data.setting and row.data.setting.key == "SABOTONESSENTIALS_AUTOGHETTO_HOSTING" then checkboxIndex = index end
end
assert(foundGhettoAction, "AutoGhetto search must be reachable in native settings")
assert(description and descriptionIndex < checkboxIndex and description:find("invite them", 1, true)
    and description:find("accept your invite", 1, true)
    and description:find("solo", 1, true) and description:find("outside a dungeon", 1, true)
    and description:find("other instances", 1, true)
    and description:find("in combat", 1, true) and description:find("leader", 1, true)
    and description:find("account-wide", 1, true) and description:find("stop offering", 1, true),
    "native settings must explain the opt-in before the checkbox")
local rendered = {}
SabotonInfoTextMixin.Init({ InfoText = { SetText = function(_, value) rendered.text = value end } },
    { GetData = function() return { text = description } end })
assert(rendered.text == description, "native description template must render the supplied text")
for key, schema in pairs(schemas) do
    local rows = schema.root and rootCategory.rows or (key == "tankhelper" and categories["Tank Helper"].rows)
        or (categories[schema.name] and categories[schema.name].rows) or {}
    for _, spec in ipairs(schema.options) do
        if spec.description then
            local descriptionRow
            for index, row in ipairs(rows) do
                if row.template == "SabotonOptionInfoTextTemplate" and row.data.text == spec.description then
                    descriptionRow = index
                end
            end
            if key == "aoetaunt" or key == "disarm" then
                -- The combined Tank Helper page prefixes these feature keys.
            elseif spec.hidden then
                assert(not descriptionRow, "hidden options must not display descriptions")
            else
                assert(descriptionRow and rows[descriptionRow - 1].data.setting.key
                    == "SABOTONESSENTIALS_" .. key:upper() .. "_" .. spec.key:upper(),
                    "each option description must immediately follow its control")
            end
        end
    end
end
local fightDescription
for _, spec in ipairs(schemas.tankhelper.options) do
    if spec.key == "fightWindow" then fightDescription = spec.description end
end
assert(fightDescription and fightDescription:find("enter combat", 1, true)
    and fightDescription:find("Unlimited", 1, true) and fightDescription:find("Reloading mid-combat", 1, true),
    "Miss Alerts must explain combat timing, unlimited, and reload behavior")
assert(not categories["Minimap Button"] and not categories["Wowhead Creature Link"])
assert(#rootCategory.rows == 2, "general settings belong on the root category")
assert(controls.SABOTONESSENTIALS_PARTYCOOLDOWNS_ENABLED.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_PARTYCOOLDOWNS_SHARING.data.setting.default == true)
assert(controls.SABOTONESSENTIALS_PARTYCOOLDOWNS_SHARING:IsEnabled(),
    "sharing must be independently configurable while display is off")
local visibilityControl = assert(controls.SABOTONESSENTIALS_PARTYCOOLDOWNS_VISIBILITY)
assert(visibilityControl.template == "dropdown" and visibilityControl.data.setting.default == "group"
    and visibilityControl:IsEnabled(), "visibility dropdown must be available while display is off")
local visibilityChoices = visibilityControl.data.options()
assert(#visibilityChoices == 3 and visibilityChoices[1][1] == "always" and visibilityChoices[1][2] == "Always"
    and visibilityChoices[2][1] == "group" and visibilityChoices[2][2] == "Party or raid"
    and visibilityChoices[3][1] == "raid" and visibilityChoices[3][2] == "Raid only")
visibilityControl.data.setting.set("raid")
assert(values.partycooldowns.visibility == "raid")
for _, spell in ipairs(addon.PartyCooldowns.presets) do
    local item = assert(controls["SABOTONESSENTIALS_PARTYCOOLDOWNS_" .. spell.key:upper()])
    assert(item.data.setting.default == (spell.default == true) and item:IsEnabled(),
        spell.key .. " display setting must be independently configurable while the tracker is hidden")
end
assert(controls.SABOTONESSENTIALS_MINIMAP_SHOWBUTTON.data.setting.default == true)
assert(controls.SABOTONESSENTIALS_WOWHEAD_MENUENABLED.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_CHATTABS_ENABLED.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_CHATTABS_HIDEINPUT.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_CHATTABS_HIDEBUTTONS.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_CHATTABS_FONT.data.setting.default == "default")
assert(controls.SABOTONESSENTIALS_CHATTABS_CUSTOMFONTSIZE.data.setting.default == false)
assert(controls.SABOTONESSENTIALS_CHATTABS_FONTSIZE.data.setting.default == 12)
local discordControl = assert(controls.SABOTONESSENTIALS_CHATTABS_DISCORDLABEL)
assert(discordControl.template == "SabotonTextInputControlTemplate" and discordControl.data.setting.default == "",
    "Guild Discord label is an optional text input")
assert(#categories["Chat Tabs"].rows == 10, "chat tab options follow the module switch and divider")
controls.SABOTONESSENTIALS_MINIMAP_SHOWBUTTON.data.setting.set(false)
controls.SABOTONESSENTIALS_WOWHEAD_MENUENABLED.data.setting.set(true)
controls.SABOTONESSENTIALS_CHATTABS_ENABLED.data.setting.set(true)
assert(not values.minimap.showButton and values.wowhead.menuEnabled and values.chattabs.enabled)
local foundMobAction = false
for _, row in ipairs(categories["Mob Spawn Timer"].rows) do
    if row.template == "button" and row.data.buttonText == "Manage mobs..." then foundMobAction = true end
end
assert(foundMobAction, "mob management must be reachable in native settings")
local foundSpellAction = false
for _, row in ipairs(categories["Tank Helper"].rows) do
    if row.template == "button" and row.data.buttonText == "Manage spells..." then foundSpellAction = true end
end
assert(foundSpellAction, "spell management must be reachable in native settings")
assert(not controls["SABOTONESSENTIALS_TANKHELPER_SPELLLIST"], "raw IDs must not be shown in settings")
for key, schema in pairs(schemas) do
    if key ~= "tankhelper" and key ~= "aoetaunt" and key ~= "disarm" then
    local section, seen, count = nil, {}, 0
    for _, row in ipairs(schema.root and {} or categories[schema.name].rows) do
        if row.template == "SettingsListSectionHeaderTemplate" then
            section = row.data.name
            assert(not seen[section], "sections must be contiguous, not repeated")
            seen[section] = true
        elseif row.data.setting and row.data.setting.key ~= "SABOTONESSENTIALS_MODULES_" .. key:upper() then
            count = count + 1
            local spec
            for _, candidate in ipairs(schema.options) do
                if row.data.setting.key == "SABOTONESSENTIALS_" .. key:upper() .. "_" .. candidate.key:upper() then spec = candidate end
            end
            assert(spec and spec.section == section, "every option must appear under its own section")
        end
    end
    local visible = 0
    for _, spec in ipairs(schema.options) do if not spec.hidden then visible = visible + 1 end end
    if not schema.root then assert(count == visible, "each visible option must appear exactly once") end
    end
end
local function control(module, key)
    return assert(controls["SABOTONESSENTIALS_" .. module:upper() .. "_" .. key:upper()])
end
assert(control("tankhelper", "fightWindow").data.sliderOptions.formatter(120) == "Unlimited")
assert(control("tankhelper", "fightWindow").data.sliderOptions.formatter(119) == "119s")
assert(not controls.SABOTONESSENTIALS_MODULES_AOETAUNT and not controls.SABOTONESSENTIALS_MODULES_DISARM)
local sectionNames, actionNames = {}, {}
for _, row in ipairs(categories["Tank Helper"].rows) do
    if row.template == "SettingsListSectionHeaderTemplate" then sectionNames[row.data.name] = true end
    if row.data.buttonText then actionNames[row.data.buttonText] = (actionNames[row.data.buttonText] or 0) + 1 end
end
assert(sectionNames["Miss Alerts"] and sectionNames["Miss Alerts appearance"] and sectionNames["AoE Taunt"]
    and sectionNames["Disarm (experimental)"] and actionNames["Manage spells..."] == 1
    and actionNames["Show / hide icon preview"] == 2, "one page contains every feature and action")
assert(control("tankhelper", "aoetaunt_enabled"):IsEnabled() and control("tankhelper", "disarm_enabled"):IsEnabled())
values.tankhelper.enabled = false
assert(control("tankhelper", "aoetaunt_enabled"):IsEnabled() and control("tankhelper", "disarm_enabled"):IsEnabled(),
    "disabling Miss Alerts must not disable the timer controls")
assert(not control("tankhelper", "fightWindow"):IsEnabled())
values.tankhelper.enabled = true
assert(control("extraattack", "comboWindow").data.sliderOptions.formatter(1) == "1.0s")
local function checkDependency(module, childKey, parentKey)
    local child = control(module, childKey)
    assert(child.watched["SABOTONESSENTIALS_" .. module:upper() .. "_" .. parentKey:upper()],
        "dependent controls must refresh when their proxy parent changes")
    values[module][parentKey] = true
    assert(child:IsEnabled())
    local saved = values[module][childKey]
    values[module][parentKey] = false
    assert(not child:IsEnabled())
    assert(values[module][childKey] == saved, "disabling a control must preserve its value")
    values[module][parentKey] = true
end
checkDependency("extraattack", "comboTextFormat", "textEnabled")
checkDependency("extraattack", "yellText", "yellEnabled")
checkDependency("extraattack", "soundKey", "soundEnabled")
checkDependency("tankhelper", "soundKey", "soundEnabled")
checkDependency("tankhelper", "textArcDuration", "textEnabled")
checkDependency("extraattack", "textOffsetX", "enabled")
checkDependency("tanktarget", "allThreat", "showThreat")
checkDependency("tanktarget", "threatLow", "showThreat")
checkDependency("tanktarget", "markSize", "enabled")
values.gather.enabled = true
checkDependency("gather", "minDuration", "minTimer")
checkDependency("gather", "maxSound", "maxTimer")
checkDependency("gather", "width", "enabled")
checkDependency("squeak", "triggerClass", "friendlyMages")
checkDependency("spyenhancement", "shareKOSReasons", "networkSyncEnabled")
checkDependency("chattabs", "fontSize", "customFontSize")
values.extraattack.enabled, values.extraattack.textEnabled = false, true
assert(not control("extraattack", "comboTextFormat"):IsEnabled(), "master off must also disable nested controls")
local spy = categories["Spy Enhancement"].rows
assert(#spy == 8 and spy[8].data.buttonText == "Manage guild sync...",
    "Spy uses one native section, three preferences, an explanation, and one management launcher")
local textControl = { EditBox = { SetEnabled = function(self, enabled) self.enabled = enabled end } }
function textControl:IsEnabled() return false end
function textControl:DisplayEnabled(enabled) self.labelEnabled = enabled end
SabotonTextInputControlMixin.EvaluateState(textControl)
assert(textControl.EditBox.enabled == false and textControl.labelEnabled == false,
    "disabled text controls must disable the actual edit box as well as its label")
assert(writes == 4, "only explicit setting changes may write preferences")
inactiveModules.chattabs, disabledModules.chattabs = true, true
addon.modules.options:OnEnable()
local inactiveChat = categories["Chat Tabs"].rows
assert(#inactiveChat == 1 and inactiveChat[1].data.setting.key == "SABOTONESSENTIALS_MODULES_CHATTABS"
    and not inactiveChat[1].data.setting.get(),
    "a disabled module page remains available with its re-enable switch only")
inactiveChat[1].data.setting.set(true)
assert(not disabledModules.chattabs and inactiveModules.chattabs,
    "re-enabling from the page waits for reload")
print("Shared options layout and dependency tests passed")
