local initFrame, messages, starts, restores, finishes, commands, stops
SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) messages[#messages + 1] = message end }
function CreateFrame()
    local frame = {}
    function frame:RegisterEvent() end
    function frame:UnregisterEvent() end
    function frame:SetScript(_, callback) self.callback = callback end
    initFrame = frame
    return frame
end

local function session(saved)
    messages, starts, restores, finishes, commands, stops = {}, {}, {}, {}, {}, {}
    SabotonEssentialsDB = saved
    local addon = {}
    assert(loadfile("src/Core.lua"))("SabotonEssentials", addon)
    for _, key in ipairs({ "chattabs", "other" }) do
        local value = "default"
        addon.RegisterModule(key, {
            OnEnable = function() starts[key] = true end,
            OnDisable = function() stops[key] = true end,
            LoadPersistentState = function(_, state) restores[key] = state end,
            FinishRestore = function() finishes[key] = true end,
            HandleCommand = function() commands[key] = true end,
            GetOptionsSchema = function() return { options = { {
                key = "choice", type = "dropdown", get = function() return value end,
                set = function(v) value = v end,
            } } } end,
            GetPersistentState = function() return { marker = key } end,
        })
    end
    addon.RegisterModule("options", { OnEnable = function() end, HandleCommand = function() end })
    initFrame.callback(initFrame, "ADDON_LOADED", "SabotonEssentials")
    return addon
end

local addon = session({ modules = {
    chattabs = { choice = "saved", state = { marker = "original" } },
    other = { choice = "other", state = { marker = "other" } },
}, disabledModules = { chattabs = true } })
assert(not starts.chattabs and not restores.chattabs and not finishes.chattabs,
    "disabled modules must not initialize or restore")
assert(starts.other and restores.other and finishes.other, "other modules still initialize normally")
SlashCmdList.SABOTON("chattabs toggle")
assert(not commands.chattabs and messages[#messages]:find("inactive", 1, true))
addon.SaveSettings()
assert(SabotonEssentialsDB.modules.chattabs.choice == "saved"
    and SabotonEssentialsDB.modules.chattabs.state.marker == "original",
    "saving while disabled preserves the complete module settings")
SlashCmdList.SABOTON("modules chattabs on")
assert(not addon.IsModuleActive("chattabs") and addon.IsModuleEnabled("chattabs"),
    "enabling a disabled module waits for reload")
addon = session(SabotonEssentialsDB)
assert(starts.chattabs and finishes.chattabs and restores.chattabs.marker == "original",
    "re-enabling restores the module on reload")
assert(addon.modules.chattabs:GetOptionsSchema().options[1].get() == "saved")
SlashCmdList.SABOTON("modules chattabs off")
assert(stops.chattabs and not addon.IsModuleActive("chattabs"), "chat tabs stop immediately")
assert(SabotonEssentialsDB.modules.chattabs.choice == "saved" and SabotonEssentialsDB.disabledModules.chattabs,
    "the latest settings are saved before chat tabs stop")
SlashCmdList.SABOTON("modules other off")
assert(addon.IsModuleActive("other") and not stops.other, "other modules wait for reload")
addon = session(SabotonEssentialsDB)
assert(not starts.chattabs and not starts.other, "both disabled modules stay stopped after reload")
SlashCmdList.SABOTON("modules other on")
addon = session(SabotonEssentialsDB)
assert(starts.other and not starts.chattabs, "modules can be independently re-enabled")
assert(not addon.SetModuleEnabled("options", false), "the options UI cannot be disabled")

print("Module switch tests passed")
