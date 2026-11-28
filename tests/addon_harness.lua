local Harness = {}

function Harness.Fire(frames, event, ...)
    for _, frame in ipairs(frames) do
        if frame.events[event] and frame.scripts.OnEvent then
            frame.scripts.OnEvent(frame, event, ...)
        end
    end
end

function Harness.LoadTOC(addonName, addon)
    assert(io and io.open, "TOC loading requires a Lua runtime with file I/O, such as standard Lua 5.1")
    local toc = assert(io.open("SabotonEssentials.toc", "r"))
    local entries = {}
    for line in toc:lines() do
        local entry = line:match("^%s*(.-)%s*$")
        if entry ~= "" and entry:sub(1, 1) ~= "#" then
            entries[#entries + 1] = entry:gsub("\\", "/")
        end
    end
    toc:close()
    assert(#entries > 0, "addon TOC has no load entries")
    for _, entry in ipairs(entries) do
        if entry:match("%.lua$") then
            assert(loadfile(entry))(addonName, addon)
        elseif entry == "src/Options.xml" then
            local xml = assert(io.open(entry, "r"))
            xml:close()
        else
            error("TOC entry needs an explicit test harness implementation: " .. entry)
        end
    end
end

return Harness
