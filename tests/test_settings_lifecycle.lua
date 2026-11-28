SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function() end }

local frame
function CreateFrame()
    frame = { events = {} }
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:UnregisterEvent(event) self.events[event] = nil end
    function frame:SetScript(_, callback) self.callback = callback end
    return frame
end

local addon = {}
assert(loadfile("src/Core.lua"))("SabotonEssentials", addon)

local initial = {
    version = 1,
    modules = {
        first = {
            state = { marker = "first state" },
            enabled = false,
            count = 42,
            mode = "saved",
            transient = "not restored",
            wrongType = "not a number",
            nan = 0 / 0,
            infinity = math.huge,
        },
        second = { state = { marker = "second state" }, enabled = true },
    },
}
SabotonEssentialsDB = initial
local loaded, restored, finished = {}, {}, {}
local firstValues = { enabled = true, count = 1, mode = "default", transient = "session",
    wrongType = 3, nan = 4, infinity = 5 }
local secondEnabled = false

local function noSaveDuringRestore()
    addon.SaveSettings()
    assert(SabotonEssentialsDB == initial, "initialization and restore must not replace saved data")
end

local function option(key, kind, transient)
    return {
        key = key, type = kind, transient = transient,
        get = function() return firstValues[key] end,
        set = function(value)
            assert(loaded.first, "persistent state must load before settings")
            restored[key] = true
            firstValues[key] = value
            noSaveDuringRestore()
        end,
    }
end

addon.RegisterModule("first", {
    OnEnable = noSaveDuringRestore,
    LoadPersistentState = function(_, state)
        assert(state == initial.modules.first.state)
        loaded.first = true
        noSaveDuringRestore()
    end,
    GetOptionsSchema = function()
        return { options = {
            option("enabled", "checkbox"),
            option("count", "slider"),
            option("mode", "dropdown"),
            option("transient", "dropdown", true),
            option("wrongType", "slider"),
            option("nan", "slider"),
            option("infinity", "slider"),
        } }
    end,
    GetPersistentState = function() return { marker = "new first state" } end,
    FinishRestore = function(_, state)
        assert(state == initial.modules.first.state)
        assert(loaded.second and secondEnabled, "all modules must finish applying before any FinishRestore")
        finished.first = true
    end,
})

addon.RegisterModule("second", {
    OnEnable = noSaveDuringRestore,
    LoadPersistentState = function(_, state)
        assert(state == initial.modules.second.state)
        loaded.second = true
        noSaveDuringRestore()
    end,
    GetOptionsSchema = function()
        return { options = { {
            key = "enabled", type = "checkbox",
            get = function() return secondEnabled end,
            set = function(value)
                assert(loaded.second)
                secondEnabled = value
                noSaveDuringRestore()
            end,
        } } }
    end,
    FinishRestore = function(_, state)
        assert(state == initial.modules.second.state)
        assert(loaded.first and restored.enabled and restored.count and restored.mode,
            "all modules must finish applying before any FinishRestore")
        addon.SaveSettings()
        assert(SabotonEssentialsDB ~= initial, "saving must be allowed during FinishRestore")
        finished.second = true
    end,
})

local missingFinished = false
addon.RegisterModule("missing", {
    LoadPersistentState = function() error("missing module state must not be loaded") end,
    FinishRestore = function(_, state)
        assert(state == nil)
        missingFinished = true
    end,
})
local optionsEnabled = false
addon.RegisterModule("options", {
    OnEnable = function()
        assert(finished.first and finished.second and missingFinished)
        optionsEnabled = true
    end,
})

addon.SaveSettings()
assert(SabotonEssentialsDB == initial, "saving before initialization must be ignored")
frame.callback(frame, "ADDON_LOADED", "AnotherAddon")
assert(not loaded.first and frame.events.ADDON_LOADED, "other addons must not trigger initialization")
frame.callback(frame, "ADDON_LOADED", "SabotonEssentials")
assert(not frame.events.ADDON_LOADED and optionsEnabled)
assert(firstValues.enabled == false and firstValues.count == 42 and firstValues.mode == "saved")
assert(firstValues.transient == "session" and firstValues.wrongType == 3
    and firstValues.nan == 4 and firstValues.infinity == 5,
    "transient and invalid values must not be restored")

local previousSnapshot = SabotonEssentialsDB
addon.SaveSettings()
assert(SabotonEssentialsDB ~= previousSnapshot and SabotonEssentialsDB.version == 1)
local saved = SabotonEssentialsDB.modules
assert(saved.first.enabled == false and saved.first.count == 42 and saved.first.mode == "saved")
assert(saved.first.transient == nil and saved.first.state.marker == "new first state")
assert(saved.second.enabled == true and saved.second.state == nil)
assert(saved.missing == nil, "modules without persistent state or options must not be saved")

print("Settings lifecycle tests passed")
