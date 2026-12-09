local _, addon = ...

local TravelEnhancements = {}
local music, shiftSound = "chocobo", "default"
local travelMusic, mountMusic = false, false
local inTravelForm, mounted, ready, musicPlaying = false, false, false, false
local formAvailable, mountAvailable, warnedForm, warnedMount = false, false, false, false
local skyborne = false
local musicPath = "Interface\\AddOns\\SabotonEssentials\\Media\\chocobo-theme.mp3"
local soundPath = "Interface\\AddOns\\SabotonEssentials\\Media\\chocobo_wark.mp3"

local function stopMusic()
    if musicPlaying then
        StopMusic()
        musicPlaying = false
    end
end

local function updateMusic()
    if not ready then return end
    if (formAvailable and inTravelForm and travelMusic) or (mountAvailable and mounted and mountMusic) then
        if not musicPlaying then
            if type(PlayMusic) ~= "function" or type(StopMusic) ~= "function" then
                addon.Print("Travel enhancements: music playback is unavailable on this client.")
            elseif PlayMusic(musicPath) then
                musicPlaying = true
            else
                addon.Print("Travel enhancements: could not play Chocobo Theme.")
            end
        end
    else
        stopMusic()
    end
end

local function updateForm(playShift)
    if not formAvailable then return end
    local form = GetShapeshiftFormID()
    if (issecretvalue and issecretvalue(form)) or (form ~= nil and type(form) ~= "number") then
        if not warnedForm then
            warnedForm = true
            addon.Print("Travel enhancements: shapeshift form is unavailable or secret.")
        end
        inTravelForm = false
        updateMusic()
        return
    end
    local wasTravelForm = inTravelForm
    inTravelForm = form == 3
    if ready and playShift and inTravelForm and not wasTravelForm
        and (shiftSound == "wark" or (shiftSound == "default" and skyborne)) then
        if type(PlaySoundFile) ~= "function" or not PlaySoundFile(soundPath, "Master") then
            addon.Print("Travel enhancements: could not play Chocobo Wark.")
        end
    end
    updateMusic()
end

local function updateMount()
    if not mountAvailable then return end
    local value = IsMounted()
    if (issecretvalue and issecretvalue(value)) or type(value) ~= "boolean" then
        if not warnedMount then
            warnedMount = true
            addon.Print("Travel enhancements: mounted state is unavailable or secret.")
        end
        mounted = false
    else
        mounted = value
    end
    updateMusic()
end

function TravelEnhancements:GetOptionsSchema()
    return {
        name = "Travel Enhancements",
        description = "Music is off by default. Skyborne get the shifting sound by default; it can be turned off.",
        options = {
            { type = "checkbox", key = "travelMusic", label = "Use music in Travel Form", default = false,
                get = function() return travelMusic end,
                set = function(value)
                    if type(value) ~= "boolean" then
                        addon.Print("Travel enhancements: invalid Travel Form music setting.")
                        return
                    end
                    travelMusic = value
                    updateMusic()
                end },
            { type = "checkbox", key = "mountMusic", label = "Use music while mounted", default = false,
                get = function() return mountMusic end,
                set = function(value)
                    if type(value) ~= "boolean" then
                        addon.Print("Travel enhancements: invalid mounted music setting.")
                        return
                    end
                    mountMusic = value
                    updateMusic()
                end },
            { type = "dropdown", key = "music", label = "Travel music", default = "chocobo",
                tooltip = "Loop the selected music when an enabled travel condition is met, using the game's music channel.",
                choices = {
                    { value = "chocobo", label = "Chocobo Theme" },
                },
                get = function() return music end,
                set = function(value)
                    if value ~= "chocobo" then
                        addon.Print("Travel enhancements: invalid music choice.")
                        return
                    end
                    music = value
                    updateMusic()
                end },
            { type = "dropdown", key = "shiftSound", label = "Travel Form shifting sound", default = "default",
                tooltip = "Play the selected sound when entering Travel Form. Default is Chocobo Wark for Skyborne and off for other races.",
                choices = {
                    { value = "default", label = skyborne and "Chocobo Wark (Skyborne default)" or "Off (default)" },
                    { value = "off", label = "Off" },
                    { value = "wark", label = "Chocobo Wark" },
                },
                get = function() return shiftSound end,
                set = function(value)
                    if value ~= "default" and value ~= "off" and value ~= "wark" then
                        addon.Print("Travel enhancements: invalid shifting sound choice.")
                        return
                    end
                    shiftSound = value
                end },
        },
    }
end

function TravelEnhancements:OnEnable()
    if type(UnitRace) == "function" then
        local _, race = UnitRace("player")
        if (issecretvalue and issecretvalue(race)) or type(race) ~= "string" then
            addon.Print("Travel enhancements: player race is unavailable; the default shifting sound is off.")
        else
            skyborne = race == "Skyborne"
        end
    else
        addon.Print("Travel enhancements: player race is unavailable; the default shifting sound is off.")
    end
    local frame = CreateFrame("Frame")
    self.frame = frame
    if type(GetShapeshiftFormID) ~= "function" then
        addon.Print("Travel enhancements: shapeshift form detection is unavailable on this client.")
    elseif not pcall(frame.RegisterEvent, frame, "UPDATE_SHAPESHIFT_FORM") then
        addon.Print("Travel enhancements: shapeshift events are unavailable on this client.")
    else
        formAvailable = true
    end
    if type(IsMounted) ~= "function" then
        addon.Print("Travel enhancements: mounted detection is unavailable on this client.")
    elseif not pcall(frame.RegisterEvent, frame, "PLAYER_MOUNT_DISPLAY_CHANGED") then
        addon.Print("Travel enhancements: mount events are unavailable on this client.")
    else
        mountAvailable = true
    end
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent", function(_, event)
        if event == "UPDATE_SHAPESHIFT_FORM" then
            updateForm(true)
        elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED" then
            updateMount()
        else
            updateForm(false)
            updateMount()
        end
    end)
    updateForm(false)
    updateMount()
end

function TravelEnhancements:FinishRestore()
    ready = true
    updateForm(false)
    updateMount()
end

function TravelEnhancements:OnDisable()
    ready = false
    stopMusic()
    if self.frame then self.frame:UnregisterAllEvents() end
    formAvailable, mountAvailable = false, false
end

function TravelEnhancements:HandleCommand(message)
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "" or command == "options" then
        addon.modules.options:HandleCommand("travelenhancements")
    elseif command == "status" then
        addon.Print("Travel enhancements: music " .. music .. "; Travel Form "
            .. (travelMusic and "on" or "off") .. "; mounted " .. (mountMusic and "on" or "off")
            .. "; shifting sound " .. shiftSound .. ".")
    else
        addon.Print("Commands: /saboton travelenhancements [options|status]")
    end
end

addon.RegisterModule("travelenhancements", TravelEnhancements)
