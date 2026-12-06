local _, addon = ...

local LavaSwim = {}
local bars = addon.TimerBars
local PERIOD, WIDTH, HEIGHT = 2, 260, 24
local active, locked, markerSeconds = false, true, 0.7
local barColor = "red"
local colors = {
    red = { 1, 0, 0 },
    brightRed = { 1, 0.15, 0.15 },
    white = { 1, 1, 1 },
    green = { 0.2, 1, 0.2 },
}
local deadline, jumped, position
local eventAvailable, jumpAvailable = false, false
local warnedSecret, warnedFalling = false, false

local function secret(value)
    return issecretvalue and issecretvalue(value)
end

local function applyColor()
    local holder = LavaSwim.holder
    if not holder then return end
    local color = colors[barColor]
    holder.bar:SetStatusBarTexture(barColor == "red" and "Interface\\TargetingFrame\\UI-StatusBar"
        or "Interface\\Buttons\\WHITE8X8")
    holder.bar:GetStatusBarTexture():SetDrawLayer("BACKGROUND")
    holder.bar:SetStatusBarColor(color[1], color[2], color[3])
    holder.marker:SetColorTexture(0, barColor == "green" and 0 or 1, 0, 1)
end

local function render()
    if not LavaSwim.frame then return end
    local holder = LavaSwim.holder
    LavaSwim.frame:SetShown(active)
    if not active then return end
    holder.marker:ClearAllPoints()
    holder.marker:SetPoint("CENTER", holder, "LEFT", WIDTH * markerSeconds / PERIOD, 0)
    if deadline then
        local remaining = math.max(0, deadline - GetTime())
        holder.bar:SetValue(remaining / PERIOD)
        holder.text:SetText(string.format("%.1f", remaining))
    else
        holder.bar:SetValue(0)
        holder.text:SetText("Waiting for fire damage")
    end
end

local function setActive(value)
    if type(value) ~= "boolean" then return end
    active, deadline, jumped = value, nil, false
    if value then
        if not eventAvailable then addon.Print("Lava swim: UNIT_COMBAT unavailable; synchronization will not work.") end
        if not jumpAvailable then addon.Print("Lava swim: jump detection unavailable; the timer cannot continue after a jump.") end
        addon.Print("Lava swim on: wait for fire damage to synchronize.")
    else
        addon.Print("Lava swim off.")
    end
    render()
end

local function advance(now)
    if not deadline or now < deadline then return end
    if jumped and now < deadline + PERIOD then
        deadline, jumped = deadline + PERIOD, false
    else
        deadline, jumped = nil, false
    end
end

function LavaSwim:GetOptionsSchema()
    return {
        name = "Lava Swim",
        description = "Timer estimate: other fire damage can reset the timer.",
        options = {
            { type = "checkbox", key = "active", label = "Show lava swim timer", default = false, transient = true,
                tooltip = "Turn the timer on or off. It always starts off after a reload.",
                description = "Hint: Type /macro, click New, choose a name and icon. Enter:\n/saboton lavaswim\nDrag it to an action bar; click to toggle.",
                get = function() return active end, set = setActive },
            { type = "checkbox", key = "locked", label = "Lock timer position", default = true,
                get = function() return locked end, set = function(value)
                    if type(value) == "boolean" then
                        locked = value
                        if LavaSwim.frame then bars.RefreshMovable(LavaSwim.frame) end
                    end
                end },
            { type = "slider", key = "marker", label = "Jump marker (seconds remaining)", min = 0.1, max = 1.5, step = 0.1,
                default = 0.7, format = "%.1fs", get = function() return markerSeconds end, set = function(value)
                    if type(value) == "number" and value == value and value >= 0.1 and value <= 1.5 then
                        markerSeconds = value
                        render()
                    end
                end },
            { type = "dropdown", key = "barColor", label = "Bar color", default = "red",
                description = "Bright colors use a solid fill. The jump marker turns black on green for contrast.",
                tooltip = "Changes the bar immediately without resetting the timer. Dark red keeps the original textured appearance.",
                choices = {
                    { value = "red", label = "Dark red (original)" },
                    { value = "brightRed", label = "Bright red" },
                    { value = "white", label = "White" },
                    { value = "green", label = "Green" },
                },
                get = function() return barColor end, set = function(value)
                    if type(value) ~= "string" or not colors[value] then
                        addon.Print("Lava swim: invalid bar color; choose a color in Options.")
                        return
                    end
                    barColor = value
                    applyColor()
                end },
        },
    }
end

function LavaSwim:GetPersistentState()
    return { position = position }
end

function LavaSwim:LoadPersistentState(state)
    if type(state) ~= "table" or type(state.position) ~= "table" then return end
    local x, y = state.position.x, state.position.y
    if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y
        or math.abs(x) > 10000 or math.abs(y) > 10000 then return end
    position = { x = x, y = y }
    if self.frame then
        self.frame:ClearAllPoints()
        self.frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
    end
end

function LavaSwim:OnEnable()
    local frame = CreateFrame("Frame", nil, UIParent)
    self.frame = frame
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    frame:SetFrameStrata("MEDIUM")
    bars.MakeMovable(frame, function() return locked end, function(x, y) position = { x = x, y = y } end)
    local holder = bars.Create(frame, "Lava swim", WIDTH, HEIGHT, "HORIZONTAL")
    self.holder = holder
    holder:SetAllPoints(frame)
    holder.title:Hide()
    local font, size = holder.text:GetFont()
    holder.text:SetFont(font, size, "OUTLINE")
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(frame)
    background:SetColorTexture(0, 0, 0, 0.7)
    holder.marker = holder:CreateTexture(nil, "OVERLAY")
    holder.marker:SetSize(3, HEIGHT)
    applyColor()
    frame:SetScript("OnUpdate", function()
        if active then advance(GetTime()) render() end
    end)
    frame:SetScript("OnEvent", function(_, _, unit, action, _, _, school)
        if not active then return end
        if secret(unit) or secret(action) then
            if not warnedSecret then
                warnedSecret = true
                addon.Print("Lava swim: damage event identity or school is secret; cannot synchronize from it.")
            end
            return
        end
        if unit ~= "player" or action ~= "WOUND" then return end
        if secret(school) then
            if not warnedSecret then
                warnedSecret = true
                addon.Print("Lava swim: damage event identity or school is secret; cannot synchronize from it.")
            end
            return
        end
        if school == 4 then
            deadline, jumped = GetTime() + PERIOD, false
            render()
        end
    end)
    eventAvailable = pcall(frame.RegisterEvent, frame, "UNIT_COMBAT")
    if type(hooksecurefunc) == "function" and type(JumpOrAscendStart) == "function" and type(IsFalling) == "function" then
        jumpAvailable = pcall(hooksecurefunc, "JumpOrAscendStart", function()
            if not active or not deadline then return end
            local now = GetTime()
            advance(now)
            if not deadline then render() return end
            local ok, falling = pcall(IsFalling)
            if not ok or secret(falling) or type(falling) ~= "boolean" then
                if not warnedFalling then
                    warnedFalling = true
                    addon.Print("Lava swim: falling state is unavailable or secret; jump detection cannot confirm this jump.")
                end
            elseif not falling then
                jumped = true
            end
        end)
    end
    render()
end

function LavaSwim:HandleCommand(message)
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    if command == "" or command == "toggle" then setActive(not active)
    elseif command == "on" then setActive(true)
    elseif command == "off" then setActive(false)
    elseif command == "status" then
        addon.Print("Lava swim " .. (active and (deadline and "on, synchronized (estimate)." or "on, waiting for fire damage.") or "off.")
            .. " UNIT_COMBAT " .. (eventAvailable and "registered" or "unavailable")
            .. "; jump hook " .. (jumpAvailable and "registered." or "unavailable."))
    else addon.Print("Commands: /saboton lavaswim [toggle|on|off|status]; adjust position, marker and bar color in Options.") end
end

addon.RegisterModule("lavaswim", LavaSwim)
