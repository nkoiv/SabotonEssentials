local _, addon = ...

local Disarm = {}
local SPELL_ID, DURATION, WINDOW = 676, 10, 0.1
local NO_WEAPON_ERROR = 57
local failures = { MISS = true, DODGE = true, PARRY = true, RESIST = true,
    IMMUNE = true, EVADE = true, DEFLECT = true }
local enabled, locked, size = true, true, 64
local sayUsed, sayExpired = false, false
local position, pending, deadline, recentError
local preview = false
local iconTexture, spellName
local warnedIcon, warnedSecret, warnedOutcome = false, false, false

local function secret(value)
    return issecretvalue and issecretvalue(value)
end

local function iconForSpell(quiet)
    if iconTexture then return iconTexture end
    if C_Spell and type(C_Spell.GetSpellTexture) == "function" then
        local ok, texture = pcall(C_Spell.GetSpellTexture, SPELL_ID)
        if ok and not secret(texture) and (type(texture) == "number" or type(texture) == "string") then
            iconTexture = texture
            return texture
        end
    end
    if not quiet and not warnedIcon then
        warnedIcon = true
        addon.Print("Disarm: spell icon unavailable; using the question-mark icon.")
    end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function name()
    if not spellName then spellName = addon.Spells.Name(SPELL_ID) end
    return spellName or "Spell 676"
end

local function render(now)
    if not Disarm.icon then return end
    addon.TimerBars.SetSpellIconDuration(Disarm.icon, deadline and (deadline - DURATION), DURATION)
    if deadline then
        Disarm.icon.text:SetText(string.format("%.1f", math.max(0, deadline - now)))
        Disarm.icon:Show()
    elseif preview then
        Disarm.icon.texture:SetTexture(iconForSpell())
        Disarm.icon.text:SetText("Move")
        Disarm.icon:Show()
    else
        Disarm.icon:Hide()
    end
end

local function advance(now)
    if deadline and now >= deadline then
        deadline = nil
        if sayExpired then SendChatMessage(name() .. ": estimated duration ended.", "SAY") end
    end
    if pending and now >= pending + WINDOW then
        local castAt = pending
        pending = nil
        if now < castAt + DURATION then
            deadline = castAt + DURATION
            Disarm.icon.texture:SetTexture(iconForSpell())
            if sayUsed then SendChatMessage(name() .. " used; duration estimated, hit not confirmed.", "SAY") end
        end
    end
    render(now)
end

local function onEvent(event, ...)
    if not enabled then return end
    local now = GetTime()
    advance(now)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, id = ...
        if not secret(unit) and unit ~= "player" then return end
        if secret(unit) or secret(id) then
            if not warnedSecret then
                warnedSecret = true
                addon.Print("Disarm: cast identity is restricted; some casts cannot start the timer.")
            end
            pending = nil
            return
        end
        pending = nil
        if id == SPELL_ID then
            if recentError and now >= recentError and now - recentError < WINDOW then
                addon.Print("Disarm: nearby no-weapons error; timer not started (timing estimate).")
            else
                pending = now
            end
        end
    elseif event == "UNIT_COMBAT" then
        local unit, outcome = ...
        if pending and (secret(unit) or (unit == "target" and secret(outcome))) and not warnedOutcome then
            warnedOutcome = true
            addon.Print("Disarm: combat outcome is restricted; failures may not be detected.")
        end
        if pending and not secret(unit) and unit == "target" and not secret(outcome)
            and failures[outcome] and now >= pending and now - pending < WINDOW then
            pending = nil
            addon.Print("Disarm: possible " .. outcome .. "; timer not started (timing estimate).")
        end
    elseif event == "UI_ERROR_MESSAGE" then
        local id = ...
        if pending and secret(id) and not warnedOutcome then
            warnedOutcome = true
            addon.Print("Disarm: error identity is restricted; failures may not be detected.")
        end
        if not secret(id) and id == NO_WEAPON_ERROR then
            recentError = now
            if pending and now >= pending and now - pending < WINDOW then
                pending = nil
                addon.Print("Disarm: nearby no-weapons error; timer not started (timing estimate).")
            end
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        pending, recentError = nil, nil
    end
end

function Disarm:GetOptionsSchema()
    return {
        name = "Disarm (experimental)",
        description = "Experimental estimate, not a confirmed hit. Nearby failure events may be missed or attributed to another attack.",
        options = {
            { type = "checkbox", key = "enabled", label = "Enable experimental Disarm timer", default = true,
                get = function() return enabled end, set = function(value)
                    if type(value) ~= "boolean" then return end
                    enabled = value
                    if not enabled then pending, deadline, recentError = nil, nil, nil end
                    render(GetTime())
                end },
            { type = "checkbox", key = "locked", label = "Lock icon position", default = true,
                tooltip = "Unlock to drag, or Alt-drag while locked, out of combat.",
                get = function() return locked end, set = function(value)
                    if type(value) ~= "boolean" then return end
                    locked = value
                    if Disarm.icon then addon.TimerBars.RefreshMovable(Disarm.icon) end
                end },
            { type = "slider", key = "size", label = "Icon size", min = 24, max = 160, step = 1, default = 64,
                format = "%d", get = function() return size end, set = function(value)
                    if type(value) ~= "number" or value ~= value or value < 24 or value > 160 then return end
                    size = math.floor(value + 0.5)
                    if Disarm.icon then addon.TimerBars.SizeSpellIcon(Disarm.icon, size) end
                end },
            { type = "checkbox", key = "sayUsed", label = "Announce estimated Disarm in Say", default = false,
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
            run = function() Disarm:HandleCommand("move") end },
    }
end

function Disarm:GetPersistentState()
    return { position = position }
end

function Disarm:LoadPersistentState(state)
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

function Disarm:OnEnable()
    self.icon = addon.TimerBars.CreateSpellIcon(size, 440, 145)
    addon.TimerBars.MakeMovable(self.icon, function() return locked end, function(x, y)
        position = { x = x, y = y }
    end)
    spellName = addon.Spells.Name(SPELL_ID)
    iconForSpell(true)
    self.frame = CreateFrame("Frame")
    self.frame:SetScript("OnEvent", function(_, event, ...) onEvent(event, ...) end)
    self.frame:SetScript("OnUpdate", function() if pending or deadline then advance(GetTime()) end end)
    for _, event in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "UNIT_COMBAT", "UI_ERROR_MESSAGE", "PLAYER_TARGET_CHANGED" }) do
        local ok, err = pcall(self.frame.RegisterEvent, self.frame, event)
        if not ok then
            addon.Print("Disarm: could not register " .. event .. ": " .. tostring(err) .. ". "
                .. (event == "UNIT_SPELLCAST_SUCCEEDED" and "Timer unavailable." or "Failure detection may be less reliable."))
        end
    end
end

function Disarm:HandleCommand(message)
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "move" then
        preview = not preview
        render(GetTime())
        addon.Print("Disarm icon preview " .. (preview and "shown; drag out of combat." or "hidden."))
    elseif command == "options" then
        addon.modules.options:HandleCommand("disarm")
    else
        addon.Print("Disarm: /saboton disarm move | options")
    end
end

addon.RegisterModule("disarm", Disarm)
