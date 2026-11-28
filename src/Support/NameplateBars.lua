local _, addon = ...

local NameplateBars = {}
addon.NameplateBars = NameplateBars

local BAR_CONTAINER_KEYS = { "UnitFrame", "unitFrame", "PlaterUnitFrame", "kui", "UnitFrameElvUI", "extended" }

local function plain(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end

local function containerBar(container)
    if type(container) ~= "table" then return nil end
    local bar = container.healthBar or container.HealthBar or container.Health or container.health
    if type(bar) == "table" and bar.IsVisible then
        local ok, visible = pcall(bar.IsVisible, bar)
        if ok and plain(visible) and visible then return bar end
    end
    return nil
end

local function scanForBar(frame, depth)
    if type(frame) ~= "table" or depth > 3 or not frame.GetChildren then return nil end
    local best, bestWidth = nil, 0
    for _, child in ipairs({ frame:GetChildren() }) do
        if type(child) == "table" then
            local candidate
            if child.GetObjectType and child.IsVisible then
                local okType, objectType = pcall(child.GetObjectType, child)
                local okVisible, visible = pcall(child.IsVisible, child)
                if okType and objectType == "StatusBar" and okVisible and plain(visible) and visible then
                    candidate = child
                end
            end
            candidate = candidate or scanForBar(child, depth + 1)
            if candidate and candidate.GetWidth then
                local ok, width = pcall(candidate.GetWidth, candidate)
                if ok and plain(width) and width > bestWidth then
                    best, bestWidth = candidate, width
                end
            end
        end
    end
    return best
end

-- Prefer known nameplate-addon containers before the depth-limited child scan.
function NameplateBars.FindVisible(plate)
    for _, key in ipairs(BAR_CONTAINER_KEYS) do
        local bar = containerBar(plate[key])
        if bar then return bar end
    end
    return scanForBar(plate, 1)
end
