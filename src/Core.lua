local ADDON_NAME, addon = ...

-- Shared namespace/registry so feature modules (see src/Modules/) stay in their own files.
addon.modules = {}
addon.moduleParents = { aoetaunt = "tankhelper", disarm = "tankhelper" }

function addon.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffSaboton Essentials|r: " .. message)
end

-- Modules call this at file scope to register themselves before ADDON_LOADED fires.
function addon.RegisterModule(name, module)
    addon.modules[name] = module
end

local persistenceReady = false
local applyingSettings = false
local disabledModules = {}
local activeModules = {}
local savedModules = {}
local savedConsumables
local initialized = false

local function isActive(name)
    return not initialized or activeModules[name] == true
end

function addon.IsModuleActive(name)
    return isActive(name)
end

function addon.IsModuleEnabled(name)
    local parent = addon.moduleParents[name]
    return disabledModules[name] ~= true and (not parent or disabledModules[parent] ~= true)
end

function addon.SetModuleEnabled(name, enabled)
    if name == "options" or not addon.modules[name] or type(enabled) ~= "boolean" then
        addon.Print("Unknown module or invalid module setting: " .. tostring(name))
        return false
    end
    if addon.moduleParents[name] then
        addon.Print(name .. " is part of Tank Helper; change its feature toggle in Tank Helper options.")
        return false
    end
    disabledModules[name] = not enabled or nil
    addon.SaveSettings()
    if not enabled and name == "chattabs" and activeModules[name] then
        addon.modules[name]:OnDisable()
        activeModules[name] = nil
    end
    addon.Print(name .. " module " .. (enabled and "enabled" or "disabled")
        .. "; reload the UI for the change to fully take effect.")
    return true
end

local function snapshotModule(module)
    local values
    if module.GetOptionsSchema then
        values = {}
        for _, spec in ipairs(module:GetOptionsSchema().options or {}) do
            if spec.get and spec.key and not spec.transient then
                values[spec.key] = spec.get()
            end
        end
    end
    if module.GetPersistentState then
        values = values or {}
        values.state = module:GetPersistentState()
    end
    return values
end

local function acceptsSavedValue(spec, value)
    local expected = spec.type == "checkbox" and "boolean" or spec.type == "slider" and "number" or "string"
    return type(value) == expected
        and (expected ~= "number" or (value == value and math.abs(value) < math.huge))
end

local function restoreModule(module, values)
    if module.LoadPersistentState then module:LoadPersistentState(values.state) end
    if module.GetOptionsSchema then
        for _, spec in ipairs(module:GetOptionsSchema().options or {}) do
            local value = values[spec.key]
            if not spec.transient and spec.set and acceptsSavedValue(spec, value) then
                spec.set(value)
            end
        end
    end
end

function addon.SaveSettings()
    if not persistenceReady or applyingSettings then return end
    local data = { version = 1, modules = {}, disabledModules = {} }
    for name, value in pairs(disabledModules) do
        if value == true then data.disabledModules[name] = true end
    end
    if not isActive("spyenhancement") and type(SabotonEssentialsDB) == "table"
        and type(SabotonEssentialsDB.spyenhancement) == "table" then
        data.spyenhancement = SabotonEssentialsDB.spyenhancement
    end
    for name, values in pairs(savedModules) do
        if addon.modules[name] and (name == "consumables" or not isActive(name)) then
            data.modules[name] = values
        end
    end
    for name, module in pairs(addon.modules) do
        if name == "consumables" then
            if isActive(name) then savedConsumables = snapshotModule(module) end
            SabotonEssentialsCharDB = { consumables = savedConsumables }
        elseif name == "options" or isActive(name) then
            data.modules[name] = snapshotModule(module)
        end
    end
    savedModules = data.modules
    SabotonEssentialsDB = data
end

function addon.ApplySettings(data)
    data = type(data) == "table" and data or {}
    applyingSettings = true
    local modules = type(data.modules) == "table" and data.modules or {}
    savedModules = modules
    for name, module in pairs(addon.modules) do
        local values = name == "consumables" and savedConsumables or modules[name]
        if isActive(name) and type(values) == "table" then
            restoreModule(module, values)
        end
    end
    applyingSettings = false
    persistenceReady = true
    for name, module in pairs(addon.modules) do
        local values = name == "consumables" and savedConsumables or modules[name]
        if isActive(name) and module.FinishRestore then
            module:FinishRestore(type(values) == "table" and values.state or nil)
        end
    end
end

local function printHelp()
    addon.Print("Commands: /saboton <module> <command>")
    addon.Print("  modules [<module> on|off|status]")
    for name in pairs(addon.modules) do
        if not addon.moduleParents[name] then
            addon.Print("  " .. name)
            if name == "tankhelper" then addon.Print("  missalerts (Tank Helper alias)") end
        end
    end
end

local function dispatch(message)
    local moduleName, rest = string.match(message or "", "^(%S*)%s*(.*)$")
    moduleName = string.lower(moduleName or "")

    if moduleName == "" or moduleName == "help" then
        printHelp()
        return
    end

    if moduleName == "modules" then
        local name, action = rest:lower():match("^(%S+)%s+(%S+)%s*$")
        name = name == "missalerts" and "tankhelper" or name
        if name and addon.moduleParents[name] then
            addon.Print(name .. " is part of Tank Helper; use /saboton options tankhelper for its feature toggle.")
        elseif name and addon.modules[name] and name ~= "options" and action == "status" then
            addon.Print(name .. " module is " .. (addon.IsModuleEnabled(name) and "enabled" or "disabled")
                .. " for the next reload; currently " .. (addon.IsModuleActive(name) and "active." or "inactive."))
        elseif name and (action == "on" or action == "off") then
            addon.SetModuleEnabled(name, action == "on")
        else
            addon.Print("Usage: /saboton modules <module> <on|off|status>; /saboton options modules opens switches.")
        end
        return
    end

    moduleName = moduleName == "missalerts" and "tankhelper" or moduleName
    local module = addon.modules[moduleName]
    if not module then
        addon.Print("Unknown module: " .. moduleName)
        printHelp()
        return
    end

    if moduleName ~= "options" and not activeModules[moduleName] then
        local parent = addon.moduleParents[moduleName] or moduleName
        addon.Print(moduleName .. " module is inactive; enable it with /saboton modules " .. parent .. " on and reload.")
        return
    end
    module:HandleCommand(rest)
    addon.SaveSettings()
end

SLASH_SABOTON1 = "/saboton"
SlashCmdList.SABOTON = dispatch

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("ADDON_LOADED")
initFrame:SetScript("OnEvent", function(_, _, loadedAddonName)
    if loadedAddonName ~= ADDON_NAME then
        return
    end

    local data = type(SabotonEssentialsDB) == "table" and SabotonEssentialsDB or {}
    savedModules = type(data.modules) == "table" and data.modules or {}
    if addon.modules.consumables then
        local character = type(SabotonEssentialsCharDB) == "table" and SabotonEssentialsCharDB or {}
        savedConsumables = type(character.consumables) == "table" and character.consumables
            or type(savedModules.consumables) == "table" and savedModules.consumables or {}
        SabotonEssentialsCharDB = { consumables = savedConsumables }
    end
    if type(data.disabledModules) == "table" then
        for name, value in pairs(data.disabledModules) do
            if type(name) == "string" and name ~= "options" and value == true then
                disabledModules[name] = true
            end
        end
        for name in pairs(addon.moduleParents) do
            if disabledModules[name] then
                local values = type(savedModules[name]) == "table" and savedModules[name] or {}
                values.enabled = false
                savedModules[name] = values
                data.modules = savedModules
                disabledModules[name] = nil
            end
        end
    end
    initialized = true
    for name, module in pairs(addon.modules) do
        if name ~= "options" and module.OnEnable then
            if addon.IsModuleEnabled(name) then
                activeModules[name] = true
                module:OnEnable()
            end
        elseif name ~= "options" and addon.IsModuleEnabled(name) then
            activeModules[name] = true
        end
    end
    addon.ApplySettings(SabotonEssentialsDB)
    if addon.modules.options and addon.modules.options.OnEnable then
        addon.modules.options:OnEnable()
    end

    addon.Print("Loaded. Use /saboton help for details.")
    if GetBuildInfo and select(4, GetBuildInfo()) == 16001 then
        addon.Print("Warning: Forever may not reload SavedVariables after relog; settings persistence is not guaranteed. No macro mirror is available.")
    end
    initFrame:UnregisterEvent("ADDON_LOADED")
end)
