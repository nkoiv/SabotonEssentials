local _, addon = ...

local ChatTabs = {}
local enabled = false
local hideInput = false
local hideButtons = false
local font = "default"
local customFontSize = false
local fontSize = 12
local driver
local running = false
local elapsed = 0
local POLL_INTERVAL = 0.1
local FONT_CHOICES = {
    { value = "default", label = "Default" },
    { value = "friz", label = "Friz Quadrata" },
    { value = "arial", label = "Arial Narrow" },
    { value = "morpheus", label = "Morpheus" },
    { value = "skurri", label = "Skurri" },
}
local FONT_PATHS = {
    friz = "Fonts\\FRIZQT__.TTF",
    arial = "Fonts\\ARIALN.TTF",
    morpheus = "Fonts\\MORPHEUS.TTF",
    skurri = "Fonts\\SKURRI.TTF",
}
local originalFonts = {}
local editBoxStates = {}
local buttonStates = {}
local reportedFontErrors = {}
local reportedSecretFocus = false
local discordLabel = ""
local discordOriginal, discordApplied
local CHAT_BUTTONS = {
    "ChatFrameMenuButton",
    "ChatFrameChannelButton",
    "QuickJoinToastButton",
    "ChatFrameToggleVoiceDeafenButton",
    "ChatFrameToggleVoiceMuteButton",
}

local function updateDiscordFormat()
    if not running then return true end
    if discordLabel == "" and not discordApplied then return true end
    local current = CHAT_GUILD_DISCORD_GET
    if issecretvalue and issecretvalue(current) then
        addon.Print("Chat Tabs: Guild Discord format is restricted.")
        return false
    end
    if discordApplied and current ~= discordApplied then
        addon.Print("Chat Tabs: Guild Discord format was changed by another addon; abbreviation was not applied.")
        discordOriginal, discordApplied = nil, nil
        return false
    end
    if discordLabel == "" then
        if discordApplied then CHAT_GUILD_DISCORD_GET = discordOriginal end
        discordOriginal, discordApplied = nil, nil
        return true
    end
    local original = discordOriginal or current
    if type(original) ~= "string" then
        addon.Print("Chat Tabs: Guild Discord format is unavailable on this client.")
        return false
    end
    local suffix = original:match("^%[[^%[%]]+%](.*)$")
    if not suffix or not suffix:find("%%s") then
        addon.Print("Chat Tabs: Guild Discord format is not recognized; it was not changed.")
        return false
    end
    discordOriginal = original
    discordApplied = "[" .. discordLabel .. "]" .. suffix
    CHAT_GUILD_DISCORD_GET = discordApplied
    return true
end

local function setDiscordLabel(value)
    if type(value) ~= "string" or (issecretvalue and issecretvalue(value)) then
        addon.Print("Chat Tabs: Guild Discord abbreviation is not readable.")
        return false
    end
    value = value:match("^%s*(.-)%s*$")
    if #value > 24 or value:find("[%c%%|%[%]]") then
        addon.Print("Chat Tabs: abbreviation must be at most 24 bytes, without brackets, %, |, or control characters.")
        return false
    end
    discordLabel = value
    return updateDiscordFormat()
end

local function isMouseOver(frame)
    return frame and frame.IsMouseOver and frame:IsMouseOver()
end

local function reportFontError(message)
    if not reportedFontErrors[message] then
        reportedFontErrors[message] = true
        addon.Print("Chat Tabs: " .. message)
    end
end

local function isActiveChatWindow(index, frame)
    if FCF_IsChatWindowIndexActive then
        return FCF_IsChatWindowIndexActive(index)
    end
    if GetChatWindowInfo then
        local _, _, _, _, _, _, shown, _, docked = GetChatWindowInfo(index)
        return shown or docked or frame.isDocked
    end
    return frame.isDocked or (frame.IsShown and frame:IsShown())
end

local function sameFontPath(left, right)
    return type(left) == "string" and type(right) == "string"
        and left:lower():gsub("/", "\\") == right:lower():gsub("/", "\\")
end

local function updateFonts()
    if not running then return end
    local customizing = font ~= "default" or customFontSize
    local count = tonumber(NUM_CHAT_WINDOWS) or 10
    for index = 1, count do
        local frame = _G["ChatFrame" .. index]
        if frame and isActiveChatWindow(index, frame) and (customizing or originalFonts[frame]) then
            if not frame.GetFont or not frame.SetFont then
                reportFontError("chat window " .. index .. " does not support font changes.")
            else
                local currentPath, currentSize, currentFlags = frame:GetFont()
                if currentPath and currentSize then
                    local original = originalFonts[frame] or {}
                    if font ~= "default" and not original.path then original.path = currentPath end
                    if customFontSize and not original.size then original.size = currentSize end
                    originalFonts[frame] = original
                    local path = FONT_PATHS[font] or original.path or currentPath
                    local size = customFontSize and fontSize or original.size or currentSize
                    local appliedPath, appliedSize = currentPath, currentSize
                    if not sameFontPath(currentPath, path) or currentSize ~= size then
                        frame:SetFont(path, size, currentFlags)
                        appliedPath, appliedSize = frame:GetFont()
                    end
                    if not sameFontPath(appliedPath, path) or appliedSize ~= size then
                        reportFontError("could not apply the selected font or size to chat window " .. index .. ".")
                    else
                        if font == "default" then original.path = nil end
                        if not customFontSize then original.size = nil end
                    end
                    if not original.path and not original.size then
                        originalFonts[frame] = nil
                    end
                else
                    reportFontError("could not read the font of chat window " .. index .. ".")
                end
            end
        end
    end
end

local function updateEditBoxes()
    if not running then return end
    local count = tonumber(NUM_CHAT_WINDOWS) or 10
    for index = 1, count do
        local editBox = _G["ChatFrame" .. index .. "EditBox"]
        if editBox and editBox.SetAlpha then
            local state = editBoxStates[editBox]
            if not state then
                state = { alpha = editBox.GetAlpha and editBox:GetAlpha() or 1 }
                editBoxStates[editBox] = state
                if editBox.HookScript then
                    editBox:HookScript("OnEditFocusGained", function()
                        if not running then return end
                        state.focused = true
                        if UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(editBox) end
                        editBox:SetAlpha(1)
                    end)
                    editBox:HookScript("OnEditFocusLost", function()
                        if not running then return end
                        state.focused = false
                        editBox:SetAlpha(hideInput and 0 or state.alpha)
                    end)
                end
            end
            local focus = editBox.HasFocus and editBox:HasFocus()
            if issecretvalue and issecretvalue(focus) then
                if not reportedSecretFocus then
                    reportedSecretFocus = true
                    addon.Print("Chat Tabs: chat input focus is secret; keeping the input visible.")
                end
                editBox:SetAlpha(1)
            else
                if editBox.HasFocus then state.focused = focus end
                if state.focused and UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(editBox) end
                local alpha = state.focused and 1 or (hideInput and 0 or state.alpha)
                if not editBox.GetAlpha or editBox:GetAlpha() ~= alpha then
                    editBox:SetAlpha(alpha)
                end
            end
        end
    end
end

local function setButtonVisibility(frame, shown)
    if not frame then return end
    if frame.GetAlpha and frame.SetAlpha then
        local state = buttonStates[frame]
        if not state then
            state = { alpha = frame:GetAlpha() }
            if frame.IsMouseEnabled and frame.EnableMouse then
                state.mouseEnabled = frame:IsMouseEnabled()
            end
            buttonStates[frame] = state
        end
        if shown and UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(frame) end
        local alpha = shown and 1 or 0
        if frame:GetAlpha() ~= alpha then frame:SetAlpha(alpha) end
        local mouseEnabled = shown and state.mouseEnabled or false
        if state.mouseEnabled ~= nil and frame:IsMouseEnabled() ~= mouseEnabled then
            frame:EnableMouse(mouseEnabled)
        end
    end
    if frame.GetChildren then
        for _, child in ipairs({ frame:GetChildren() }) do
            setButtonVisibility(child, shown)
        end
    end
end

local function updateButtons()
    if not running then return end
    if not hideButtons then
        for frame, state in pairs(buttonStates) do
            frame:SetAlpha(state.alpha)
            if state.mouseEnabled ~= nil then frame:EnableMouse(state.mouseEnabled) end
            buttonStates[frame] = nil
        end
        return
    end
    local count = tonumber(NUM_CHAT_WINDOWS) or 10
    local leftButtonDown = IsMouseButtonDown and IsMouseButtonDown("LeftButton")
    for index = 1, count do
        local frame = _G["ChatFrame" .. index]
        local scrolled = frame and frame.AtBottom and frame:AtBottom() == false
        -- Disabling mouse input mid-drag can prevent Blizzard's mouse-up cleanup.
        if scrolled or not leftButtonDown then
            setButtonVisibility(_G["ChatFrame" .. index .. "ButtonFrame"], scrolled)
            setButtonVisibility(_G["ChatFrame" .. index .. "ScrollBar"], scrolled)
            if frame then
                setButtonVisibility(frame.ButtonFrame, scrolled)
                setButtonVisibility(frame.ScrollBar, scrolled)
                setButtonVisibility(frame.ScrollToBottomButton, scrolled)
            end
        end
    end
    for _, name in ipairs(CHAT_BUTTONS) do
        setButtonVisibility(_G[name], false)
    end
end

local function updateTabs()
    if not running then return end
    local count = tonumber(NUM_CHAT_WINDOWS) or 10
    for index = 1, count do
        local chatFrame = _G["ChatFrame" .. index]
        local tab = _G["ChatFrame" .. index .. "Tab"]
        if tab and tab.SetAlpha then
            local shown = not enabled or isMouseOver(chatFrame) or isMouseOver(tab)
            local alpha = shown and 1 or 0
            if tab.sabotonChatTabsShown ~= shown or (enabled and tab.GetAlpha and tab:GetAlpha() ~= alpha) then
                tab:SetAlpha(alpha)
                tab.sabotonChatTabsShown = shown
            end
        end
    end
    updateFonts()
    updateEditBoxes()
    updateButtons()
end

local function setFont(value)
    if value ~= "default" and not FONT_PATHS[value] then
        reportFontError("unknown chat message font: " .. tostring(value) .. ".")
        return false
    end
    font = value
    updateFonts()
    return true
end

local function setFontSize(value)
    if type(value) ~= "number" or value ~= value or value < 8 or value > 24 or value % 1 ~= 0 then
        reportFontError("chat message font size must be an integer from 8 to 24.")
        return false
    end
    fontSize = value
    updateFonts()
    return true
end

function ChatTabs:GetOptionsSchema()
    return {
        name = "Chat Tabs",
        options = {
            {
                type = "checkbox",
                key = "enabled",
                label = "Hide chat tabs until hovered",
                tooltip = "Hide each chat window's tab until the cursor is over that window or its tab.",
                default = false,
                get = function() return enabled end,
                set = function(value)
                    enabled = value
                    updateTabs()
                end,
            },
            {
                type = "checkbox",
                key = "hideInput",
                label = "Hide chat input box until typing",
                tooltip = "Hide each chat input box while it is not focused. Focused input stays fully visible while you type.",
                default = false,
                get = function() return hideInput end,
                set = function(value)
                    hideInput = value
                    updateEditBoxes()
                end,
            },
            {
                type = "dropdown",
                key = "font",
                label = "Chat message font",
                tooltip = "Choose a font for chat messages, or use each window's original font.",
                default = "default",
                choices = FONT_CHOICES,
                get = function() return font end,
                set = setFont,
            },
            {
                type = "checkbox",
                key = "customFontSize",
                label = "Use custom chat message font size",
                tooltip = "Override the font size of chat messages in all chat windows.",
                default = false,
                get = function() return customFontSize end,
                set = function(value)
                    customFontSize = value
                    updateFonts()
                end,
            },
            {
                type = "slider",
                key = "fontSize",
                label = "Chat message font size",
                tooltip = "Set the font size for chat messages in all chat windows.",
                dependsOn = "customFontSize",
                min = 8,
                max = 24,
                step = 1,
                format = "%d",
                default = 12,
                get = function() return fontSize end,
                set = setFontSize,
            },
            {
                type = "checkbox",
                key = "hideButtons",
                label = "Hide chat buttons",
                tooltip = "Hide the chat menu, channel, voice, quick join and scrolling controls. Scrolling controls remain visible while chat is scrolled away from the bottom.",
                description = "Scrolling controls remain visible while you are scrolled up, so you can return to the latest messages.",
                default = false,
                get = function() return hideButtons end,
                set = function(value)
                    hideButtons = value
                    updateButtons()
                end,
            },
            {
                type = "text",
                key = "discordLabel",
                label = "Guild Discord label (empty = default)",
                tooltip = "Enter an abbreviation such as GD or Discord, then press Enter. Clear it to restore the default.",
                default = "",
                get = function() return discordLabel end,
                set = setDiscordLabel,
            },
        },
    }
end

function ChatTabs:OnEnable()
    running = true
    updateEditBoxes()
    driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed < POLL_INTERVAL then return end
        elapsed = 0
        updateTabs()
    end)
    updateTabs()
end

function ChatTabs:OnDisable()
    driver:SetScript("OnUpdate", nil)
    if enabled then
        local count = tonumber(NUM_CHAT_WINDOWS) or 10
        for index = 1, count do
            local tab = _G["ChatFrame" .. index .. "Tab"]
            if tab and tab.SetAlpha then
                tab:SetAlpha(1)
                tab.sabotonChatTabsShown = true
            end
        end
    end
    for editBox, state in pairs(editBoxStates) do
        editBox:SetAlpha(state.alpha)
    end
    local oldFont, oldCustomSize, oldHideButtons = font, customFontSize, hideButtons
    font, customFontSize, hideButtons = "default", false, false
    updateFonts()
    updateButtons()
    font, customFontSize, hideButtons = oldFont, oldCustomSize, oldHideButtons
    local oldDiscordLabel = discordLabel
    discordLabel = ""
    updateDiscordFormat()
    discordLabel = oldDiscordLabel
    running = false
end

function ChatTabs:HandleCommand(message)
    local abbreviation = (message or ""):match("^%s*[Dd][Ii][Ss][Cc][Oo][Rr][Dd]%s+(.+)$")
    if abbreviation then
        if abbreviation:lower() == "default" then
            if setDiscordLabel("") then addon.Print("Guild Discord chat label restored.") end
        elseif setDiscordLabel(abbreviation) then
            addon.Print("Guild Discord chat label set to [" .. discordLabel .. "].")
        end
        return
    end
    message = string.lower((message or ""):match("^%s*(.-)%s*$"))
    local command, value = message:match("^(%S+)%s+(%S+)$")
    if command == "font" then
        if setFont(value) then addon.Print("Chat message font: " .. value .. ".") end
        return
    elseif command == "size" then
        if value == "default" then
            customFontSize = false
            updateFonts()
            addon.Print("Chat message size restored to each window's original size.")
        elseif setFontSize(tonumber(value)) then
            customFontSize = true
            updateFonts()
            addon.Print("Chat message font size: " .. fontSize .. ".")
        end
        return
    end
    if message == "" or message == "toggle" then
        enabled = not enabled
    elseif message == "enable" then
        enabled = true
    elseif message == "disable" then
        enabled = false
    elseif message == "status" then
        addon.Print("Chat-tab hiding " .. (enabled and "enabled" or "disabled") .. ".")
        return
    else
        addon.Print("Usage: /saboton chattabs [enable|disable|toggle|status|font <default|friz|arial|morpheus|skurri>|size <default|8-24>|discord <label|default>]")
        return
    end
    updateTabs()
    addon.Print("Chat-tab hiding " .. (enabled and "enabled" or "disabled") .. ".")
end

addon.RegisterModule("chattabs", ChatTabs)
