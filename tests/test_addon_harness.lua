local harness = assert(loadfile("tests/addon_harness.lua"))()

local calls = {}
local frames = {
    { events = { TEST = true }, scripts = { OnEvent = function(self, event, a, b)
        calls[#calls + 1] = { self, event, a, b }
    end } },
    { events = {}, scripts = { OnEvent = function() error("unregistered event delivered") end } },
    { events = { TEST = true }, scripts = {} },
}
harness.Fire(frames, "TEST", "first", 2)
assert(#calls == 1 and calls[1][1] == frames[1] and calls[1][2] == "TEST"
    and calls[1][3] == "first" and calls[1][4] == 2)

local originalOpen, originalLoadfile = io.open, loadfile
local manifest, loaded, closed = {}, {}, {}
io.open = function(path)
    if path == "SabotonEssentials.toc" then
        local index = 0
        return {
            lines = function()
                return function()
                    index = index + 1
                    return manifest[index]
                end
            end,
            close = function() closed[path] = true end,
        }
    end
    if path == "src/Options.xml" then
        return { close = function() closed[path] = true end }
    end
    return nil, "missing " .. path
end
loadfile = function(path)
    return function(name, addon)
        loaded[#loaded + 1] = { path, name, addon }
    end
end

local addon = {}
manifest = { "## Interface: 16001", "", " src\\Core.lua ", "src\\Options.xml", "src\\Options.lua" }
harness.LoadTOC("TestAddon", addon)
assert(#loaded == 2 and loaded[1][1] == "src/Core.lua" and loaded[2][1] == "src/Options.lua")
assert(loaded[1][2] == "TestAddon" and loaded[1][3] == addon)
assert(closed["SabotonEssentials.toc"] and closed["src/Options.xml"])

manifest = { "src\\Other.xml" }
local ok, err = pcall(harness.LoadTOC, "TestAddon", addon)
assert(not ok and err:find("src/Other.xml", 1, true), "unsupported TOC entries must fail explicitly")
manifest = { "## Interface: 16001" }
ok, err = pcall(harness.LoadTOC, "TestAddon", addon)
assert(not ok and err:find("no load entries", 1, true))

io.open, loadfile = originalOpen, originalLoadfile
print("Addon test harness tests passed")
