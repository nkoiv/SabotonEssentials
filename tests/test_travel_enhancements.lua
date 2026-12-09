local form, mounted, frame, module = nil, false
local race = "NightElf"
local musicCalls, soundCalls, stops, messages = {}, {}, 0, {}
local musicSucceeds, soundSucceeds, rejectEvent = true, true, false
local secret = {}

function issecretvalue(value) return value == secret end
function GetShapeshiftFormID() return form end
function IsMounted() return mounted end
function UnitRace() return race, race end
function PlayMusic(path) musicCalls[#musicCalls + 1] = path return musicSucceeds end
function StopMusic() stops = stops + 1 end
function PlaySoundFile(path, channel)
    soundCalls[#soundCalls + 1] = { path, channel }
    return soundSucceeds
end
function CreateFrame()
    frame = { events = {} }
    function frame:RegisterEvent(event)
        if rejectEvent and event == "UPDATE_SHAPESHIFT_FORM" then error("unsupported event") end
        self.events[event] = true
    end
    function frame:UnregisterAllEvents() self.events = {} end
    function frame:SetScript(_, callback) self.callback = callback end
    return frame
end

local addon = {
    Print = function(message) messages[#messages + 1] = message end,
    RegisterModule = function(name, value) assert(name == "travelenhancements") module = value end,
    modules = { options = { HandleCommand = function(_, command) assert(command == "travelenhancements") end } },
}
local function load()
    assert(loadfile("src/Modules/TravelEnhancements.lua"))("SabotonEssentials", addon)
    module:OnEnable()
end
local function option(key)
    for _, spec in ipairs(module:GetOptionsSchema().options) do
        if spec.key == key then return spec end
    end
    error("missing option " .. key)
end
local function fire(event)
    assert(frame.events[event])
    frame.callback(frame, event)
end
local function said(fragment)
    for _, message in ipairs(messages) do if message:find(fragment, 1, true) then return true end end
    return false
end

load()
local music, sound = option("music"), option("shiftSound")
local travel, mount = option("travelMusic"), option("mountMusic")
assert(music.get() == "chocobo" and sound.get() == "default" and not travel.get() and not mount.get())
module:FinishRestore()
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
assert(#musicCalls == 0 and #soundCalls == 0, "defaults must be silent")
travel.set(true)
assert(#musicCalls == 1 and musicCalls[1]:find("chocobo-theme.mp3", 1, true))
sound.set("wark")
fire("UPDATE_SHAPESHIFT_FORM")
assert(#musicCalls == 1 and #soundCalls == 0, "repeated events and setting changes must not fake a shift")
form = 4
fire("UPDATE_SHAPESHIFT_FORM")
assert(stops == 1, "other forms stop the theme")
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
assert(#musicCalls == 2 and #soundCalls == 1 and soundCalls[1][1]:find("chocobo_wark.mp3", 1, true)
    and soundCalls[1][2] == "Master")
travel.set(false)
assert(stops == 2, "turning music off stops it immediately")
music.set("invalid")
sound.set("invalid")
assert(music.get() == "chocobo" and sound.get() == "wark" and said("invalid"))
form = nil
fire("UPDATE_SHAPESHIFT_FORM")
soundSucceeds = false
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
assert(said("could not play Chocobo Wark"))
soundSucceeds = true
musicSucceeds = false
travel.set(true)
assert(said("could not play Chocobo Theme"))
musicSucceeds = true
travel.set(false)
travel.set(true)
form = secret
fire("UPDATE_SHAPESHIFT_FORM")
assert(stops == 3 and said("unavailable or secret"))
module:OnDisable()
assert(not next(frame.events))

-- Mount and form settings are independent, and music continues across overlap.
form, mounted = nil, false
load()
travel, mount = option("travelMusic"), option("mountMusic")
module:FinishRestore()
local beforeMount = #musicCalls
mounted = true
fire("PLAYER_MOUNT_DISPLAY_CHANGED")
assert(#musicCalls == beforeMount and not travel.get() and not mount.get())
mount.set(true)
assert(#musicCalls == beforeMount + 1)
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
travel.set(true)
local beforeStops = stops
mounted = false
fire("PLAYER_MOUNT_DISPLAY_CHANGED")
assert(stops == beforeStops and #musicCalls == beforeMount + 1, "overlapping conditions must not restart music")
form = nil
fire("UPDATE_SHAPESHIFT_FORM")
assert(stops == beforeStops + 1)
mounted = secret
fire("PLAYER_MOUNT_DISPLAY_CHANGED")
assert(said("mounted state is unavailable or secret"))
module:OnDisable()

-- Restore while already shifted starts music without synthesizing a shift sound.
form, mounted = 3, false
load()
music, sound = option("music"), option("shiftSound")
travel = option("travelMusic")
local beforeMusic, beforeSound = #musicCalls, #soundCalls
music.set("chocobo")
travel.set(true)
sound.set("wark")
assert(#musicCalls == beforeMusic)
module:FinishRestore()
assert(#musicCalls == beforeMusic + 1 and #soundCalls == beforeSound)
fire("PLAYER_ENTERING_WORLD")
assert(#musicCalls == beforeMusic + 1 and #soundCalls == beforeSound)
module:OnDisable()

race, form, mounted = "Skyborne", nil, false
load()
sound = option("shiftSound")
module:FinishRestore()
beforeSound = #soundCalls
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
assert(#soundCalls == beforeSound + 1, "Skyborne get Wark by default")
sound.set("off")
form = nil
fire("UPDATE_SHAPESHIFT_FORM")
form = 3
fire("UPDATE_SHAPESHIFT_FORM")
assert(#soundCalls == beforeSound + 1, "an explicit off overrides the Skyborne default")
module:OnDisable()

form, mounted = nil, true
load()
mount = option("mountMusic")
beforeMount = #musicCalls
mount.set(true)
module:FinishRestore()
assert(#musicCalls == beforeMount + 1, "saved mount music should start while already mounted")
module:OnDisable()

GetShapeshiftFormID = nil
load()
module:FinishRestore()
assert(said("shapeshift form detection is unavailable"))
GetShapeshiftFormID = function() return nil end
IsMounted = nil
load()
module:FinishRestore()
assert(said("mounted detection is unavailable"))
IsMounted = function() return false end
rejectEvent = true
load()
module:FinishRestore()
assert(said("shapeshift events are unavailable"))
print("Travel enhancements tests passed")
