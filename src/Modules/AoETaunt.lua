local _, addon = ...

local AoETaunt = {}
local DURATION = 6
local SPELLS = { [1161] = true, [5209] = true }
local enabled, locked, size = true, true, 64
local sayUsed, sayExpired = false, false
local position, deadline, activeName
local preview = false
local warnedIcon, warnedCast = false, false
local names, icons = {}, {}

local function secret(value)
    return issecretvalue and issecretvalue(value)
end

local function spellIcon(id, quiet)
    if icons[id] then return icons[id] end
    if C_Spell and type(C_Spell.GetSpellTexture) == "function" then
        local ok, texture = pcall(C_Spell.GetSpellTexture, id)
        if ok and not secret(texture) and (type(texture) == "number" or type(texture) == "string") then
            icons[id] = texture
            return texture
        end
    end
    if not quiet and not warnedIcon then
        warnedIcon = true
        addon.Print("AoE Taunt: spell icon unavailable; using the question-mark icon.")
    end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function spellName(id)
    if not names[id] then names[id] = addon.Spells.Name(id) end
    return names[id] or ("Spell " .. id)
end

local function applySize()
    if not AoETaunt.icon then return end
    addon.TimerBars.SizeSpellIcon(AoETaunt.icon, size)
end

local function render()
    if not AoETaunt.icon then return end
    local icon = AoETaunt.icon
    addon.TimerBars.SetSpellIconDuration(icon, deadline and (deadline - DURATION), DURATION)
    if deadline then
        icon.text:SetText(string.format("%.1f", math.max(0, deadline - GetTime())))
        icon:Show()
    elseif preview then
        icon.texture:SetTexture(spellIcon(1161))
        icon.text:SetText("Move")
        icon:Show()
    else
        icon:Hide()
    end
end

local function advance(now)
    if deadline and now >= deadline then
        local name = activeName
        deadline, activeName = nil, nil
        if sayExpired then SendChatMessage(name .. ": estimated taunt duration ended.", "SAY") end
    end
    render()
end

local function onCast(unit, id)
    if not enabled then return end
    if not secret(unit) and unit ~= "player" then return end
    if secret(unit) or secret(id) then
        if not warnedCast then
            warnedCast = true
            addon.Print("AoE Taunt: cast identity is restricted; some casts cannot start the timer.")
        end
        return
    end
    if type(id) ~= "number" or not SPELLS[id] then return end
    local now = GetTime()
    advance(now)
    activeName = spellName(id)
    deadline = now + DURATION
    AoETaunt.icon.texture:SetTexture(spellIcon(id))
    if sayUsed then SendChatMessage(activeName .. " used. 6 seconds remaining (estimated).", "SAY") end
    render()
end

function AoETaunt:GetOptionsSchema()
    return {
        name = "AoE Taunt",
        description = "Estimated duration after your cast; does not confirm hits or early removal.",
        options = {
            { type = "checkbox", key = "enabled", label = "Enable AoE taunt timer", default = true,
                get = function() return enabled end, set = function(value)
                    if type(value) ~= "boolean" then return end
                    enabled = value
                    if not enabled then deadline, activeName = nil, nil end
                    render()
                end },
            { type = "checkbox", key = "locked", label = "Lock icon position", default = true,
                tooltip = "Unlock to drag, or Alt-drag while locked, out of combat.",
                get = function() return locked end, set = function(value)
                    if type(value) ~= "boolean" then return end
                    locked = value
                    if AoETaunt.icon then addon.TimerBars.RefreshMovable(AoETaunt.icon) end
                end },
            { type = "slider", key = "size", label = "Icon size", min = 24, max = 160, step = 1, default = 64,
                format = "%d", get = function() return size end, set = function(value)
                    if type(value) ~= "number" or value ~= value or value < 24 or value > 160 then return end
                    size = math.floor(value + 0.5)
                    applySize()
                end },
            { type = "checkbox", key = "sayUsed", label = "Announce taunt use in Say", default = false,
                tooltip = "Nearby players can see this message. It does not confirm a hit.",
                get = function() return sayUsed end, set = function(value)
                    if type(value) == "boolean" then sayUsed = value end
                end },
            { type = "checkbox", key = "sayExpired", label = "Announce estimated expiry in Say", default = false,
                tooltip = "Nearby players can see this message. It does not confirm the effect actually faded.",
                get = function() return sayExpired end, set = function(value)
                    if type(value) == "boolean" then sayExpired = value end
                end },
        },
        action = { label = "Position icon", button = "Show / hide icon preview",
            tooltip = "Drag the preview out of combat; Alt-drag also works while locked.",
            run = function() AoETaunt:HandleCommand("move") end },
    }
end

function AoETaunt:GetPersistentState()
    return { position = position }
end

function AoETaunt:LoadPersistentState(state)
    if type(state) ~= "table" or type(state.position) ~= "table" then return end
    local x, y = state.position.x, state.position.y
    if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y
        or math.abs(x) > 10000 or math.abs(y) > 10000 then return end
    position = { x = x, y = y }
    if self.icon then
        self.icon:ClearAllPoints()
        self.icon:SetPoint("CENTER", UIParent, "CENTER", x, y)
    end
end

function AoETaunt:OnEnable()
    local icon = addon.TimerBars.CreateSpellIcon(size, 360, 145)
    self.icon = icon
    addon.TimerBars.MakeMovable(icon, function() return locked end, function(x, y)
        position = { x = x, y = y }
    end)
    for id in pairs(SPELLS) do
        names[id] = addon.Spells.Name(id)
        spellIcon(id, true)
    end

    self.frame = CreateFrame("Frame")
    self.frame:SetScript("OnEvent", function(_, _, unit, _, id) onCast(unit, id) end)
    self.frame:SetScript("OnUpdate", function() if deadline then advance(GetTime()) end end)
    local ok, err = pcall(self.frame.RegisterEvent, self.frame, "UNIT_SPELLCAST_SUCCEEDED")
    if not ok then addon.Print("AoE Taunt: could not register UNIT_SPELLCAST_SUCCEEDED: " .. tostring(err) .. ". Timer unavailable.") end
end

function AoETaunt:HandleCommand(message)
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "move" then
        preview = not preview
        render()
        addon.Print("AoE Taunt icon preview " .. (preview and "shown; drag out of combat." or "hidden."))
    elseif command == "options" then
        addon.modules.options:HandleCommand("aoetaunt")
    else
        addon.Print("AoE Taunt: /saboton aoetaunt move | options")
    end
end

addon.RegisterModule("aoetaunt", AoETaunt)
