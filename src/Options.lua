local ADDON_NAME, addon = ...

-- Builds one Settings panel from declarative option schemas exposed by other modules
-- (see each module's GetOptionsSchema), keeping all Settings-API/UI code out of them.
--
-- Without Settings, retain the offset sliders and expose module dashboards in fallback windows.
local Options = {}

local settingsAvailable = rawget(_G, "Settings") ~= nil
local optionModules = {}
local moduleSwitchSettings = {}

local function activeModule(key)
    if addon.IsModuleActive and not addon.IsModuleActive(key) then return nil end
    return addon.modules[key]
end

local function saveOption(spec, value)
    local key = optionModules[spec]
    if key and not activeModule(key) then
        addon.Print(key .. " module is inactive; enable it and reload before changing its settings.")
        return
    end
    spec.set(value)
    if addon.SaveSettings then addon.SaveSettings() end
end

-- Settings proxy variable keys are global across the client, so namespace them per addon+module+option.
local function toVariableKey(moduleKey, optionKey)
    return string.format("SABOTONESSENTIALS_%s_%s", string.upper(moduleKey), string.upper(optionKey))
end

local function registerCheckbox(subcategory, moduleKey, spec)
    return Settings.RegisterProxySetting(
        subcategory,
        toVariableKey(moduleKey, spec.key),
        Settings.VarType.Boolean,
        spec.label,
        spec.default or false,
        spec.get,
        function(value) saveOption(spec, value) end
    )
end

local function createCheckbox(subcategory, moduleKey, spec)
    local setting = registerCheckbox(subcategory, moduleKey, spec)
    if moduleKey == "modules" then moduleSwitchSettings[spec.key] = setting end
    return Settings.CreateCheckbox(subcategory, setting, spec.tooltip)
end

local function createSlider(subcategory, moduleKey, spec)
    local setting = Settings.RegisterProxySetting(
        subcategory,
        toVariableKey(moduleKey, spec.key),
        Settings.VarType.Number,
        spec.label,
        spec.default or spec.min or 0,
        spec.get,
        function(value) saveOption(spec, value) end
    )

    local sliderOptions = Settings.CreateSliderOptions(spec.min, spec.max, spec.step)
    sliderOptions:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
        if spec.formatValue then return spec.formatValue(value) end
        return string.format(spec.format or "%.1f", value)
    end)

    return Settings.CreateSlider(subcategory, setting, sliderOptions, spec.tooltip)
end

local function createDropdown(subcategory, moduleKey, spec)
    local setting = Settings.RegisterProxySetting(
        subcategory,
        toVariableKey(moduleKey, spec.key),
        Settings.VarType.String,
        spec.label,
        spec.default,
        spec.get,
        function(value) saveOption(spec, value) end
    )

    -- spec.choices may be a static list or a function, so callers can compute choices dynamically
    -- (e.g. filtering by another option's current value) each time the dropdown is opened.
    local function GetOptions()
        local container = Settings.CreateControlTextContainer()
        local choices = type(spec.choices) == "function" and spec.choices() or spec.choices
        for _, choice in ipairs(choices) do
            container:Add(choice.value, choice.label)
        end
        return container:GetData()
    end

    return Settings.CreateDropdown(subcategory, setting, GetOptions, spec.tooltip)
end

local optionBuilders = {
    checkbox = createCheckbox,
    slider = createSlider,
    dropdown = createDropdown,
}

local function displayText(value)
    return tostring(value):gsub("|", "||")
end

local function tooltip(control, text)
    control:SetScript("OnEnter", function()
        if not GameTooltip then return end
        GameTooltip:SetOwner(control, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    control:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

local function createDashboard(parent, schema, includeOptions)
    local panel = CreateFrame("Frame", nil, parent)
    local optionsHeight = includeOptions and (#(schema.options or {}) * 28 + 12) or 0
    local switchHeight = includeOptions and addon.SetModuleEnabled and 40 or 0
    panel:SetSize(540, 626 + optionsHeight + switchHeight)
    local dashboard = schema.dashboard
    local function label(text, y, height, font)
        local item = panel:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
        item:SetPoint("TOPLEFT", 12, (y <= -104 and y - optionsHeight or y) - (y <= -42 and switchHeight or 0))
        item:SetWidth(510)
        item:SetHeight(height)
        item:SetJustifyH("LEFT")
        item:SetJustifyV("TOP")
        item:SetText(text)
        return item
    end
    label(schema.name, -12, 24, "GameFontNormalLarge")
    local moduleSwitch
    if switchHeight > 0 then
        moduleSwitch = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        moduleSwitch:SetSize(26, 26)
        moduleSwitch:SetPoint("TOPLEFT", 10, -38)
        moduleSwitch:SetHitRectInsets(0, -460, 0, 0)
        local text = moduleSwitch:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("LEFT", moduleSwitch, "RIGHT", 4, 0)
        text:SetText("Enable Spy Enhancement module (reload required)")
        tooltip(moduleSwitch, "Enable or disable the entire module. Settings are retained; reload the UI to apply the change.")
        moduleSwitch:SetScript("OnClick", function(self)
            addon.SetModuleEnabled("spyenhancement", self:GetChecked() == true)
            panel:Refresh()
        end)
        local divider = panel:CreateTexture(nil, "ARTWORK")
        divider:SetPoint("TOPLEFT", 12, -70)
        divider:SetPoint("TOPRIGHT", -12, -70)
        divider:SetHeight(1)
        divider:SetColorTexture(0.45, 0.45, 0.45, 0.8)
    end
    label(dashboard.description, -42, 62)
    panel.checkboxes = {}
    local masterSpec
    for index, spec in ipairs(includeOptions and schema.options or {}) do
        if spec.key == schema.enabledKey then masterSpec = spec end
        local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", 10, -108 - switchHeight - (index - 1) * 28)
        local text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        text:SetPoint("LEFT", check, "RIGHT", 4, 0)
        text:SetText(spec.label)
        check:SetHitRectInsets(0, -330, 0, 0)
        tooltip(check, spec.tooltip or spec.label)
        check:SetScript("OnClick", function(self)
            saveOption(spec, self:GetChecked() == true)
            panel:Refresh()
        end)
        panel.checkboxes[index] = { control = check, spec = spec }
    end
    local function button(text, x, y, width, callback)
        local control = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        control:SetSize(width, 24)
        control:SetPoint("TOPLEFT", x, y - optionsHeight - switchHeight)
        control:SetText(text)
        control:SetScript("OnClick", callback)
        return control
    end
    label("Guild sync", -192, 22, "GameFontNormal")
    panel.sync = button("Sync Now", 12, -220, 120, function() dashboard.sync() panel:Refresh() end)
    panel.cancel = button("Cancel", 142, -220, 100, function() dashboard.cancel() panel:Refresh() end)
    label("Import cleanup", -284, 22, "GameFontNormal")
    panel.removeImports = button("Remove imported KoS", 12, -312, 180, function()
        dashboard.removeImports(panel.includeSuspected:GetChecked() == true)
        panel.includeSuspected:SetChecked(false)
        panel:Refresh()
    end)
    panel.includeSuspected = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    panel.includeSuspected:SetSize(26, 26)
    panel.includeSuspected:SetPoint("TOPLEFT", 10, -342 - optionsHeight - switchHeight)
    panel.includeSuspected:SetHitRectInsets(0, -460, 0, 0)
    panel.includeSuspected.text = panel.includeSuspected:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    panel.includeSuspected.text:SetPoint("LEFT", panel.includeSuspected, "RIGHT", 4, 0)
    panel.includeSuspected:SetScript("OnClick", function() panel:Refresh() end)
    tooltip(panel.includeSuspected, "One cleanup only; off by default. Also removes untracked KoS names with no zone, level, or class. These may be locally added players, not imports. Explicit local adds observed by this addon are excluded. Review Spy's list first; removal also applies Spy's cross-character rules.")
    label("Warning: suspected entries may be local. Review Spy before removal.", -372, 22, "GameFontNormal")
    tooltip(panel.sync, "Reconcile names and optionally shared KoS reasons with v4 guild peers. Existing receiver reasons win. Combat/chat restrictions queue the work.")
    tooltip(panel.cancel, "Cancel local pending work. Names already imported remain in Spy.")
    tooltip(panel.removeImports, "Remove tracked guild-imported KoS players from Spy, cancel pending sync, and suppress their return. Optionally includes suspected old imports when checked below; those can be local players. Watched guilds are kept. Spy's cross-character KoS removal rules still apply.")
    panel.status = label("", -104, 24, "GameFontNormal")
    panel.summary = label("", -134, 40)
    panel.progress = label("", -250, 30)
    label("Removed imports (kept out of future syncs)", -406, 22, "GameFontNormal")
    panel.allowAll = button("Allow all", 400, -402, 112, function()
        dashboard.allowAll()
        panel:Refresh()
    end)
    tooltip(panel.allowAll, "Permit all suppressed player and guild names to be imported on the next sync. This does not immediately add them to Spy.")
    panel.rows = {}
    for index = 1, 4 do
        local row = {}
        row.text = label("", -433 - (index - 1) * 28, 24)
        row.text:SetWidth(370)
        row.allow = button("Allow again", 400, -429 - (index - 1) * 28, 112, function()
            if row.key then dashboard.allow(row.key) panel:Refresh() end
        end)
        tooltip(row.allow, "Permit this name to be imported on the next sync. This does not immediately add it to Spy.")
        panel.rows[index] = row
    end
    panel.page, panel.pages = 1, 1
    panel.previous = button("Previous", 12, -574, 100, function()
        panel.page = math.max(1, panel.page - 1)
        panel:Refresh()
    end)
    panel.next = button("Next", 122, -574, 100, function()
        panel.page = math.min(panel.pages, panel.page + 1)
        panel:Refresh()
    end)
    panel.pageLabel = label("", -604, 22)
    function panel:Refresh()
        if moduleSwitch then moduleSwitch:SetChecked(addon.IsModuleEnabled("spyenhancement")) end
        local view = dashboard.view(self.includeSuspected:GetChecked() == true)
        self.includeSuspected.text:SetText(string.format("Include suspected old imports (%d candidates)", view.suspectedImports or 0))
        for _, entry in ipairs(self.checkboxes) do
            entry.control:SetChecked(entry.spec.get())
            entry.control:SetEnabled(not masterSpec or entry.spec == masterSpec or masterSpec.get())
        end
        self.sync:SetEnabled(view.canSync)
        self.cancel:SetEnabled(view.canCancel)
        self.removeImports:SetEnabled(view.canRemoveImports)
        self.status:SetText(displayText("Status: " .. view.status))
        self.summary:SetText(displayText(view.summary))
        self.progress:SetText(displayText(view.progress))
        local entries = dashboard.suppressed()
        self.allowAll:SetEnabled(#entries > 0)
        self.pages = math.max(1, math.ceil(#entries / #self.rows))
        self.page = math.min(self.page, self.pages)
        for index, row in ipairs(self.rows) do
            local entry = entries[(self.page - 1) * #self.rows + index]
            row.key = entry and entry.key
            row.text:SetText(entry and displayText(entry.label) or "")
            row.allow:SetShown(entry ~= nil)
        end
        self.previous:SetEnabled(self.page > 1)
        self.next:SetEnabled(self.page < self.pages)
        self.pageLabel:SetText(#entries == 0 and "No suppressed imports."
            or string.format("Page %d / %d (%d names)", self.page, self.pages, #entries))
    end
    panel:SetScript("OnShow", function(self)
        self.elapsed = 0
        self.includeSuspected:SetChecked(false)
        self:Refresh()
    end)
    panel:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = (self.elapsed or 0) + elapsed
        if self.elapsed >= 1 then self.elapsed = 0 self:Refresh() end
    end)
    return panel
end

local function createDashboardWindow(schema, includeOptions)
    local window = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    window:SetSize(570, 666 + (includeOptions and (#(schema.options or {}) * 28 + 12) or 0)
        + (includeOptions and addon.SetModuleEnabled and 40 or 0))
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
        insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    window:EnableMouse(true)
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    local dashboard = createDashboard(window, schema, includeOptions)
    dashboard:SetPoint("TOPLEFT", 12, -22)
    window.dashboard = dashboard
    window:Hide()
    window:SetScript("OnShow", function() dashboard:Refresh() end)
    return window
end

function Options:ToggleSpyDashboard()
    local module = activeModule("spyenhancement")
    if not module then addon.Print("Spy Enhancement options are unavailable.") return end
    self.spyWindow = self.spyWindow or createDashboardWindow(module:GetOptionsSchema(), not settingsAvailable)
    if self.spyWindow:IsShown() then self.spyWindow:Hide() else self.spyWindow:Show() end
end

local function schemaActions(schema)
    local actions = {}
    if schema.action then actions[#actions + 1] = schema.action end
    for _, action in ipairs(schema.actions or {}) do actions[#actions + 1] = action end
    return actions
end

local function createSchemaWindow(schema, moduleKey)
    local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
        insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    panel:EnableMouse(true)
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -20)
    title:SetText(schema.name)
    local handle = CreateFrame("Frame", nil, panel)
    handle:SetHeight(35)
    handle:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -5)
    handle:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -35, -5)
    addon.TimerBars.MakeMovable(panel, function() return false end, function() end, handle)
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    local controls, specs, y = {}, {}, 55
    local moduleSwitch
    if moduleKey and addon.SetModuleEnabled then
        moduleSwitch = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        moduleSwitch:SetSize(26, 26)
        moduleSwitch:SetPoint("TOPLEFT", 25, -y)
        moduleSwitch:SetHitRectInsets(0, -340, 0, 0)
        local label = moduleSwitch:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("LEFT", moduleSwitch, "RIGHT", 4, 0)
        label:SetText("Enable " .. schema.name .. " module (reload required)")
        tooltip(moduleSwitch, "Enable or disable the entire module. Settings are retained; reload the UI to apply the change.")
        moduleSwitch:SetScript("OnClick", function(self)
            addon.SetModuleEnabled(moduleKey, self:GetChecked() == true)
            panel:Refresh()
        end)
        local divider = panel:CreateTexture(nil, "ARTWORK")
        divider:SetPoint("TOPLEFT", 30, -85)
        divider:SetPoint("TOPRIGHT", -30, -85)
        divider:SetHeight(1)
        divider:SetColorTexture(0.45, 0.45, 0.45, 0.8)
        y = y + 40
    end
    local sections, sectionIndex = schema.fallbackGroups or { "General", "Utility", "Defensive", "Offensive" }, 1
    local sectionStart = moduleSwitch and 125 or 85
    local sectionY = {}
    for _, section in ipairs(sections) do sectionY[section] = sectionStart end
    local sectionLabel, previous, nextButton
    if schema.fallbackSections then
        previous = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        previous:SetSize(28, 22)
        previous:SetPoint("TOPLEFT", 25, moduleSwitch and -90 or -50)
        nextButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        nextButton:SetSize(28, 22)
        nextButton:SetPoint("TOPRIGHT", -25, moduleSwitch and -90 or -50)
        previous:SetText("<")
        nextButton:SetText(">")
        sectionLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        sectionLabel:SetPoint("TOP", 0, moduleSwitch and -95 or -55)
        previous:SetScript("OnClick", function()
            sectionIndex = math.max(1, sectionIndex - 1)
            panel:Refresh()
        end)
        nextButton:SetScript("OnClick", function()
            sectionIndex = math.min(#sections, sectionIndex + 1)
            panel:Refresh()
        end)
    end
    if schema.description then
        if schema.fallbackSections then y = sectionStart end
        local description = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        description:SetPoint("TOPLEFT", 30, -y)
        description:SetWidth(350)
        description:SetHeight(88)
        description:SetJustifyH("LEFT")
        description:SetJustifyV("TOP")
        description:SetText(schema.description)
        y = y + 100
        if schema.fallbackSections then
            for section in pairs(sectionY) do sectionY[section] = sectionY[section] + 100 end
        end
    end
    for _, spec in ipairs(schema.options or {}) do specs[spec.key] = spec end
    for _, spec in ipairs(schema.options or {}) do
        if not spec.hidden then
            local section = (spec.section == "Appearance" and "General" or spec.section)
            if schema.fallbackSections then y = assert(sectionY[section], "unknown fallback section") end
            local control, label
            if spec.type == "checkbox" then
                control = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
                control:SetSize(26, 26)
                control:SetPoint("TOPLEFT", 25, -y)
                control:SetHitRectInsets(0, -340, 0, 0)
                label = control:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                label:SetPoint("LEFT", control, "RIGHT", 4, 0)
                label:SetText(spec.label)
                control:SetScript("OnClick", function(self)
                    saveOption(spec, self:GetChecked() == true)
                    panel:Refresh()
                end)
                y = y + 30
            elseif spec.type == "dropdown" then
                label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                label:SetPoint("TOPLEFT", 30, -y)
                control = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
                control:SetSize(340, 24)
                control:SetPoint("TOPLEFT", 30, -y - 22)
                control:SetScript("OnClick", function()
                    local choices = type(spec.choices) == "function" and spec.choices() or spec.choices
                    for index, choice in ipairs(choices) do
                        if choice.value == spec.get() then
                            saveOption(spec, choices[index % #choices + 1].value)
                            panel:Refresh()
                            return
                        end
                    end
                    addon.Print("Fallback options: current selection is invalid for " .. spec.label .. ".")
                end)
                y = y + 56
            elseif spec.type == "slider" then
                label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                label:SetPoint("TOPLEFT", 30, -y)
                control = CreateFrame("Slider", nil, panel)
                control:SetSize(340, 16)
                control:SetPoint("TOPLEFT", 30, -y - 22)
                control:SetOrientation("HORIZONTAL")
                control:SetMinMaxValues(spec.min, spec.max)
                control:SetValueStep(spec.step)
                control:SetObeyStepOnDrag(true)
                control:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
                local track = control:CreateTexture(nil, "BACKGROUND")
                track:SetPoint("LEFT")
                track:SetPoint("RIGHT")
                track:SetHeight(3)
                track:SetColorTexture(0.45, 0.45, 0.45, 1)
                control:SetScript("OnValueChanged", function(_, value)
                    if not panel.refreshing then saveOption(spec, value) panel:Refresh() end
                end)
                y = y + 60
            elseif spec.type == "text" then
                label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                label:SetPoint("TOPLEFT", 30, -y)
                label:SetText(spec.label .. " (press Enter)")
                control = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
                control:SetSize(330, 24)
                control:SetPoint("TOPLEFT", 35, -y - 22)
                control:SetAutoFocus(false)
                control:SetScript("OnEnterPressed", function(self)
                    saveOption(spec, self:GetText())
                    self:ClearFocus()
                    panel:Refresh()
                end)
                control:SetScript("OnEscapePressed", function(self)
                    self:ClearFocus()
                    panel:Refresh()
                end)
                y = y + 56
            else
                addon.Print("Fallback options: unsupported control for " .. spec.label .. ".")
            end
            if control then
                tooltip(control, spec.tooltip or spec.label)
                local description
                if spec.description then
                    description = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    description:SetPoint("TOPLEFT", 30, -y)
                    description:SetWidth(350)
                    description:SetHeight(58)
                    description:SetJustifyH("LEFT")
                    description:SetJustifyV("TOP")
                    description:SetText(spec.description)
                    y = y + 64
                end
                controls[#controls + 1] = { control = control, label = label, description = description,
                    spec = spec, section = section }
            end
            if schema.fallbackSections then sectionY[section] = y end
        end
    end
    if schema.fallbackSections then y = sectionY[sections[1]] end
    local actions = {}
    for _, spec in ipairs(schemaActions(schema)) do
        local section = schema.fallbackGroups and spec.section or sections[1]
        if schema.fallbackGroups then y = assert(sectionY[section], "unknown fallback action section") end
        local action = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        action:SetSize(340, 24)
        action:SetPoint("TOPLEFT", 30, -y)
        action:SetText(spec.button)
        tooltip(action, spec.tooltip or spec.label)
        action:SetScript("OnClick", function() spec.run() panel:Refresh() end)
        actions[#actions + 1] = { control = action, section = section }
        y = y + 34
        if schema.fallbackGroups then sectionY[section] = y end
    end
    if schema.fallbackSections then
        for _, endY in pairs(sectionY) do y = math.max(y, endY) end
    end
    panel:SetSize(410, y + 25)
    function panel:Refresh()
        self.refreshing = true
        if moduleSwitch then moduleSwitch:SetChecked(addon.IsModuleEnabled(moduleKey)) end
        for _, entry in ipairs(controls) do
            local spec, control = entry.spec, entry.control
            if schema.fallbackSections then
                local visible = entry.section == sections[sectionIndex]
                control:SetShown(visible)
                if entry.label then entry.label:SetShown(visible) end
                if entry.description then entry.description:SetShown(visible) end
            end
            local master = spec.allowWhenDisabled or not schema.enabledKey or spec.key == schema.enabledKey or specs[schema.enabledKey].get()
            if spec.masterKey then master = master and specs[spec.masterKey].get() end
            control:SetEnabled((not moduleKey or activeModule(moduleKey))
                and master and (not spec.dependsOn or specs[spec.dependsOn].get()))
            if spec.type == "checkbox" then control:SetChecked(spec.get())
            elseif spec.type == "dropdown" then
                local choices = type(spec.choices) == "function" and spec.choices() or spec.choices
                local selected
                for _, choice in ipairs(choices) do if choice.value == spec.get() then selected = choice.label break end end
                control:SetText(selected or "Invalid selection")
                entry.label:SetText(spec.label .. " (click to change)")
            elseif spec.type == "text" then
                control:SetText(spec.get())
            else
                control:SetValue(spec.get())
                entry.label:SetText(spec.label .. ": " .. (spec.formatValue and spec.formatValue(spec.get())
                    or string.format(spec.format or "%d", spec.get())))
            end
        end
        if schema.fallbackSections then
            sectionLabel:SetText(sections[sectionIndex] .. " (" .. sectionIndex .. "/" .. #sections .. ")")
            previous:SetEnabled(sectionIndex > 1)
            nextButton:SetEnabled(sectionIndex < #sections)
            for _, action in ipairs(actions) do action.control:SetShown(action.section == sections[sectionIndex]) end
        end
        self.refreshing = false
    end
    panel:Hide()
    panel:SetScript("OnShow", function() panel:Refresh() end)
    return panel
end

local function createFallbackPanel()
    local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    local spyModule, mobModule = activeModule("spyenhancement"), activeModule("mobtimer")
    local tankModule, cooldownModule = activeModule("tankhelper"), activeModule("partycooldowns")
    local ghettoModule, lavaModule = activeModule("autoghetto"), activeModule("lavaswim")
    local chatModule, consumablesModule = addon.modules.chattabs, addon.modules.consumables
    local extraModule = activeModule("extraattack")
    local launchers = (spyModule and 1 or 0) + (mobModule and 1 or 0)
        + (tankModule and 1 or 0) + (cooldownModule and 1 or 0)
        + (ghettoModule and 1 or 0) + (lavaModule and 1 or 0) + (chatModule and 1 or 0)
        + (consumablesModule and 1 or 0) + (addon.modules.extraattack and 1 or 0)
    local anchorLaunchers = (extraModule and 1 or 0) + (tankModule and 1 or 0)
    local general = {}
    for _, key in ipairs({ "chattabs", "minimap", "wowhead" }) do
        local module = activeModule(key)
        if module and module.GetOptionsSchema then
            for _, spec in ipairs(module:GetOptionsSchema().options or {}) do
                optionModules[spec] = key
                if spec.type == "checkbox" and not spec.hidden then general[#general + 1] = spec end
            end
        end
    end
    local generalHeight = #general * 28
    panel:SetSize(360, 322 + (launchers + anchorLaunchers) * 45 + generalHeight)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    panel:EnableMouse(true)
    panel:Hide()

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -20)
    title:SetText("Saboton Essentials")

    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)

    local refreshers = {}
    for index, spec in ipairs(general) do
        local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", 25, -40 - (index - 1) * 28)
        local label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        label:SetText(spec.label)
        tooltip(check, spec.tooltip or spec.label)
        check:SetScript("OnClick", function(self) saveOption(spec, self:GetChecked() == true) end)
        refreshers[#refreshers + 1] = function() check:SetChecked(spec.get()) end
    end

    local options = extraModule and extraModule:GetOptionsSchema().options or {}
    local row = 0
    for _, spec in ipairs(options) do
        if spec.key == "textOffsetX" or spec.key == "textOffsetY" or spec.key == "textArcDuration" or spec.key == "textFadeDuration" then
            optionModules[spec] = "extraattack"
            row = row + 1
            local label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            label:SetPoint("TOPLEFT", 30, -40 - generalHeight - row * 50)

            local slider = CreateFrame("Slider", nil, panel)
            slider:SetSize(290, 16)
            slider:SetPoint("TOPLEFT", 30, -57 - generalHeight - row * 50)
            slider:SetOrientation("HORIZONTAL")
            slider:SetMinMaxValues(spec.min, spec.max)
            slider:SetValueStep(spec.step)
            slider:SetObeyStepOnDrag(true)
            slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
            local track = slider:CreateTexture(nil, "BACKGROUND")
            track:SetPoint("LEFT")
            track:SetPoint("RIGHT")
            track:SetHeight(3)
            track:SetColorTexture(0.45, 0.45, 0.45, 1)
            slider:SetValue(spec.get())
            label:SetText(spec.label .. ": " .. string.format(spec.format, spec.get()))
            slider:SetScript("OnValueChanged", function(_, value)
                saveOption(spec, value)
                label:SetText(spec.label .. ": " .. string.format(spec.format, value))
            end)
            refreshers[#refreshers + 1] = function()
                slider:SetValue(spec.get())
                label:SetText(spec.label .. ": " .. string.format(spec.format, spec.get()))
            end
        end
    end
    if spyModule then
        local spy = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        spy:SetSize(290, 24)
        spy:SetPoint("BOTTOM", 0, 56)
        spy:SetText("Spy Enhancement: sync and options")
        spy:SetScript("OnClick", function() Options:HandleCommand("spyenhancement") end)
    end
    if mobModule then
        local mob = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        mob:SetSize(290, 24)
        mob:SetPoint("BOTTOM", 0, spyModule and 88 or 56)
        mob:SetText("Mob Spawn Timer: manage mobs")
        mob:SetScript("OnClick", function() mobModule:ToggleEditor() end)
    end
    if tankModule then
        local miss = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        miss:SetSize(290, 24)
        local offset = (spyModule and 32 or 0) + (mobModule and 32 or 0)
        miss:SetPoint("BOTTOM", 0, 56 + offset)
        miss:SetText("Tank Helper: options")
        miss:SetScript("OnClick", function() Options:HandleCommand("tankhelper") end)
    end
    if cooldownModule then
        local cooldowns = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        cooldowns:SetSize(290, 24)
        local offset = (spyModule and 32 or 0) + (mobModule and 32 or 0)
            + (tankModule and 32 or 0)
        cooldowns:SetPoint("BOTTOM", 0, 56 + offset)
        cooldowns:SetText("Party Cooldowns: options")
        cooldowns:SetScript("OnClick", function() Options:HandleCommand("partycooldowns") end)
    end
    if ghettoModule then
        local ghetto = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        ghetto:SetSize(290, 24)
        local offset = (spyModule and 32 or 0) + (mobModule and 32 or 0)
            + (tankModule and 32 or 0) + (cooldownModule and 32 or 0)
        ghetto:SetPoint("BOTTOM", 0, 56 + offset)
        ghetto:SetText("AutoGhetto: options")
        ghetto:SetScript("OnClick", function() Options:HandleCommand("autoghetto") end)
    end
    if lavaModule then
        local lava = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        lava:SetSize(290, 24)
        local offset = (spyModule and 32 or 0) + (mobModule and 32 or 0)
            + (tankModule and 32 or 0) + (cooldownModule and 32 or 0)
            + (ghettoModule and 32 or 0)
        lava:SetPoint("BOTTOM", 0, 56 + offset)
        lava:SetText("Lava Swim: options")
        lava:SetScript("OnClick", function() Options:HandleCommand("lavaswim") end)
    end
    if chatModule then
        local chat = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        chat:SetSize(290, 24)
        chat:SetPoint("BOTTOM", 0, 56 + (launchers - 1 - (consumablesModule and 1 or 0)
            - (addon.modules.extraattack and 1 or 0)) * 32)
        chat:SetText("Chat Tabs: options")
        chat:SetScript("OnClick", function() Options:HandleCommand("chattabs") end)
    end
    if consumablesModule then
        local consumables = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        consumables:SetSize(290, 24)
        consumables:SetPoint("BOTTOM", 0, 56 + (launchers - 1 - (addon.modules.extraattack and 1 or 0)) * 32)
        consumables:SetText("Consumables: options")
        consumables:SetScript("OnClick", function() Options:HandleCommand("consumables") end)
    end
    if addon.modules.extraattack then
        local extra = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        extra:SetSize(290, 24)
        extra:SetPoint("BOTTOM", 0, 56 + (launchers - 1) * 32)
        extra:SetText("Extra Attack: options")
        extra:SetScript("OnClick", function() Options:HandleCommand("extraattack") end)
    end
    local anchorRow = 0
    for _, key in ipairs({ "extraattack", "tankhelper" }) do
        local module = activeModule(key)
        if module then
            local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
            button:SetSize(290, 24)
            button:SetPoint("BOTTOM", 0, 56 + (launchers + anchorRow) * 32)
            button:SetText((key == "extraattack" and "Extra Attack" or "Miss Alerts") .. ": position text")
            tooltip(button, "Show / hide a stationary text anchor. Alt + left-drag out of combat.")
            button:SetScript("OnClick", function() module:HandleCommand("move") end)
            anchorRow = anchorRow + 1
        end
    end
    if addon.SetModuleEnabled then
        local modules = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        modules:SetSize(290, 24)
        modules:SetPoint("BOTTOM", 0, 24)
        modules:SetText("Enable or disable modules")
        modules:SetScript("OnClick", function() Options:HandleCommand("modules") end)
    end
    panel:SetScript("OnShow", function()
        for _, refresh in ipairs(refreshers) do refresh() end
    end)
    return panel
end

-- Backs SabotonTextInputControlTemplate (src\Options.xml): an inline text-input row for the
-- vertical Settings list, since that API has no built-in free-text control of its own.
-- Defined only where the Settings API exists; on Forever the template never loads either.
if settingsAvailable then
    SabotonModuleDividerMixin = {}
    function SabotonModuleDividerMixin:Init() end
    function SabotonModuleDividerMixin:NarrationGetName() return "" end

    SabotonInfoTextMixin = {}
    function SabotonInfoTextMixin:Init(initializer)
        self.InfoText:SetText(initializer:GetData().text)
    end

    function SabotonInfoTextMixin:NarrationGetName()
        return self.InfoText:GetText()
    end

    SabotonTextInputControlMixin = CreateFromMixins(SettingsControlMixin)

    function SabotonTextInputControlMixin:OnLoad()
        SettingsControlMixin.OnLoad(self)

        self.EditBox:SetScript("OnEnterPressed", function(editBox)
            self:GetSetting():SetValue(editBox:GetText())
            editBox:ClearFocus()
        end)
        self.EditBox:SetScript("OnEscapePressed", function(editBox)
            editBox:SetText(self:GetSetting():GetValue())
            editBox:ClearFocus()
        end)
    end

    function SabotonTextInputControlMixin:Init(initializer)
        SettingsControlMixin.Init(self, initializer)
        self.EditBox:SetText(self:GetSetting():GetValue())
        self:EvaluateState()
    end

    function SabotonTextInputControlMixin:EvaluateState()
        SettingsControlMixin.EvaluateState(self)
        local enabled = self:IsEnabled()
        self:DisplayEnabled(enabled)
        self.EditBox:SetEnabled(enabled)
    end

    function SabotonTextInputControlMixin:SetValue(value)
        self.EditBox:SetText(value)
    end
end

local function createTextInput(subcategory, moduleKey, spec)
    local setting = Settings.RegisterProxySetting(
        subcategory,
        toVariableKey(moduleKey, spec.key),
        Settings.VarType.String,
        spec.label,
        spec.default,
        spec.get,
        function(value) saveOption(spec, value) end
    )

    local data = Settings.CreateSettingInitializerData(setting, nil, spec.tooltip)
    local initializer = Settings.CreateElementInitializer("SabotonTextInputControlTemplate", data)
    Settings.RegisterInitializer(subcategory, initializer)
    return initializer
end

optionBuilders.text = createTextInput

local moduleNames = {
    aoetaunt = "AoE Taunt", autoghetto = "AutoGhetto", chattabs = "Chat Tabs", consumables = "Consumables", disarm = "Disarm (experimental)", extraattack = "Extra Attack",
    gather = "Gathering Timer", lavaswim = "Lava Swim", minimap = "Minimap Button",
    mobprobe = "Mob Death Probe", mobtimer = "Mob Spawn Timer",
    partycooldowns = "Party Cooldowns (beta)", spyenhancement = "Spy Enhancement",
    squeak = "Squeaky Toy", tankhelper = "Tank Helper", tanktarget = "Tank Target",
    wowhead = "Wowhead Creature Link",
}

local function tankHelperSchema()
    local result = { name = "Tank Helper", options = {}, actions = {}, fallbackSections = true,
        fallbackGroups = { "Miss Alerts", "Miss Alerts appearance", "AoE Taunt", "Disarm (experimental)" } }
    local function append(moduleKey, section)
        local module = activeModule(moduleKey)
        if not module or not module.GetOptionsSchema then return end
        local schema = module:GetOptionsSchema()
        local prefix = moduleKey == "tankhelper" and "" or moduleKey .. "_"
        for _, spec in ipairs(schema.options or {}) do
            local copy = {}
            for key, value in pairs(spec) do copy[key] = value end
            copy.key = prefix .. spec.key
            if spec.dependsOn then copy.dependsOn = prefix .. spec.dependsOn end
            copy.section = section or (spec.section == "Alerts" and "Miss Alerts appearance" or "Miss Alerts")
            if moduleKey == "tankhelper" and schema.enabledKey and spec.key ~= schema.enabledKey
                and not spec.allowWhenDisabled then copy.masterKey = schema.enabledKey end
            if prefix ~= "" and spec.key == "enabled" and schema.description then
                copy.description = schema.description
            end
            result.options[#result.options + 1] = copy
        end
        for _, action in ipairs(schemaActions(schema)) do
            local copy = {}
            for key, value in pairs(action) do copy[key] = value end
            copy.section = section or (action.section == "Alerts" and "Miss Alerts appearance" or "Miss Alerts")
            result.actions[#result.actions + 1] = copy
        end
    end
    append("tankhelper")
    append("aoetaunt", "AoE Taunt")
    append("disarm", "Disarm (experimental)")
    return result
end

local function moduleSwitchSchema()
    local keys, options = {}, {}
    for key in pairs(addon.modules) do
        if key ~= "options" and not (addon.moduleParents and addon.moduleParents[key]) then keys[#keys + 1] = key end
    end
    table.sort(keys)
    for _, key in ipairs(keys) do
        options[#options + 1] = {
            type = "checkbox", key = key,
            label = key == "consumables" and "Enable Consumables (reload)"
                or "Enable " .. (moduleNames[key] or key) .. " module (reload required)", default = true,
            tooltip = "Enable or disable the entire module. Settings are retained; reload the UI to apply the change.",
            get = function() return addon.IsModuleEnabled(key) end,
            set = function(value) addon.SetModuleEnabled(key, value) end,
        }
    end
    return {
        name = "Modules",
        options = options,
    }
end

local function buildModulePanel(rootCategory, moduleKey, schema)
    local subcategory = schema.root and rootCategory or Settings.RegisterVerticalLayoutSubcategory(rootCategory, schema.name or moduleKey)
    Options.moduleCategories = Options.moduleCategories or {}
    if not schema.root then Options.moduleCategories[moduleKey] = subcategory end
    if moduleKey ~= "modules" and not schema.root and moduleSwitchSettings[moduleKey] then
        Settings.CreateCheckbox(subcategory, moduleSwitchSettings[moduleKey],
            "Enable or disable the entire module. Settings are retained; reload the UI to apply the change.")
        if activeModule(moduleKey) then
            Settings.RegisterInitializer(subcategory,
                Settings.CreateElementInitializer("SabotonModuleDividerTemplate", {}))
        end
    end
    if schema.description then
        Settings.RegisterInitializer(subcategory,
            Settings.CreateElementInitializer("SabotonInfoTextTemplate", { name = schema.name, text = schema.description }))
    end
    local specs, groups, order = {}, {}, {}
    for _, optionSpec in ipairs(schema.options or {}) do
        if moduleKey ~= "modules" then optionModules[optionSpec] = moduleKey end
        specs[optionSpec.key] = optionSpec
        local section = optionSpec.section or ""
        if not groups[section] then
            groups[section] = {}
            order[#order + 1] = section
        end
        table.insert(groups[section], optionSpec)
    end
    for _, section in ipairs(order) do
        if section ~= "" then
            Settings.RegisterInitializer(subcategory,
                Settings.CreateElementInitializer("SettingsListSectionHeaderTemplate", { name = section }))
        end
        for _, spec in ipairs(groups[section]) do
            local build = not spec.hidden and optionBuilders[spec.type]
            if build then
                local initializer = build(subcategory, moduleKey, spec)
                if initializer and initializer.AddModifyPredicate then
                    if moduleKey ~= "modules" and addon.IsModuleActive then
                        initializer:AddModifyPredicate(function() return addon.IsModuleActive(moduleKey) end)
                        initializer:AddEvaluateStateCVar(toVariableKey("modules", moduleKey))
                    end
                    local function requireOption(key)
                        initializer:AddModifyPredicate(specs[key].get)
                        -- This native hook watches proxy-setting variables as well as CVars.
                        initializer:AddEvaluateStateCVar(toVariableKey(moduleKey, key))
                    end
                    if schema.enabledKey and spec.key ~= schema.enabledKey and not spec.allowWhenDisabled then
                        requireOption(schema.enabledKey)
                    end
                    if spec.masterKey then requireOption(spec.masterKey) end
                    if spec.dependsOn then requireOption(spec.dependsOn) end
                end
                if spec.description then
                    Settings.RegisterInitializer(subcategory,
                        Settings.CreateElementInitializer("SabotonOptionInfoTextTemplate",
                            { name = spec.label, text = spec.description }))
                end
            end
        end
        for _, action in ipairs(schemaActions(schema)) do
            if action.section == section then
                Settings.RegisterInitializer(subcategory, CreateSettingsButtonInitializer(
                    action.label, action.button, action.run, action.tooltip, true))
            end
        end
    end
    for _, action in ipairs(schemaActions(schema)) do
        if not action.section then
            Settings.RegisterInitializer(subcategory, CreateSettingsButtonInitializer(
                action.label, action.button, action.run, action.tooltip, true))
        end
    end
    if schema.dashboard then
        Settings.RegisterInitializer(subcategory, CreateSettingsButtonInitializer(
            "Guild sync", "Manage guild sync...", function() Options:ToggleSpyDashboard() end,
            "View sync status, sync with guild peers, or manage imported and suppressed names. Edit lists in Spy.", true))
    end
end

function Options:OnEnable()
    if not settingsAvailable then
        return
    end

    local rootCategory = Settings.RegisterVerticalLayoutCategory(ADDON_NAME)

    if addon.SetModuleEnabled then buildModulePanel(rootCategory, "modules", moduleSwitchSchema()) end
    -- Modules opt in by implementing GetOptionsSchema(); Options never reaches into module internals.
    local keys = {}
    for moduleKey, module in pairs(addon.modules) do
        if not (addon.moduleParents and addon.moduleParents[moduleKey]) and module.GetOptionsSchema and (activeModule(moduleKey)
            or (addon.SetModuleEnabled and moduleKey ~= "minimap" and moduleKey ~= "wowhead")) then
            keys[#keys + 1] = moduleKey
        end
    end
    table.sort(keys)
    for _, moduleKey in ipairs(keys) do
        local module = addon.modules[moduleKey]
        local schema = activeModule(moduleKey) and (moduleKey == "tankhelper" and tankHelperSchema() or module:GetOptionsSchema())
            or { name = moduleNames[moduleKey] or moduleKey, options = {} }
        buildModulePanel(rootCategory, moduleKey, schema)
    end

    Settings.RegisterAddOnCategory(rootCategory)
    self.category = rootCategory
end

function Options:HandleCommand(message)
    if message == "aoetaunt" or message == "disarm" or message == "missalerts" then message = "tankhelper" end
    if message == "modules" and addon.SetModuleEnabled then
        local category = self.moduleCategories and self.moduleCategories.modules
        if category then Settings.OpenToCategory(category:GetID()) return end
        self.moduleSwitchWindow = self.moduleSwitchWindow or createSchemaWindow(moduleSwitchSchema())
        if self.moduleSwitchWindow:IsShown() then self.moduleSwitchWindow:Hide() else self.moduleSwitchWindow:Show() end
        return
    end
    if message == "spyenhancement" then
        local category = self.moduleCategories and self.moduleCategories.spyenhancement
        if category then Settings.OpenToCategory(category:GetID()) return end
        if not activeModule("spyenhancement") and addon.modules.spyenhancement and addon.SetModuleEnabled then
            self.moduleWindows = self.moduleWindows or {}
            local window = self.moduleWindows.spyenhancement
                or createSchemaWindow({ name = "Spy Enhancement", options = {} }, "spyenhancement")
            self.moduleWindows.spyenhancement = window
            if window:IsShown() then window:Hide() else window:Show() end
            return
        end
        self:ToggleSpyDashboard()
        return
    end
    if message == "partycooldowns" or message == "autoghetto" or message == "lavaswim" or message == "chattabs" or message == "tankhelper"
        or message == "consumables" or message == "extraattack" then
        local module = activeModule(message)
        if not addon.modules[message] then
            addon.Print((moduleNames[message] or message) .. " options are unavailable.")
            return
        end
        local category = self.moduleCategories and self.moduleCategories[message]
        if category then Settings.OpenToCategory(category:GetID()) return end
        self.moduleWindows = self.moduleWindows or {}
        local schema = module and (message == "tankhelper" and tankHelperSchema() or module:GetOptionsSchema())
            or { name = moduleNames[message] or message, options = {} }
        local window = self.moduleWindows[message] or createSchemaWindow(schema, message)
        self.moduleWindows[message] = window
        if window:IsShown() then window:Hide() else window:Show() end
        return
    end
    if not settingsAvailable then
        self.fallbackPanel = self.fallbackPanel or createFallbackPanel()
        if self.fallbackPanel:IsShown() then self.fallbackPanel:Hide() else self.fallbackPanel:Show() end
        return
    end
    if not self.category then
        addon.Print("Options panel is unavailable; use /saboton <module> <command> instead.")
        return
    end

    Settings.OpenToCategory(self.category:GetID())
end

addon.RegisterModule("options", Options)
