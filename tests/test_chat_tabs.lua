local frames = {}
function CreateFrame()
    local frame = { scripts = {} }
    function frame:SetScript(name, callback) self.scripts[name] = callback end
    frames[#frames + 1] = frame
    return frame
end

local function chatFrame(path, size, flags)
    return {
        hovered = false,
        atBottom = true,
        path = path or "Fonts\\CHAT.TTF",
        size = size or 14,
        flags = flags or "OUTLINE",
        active = true,
        writes = 0,
        IsMouseOver = function(self) return self.hovered end,
        AtBottom = function(self) return self.atBottom end,
        GetFont = function(self) return self.path, self.size, self.flags end,
        SetFont = function(self, path, size, fontFlags)
            self.path, self.size, self.flags = path, size, fontFlags
            self.writes = self.writes + 1
        end,
    }
end

local function tab()
    return {
        hovered = false,
        writes = 0,
        IsMouseOver = function(self) return self.hovered end,
        GetAlpha = function(self) return self.alpha end,
        SetAlpha = function(self, value) self.alpha = value self.writes = self.writes + 1 end,
    }
end

NUM_CHAT_WINDOWS = 2
ChatFrame1, ChatFrame2 = chatFrame(), chatFrame("Fonts\\OTHER.TTF", 18, "THICKOUTLINE")
function FCF_IsChatWindowIndexActive(index)
    local frame = _G["ChatFrame" .. index]
    return frame and frame.active
end
ChatFrame1Tab, ChatFrame2Tab = tab(), tab()

local function tabText()
    return {
        path = "Fonts\\BASE.TTF",
        size = 12,
        flags = "OUTLINE",
        GetFont = function(self) return self.path, self.size, self.flags end,
        SetFont = function(self, path, size, flags)
            self.path, self.size, self.flags = path, size, flags
            return true
        end,
    }
end
local firstTabText, secondTabText = tabText(), tabText()
function ChatFrame1Tab:GetFontString() return firstTabText end
ChatFrame2Tab.Text = secondTabText

local function editBox()
    return {
        alpha = 1,
        focused = false,
        GetAlpha = function(self) return self.alpha end,
        SetAlpha = function(self, value) self.alpha = value end,
        HasFocus = function(self) return self.focused end,
        HookScript = function(self, name, callback) self.hooks = self.hooks or {} self.hooks[name] = callback end,
    }
end
ChatFrame1EditBox, ChatFrame2EditBox = editBox(), editBox()

local unpackValues = unpack or table.unpack
local function button(alpha, mouseEnabled, children)
    return {
        alpha = alpha,
        mouseEnabled = mouseEnabled,
        GetAlpha = function(self) return self.alpha end,
        SetAlpha = function(self, value) self.alpha = value end,
        IsMouseEnabled = function(self) return self.mouseEnabled end,
        EnableMouse = function(self, value) self.mouseEnabled = value end,
        GetChildren = function() return unpackValues(children or {}) end,
    }
end
local scrollChild = button(0.7, true)
local scrollThumb = button(0.9, true)
local leftButtonDown = false
function IsMouseButtonDown(name)
    assert(name == "LeftButton")
    return leftButtonDown
end
local removedFades = {}
function UIFrameFadeRemoveFrame(frame) removedFades[frame] = true end
ChatFrame1ButtonFrame = button(0.8, false, { scrollChild })
ChatFrameMenuButton = button(1, true)
ChatFrameChannelButton = button(0.5, true)
QuickJoinToastButton = button(1, true)
ChatFrameToggleVoiceDeafenButton = button(1, true)
ChatFrameToggleVoiceMuteButton = button(1, true)
ChatFrame2.ScrollBar = button(0.6, true, { scrollThumb })

local addon = { modules = {}, messages = {} }
function addon.RegisterModule(name, module) addon.modules[name] = module end
function addon.Print(message) addon.messages[#addon.messages + 1] = message end
assert(loadfile("src/Modules/ChatTabs.lua"))("SabotonEssentials", addon)

local module = addon.modules.chattabs
module:OnEnable()
assert(ChatFrame1Tab.alpha == 1 and ChatFrame2Tab.alpha == 1, "chat-tab hiding is off by default")
assert(firstTabText.path == "Fonts\\BASE.TTF" and firstTabText.size == 12,
    "font settings preserve the client's defaults")
assert(ChatFrame1.writes == 0 and ChatFrame2.writes == 0, "default settings do not touch chat fonts")
local options = module:GetOptionsSchema().options
assert(options[1].default == false and options[2].default == false
    and options[3].default == "default" and options[4].default == false and options[5].default == 12
    and options[6].default == false)
assert(ChatFrameMenuButton.alpha == 1 and ChatFrameMenuButton.mouseEnabled, "buttons remain unchanged by default")
options[6].set(true)
for _, frame in ipairs({ ChatFrameMenuButton, ChatFrameChannelButton, QuickJoinToastButton,
    ChatFrameToggleVoiceDeafenButton, ChatFrameToggleVoiceMuteButton, ChatFrame1ButtonFrame,
    scrollChild, ChatFrame2.ScrollBar }) do
    assert(frame.alpha == 0 and not frame.mouseEnabled, "chat buttons and their children are hidden and non-interactive")
end
assert(ChatFrame1Tab.alpha == 1 and ChatFrame1EditBox.alpha == 1, "button hiding does not hide tabs or input")
ChatFrameMenuButton.alpha, ChatFrameMenuButton.mouseEnabled = 1, true
ChatFrame2.ScrollToBottomButton = button(0.4, true)
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrameMenuButton.alpha == 0 and not ChatFrameMenuButton.mouseEnabled,
    "client changes do not leave buttons visible or clickable")
assert(ChatFrame2.ScrollToBottomButton.alpha == 0, "late-created chat buttons are hidden")
options[1].set(true)
options[2].set(true)
ChatFrame1.atBottom = false
ChatFrame2.atBottom = false
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame1ButtonFrame.alpha == 1 and scrollChild.alpha == 1 and scrollChild.mouseEnabled,
    "legacy scrolling controls and children become visible and usable while scrolled")
assert(ChatFrame2.ScrollBar.alpha == 1 and ChatFrame2.ScrollBar.mouseEnabled
    and ChatFrame2.ScrollToBottomButton.alpha == 1 and ChatFrame2.ScrollToBottomButton.mouseEnabled,
    "scrollbar and return-to-bottom button become visible and usable while scrolled")
assert(removedFades[ChatFrame2.ScrollBar], "active scrollbar fades are cancelled while scrolled")
assert(ChatFrameMenuButton.alpha == 0 and ChatFrame1Tab.alpha == 0 and ChatFrame1EditBox.alpha == 0,
    "scrolling does not reveal unrelated buttons, tabs or input")
ChatFrame2.atBottom = true
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame2.ScrollBar.alpha == 0 and not ChatFrame2.ScrollBar.mouseEnabled
    and ChatFrame2.ScrollToBottomButton.alpha == 0 and scrollChild.alpha == 1,
    "returning one window to the bottom hides only its scrolling controls")
ChatFrame2.atBottom = false
frames[1].scripts.OnUpdate(frames[1], 0.1)
leftButtonDown = true
ChatFrame1.atBottom, ChatFrame2.atBottom = true, true
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame1ButtonFrame.alpha == 1 and scrollChild.mouseEnabled
    and ChatFrame2.ScrollBar.alpha == 1 and scrollThumb.mouseEnabled,
    "reaching the bottom during a drag preserves legacy and modern scrolling controls for mouse-up")
assert(ChatFrameMenuButton.alpha == 0 and not ChatFrameMenuButton.mouseEnabled,
    "holding the mouse does not reveal unrelated chat buttons")
leftButtonDown = false
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame1ButtonFrame.alpha == 0 and not scrollChild.mouseEnabled
    and ChatFrame2.ScrollBar.alpha == 0 and not scrollThumb.mouseEnabled
    and ChatFrame2.ScrollToBottomButton.alpha == 0,
    "scrolling controls hide on the next poll after release")
leftButtonDown = true
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame2.ScrollBar.alpha == 0 and not scrollThumb.mouseEnabled,
    "pressing the mouse elsewhere does not reveal hidden scrolling controls")
leftButtonDown = false
options[6].set(false)
assert(ChatFrameMenuButton.alpha == 1 and ChatFrameMenuButton.mouseEnabled)
assert(ChatFrameChannelButton.alpha == 0.5 and ChatFrame1ButtonFrame.alpha == 0.8
    and not ChatFrame1ButtonFrame.mouseEnabled and scrollChild.alpha == 0.7 and scrollChild.mouseEnabled
    and ChatFrame2.ScrollBar.alpha == 0.6 and ChatFrame2.ScrollToBottomButton.alpha == 0.4,
    "disabling restores each button's original alpha and mouse state")
ChatFrame1.atBottom = true
options[1].set(false)
options[2].set(false)
ChatFrameMenuButton.alpha = 0.3
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrameMenuButton.alpha == 0.3, "disabled button hiding leaves client changes alone")
assert(ChatFrame1EditBox.alpha == 1 and ChatFrame2EditBox.alpha == 1, "input hiding is off by default")
options[2].set(true)
assert(ChatFrame1EditBox.alpha == 0 and ChatFrame2EditBox.alpha == 0, "inactive input boxes hide when enabled")
ChatFrame1EditBox.focused = true
ChatFrame1EditBox.hooks.OnEditFocusGained()
assert(ChatFrame1EditBox.alpha == 1 and ChatFrame2EditBox.alpha == 0, "focused input remains visible")
ChatFrame1EditBox.focused = false
ChatFrame1EditBox.hooks.OnEditFocusLost()
assert(ChatFrame1EditBox.alpha == 0, "input hides when typing ends")
options[2].set(false)
assert(ChatFrame1EditBox.alpha == 1 and ChatFrame2EditBox.alpha == 1, "disabling input hiding restores alpha")
NUM_CHAT_WINDOWS = 3
ChatFrame3EditBox = editBox()
ChatFrame3EditBox.alpha = 0.25
frames[1].scripts.OnUpdate(frames[1], 0.1)
ChatFrame3EditBox.focused = true
ChatFrame3EditBox.hooks.OnEditFocusGained()
assert(ChatFrame3EditBox.alpha == 1 and removedFades[ChatFrame3EditBox],
    "focused input is fully visible even when its original alpha was faded")
ChatFrame3EditBox.alpha = 0.3
frames[1].scripts.OnUpdate(frames[1], 0.1)
assert(ChatFrame3EditBox.alpha == 1, "client fades cannot leave focused typing faded")
options[2].set(true)
assert(ChatFrame3EditBox.alpha == 1, "hiding inactive input does not fade focused typing")
ChatFrame3EditBox.focused = false
ChatFrame3EditBox.hooks.OnEditFocusLost()
assert(ChatFrame3EditBox.alpha == 0, "input hiding still applies after focus is lost")
options[2].set(false)
assert(ChatFrame3EditBox.alpha == 0.25, "disabling input hiding restores the original alpha")
NUM_CHAT_WINDOWS, ChatFrame3EditBox = 2, nil
options[1].set(true)
assert(ChatFrame1Tab.alpha == 0 and ChatFrame2Tab.alpha == 0, "enabling the option hides tabs")
local driver = frames[1]

ChatFrame1Tab:SetAlpha(1)
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 0, "external alpha changes cannot leave an unhovered tab visible")
local writes = ChatFrame1Tab.writes
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.writes == writes, "unchanged tab alpha is not repeatedly written")

ChatFrame1.hovered = true
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 1 and ChatFrame2Tab.alpha == 0, "hovering one window shows only its tab")
ChatFrame1Tab:SetAlpha(0.3)
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 1, "external alpha changes cannot leave a hovered tab faded")

ChatFrame1.hovered, ChatFrame1Tab.hovered = false, true
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 1, "hovering the tab keeps it visible")

ChatFrame1Tab.hovered = false
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 0, "tabs hide after leaving the window")

options[1].set(false)
assert(ChatFrame1Tab.alpha == 1 and ChatFrame2Tab.alpha == 1, "disabling the feature shows all tabs")
ChatFrame1Tab:SetAlpha(0.6)
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1Tab.alpha == 0.6, "disabled tab hiding does not override client alpha changes")
module:HandleCommand("toggle")
assert(ChatFrame1Tab.alpha == 0 and ChatFrame2Tab.alpha == 0, "slash toggle enables hiding without cursor")
module:HandleCommand("STATUS")
assert(addon.messages[#addon.messages]:find("enabled", 1, true), "status reports the setting")
local messagesBeforeFontChange = #addon.messages
options[3].set("arial")
assert(#addon.messages == messagesBeforeFontChange, "a successful SetFont with no return value must not report failure")
assert(ChatFrame1.path == "Fonts\\ARIALN.TTF" and ChatFrame1.size == 14 and ChatFrame1.flags == "OUTLINE")
assert(ChatFrame2.path == "Fonts\\ARIALN.TTF" and ChatFrame2.size == 18 and ChatFrame2.flags == "THICKOUTLINE",
    "font choice changes chat messages without changing per-window sizes or flags")
ChatFrame1.size = 12
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1.size == 12, "a custom font does not override client size changes when custom size is disabled")
options[5].set(16)
assert(ChatFrame1.size == 12, "size changes stay inactive until opted in")
options[4].set(true)
assert(ChatFrame1.size == 16 and ChatFrame2.size == 16, "custom size applies to all chat windows")
options[4].set(false)
assert(ChatFrame1.size == 12 and ChatFrame2.size == 18 and ChatFrame1.path == "Fonts\\ARIALN.TTF",
    "disabling size restores the latest client sizes without disabling the custom font")
ChatFrame1.size = 13
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1.size == 13, "client size changes remain effective after disabling the size override")
options[4].set(true)
assert(ChatFrame1.size == 16, "size override can be enabled again")
assert(firstTabText.path == "Fonts\\BASE.TTF" and firstTabText.size == 12 and secondTabText.size == 12,
    "message settings do not alter tab labels")
options[3].set("default")
assert(ChatFrame1.path == "Fonts\\CHAT.TTF" and ChatFrame1.size == 16 and ChatFrame2.path == "Fonts\\OTHER.TTF",
    "default font choice restores the client's face while retaining selected size")

NUM_CHAT_WINDOWS = 3
ChatFrame3 = chatFrame("Fonts\\THIRD.TTF", 11)
ChatFrame3Tab = tab()
ChatFrame3.active = false
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame3.size == 11 and ChatFrame3.writes == 0, "unused chat frames are not modified")
ChatFrame3.active = true
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame3.size == 16 and ChatFrame3.path == "Fonts\\THIRD.TTF",
    "late-created chat windows receive the selected size")
ChatFrame3.active = false
options[4].set(false)
assert(ChatFrame1.size == 13 and ChatFrame2.size == 18 and ChatFrame3.size == 16,
    "disabling restores active windows without touching inactive frames")
FCF_IsChatWindowIndexActive = nil
function GetChatWindowInfo(index)
    local frame = _G["ChatFrame" .. index]
    return nil, nil, nil, nil, nil, nil, frame.active, nil, false
end
ChatFrame3.active = true
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame3.size == 11, "a window restored after becoming active uses its original size")
ChatFrame1.size = 17
driver.scripts.OnUpdate(driver, 0.1)
assert(ChatFrame1.size == 17, "client font changes remain intact with overrides disabled")
options[3].set("invalid")
assert(options[3].get() == "default" and addon.messages[#addon.messages]:find("unknown chat message font", 1, true))
module:HandleCommand("size 20")
assert(ChatFrame1.size == 20 and options[4].get(), "slash command enables custom size")
module:HandleCommand("size default")
assert(ChatFrame1.size == 17 and not options[4].get(), "slash command restores original sizes")
module:HandleCommand("font morpheus")
assert(ChatFrame1.path == "Fonts\\MORPHEUS.TTF", "slash font command changes chat messages")
module:HandleCommand("font default")
function ChatFrame1:SetFont() end
options[4].set(true)
assert(addon.messages[#addon.messages]:find("could not apply", 1, true), "rejected font changes are reported")
local count = #addon.messages
driver.scripts.OnUpdate(driver, 0.1)
assert(#addon.messages == count, "repeated font failures do not spam chat")

local secretFocus = {}
function issecretvalue(value) return value == secretFocus end
CHAT_GUILD_DISCORD_GET = "[Guild Discord] %s: "
local discord = options[7]
assert(discord.default == "" and discord.get() == "")
assert(CHAT_GUILD_DISCORD_GET == "[Guild Discord] %s: ", "default leaves the format unchanged")
assert(discord.set("GD") and CHAT_GUILD_DISCORD_GET == "[GD] %s: ")
assert(string.format(CHAT_GUILD_DISCORD_GET, "Player") == "[GD] Player: ")
assert(discord.set("Discord") and CHAT_GUILD_DISCORD_GET == "[Discord] %s: ")
assert(not discord.set("bad%name") and discord.get() == "Discord", "format specifiers are rejected")
assert(not discord.set("bad|name") and discord.get() == "Discord", "chat markup is rejected")
assert(discord.set("") and CHAT_GUILD_DISCORD_GET == "[Guild Discord] %s: ", "clearing restores the original")
module:HandleCommand("discord My Guild")
assert(CHAT_GUILD_DISCORD_GET == "[My Guild] %s: " and discord.get() == "My Guild")
module:HandleCommand("discord default")
assert(CHAT_GUILD_DISCORD_GET == "[Guild Discord] %s: " and discord.get() == "")
CHAT_GUILD_DISCORD_GET = "unexpected format"
assert(not discord.set("GD") and CHAT_GUILD_DISCORD_GET == "unexpected format",
    "unrecognized formats are reported and left unchanged")
CHAT_GUILD_DISCORD_GET = secretFocus
assert(not discord.set("GD") and CHAT_GUILD_DISCORD_GET == secretFocus,
    "restricted formats are reported and left unchanged")
CHAT_GUILD_DISCORD_GET = "[Guild Discord] %s: "
assert(discord.set("GD"))
CHAT_GUILD_DISCORD_GET = "[Other] %s: "
assert(not discord.set("") and CHAT_GUILD_DISCORD_GET == "[Other] %s: ",
    "restoration does not overwrite another addon's change")
CHAT_GUILD_DISCORD_GET = "[Guild Discord] %s: "
assert(discord.set("GD"))
ChatFrame1EditBox.focused = secretFocus
options[2].set(true)
assert(ChatFrame1EditBox.alpha == 1 and addon.messages[#addon.messages]:find("focus is secret", 1, true),
    "secret focus keeps the input visible and reports the limitation")
count = #addon.messages
driver.scripts.OnUpdate(driver, 0.1)
assert(#addon.messages == count, "secret focus warnings must not repeat")
ChatFrame1EditBox.HasFocus = function() error("disabled module queried focus") end
module:OnDisable()
assert(CHAT_GUILD_DISCORD_GET == "[Guild Discord] %s: ", "disabling restores the original format")
assert(not driver.scripts.OnUpdate, "disabling the module removes its polling script")
ChatFrame1EditBox.alpha = 0.4
ChatFrame1EditBox.hooks.OnEditFocusGained()
ChatFrame1EditBox.hooks.OnEditFocusLost()
assert(ChatFrame1EditBox.alpha == 0.4, "disabled focus hooks leave the edit box alone")
options[2].set(false)
options[1].set(false)
assert(ChatFrame1EditBox.alpha == 0.4, "settings changes do not restart a disabled module")

print("Chat tab tests passed")
