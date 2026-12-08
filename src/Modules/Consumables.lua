local _, addon = ...

local Module = {}
local enabled, locked, visibility, confirmation, hideUnavailable, hideBattlegrounds = true, true, "group", "flasks", false, true
local instanceVisibility = "always"
local position, frame, events, ticker, positionPending
local buttons, selected, reported = {}, {}, {}
local pendingLayout = false

local items = {
    { key = "giants", label = "Elixir of Greater Strength", item = 9206, aura = 11405, section = "Offensive" },
    { key = "mongoose", label = "Elixir of the Mongoose", item = 13452, aura = 17538, section = "Offensive" },
    { key = "agility", label = "Elixir of Greater Agility", item = 9187, aura = 11334, section = "Offensive" },
    { key = "intellect", label = "Elixir of Greater Intellect", item = 9179, aura = 11396, section = "Offensive" },
    { key = "sages", label = "Elixir of the Sages", item = 13447, aura = 17535, section = "Offensive" },
    { key = "bruteforce", label = "Elixir of Brute Force", item = 13453, aura = 17537, section = "Offensive" },
    { key = "arcane", label = "Greater Arcane Elixir", item = 13454, aura = 17539, section = "Offensive" },
    { key = "firepower", label = "Elixir of Holy Power", item = 21546, aura = 1310077, section = "Offensive" },
    { key = "shadowpower", label = "Elixir of Shadow Power", item = 9264, aura = 11474, section = "Offensive" },
    { key = "frostpower", label = "Elixir of Frost Power", item = 17708, aura = 21920, section = "Offensive" },
    { key = "firewater", label = "Winterfall Firewater", item = 12820, aura = 17038, section = "Offensive", sharedEffect = true },
    { key = "juju_power", label = "Juju Power", item = 12451, aura = 16323, section = "Offensive" },
    { key = "juju_might", label = "Juju Might", item = 12460, aura = 16329, section = "Offensive" },
    { key = "fortitude", label = "Elixir of Lesser Fortitude", item = 3825, aura = 3593, section = "Defensive" },
    { key = "defense", label = "Elixir of Greater Defense", item = 13445, aura = 11348, section = "Defensive" },
    { key = "titans", label = "Flask of the Titans", item = 13510, aura = 17626, section = "Defensive", flask = true },
    { key = "wisdom", label = "Flask of Distilled Wisdom", item = 13511, aura = 17627, section = "Defensive", flask = true },
    { key = "supreme", label = "Flask of Supreme Power", item = 13512, aura = 17628, section = "Defensive", flask = true },
    { key = "chromatic", label = "Flask of Chromatic Resistance", item = 13513, aura = 17629, section = "Defensive", flask = true },
    { key = "fire_protection", label = "Greater Fire Protection Potion", item = 13457, aura = 17543, section = "Defensive", protection = "Fire" },
    { key = "nature_protection", label = "Greater Nature Protection Potion", item = 13458, aura = 17546, section = "Defensive", protection = "Nature" },
    { key = "frost_protection", label = "Greater Frost Protection Potion", item = 13456, aura = 17544, section = "Defensive", protection = "Frost" },
    { key = "arcane_protection", label = "Greater Arcane Protection Potion", item = 13461, aura = 17549, section = "Defensive", protection = "Arcane" },
    { key = "shadow_protection", label = "Greater Shadow Protection Potion", item = 13459, aura = 17548, section = "Defensive", protection = "Shadow" },
    { key = "mageblood", label = "Mageblood Elixir", item = 20007, aura = 24363, section = "Utility" },
    { key = "chili", label = "Dragonbreath Chili", item = 12217, aura = 15852, section = "Utility" },
    { key = "squid", label = "Grilled Squid", item = 13928, aura = 1249523, section = "Utility" },
    { key = "dumplings", label = "Smoked Desert Dumplings", item = 20452, aura = 1248422, section = "Utility", sharedEffect = true },
    { key = "mainhand", label = "Main-hand temporary enchant", hand = "main", section = "Utility" },
    { key = "offhand", label = "Off-hand temporary enchant", hand = "off", section = "Utility" },
    { key = "cunning", label = "Elixir of Cunning", item = 250328, aura = 1250918, section = "Offensive" },
    { key = "ferocity", label = "Elixir of Ferocity", item = 250350, aura = 1250985, section = "Offensive" },
    { key = "greater_spirit", label = "Elixir of Greater Spirit", item = 250347, aura = 1250979, section = "Offensive" },
    { key = "nature_power", label = "Elixir of Nature Power", item = 250343, aura = 1250972, section = "Offensive" },
    { key = "new_sages", label = "Elixir of Sages", item = 250338, aura = 1250941, section = "Offensive" },
    { key = "grizzly", label = "Elixir of the Grizzly", item = 250351, aura = 1250986, section = "Offensive" },
    { key = "owl", label = "Elixir of the Owl", item = 250337, aura = 1250940, section = "Offensive" },
    { key = "whale", label = "Elixir of the Whale", item = 250348, aura = 1250981, section = "Offensive" },
    { key = "cleric", label = "Greater Cleric's Elixir", item = 250333, aura = 1250926, section = "Offensive" },
    { key = "distilled_firewater", label = "Distilled Firewater", item = 246948, aura = 17038, section = "Offensive", sharedEffect = true },
    { key = "beast_slaying", label = "Potion of Beast Slaying", item = 250955, aura = 1252559, section = "Offensive" },
    { key = "elemental_purging", label = "Potion of Elemental Purging", item = 250954, aura = 1252558, section = "Offensive" },
    { key = "major_frenzy", label = "Major Frenzy Potion", item = 250943, aura = 1251940, section = "Offensive" },
    { key = "major_spellblasting", label = "Major Spellblasting Potion", item = 250937, aura = 1251932, section = "Offensive" },
    { key = "major_menders", label = "Major Mender's Potion", item = 250949, aura = 1251948, section = "Offensive" },
    { key = "mighty_rage", label = "Mighty Rage Potion", item = 13442, aura = 17528, section = "Offensive" },
    { key = "greater_fortitude", label = "Elixir of Greater Fortitude", item = 250335, aura = 1250931, section = "Defensive" },
    { key = "phalanx", label = "Elixir of the Phalanx", item = 250329, aura = 1250920, section = "Defensive" },
    { key = "gift_arthas", label = "Gift of Arthas", item = 9088, aura = 11371, section = "Defensive" },
    { key = "natural_accuracy", label = "Flask of Natural Accuracy", item = 274273, aura = 1293740, section = "Defensive", flask = true },
    { key = "natural_aggression", label = "Flask of Natural Aggression", item = 274274, aura = 1293741, section = "Defensive", flask = true },
    { key = "natural_precision", label = "Flask of Natural Precision", item = 274275, aura = 1293742, section = "Defensive", flask = true },
    { key = "natural_swiftness", label = "Flask of Natural Swiftness", item = 274276, aura = 1293743, section = "Defensive", flask = true },
    { key = "holy_protection", label = "Greater Holy Protection Potion", item = 13460, aura = 17545, section = "Defensive", protection = "Holy" },
    { key = "stoneshield", label = "Greater Stoneshield Potion", item = 13455, aura = 17540, section = "Defensive" },
    { key = "magic_resistance", label = "Magic Resistance Potion", item = 9036, aura = 11364, section = "Defensive" },
    { key = "free_action", label = "Free Action Potion", item = 5634, aura = 6615, section = "Defensive" },
    { key = "greater_mageblood", label = "Greater Mageblood Elixir", item = 250341, aura = 1250948, section = "Utility" },
    { key = "wicked_regeneration", label = "Elixir of Wicked Regeneration", item = 250336, aura = 1250932, section = "Utility" },
    { key = "trolls_blood", label = "Major Troll's Blood Elixir", item = 20004, aura = 24361, section = "Utility" },
    { key = "predatory_senses", label = "Potion of Predatory Senses", item = 250327, aura = 1250889, section = "Utility" },
    { key = "poached_salmon", label = "Poached Sunscale Salmon", item = 13932, aura = 1249519, section = "Utility", sharedEffect = true },
    { key = "mightfish", label = "Mightfish Steak", item = 13934, aura = 1249519, section = "Utility", sharedEffect = true },
    { key = "nightfin", label = "Nightfin Soup", item = 13931, aura = 1249520, section = "Utility", sharedEffect = true },
    { key = "baked_salmon", label = "Baked Salmon", item = 13935, aura = 1249520, section = "Utility", sharedEffect = true },
    { key = "sunny_tea", label = "Sunny Tea", item = 249869, aura = 1249927, section = "Utility", sharedEffect = true },
    { key = "sages_tea", label = "Sage's Tea", item = 249870, aura = 1249927, section = "Utility", sharedEffect = true },
    { key = "spider_sausage", label = "Spider Sausage", item = 17222, aura = 1248406, section = "Utility", sharedEffect = true },
    { key = "turtle_stew", label = "Savory Turtle Stew", item = 250068, aura = 1248406, section = "Utility", sharedEffect = true },
    { key = "goldthorn_tea", label = "Goldthorn Tea", item = 10841, aura = 1249907, section = "Utility" },
    { key = "redgill", label = "Filet of Redgill", item = 13930, aura = 1249521, section = "Utility", sharedEffect = true },
    { key = "halibut", label = "Spinefin Halibut", item = 8957, aura = 1249521, section = "Utility", sharedEffect = true },
    { key = "stag_sliders", label = "Savory Stag Sliders", item = 250065, aura = 1248422, section = "Utility", sharedEffect = true },
    { key = "stag_steak", label = "Steaming Stag Steak", item = 250071, aura = 1248422, section = "Utility", sharedEffect = true },
    { key = "wolf_steak", label = "Tender Wolf Steak", item = 18045, aura = 1248420, section = "Utility", sharedEffect = true },
    { key = "swiftstrike", label = "Swiftstrike Steak", item = 250072, aura = 1248420, section = "Utility", sharedEffect = true },
    { key = "rouladen", label = "Raptor Rouladen", item = 250076, aura = 1248421, section = "Utility", sharedEffect = true },
    { key = "pulled_raptor", label = "Prehistoric Pulled Raptor", item = 250075, aura = 1248421, section = "Utility", sharedEffect = true },
    { key = "spicy_smoothie", label = "Spicy Smoothie", item = 249875, aura = 1249926, section = "Utility", sharedEffect = true },
    { key = "wicked_smoothie", label = "Wicked Smoothie", item = 249876, aura = 1249926, section = "Utility", sharedEffect = true },
    { key = "rumsey_rum", label = "Rumsey Rum", item = 17048, aura = 20875, section = "Utility" },
    { key = "rumsey_light", label = "Rumsey Rum Light", item = 20709, aura = 25037, section = "Utility" },
    { key = "rumsey_dark", label = "Rumsey Rum Dark", item = 21114, aura = 25722, section = "Utility" },
    { key = "rumsey_black", label = "Rumsey Rum Black Label", item = 21151, aura = 25804, section = "Utility" },
    { key = "gordok_grog", label = "Gordok Green Grog", item = 18269, aura = 22789, section = "Utility" },
}

local weaponChoices = {
    { value = "20749", label = "Brilliant Wizard Oil" },
    { value = "20748", label = "Brilliant Mana Oil" },
    { value = "20750", label = "Wizard Oil" },
    { value = "12404", label = "Dense Sharpening Stone" },
    { value = "12643", label = "Dense Weightstone" },
    { value = "18262", label = "Elemental Sharpening Stone" },
    { value = "23123", label = "Blessed Wizard Oil" },
    { value = "23122", label = "Consecrated Sharpening Stone" },
    { value = "3829", label = "Frost Oil" },
    { value = "3824", label = "Shadow Oil" },
}
local weaponItems = { main = "20749", off = "20749" }
local visibilityChoices = {
    { value = "always", label = "Always" },
    { value = "group", label = "Party or raid" },
    { value = "raid", label = "Raid only" },
}
local instanceVisibilityChoices = {
    { value = "always", label = "Always" },
    { value = "instances", label = "Only in instances" },
}
local confirmationChoices = {
    { value = "never", label = "Never" },
    { value = "flasks", label = "For flasks" },
    { value = "all", label = "For all consumables" },
}

local categoryKeys = {
    Drinks = { rumsey_rum = true, rumsey_light = true, rumsey_dark = true, rumsey_black = true, gordok_grog = true },
    Elixirs = {
        giants = true, mongoose = true, agility = true, intellect = true, sages = true, bruteforce = true,
        arcane = true, firepower = true, shadowpower = true, frostpower = true, fortitude = true, defense = true,
        mageblood = true, cunning = true, ferocity = true, greater_spirit = true, nature_power = true,
        new_sages = true, grizzly = true, owl = true, whale = true, cleric = true, greater_fortitude = true,
        phalanx = true, gift_arthas = true, greater_mageblood = true, wicked_regeneration = true, trolls_blood = true,
    },
    Food = {
        chili = true, squid = true, dumplings = true, poached_salmon = true, mightfish = true, nightfin = true,
        baked_salmon = true, sunny_tea = true, sages_tea = true, spider_sausage = true, turtle_stew = true,
        goldthorn_tea = true, redgill = true, halibut = true, stag_sliders = true, stag_steak = true,
        wolf_steak = true, swiftstrike = true, rouladen = true, pulled_raptor = true, spicy_smoothie = true,
        wicked_smoothie = true,
    },
    Potions = {
        beast_slaying = true, elemental_purging = true, major_frenzy = true, major_spellblasting = true,
        major_menders = true, mighty_rage = true, stoneshield = true, magic_resistance = true,
        free_action = true, predatory_senses = true,
    },
}

local function secret(value)
    return (issecretvalue and issecretvalue(value)) or (issecrettable and issecrettable(value))
end

local function notify(message)
    if not reported[message] then
        reported[message] = true
        addon.Print("Consumables: " .. message .. ".")
    end
end

local function combat()
    if type(InCombatLockdown) ~= "function" then return true end
    local ok, value = pcall(InCombatLockdown)
    return not ok or secret(value) or (value ~= false and value ~= nil)
end

local function read(fn, label, ...)
    if type(fn) ~= "function" then notify(label .. " unavailable") return nil, false end
    local ok, value = pcall(fn, ...)
    if not ok then notify(label .. " failed") return nil, false end
    if secret(value) then return nil, false end
    return value, true
end

local function itemID(entry)
    return entry.item or tonumber(weaponItems[entry.hand])
end

local function itemCount(id)
    local count, readable = read(C_Item and C_Item.GetItemCount, "item count", id)
    if readable and (type(count) ~= "number" or count ~= count or count < 0 or count == math.huge) then
        notify("item count returned an invalid value")
        return nil, false
    end
    return count, readable
end

local function category(entry)
    if entry.flask then return "Flasks" end
    if entry.hand then return "Weapons" end
    if entry.protection then return "Potions" end
    for name, keys in pairs(categoryKeys) do
        if keys[entry.key] then return name end
    end
    return "Other"
end

local barItems = {}
for _, name in ipairs({ "Flasks", "Elixirs", "Other", "Weapons", "Food", "Drinks", "Potions" }) do
    for _, entry in ipairs(items) do
        if category(entry) == name then barItems[#barItems + 1] = entry end
    end
end

local function itemLabel(entry)
    if not entry.hand then return entry.label end
    for _, choice in ipairs(weaponChoices) do
        if choice.value == weaponItems[entry.hand] then
            return (entry.hand == "main" and "Main hand: " or "Off hand: ") .. choice.label
        end
    end
    return entry.label
end

local function auraState(entry, now)
    local aura, readable = read(C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID, "buff lookup", entry.aura)
    if not readable then return "unknown" end
    if aura == nil then return combat() and "unknown" or "missing" end
    if type(aura) ~= "table" then return "unknown" end
    local expires = aura.expirationTime
    if secret(expires) or type(expires) ~= "number" or expires ~= expires or math.abs(expires) == math.huge then return "unknown" end
    if expires == 0 then return "active" end
    if expires > now then return "active", expires - now end
    return combat() and "unknown" or "missing"
end

local function weaponState(hand)
    local api = C_Item and C_Item.GetWeaponEnchantInfo
    local slots, types = Enum and Enum.WeaponSlot, Enum and Enum.ItemEnchantType
    if type(api) == "function" and slots and types then
        local slot = hand == "main" and slots.MainHand or slots.OffHand
        if slot == nil or types.Temporary == nil or types.Imbue == nil then return "unknown" end
        local list, readable = read(api, "weapon enchant lookup", slot)
        if not readable or type(list) ~= "table" then return "unknown" end
        local best
        for _, entry in ipairs(list) do
            if secret(entry) or type(entry) ~= "table" then return "unknown" end
            local has, kind, remaining = entry.hasEnchant, entry.enchantType, entry.timeLeft
            if secret(has) or secret(kind) or secret(remaining) then return "unknown" end
            if has ~= true and has ~= false then return "unknown" end
            if has and kind == nil then return "unknown" end
            if has and (kind == types.Temporary or kind == types.Imbue) then
                if type(remaining) ~= "number" or remaining ~= remaining or remaining < 0 or remaining == math.huge then return "unknown" end
                best = math.max(best or 0, remaining / 1000)
            end
        end
        if best then return "active", best end
        return combat() and "unknown" or "missing"
    end
    if type(GetWeaponEnchantInfo) ~= "function" then notify("weapon enchant lookup unavailable") return "unknown" end
    local ok, hasMain, mainTime, _, _, hasOff, offTime = pcall(GetWeaponEnchantInfo)
    if not ok then notify("weapon enchant lookup failed") return "unknown" end
    local has, remaining
    if hand == "main" then has, remaining = hasMain, mainTime else has, remaining = hasOff, offTime end
    if secret(has) or secret(remaining) then return "unknown" end
    if has == false or has == nil or has == 0 then return combat() and "unknown" or "missing" end
    if has ~= true and has ~= 1 then return "unknown" end
    if type(remaining) ~= "number" or remaining ~= remaining or remaining < 0 or remaining == math.huge then return "unknown" end
    return "active", remaining / 1000
end

local function shouldDisplay(entry, now)
    if not enabled or not selected[entry.key] then return false end
    if not hideUnavailable then return true end
    local count, readable = itemCount(itemID(entry))
    if not readable or count > 0 then return true end
    local state
    if entry.hand then state = weaponState(entry.hand) else state = auraState(entry, now) end
    return state ~= "missing"
end

local function formatTime(seconds)
    if not seconds then return "" end
    seconds = math.max(0, math.ceil(seconds))
    if seconds >= 3600 then return string.format("%dh", math.ceil(seconds / 3600)) end
    if seconds >= 60 then return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60) end
    return tostring(seconds)
end

local function showForGroup()
    if visibility == "always" then return true end
    local raid, readable = read(IsInRaid, "raid status")
    if not readable then return false end
    if raid == true then return true end
    if visibility == "raid" then return false end
    local group, groupReadable = read(IsInGroup, "group status")
    return groupReadable and group == true
end

local function showForInstance()
    if instanceVisibility == "always" then return true end
    local inside, readable = read(IsInInstance, "instance status")
    if not readable or type(inside) ~= "boolean" then
        notify("instance status unavailable; bar hidden")
        return false
    end
    return inside
end

local function inBattleground()
    if type(IsInInstance) ~= "function" then
        notify("battleground status unavailable; bar visibility may be incorrect")
        return false
    end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or secret(inside) or secret(kind) or type(inside) ~= "boolean"
        or (inside and type(kind) ~= "string") then
        notify("battleground status unavailable; bar visibility may be incorrect")
        return false
    end
    return inside and kind == "pvp"
end

local function updateButton(button, now)
    local entry = button.entry
    local state, remaining
    if entry.hand then state, remaining = weaponState(entry.hand) else state, remaining = auraState(entry, now) end
    local count, readable = itemCount(button.itemID)
    local icon = C_Item and C_Item.GetItemIconByID
    local texture = read(icon, "item icon", button.itemID)
    button.icon:SetTexture(texture or 134400)
    button.icon:SetAlpha(state == "active" and 0.5 or 1)
    button.icon:SetDesaturated(readable and count == 0)
    if state == "active" then
        button.border:SetVertexColor(0.35, 0.85, 0.35, 1)
    elseif state == "unknown" then
        button.border:SetVertexColor(0.5, 0.7, 1, 1)
    elseif readable and count == 0 then
        button.border:SetVertexColor(1, 0.15, 0.15, 1)
    else
        button.border:SetVertexColor(1, 0.85, 0.15, 1)
    end
    button.timer:SetText(state == "unknown" and "?" or formatTime(remaining))
    button.count:SetText(readable and tostring(count) or "?")
    button.state = state
end

local function render(now)
    if not frame or not enabled then return end
    for _, button in pairs(buttons) do
        if button.active then updateButton(button, now) end
    end
end

local layout
local function update()
    if not enabled then return end
    local now = GetTime()
    if hideUnavailable and not combat() then
        for _, entry in ipairs(items) do
            local button = buttons[entry.key]
            if shouldDisplay(entry, now) ~= (button and button.active == true or false) then
                layout()
                return
            end
        end
    end
    render(now)
end

local function makeButton(entry)
    local button = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
    button.entry = entry
    button:SetSize(38, 38)
    button:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "item")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints()
    button.border = button:CreateTexture(nil, "OVERLAY")
    button.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    button.border:SetBlendMode("ADD")
    button.border:SetPoint("CENTER")
    button.border:SetSize(62, 62)
    button.timer = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.timer:SetPoint("CENTER")
    button.count = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.count:SetPoint("BOTTOMRIGHT", -1, 1)
    button.confirm = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.confirm:SetPoint("TOP", 0, -1)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.label:SetPoint("TOP", button, "BOTTOM", 0, -1)
    button.label:SetText(entry.protection or (entry.hand == "main" and "MH" or entry.hand == "off" and "OH") or "")
    button:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink("item:" .. self.itemID)
        if entry.hand then
            GameTooltip:AddLine("Any temporary enchant or imbue on this hand counts as active.", 1, 1, 1, true)
            GameTooltip:AddLine("Click, then select the weapon to apply the item.", 1, 0.82, 0, true)
        else
            GameTooltip:AddLine("Click to use. Buff: " .. (self.state or "unknown") .. ".", 1, 1, 1, true)
            if entry.sharedEffect then
                GameTooltip:AddLine("Several items share this buff ID, sometimes with different strengths; the specific item cannot be identified.", 1, 0.82, 0, true)
            end
        end
        if self:GetAttribute("confirmRequired") then
            GameTooltip:AddLine("Click twice to use; moving away cancels confirmation.", 1, 0.82, 0, true)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    button:SetScript("OnAttributeChanged", function(self, name, value)
        if name == "confirmArmed" then self.confirm:SetText(value and "Confirm" or "") end
    end)
    SecureHandlerWrapScript(button, "OnClick", button, [[
        if button == "LeftButton" and not down and self:GetAttribute("confirmRequired") then
            if self:GetAttribute("confirmArmed") then
                self:SetAttribute("confirmArmed", false)
                self:SetAttribute("type1", "item")
            else
                self:SetAttribute("confirmArmed", true)
                self:SetAttribute("type1", "")
            end
            return nil, true
        end
    ]], [[
        self:SetAttribute("type1", "")
    ]])
    local cancelConfirmation = [[
        self:SetAttribute("confirmArmed", false)
    ]]
    SecureHandlerWrapScript(button, "OnLeave", button, cancelConfirmation)
    SecureHandlerWrapScript(button, "OnHide", button, cancelConfirmation)
    buttons[entry.key] = button
    return button
end

local function initialize()
    if frame then return end
    frame = CreateFrame("Frame", "SabotonConsumablesFrame", UIParent)
    Module.frame = frame
    frame:SetPoint("CENTER", UIParent, "CENTER", position and position.x or 0, position and position.y or -160)
    local handle = CreateFrame("Frame", nil, frame)
    handle:SetHeight(16)
    handle:SetPoint("BOTTOMLEFT", frame, "TOPLEFT")
    handle:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT")
    local text = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")
    text:SetText("Consumables (drag)")
    frame.handle = handle
    addon.TimerBars.MakeMovable(frame, function() return locked end,
        function(x, y) position = { x = x, y = y } end, handle)
end

layout = function()
    if combat() then
        pendingLayout = true
        notify("bar layout and item changes wait until combat ends")
        return
    end
    pendingLayout = false
    local total, normalTotal, displayed, now = 0, 0, {}, GetTime()
    for _, entry in ipairs(items) do
        if shouldDisplay(entry, now) then
            displayed[entry.key] = true
            total = total + 1
            if not entry.protection then normalTotal = normalTotal + 1 end
        end
    end
    if not frame and enabled and (total > 0 or not locked) then initialize() end
    if not frame then return end
    if positionPending and position then
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", position.x, position.y)
        positionPending = false
    end
    local normal, protection = 0, 0
    for _, entry in ipairs(barItems) do
        local button = buttons[entry.key]
        if displayed[entry.key] then
            button = button or makeButton(entry)
            button.itemID = itemID(entry)
            button:SetAttribute("item", "item:" .. button.itemID)
            local needsConfirmation = confirmation == "all" or (confirmation == "flasks" and entry.flask)
            button:SetAttribute("confirmRequired", needsConfirmation and true or false)
            button:SetAttribute("confirmArmed", false)
            button:SetAttribute("type1", needsConfirmation and "" or "item")
            button.active = true
            button:ClearAllPoints()
            local index
            if entry.protection then index = protection protection = protection + 1
            else index = normal normal = normal + 1 end
            local row = math.floor(index / 12)
            local offset = entry.protection and (math.ceil(normalTotal / 12) * 55) or 0
            button:SetPoint("TOPLEFT", frame, "TOPLEFT", (index % 12) * 42, -row * 55 - offset)
            button:Show()
        elseif button then button.active = false button:Hide() end
    end
    local rows = math.ceil(normal / 12) + math.ceil(protection / 12)
    frame:SetSize(math.max(1, math.min(12, math.max(normal, protection))) * 42, math.max(1, rows) * 55)
    addon.TimerBars.RefreshMovable(frame.handle)
    frame.handle:SetShown(not locked)
    frame:SetShown(enabled and (total > 0 or not locked) and (not hideBattlegrounds or not inBattleground())
        and (not locked or (showForGroup() and showForInstance())))
    render(now)
end

local function refreshRuntime()
    if enabled and not ticker then
        ticker = C_Timer.NewTicker(1, update)
    elseif not enabled and ticker then
        ticker:Cancel()
        ticker = nil
    end
    layout()
end

function Module:OnEnable()
    events = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED",
        "PLAYER_REGEN_DISABLED", "UNIT_AURA", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }) do
        if not pcall(events.RegisterEvent, events, event) then notify("could not register " .. event) end
    end
    events:SetScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_REGEN_ENABLED" or event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD"
            or event == "ZONE_CHANGED_NEW_AREA" then
            layout()
        elseif event ~= "UNIT_AURA" or (not secret(unit) and unit == "player") then
            update()
        end
        if event == "BAG_UPDATE_DELAYED" and Module.editor and Module.editor:IsShown() then
            Module.editor:Refresh()
        end
    end)
end

function Module:FinishRestore()
    refreshRuntime()
end

local function setSelection(entry, value)
    if type(value) ~= "boolean" then notify("invalid consumable selection") return end
    selected[entry.key] = value
    layout()
    if Module.editor and Module.editor:IsShown() then Module.editor:Refresh() end
end

function Module:GetOptionsSchema()
    local options = {
        { type = "checkbox", key = "enabled", label = "Show consumables bar", section = "General", default = true,
          get = function() return enabled end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid display setting") return end
              enabled = v refreshRuntime()
          end },
        { type = "dropdown", key = "visibility", label = "Show bar when", section = "General",
          default = "group", choices = visibilityChoices, allowWhenDisabled = true,
          get = function() return visibility end, set = function(v)
              for _, choice in ipairs(visibilityChoices) do
                  if v == choice.value then visibility = v layout() return end
              end
              notify("invalid visibility mode")
          end },
        { type = "dropdown", key = "instanceVisibility", label = "Show bar by location", section = "General",
          default = "always", choices = instanceVisibilityChoices, allowWhenDisabled = true,
          get = function() return instanceVisibility end, set = function(v)
              for _, choice in ipairs(instanceVisibilityChoices) do
                  if v == choice.value then instanceVisibility = v layout() return end
              end
              notify("invalid instance visibility mode")
          end, tooltip = "Combines with the group setting. Unlocking the bar temporarily bypasses both filters; battleground hiding still applies." },
        { type = "checkbox", key = "hideBattlegrounds", label = "Hide bar in battlegrounds", section = "General",
          default = true, allowWhenDisabled = true, get = function() return hideBattlegrounds end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid battleground visibility setting") return end
              hideBattlegrounds = v layout()
          end, tooltip = "Hide the bar and its drag handle in battlegrounds. Changes in combat apply afterwards." },
        { type = "checkbox", key = "locked", label = "Lock bar position", section = "General", default = true,
          allowWhenDisabled = true, get = function() return locked end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid lock setting") return end
              locked = v layout()
          end, tooltip = "Unlock to show a draggable handle, even while solo. Move out of combat." },
        { type = "dropdown", key = "confirmation", label = "Confirmation click needed", section = "General",
          default = "flasks", choices = confirmationChoices, allowWhenDisabled = true,
          get = function() return confirmation end, set = function(v)
              for _, choice in ipairs(confirmationChoices) do
                  if v == choice.value then confirmation = v layout() return end
              end
              notify("invalid confirmation setting")
          end, tooltip = "Click the same icon twice to use it. Moving away cancels confirmation; changes in combat apply afterwards." },
        { type = "checkbox", key = "hideUnavailable", label = "Hide missing buffs when out of items", section = "General",
          default = false, allowWhenDisabled = true, get = function() return hideUnavailable end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid unavailable-item setting") return end
              hideUnavailable = v layout()
          end, tooltip = "Hide only when the buff is missing and the item count is zero. Active or unknown buffs remain visible. Changes to protected buttons wait until combat ends." },
        { type = "dropdown", key = "mainItem", label = "Main-hand application item", section = "Utility",
          default = "20749", choices = weaponChoices, allowWhenDisabled = true,
          get = function() return weaponItems.main end, set = function(v) Module:SetWeaponItem("main", v) end },
        { type = "dropdown", key = "offItem", label = "Off-hand application item", section = "Utility",
          default = "20749", choices = weaponChoices, allowWhenDisabled = true,
          get = function() return weaponItems.off end, set = function(v) Module:SetWeaponItem("off", v) end },
    }
    for _, entry in ipairs(items) do
        options[#options + 1] = {
            type = "checkbox", key = entry.key, label = entry.label, section = "General",
            default = false, allowWhenDisabled = true, hidden = true,
            get = function() return selected[entry.key] == true end,
            set = function(v) setSelection(entry, v) end,
            tooltip = entry.hand and "Tracks any temporary enchant or imbue on this hand, not the selected item's identity."
                or entry.sharedEffect and "Other items can share this buff, including different strengths. Click to use this item."
                or "Track this buff and click its icon to use the item.",
        }
    end
    return { name = "Consumables", enabledKey = "enabled", options = options,
        action = { label = "Tracked consumables", button = "Manage consumables...", run = function() Module:ToggleEditor() end,
            tooltip = "Search and select the consumables shown on the bar." },
        description = "Select consumables with Manage consumables. Click a bar icon to use its item. Yellow means missing, red means missing with none in bags, green means active, and blue or ? means unknown." }
end

function Module:SetWeaponItem(hand, value)
    for _, choice in ipairs(weaponChoices) do
        if choice.value == value then
            weaponItems[hand] = value
            layout()
            if self.editor and self.editor:IsShown() then self.editor:Refresh() end
            return
        end
    end
    notify("invalid weapon application item")
end

function Module:ToggleEditor()
    if not self.editor then self.editor = self:CreateEditor() end
    if self.editor:IsShown() then self.editor:Hide() else self.editor:Show() end
end

function Module:CreateEditor()
    local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    panel:SetSize(620, 550)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
        insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    panel:EnableMouse(true)
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, -20)
    title:SetText("Manage consumables")
    local searchLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    searchLabel:SetPoint("TOPLEFT", 20, -55)
    searchLabel:SetText("Search")
    panel.search = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    panel.search:SetSize(470, 24)
    panel.search:SetPoint("TOPLEFT", 95, -50)
    panel.search:SetAutoFocus(false)
    panel.search:SetText("")
    panel.search:SetScript("OnTextChanged", function()
        panel.scroll:SetVerticalScroll(0)
        panel:Refresh()
    end)
    panel.search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    panel.view, panel.category = "All", "All"
    panel.viewButtons, panel.categoryButtons = {}, {}
    local function filterButton(text, x, y, width, group, field)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetSize(width, 24)
        b:SetPoint("TOPLEFT", x, y)
        b:SetText(text)
        b:SetScript("OnClick", function()
            panel[field] = text
            panel.scroll:SetVerticalScroll(0)
            panel:Refresh()
        end)
        group[text] = b
    end
    for index, name in ipairs({ "All", "Tracked", "In bags" }) do
        filterButton(name, 20 + (index - 1) * 95, -82, 90, panel.viewButtons, "view")
    end
    for index, name in ipairs({ "All", "Flasks", "Elixirs", "Food", "Drinks", "Potions", "Weapons", "Other" }) do
        filterButton(name, 20 + (index - 1) * 73, -112, 69, panel.categoryButtons, "category")
    end

    panel.scroll = CreateFrame("ScrollFrame", "SabotonConsumablesEditorScrollFrame", panel, "UIPanelScrollFrameTemplate")
    panel.scroll:SetPoint("TOPLEFT", 20, -145)
    panel.scroll:SetSize(555, 355)
    panel.content = CreateFrame("Frame", nil, panel.scroll)
    panel.content:SetSize(545, 1)
    panel.scroll:SetScrollChild(panel.content)
    panel.empty = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    panel.empty:SetPoint("TOP", 0, -180)
    panel.empty:SetText("No consumables match these filters.")
    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("BOTTOMLEFT", 20, 20)
    hint:SetText("Click a row to track or untrack. Items in bags appear first.")
    panel.rows = {}
    for _, entry in ipairs(items) do
        local row = CreateFrame("Button", nil, panel.content)
        row:SetSize(540, 34)
        row.entry = entry
        row.background = row:CreateTexture(nil, "BACKGROUND")
        row.background:SetAllPoints()
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(28, 28)
        row.icon:SetPoint("LEFT", 3, 0)
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.name:SetPoint("LEFT", 38, 0)
        row.name:SetWidth(335)
        row.name:SetJustifyH("LEFT")
        row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.count:SetPoint("RIGHT", -105, 0)
        row.tracked = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.tracked:SetPoint("RIGHT", -8, 0)
        row:SetScript("OnClick", function()
            setSelection(entry, not selected[entry.key])
            addon.SaveSettings()
        end)
        row:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. itemID(entry))
            if entry.hand then
                GameTooltip:AddLine("Tracks any temporary enchant or imbue on this hand, not the selected item's identity.", 1, 0.82, 0, true)
            elseif entry.sharedEffect then
                GameTooltip:AddLine("Other items can share this buff, including different strengths.", 1, 0.82, 0, true)
            end
            GameTooltip:AddLine("Click to " .. (selected[entry.key] and "stop tracking." or "track."), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        panel.rows[#panel.rows + 1] = row
    end

    function panel:Refresh()
        local query = self.search:GetText():lower()
        local matches = {}
        for _, row in ipairs(self.rows) do
            local entry, label = row.entry, itemLabel(row.entry)
            local count, readable = itemCount(itemID(entry))
            local owned = readable and count > 0
            row:Hide()
            if (self.view == "All" or (self.view == "Tracked" and selected[entry.key])
                or (self.view == "In bags" and owned))
                and (self.category == "All" or category(entry) == self.category)
                and label:lower():find(query, 1, true) then
                matches[#matches + 1] = { row = row, label = label, count = count, readable = readable,
                    rank = owned and 1 or readable and 2 or 3 }
            end
        end
        table.sort(matches, function(a, b)
            if a.rank ~= b.rank then return a.rank < b.rank end
            return a.label:lower() < b.label:lower()
        end)
        for index, match in ipairs(matches) do
            local row, entry = match.row, match.row.entry
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -(index - 1) * 36)
            row.background:SetColorTexture(match.rank == 1 and 0.12 or 0.08,
                match.rank == 1 and 0.25 or 0.08, 0.08, 0.8)
            local texture = read(C_Item and C_Item.GetItemIconByID, "item icon", itemID(entry))
            row.icon:SetTexture(texture or 134400)
            row.name:SetText(match.label)
            row.count:SetText("Bags: " .. (match.readable and tostring(match.count) or "?"))
            row.tracked:SetText(selected[entry.key] and "Tracked" or "+ Track")
            row:Show()
        end
        local height = math.max(1, #matches * 36)
        self.content:SetHeight(height)
        self.empty:SetShown(#matches == 0)
        if self.scroll:GetVerticalScroll() > math.max(0, height - 355) then
            self.scroll:SetVerticalScroll(math.max(0, height - 355))
        end
        for name, button in pairs(self.viewButtons) do button:SetEnabled(name ~= self.view) end
        for name, button in pairs(self.categoryButtons) do button:SetEnabled(name ~= self.category) end
    end
    panel:Hide()
    panel:SetScript("OnShow", function() panel:Refresh() end)
    return panel
end

function Module:GetPersistentState()
    return { position = position }
end

function Module:LoadPersistentState(state)
    if type(state) ~= "table" or type(state.position) ~= "table" then return end
    local x, y = state.position.x, state.position.y
    if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y
        or math.abs(x) > 10000 or math.abs(y) > 10000 then return end
    position = { x = x, y = y }
    positionPending = true
    if frame and not combat() then
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
        positionPending = false
    end
end

function Module:HandleCommand(message)
    message = (message or ""):lower():match("^%s*(.-)%s*$")
    if message == "on" or message == "off" then
        enabled = message == "on"
        refreshRuntime()
        addon.Print("Consumables: bar " .. (enabled and "enabled" or "disabled") .. (pendingLayout and " (layout updates after combat)." or "."))
    elseif message == "status" then
        addon.Print("Consumables: bar " .. (enabled and "enabled" or "disabled") .. ", visibility " .. visibility
            .. ", location " .. instanceVisibility
            .. (pendingLayout and "; layout changes pending combat end." or "."))
    elseif message == "" or message == "options" then
        addon.modules.options:HandleCommand("consumables")
    else
        addon.Print("Usage: /saboton consumables [on|off|status|options]")
    end
end

addon.RegisterModule("consumables", Module)
