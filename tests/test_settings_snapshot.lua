SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
function CreateFrame()
    return {
        RegisterEvent = function() end,
        SetScript = function() end,
    }
end

local addon = {}
assert(loadfile("src/Core.lua"))("SabotonEssentials", addon)

local schemaCalls, value, failGetter = 0, "initial", false
local selectedKey = "first"
addon.RegisterModule("dynamic", {
    GetOptionsSchema = function()
        schemaCalls = schemaCalls + 1
        return { options = {
            { key = selectedKey, type = "dropdown", get = function()
                if failGetter then error("getter failed") end
                return value
            end, set = function(v) value = v end },
            { key = "session", transient = true, get = function() error("transient getter called") end,
                set = function() error("transient setter called") end },
            { key = "setterOnly", type = "dropdown", set = function(v) value = v end },
            { type = "dropdown", get = function() error("keyless getter called") end },
        } }
    end,
})
addon.RegisterModule("stateOnly", {
    GetPersistentState = function() return { flag = false } end,
})
addon.RegisterModule("emptySchema", { GetOptionsSchema = function() return {} end })
addon.RegisterModule("unsaved", {})

addon.ApplySettings(nil)
assert(schemaCalls == 0, "missing saved module must not build a schema during restore")
addon.SaveSettings()
local first = SabotonEssentialsDB
assert(schemaCalls == 1 and first.modules.dynamic.first == "initial")
assert(first.modules.dynamic.session == nil and first.modules.stateOnly.state.flag == false)
assert(type(first.modules.emptySchema) == "table" and first.modules.unsaved == nil)

selectedKey, value = "second", "updated"
addon.SaveSettings()
local second = SabotonEssentialsDB
assert(schemaCalls == 2 and second ~= first and second.modules.dynamic.first == nil
    and second.modules.dynamic.second == "updated", "each save must rebuild the current schema")

failGetter = true
local ok, err = pcall(addon.SaveSettings)
assert(not ok and tostring(err):find("getter failed", 1, true))
assert(SabotonEssentialsDB == second, "failed snapshots must not replace the previous database")
failGetter = false

addon.ApplySettings({ modules = { dynamic = { second = "restored", session = "ignored" } } })
assert(value == "restored" and schemaCalls == 4, "restore must use the current schema")
addon.ApplySettings({ modules = { dynamic = { setterOnly = "setter only" } } })
assert(value == "setter only", "a setter without a getter can restore a saved value")

print("Settings snapshot tests passed")
