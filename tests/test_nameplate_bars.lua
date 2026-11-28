local addon = {}
assert(loadfile("src/Support/NameplateBars.lua"))("SabotonEssentials", addon)
local find = addon.NameplateBars.FindVisible
local secret = {}
function issecretvalue(value) return value == secret end

local function bar(width, visible)
    return {
        GetObjectType = function() return "StatusBar" end,
        IsVisible = function() return visible end,
        GetWidth = function() return width end,
    }
end
local function container(...)
    local children = { ... }
    return { GetChildren = function() return (unpack or table.unpack)(children) end }
end

local first, second = bar(50, true), bar(100, true)
local plate = container(second)
plate.UnitFrame = { healthBar = first }
plate.PlaterUnitFrame = { HealthBar = second }
assert(find(plate) == first, "known containers take precedence over child scanning")
plate.UnitFrame.healthBar = bar(10, false)
assert(find(plate) == second, "hidden known bars do not block later known containers")
plate.UnitFrame.healthBar.IsVisible = function() error("unavailable") end
assert(find(plate) == second, "a failed visibility check does not block later containers")
plate.PlaterUnitFrame.HealthBar = bar(10, secret)
assert(find(plate) == second, "secret visibility is not treated as readable")

local hidden, unreadableWidth = bar(1000, false), bar(secret, true)
plate = container(first, hidden, unreadableWidth, container(second))
assert(find(plate) == second, "scan chooses the widest readable visible bar")
local tooDeep = bar(999, true)
plate = container(container(container(container(tooDeep))))
assert(find(plate) == nil, "scan must not descend beyond its depth limit")
assert(find(container()) == nil, "a plate without a visible bar has no anchor")

print("Nameplate health-bar discovery tests passed")
