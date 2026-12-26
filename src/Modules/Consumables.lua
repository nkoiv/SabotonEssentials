local _, addon = ...

local Module = {}
local enabled, visibility, confirmation, hideUnavailable, hideBattlegrounds = true, "group", "flasks", false, true
local instanceVisibility, showInCities = "always", false
local bars = { { selected = {}, buttons = {}, locked = true } }
local spareBars = {}
local events, ticker
local selected, reported = bars[1].selected, {}
local pendingLayout = false
local poisonEnabled, poisonLocked = false, true
if type(UnitClass) == "function" then
    local ok, _, class = pcall(UnitClass, "player")
    poisonEnabled = ok and not (issecretvalue and issecretvalue(class)) and class == "ROGUE"
end
local poisonDefault = poisonEnabled
local poisonPosition, poisonPositionPending, poisonFrame
local poisonButtons = {}
local showPoisonRanks, poisonRanks = false, {}

local poisons = {
    { key = "poison_instant_1", label = "Instant Poison", item = 6947, recipe = 8681 },
    { key = "poison_instant_2", label = "Instant Poison II", item = 6949, recipe = 8687 },
    { key = "poison_instant_3", label = "Instant Poison III", item = 6950, recipe = 8691 },
    { key = "poison_instant_4", label = "Instant Poison IV", item = 8926, recipe = 11341 },
    { key = "poison_instant_5", label = "Instant Poison V", item = 8927, recipe = 11342 },
    { key = "poison_instant_6", label = "Instant Poison VI", item = 8928, recipe = 11343 },
    { key = "poison_deadly_1", label = "Deadly Poison", item = 2892, recipe = 2835 },
    { key = "poison_deadly_2", label = "Deadly Poison II", item = 2893, recipe = 2837 },
    { key = "poison_deadly_3", label = "Deadly Poison III", item = 8984, recipe = 11357 },
    { key = "poison_deadly_4", label = "Deadly Poison IV", item = 8985, recipe = 11358 },
    { key = "poison_deadly_5", label = "Deadly Poison V", item = 20844, recipe = 25347 },
    { key = "poison_crippling_1", label = "Crippling Poison", item = 3775, recipe = 3420 },
    { key = "poison_crippling_2", label = "Crippling Poison II", item = 3776, recipe = 3421 },
    { key = "poison_mind_1", label = "Mind-numbing Poison", item = 5237, recipe = 5763 },
    { key = "poison_mind_2", label = "Mind-numbing Poison II", item = 6951, recipe = 8694 },
    { key = "poison_mind_3", label = "Mind-numbing Poison III", item = 9186, recipe = 11400 },
    { key = "poison_wound_1", label = "Wound Poison", item = 10918, recipe = 13220 },
    { key = "poison_wound_2", label = "Wound Poison II", item = 10920, recipe = 13228 },
    { key = "poison_wound_3", label = "Wound Poison III", item = 10921, recipe = 13229 },
    { key = "poison_wound_4", label = "Wound Poison IV", item = 10922, recipe = 13230 },
}

local poisonGroups = {
    { key = "poison_group_instant", label = "Instant Poison", prefix = "poison_instant_" },
    { key = "poison_group_deadly", label = "Deadly Poison", prefix = "poison_deadly_" },
    { key = "poison_group_crippling", label = "Crippling Poison", prefix = "poison_crippling_" },
    { key = "poison_group_mind", label = "Mind-numbing Poison", prefix = "poison_mind_" },
    { key = "poison_group_wound", label = "Wound Poison", prefix = "poison_wound_" },
}
local poisonEntries = {}
for _, group in ipairs(poisonGroups) do
    group.ranks = {}
    poisonEntries[#poisonEntries + 1] = group
    for _, rank in ipairs(poisons) do
        if rank.key:sub(1, #group.prefix) == group.prefix then
            group.ranks[#group.ranks + 1] = rank
            poisonEntries[#poisonEntries + 1] = rank
        end
    end
end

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
    { key = "demon_slaying", label = "Potion of Demon Slaying", item = 9224, aura = 11406, section = "Offensive" },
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
    { key = "major_mana", label = "Major Mana Potion", item = 13444, instant = true, section = "Utility" },
    { key = "major_healing", label = "Major Healing Potion", item = 13446, instant = true, section = "Utility" },
    { key = "major_healthstone", label = "Major Healthstone", item = 9421, variants = { 9421, 19012, 19013 }, instant = true, section = "Utility" },
    { key = "thistle_tea", label = "Thistle Tea", item = 7676, instant = true, section = "Utility" },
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
    { key = "flank_au_poivre", label = "Flank au Poivre", item = 250069, aura = 1248420, section = "Utility", sharedEffect = true },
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
        wicked_smoothie = true, flank_au_poivre = true,
    },
    Potions = {
        beast_slaying = true, demon_slaying = true, elemental_purging = true, major_frenzy = true, major_spellblasting = true,
        major_menders = true, mighty_rage = true, stoneshield = true, magic_resistance = true,
        free_action = true, predatory_senses = true,
    },
    Recovery = { major_mana = true, major_healing = true, major_healthstone = true, thistle_tea = true },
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

local function itemCount(id)
    local count, readable = read(C_Item and C_Item.GetItemCount, "item count", id)
    if readable and (type(count) ~= "number" or count ~= count or count < 0 or count == math.huge) then
        notify("item count returned an invalid value")
        return nil, false
    end
    return count, readable
end

local function itemID(entry)
    if entry.ranks then return poisonRanks[entry.key] end
    if entry.variants then
        for _, id in ipairs(entry.variants) do
            local count, readable = itemCount(id)
            if readable and count > 0 then return id end
        end
    end
    return entry.item or tonumber(weaponItems[entry.hand])
end

local function displayItemID(entry)
    return itemID(entry) or (entry.ranks and entry.ranks[1].item)
end

local function entryCount(entry)
    if not entry.variants then return itemCount(itemID(entry)) end
    local total = 0
    for _, id in ipairs(entry.variants) do
        local count, readable = itemCount(id)
        if not readable then return nil, false end
        total = total + count
    end
    return total, true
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
for _, name in ipairs({ "Flasks", "Elixirs", "Other", "Weapons", "Food", "Drinks", "Potions", "Recovery" }) do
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

local function shouldDisplay(entry, now, selection)
    if not enabled or not selection[entry.key] then return false end
    if not hideUnavailable then return true end
    local count, readable = entryCount(entry)
    if not readable or count > 0 then return true end
    if entry.instant then return false end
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

local function inCapitalCity()
    local mapID, mapReadable = read(C_Map and C_Map.GetBestMapForUnit, "city map", "player")
    if mapReadable and type(mapID) == "number" then
        local isCity, cityReadable = read(C_Map and C_Map.IsCityMap, "city status", mapID)
        if cityReadable and isCity == true then return true end
        if cityReadable and type(isCity) ~= "boolean" then notify("city status unavailable") end
    else
        notify("city map unavailable")
    end
    local subzone, readable = read(GetSubZoneText, "subzone")
    if not readable then return false end
    if type(subzone) ~= "string" then notify("subzone unavailable") return false end
    if subzone == "" then return false end
    if subzone == "Powerfuse Port" then return true end
    for _, areaID in ipairs({ 976, 2255 }) do
        local name, nameReadable = read(C_Map and C_Map.GetAreaInfo, "city area name", areaID)
        if nameReadable then
            if type(name) ~= "string" or name == "" then notify("city area name unavailable")
            elseif subzone == name then return true end
        end
    end
    return false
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
    local count, readable
    if entry.variants then count, readable = entryCount(entry)
    else count, readable = itemCount(button.itemID) end
    local state, remaining
    if entry.instant then state = not readable and "unknown" or count > 0 and "available" or "missing"
    elseif entry.hand then state, remaining = weaponState(entry.hand)
    else state, remaining = auraState(entry, now) end
    local icon = C_Item and C_Item.GetItemIconByID
    local texture = read(icon, "item icon", button.itemID)
    button.icon:SetTexture(texture or 134400)
    button.icon:SetAlpha(state == "active" and 0.5 or 1)
    button.icon:SetDesaturated(readable and count == 0)
    if state == "available" then
        button.border:SetVertexColor(1, 1, 1, 1)
    elseif state == "active" then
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
    if not enabled then return end
    for _, bar in ipairs(bars) do
        for _, button in pairs(bar.buttons) do
            if button.active then updateButton(button, now) end
        end
    end
end

local layout, layoutPoisons
local function scanPoisonRanks()
    local api = C_TradeSkillUI
    if not api or type(api.IsTradeSkillReady) ~= "function" or type(api.GetAllRecipeIDs) ~= "function"
        or type(api.GetRecipeInfo) ~= "function" then return end
    local ready, readyReadable = read(api.IsTradeSkillReady, "trade skill status")
    if not readyReadable or ready ~= true then return end
    local ids, readable = read(api.GetAllRecipeIDs, "recipe list")
    if not readable or type(ids) ~= "table" then return end
    local found, best = {}, {}
    for _, id in ipairs(ids) do
        if not secret(id) and type(id) == "number" then
            for _, group in ipairs(poisonGroups) do
                for index, rank in ipairs(group.ranks) do
                    if id == rank.recipe then
                        local info, infoReadable = read(api.GetRecipeInfo, "recipe information", id)
                        if not infoReadable or type(info) ~= "table" or secret(info.learned)
                            or type(info.learned) ~= "boolean" then
                            notify("poison recipe learning status unavailable")
                            return
                        end
                        found[group.key] = true
                        if info.learned and (not best[group.key] or index > best[group.key]) then
                            best[group.key] = index
                        end
                    end
                end
            end
        end
    end
    local changed = false
    for _, group in ipairs(poisonGroups) do
        if found[group.key] then
            local rank = best[group.key] and group.ranks[best[group.key]].item or nil
            if poisonRanks[group.key] ~= rank then
                poisonRanks[group.key] = rank
                changed = true
            end
        end
    end
    if changed then
        layoutPoisons()
        if Module.poisonEditor and Module.poisonEditor:IsShown() then Module.poisonEditor:Refresh() end
        addon.SaveSettings()
    end
end

local function update()
    local now = GetTime()
    if enabled and not combat() then
        for _, bar in ipairs(bars) do
            for _, entry in ipairs(items) do
                local button = bar.buttons[entry.key]
                if (hideUnavailable and shouldDisplay(entry, now, bar.selected) ~= (button and button.active == true or false))
                    or (entry.variants and button and button.active and button.itemID ~= itemID(entry)) then
                    layout()
                    return
                end
            end
        end
    end
    render(now)
    if poisonEnabled then
        for _, button in pairs(poisonButtons) do
            if button.active then
                local count, readable
                if button.itemID then count, readable = itemCount(button.itemID) end
                button.count:SetText(readable and tostring(count) or "?")
                button.icon:SetDesaturated(readable and count == 0)
                local iconItem = button.itemID or (button.entry.ranks and button.entry.ranks[1].item)
                button.icon:SetTexture(read(C_Item and C_Item.GetItemIconByID, "item icon", iconItem) or 134400)
            end
        end
    end
end

local function craftPoison(entry, expectedItem, quantity)
    if combat() then addon.Print("Consumables: crafting is unavailable in combat.") return end
    if not expectedItem then
        addon.Print("Consumables: open your Poisons profession to identify the highest learned rank.")
        return
    end
    if itemID(entry) ~= expectedItem then
        addon.Print("Consumables: the selected poison rank changed; reopen the craft dialog.")
        return
    end
    local api = C_TradeSkillUI
    if not api or type(api.GetAllRecipeIDs) ~= "function" or type(api.GetRecipeItemLink) ~= "function"
        or type(api.GetRecipeInfo) ~= "function" or type(api.CraftRecipe) ~= "function"
        or type(api.IsTradeSkillReady) ~= "function" or type(api.GetCraftableCount) ~= "function" then
        addon.Print("Consumables: poison crafting APIs are unavailable.")
        return
    end
    if type(quantity) ~= "number" or quantity ~= math.floor(quantity) or quantity < 1 or quantity > 10000 then
        addon.Print("Consumables: enter a whole number between 1 and 10000.")
        return
    end
    local ready, readyReadable = read(api.IsTradeSkillReady, "trade skill status")
    if not readyReadable or ready ~= true then
        addon.Print("Consumables: open your Poisons crafting window first.")
        return
    end
    local ids, readable = read(api.GetAllRecipeIDs, "recipe list")
    if not readable or type(ids) ~= "table" then
        addon.Print("Consumables: poison recipes are unavailable.")
        return
    end
    for _, id in ipairs(ids) do
        if not secret(id) and type(id) == "number" then
            local link, linkReadable = read(api.GetRecipeItemLink, "recipe output", id)
            if linkReadable and type(link) == "string" and tonumber(link:match("item:(%d+)")) == expectedItem then
                local info, infoReadable = read(api.GetRecipeInfo, "recipe information", id)
                if not infoReadable or type(info) ~= "table" or secret(info.learned) or info.learned ~= true then
                    addon.Print("Consumables: that poison recipe is not learned or unavailable.")
                    return
                end
                if secret(info.disabled) or info.disabled == true then
                    addon.Print("Consumables: that poison recipe is disabled or unavailable.")
                    return
                end
                local available, countReadable = read(api.GetCraftableCount, "craftable count", id)
                if not countReadable or type(available) ~= "number" or available ~= available
                    or available < 0 or available == math.huge then
                    addon.Print("Consumables: craftable quantity is unavailable.")
                    return
                end
                if quantity > available then
                    addon.Print("Consumables: not enough reagents; currently craftable: " .. available .. ".")
                    return
                end
                local ok = pcall(api.CraftRecipe, id, quantity)
                if not ok then addon.Print("Consumables: poison crafting failed.") return end
                return true
            end
        end
    end
    addon.Print("Consumables: recipe not found; open your Poisons crafting window and learn the recipe.")
end

local function showCraftPoison(entry)
    if not Module.poisonCraft then
        local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        panel:SetSize(300, 150)
        panel:SetPoint("CENTER")
        panel:SetFrameStrata("DIALOG")
        panel:SetClampedToScreen(true)
        panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
            insets = { left = 6, right = 6, top = 6, bottom = 6 } })
        panel:EnableMouse(true)
        panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        panel.title:SetPoint("TOP", 0, -22)
        local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        hint:SetPoint("TOP", 0, -45)
        hint:SetText("Open Poisons crafting first; enter quantity:")
        panel.quantity = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
        panel.quantity:SetSize(100, 24)
        panel.quantity:SetPoint("TOP", 0, -68)
        panel.quantity:SetAutoFocus(false)
        panel.quantity:SetNumeric(true)
        local craft = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        craft:SetSize(100, 24)
        craft:SetPoint("BOTTOMLEFT", 35, 18)
        craft:SetText("Craft")
        craft:SetScript("OnClick", function()
            if craftPoison(panel.entry, panel.itemID, tonumber(panel.quantity:GetText())) then panel:Hide() end
        end)
        local cancel = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        cancel:SetSize(100, 24)
        cancel:SetPoint("BOTTOMRIGHT", -35, 18)
        cancel:SetText("Cancel")
        cancel:SetScript("OnClick", function() panel:Hide() end)
        panel.quantity:SetScript("OnEscapePressed", function() panel:Hide() end)
        Module.poisonCraft = panel
    end
    local panel = Module.poisonCraft
    panel.entry = entry
    panel.itemID = itemID(entry)
    local label = entry.label
    if entry.ranks then
        for _, rank in ipairs(entry.ranks) do if rank.item == panel.itemID then label = rank.label end end
    end
    panel.title:SetText("Craft " .. label)
    panel.quantity:SetText("1")
    panel:Show()
end

local function makePoisonButton(entry)
    local button = CreateFrame("Button", nil, poisonFrame, "SecureActionButtonTemplate")
    button.entry = entry
    button:SetSize(38, 38)
    button:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("shift-type1", "")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints()
    button.icon:SetTexture(read(C_Item and C_Item.GetItemIconByID, "item icon", displayItemID(entry)) or 134400)
    button.count = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.count:SetPoint("BOTTOMRIGHT", -1, 1)
    button:HookScript("OnClick", function(_, mouseButton, down)
        if mouseButton == "LeftButton" and not down and IsShiftKeyDown and IsShiftKeyDown() then
            showCraftPoison(entry)
        end
    end)
    button:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink("item:" .. (self.itemID or displayItemID(entry)))
        if entry.ranks then
            GameTooltip:AddLine(self.itemID and "Highest learned rank (last checked in the Poisons window)."
                or "Rank unavailable: learn a recipe and open the Poisons profession window.", 1, 0.82, 0, true)
        end
        GameTooltip:AddLine("Click, then select a weapon to apply. Shift-click to choose a craft quantity.", 1, 1, 1, true)
        GameTooltip:AddLine("Open the Poisons crafting window before crafting. This bar shows bag counts, not weapon poison status.", 1, 0.82, 0, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    poisonButtons[entry.key] = button
    return button
end

layoutPoisons = function()
    if combat() then pendingLayout = true return end
    local total = 0
    for _, entry in ipairs(poisonEntries) do
        if poisonEnabled and selected[entry.key] then total = total + 1 end
    end
    if not poisonFrame and poisonEnabled and (total > 0 or not poisonLocked) then
        poisonFrame = CreateFrame("Frame", "SabotonPoisonsFrame", UIParent)
        Module.poisonFrame = poisonFrame
        poisonFrame:SetPoint("CENTER", UIParent, "CENTER", poisonPosition and poisonPosition.x or 0, poisonPosition and poisonPosition.y or -220)
        local handle = CreateFrame("Frame", nil, poisonFrame)
        handle:SetHeight(16)
        handle:SetPoint("BOTTOMLEFT", poisonFrame, "TOPLEFT")
        handle:SetPoint("BOTTOMRIGHT", poisonFrame, "TOPRIGHT")
        local text = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        text:SetPoint("CENTER")
        text:SetText("Poisons (drag)")
        poisonFrame.handle = handle
        addon.TimerBars.MakeMovable(poisonFrame, function() return poisonLocked end,
            function(x, y) poisonPosition = { x = x, y = y } end, handle)
    end
    if not poisonFrame then return end
    if poisonPositionPending and poisonPosition then
        poisonFrame:ClearAllPoints()
        poisonFrame:SetPoint("CENTER", UIParent, "CENTER", poisonPosition.x, poisonPosition.y)
        poisonPositionPending = false
    end
    local index = 0
    for _, entry in ipairs(poisonEntries) do
        local button = poisonButtons[entry.key]
        if poisonEnabled and selected[entry.key] then
            button = button or makePoisonButton(entry)
            button.itemID = itemID(entry)
            button:SetAttribute("item", button.itemID and ("item:" .. button.itemID) or nil)
            button:SetAttribute("type1", button.itemID and "item" or "")
            button.active = true
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", poisonFrame, "TOPLEFT", (index % 12) * 42, -math.floor(index / 12) * 42)
            button:Show()
            index = index + 1
        elseif button then button.active = false button:Hide() end
    end
    poisonFrame:SetSize(math.max(1, math.min(12, total)) * 42, math.max(1, math.ceil(total / 12)) * 42)
    addon.TimerBars.RefreshMovable(poisonFrame.handle)
    poisonFrame.handle:SetShown(not poisonLocked)
    poisonFrame:SetShown(poisonEnabled and (total > 0 or not poisonLocked))
    update()
end

local function makeButton(bar, entry)
    local button = CreateFrame("Button", nil, bar.frame, "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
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
        elseif entry.instant then
            GameTooltip:AddLine("Click to use. Tracks bag count, not a buff or cooldown.", 1, 1, 1, true)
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
    button:RegisterForDrag("LeftButton")
    local startDragging = bar.frame.handle:GetScript("OnDragStart")
    button:SetScript("OnDragStart", function(self)
        if not combat() and (not bar.locked or (IsAltKeyDown and IsAltKeyDown())) then
            self:SetAttribute("confirmArmed", false)
        end
        startDragging(self)
    end)
    button:SetScript("OnDragStop", bar.frame.handle:GetScript("OnDragStop"))
    bar.buttons[entry.key] = button
    return button
end

local function createBar()
    local bar = table.remove(spareBars) or { buttons = {} }
    bar.selected, bar.locked, bar.position = {}, true, nil
    bar.positionPending = bar.frame ~= nil
    bars[#bars + 1] = bar
    return bar
end

local function barPosition(bar, index)
    if bar.position then return bar.position.x, bar.position.y end
    local firstPosition = bars[1].position
    return index > 1 and firstPosition and firstPosition.x or 0,
        (index > 1 and firstPosition and firstPosition.y or -160) + (index - 1) * 80
end

local function initialize(bar, index)
    if bar.frame then return end
    bar.frame = CreateFrame("Frame", index == 1 and "SabotonConsumablesFrame" or nil, UIParent)
    if index == 1 then
        Module.frame = bar.frame
    end
    local x, y = barPosition(bar, index)
    bar.frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
    local handle = CreateFrame("Frame", nil, bar.frame)
    handle:SetHeight(16)
    handle:SetPoint("BOTTOMLEFT", bar.frame, "TOPLEFT")
    handle:SetPoint("BOTTOMRIGHT", bar.frame, "TOPRIGHT")
    local text = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")
    bar.handleText = text
    bar.frame.handle = handle
    addon.TimerBars.MakeMovable(bar.frame, function() return bar.locked end,
        function(x, y) bar.position = { x = x, y = y } end, handle)
    bar.frame:SetClampRectInsets(0, 0, 16, 0)
end

layout = function()
    if combat() then
        pendingLayout = true
        notify("bar layout and item changes wait until combat ends")
        return
    end
    pendingLayout = false
    local now = GetTime()
    for index, bar in ipairs(bars) do
        local total, normalTotal, displayed = 0, 0, {}
        for _, entry in ipairs(items) do
            if shouldDisplay(entry, now, bar.selected) then
                displayed[entry.key] = true
                total = total + 1
                if not entry.protection then normalTotal = normalTotal + 1 end
            end
        end
        if not bar.frame and enabled and (total > 0 or not bar.locked) then initialize(bar, index) end
        if bar.frame then
            bar.handleText:SetText(index == 1 and "Consumables (drag)" or "Consumables " .. index .. " (drag)")
            if bar.positionPending then
                local x, y = barPosition(bar, index)
                bar.frame:ClearAllPoints()
                bar.frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
                bar.positionPending = false
            end
            local normal, protection = 0, 0
            for _, entry in ipairs(barItems) do
                local button = bar.buttons[entry.key]
                if displayed[entry.key] then
                    button = button or makeButton(bar, entry)
                    button.itemID = itemID(entry)
                    button:SetAttribute("item", "item:" .. button.itemID)
                    local needsConfirmation = confirmation == "all" or (confirmation == "flasks" and entry.flask)
                    button:SetAttribute("confirmRequired", needsConfirmation and true or false)
                    button:SetAttribute("confirmArmed", false)
                    button:SetAttribute("type1", needsConfirmation and "" or "item")
                    button.active = true
                    button:ClearAllPoints()
                    local itemIndex
                    if entry.protection then itemIndex = protection protection = protection + 1
                    else itemIndex = normal normal = normal + 1 end
                    local row = math.floor(itemIndex / 12)
                    local offset = entry.protection and (math.ceil(normalTotal / 12) * 55) or 0
                    button:SetPoint("TOPLEFT", bar.frame, "TOPLEFT", (itemIndex % 12) * 42, -row * 55 - offset)
                    button:Show()
                elseif button then
                    button.active = false
                    button:Hide()
                end
            end
            local rows = math.ceil(normal / 12) + math.ceil(protection / 12)
            bar.frame:SetSize(math.max(1, math.min(12, math.max(normal, protection))) * 42, math.max(1, rows) * 55)
            addon.TimerBars.RefreshMovable(bar.frame.handle)
            bar.frame.handle:SetShown(not bar.locked)
            bar.frame:SetShown(enabled and (total > 0 or not bar.locked)
                and (not hideBattlegrounds or not inBattleground())
                and (not bar.locked or (showInCities and inCapitalCity()) or (showForGroup() and showForInstance())))
        end
    end
    render(now)
end

local function refreshRuntime()
    if (enabled or poisonEnabled) and not ticker then
        ticker = C_Timer.NewTicker(1, update)
    elseif not enabled and not poisonEnabled and ticker then
        ticker:Cancel()
        ticker = nil
    end
    layout()
    layoutPoisons()
end

function Module:OnEnable()
    events = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED",
        "PLAYER_REGEN_DISABLED", "UNIT_AURA", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED",
        "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED", "NEW_RECIPE_LEARNED" }) do
        if not pcall(events.RegisterEvent, events, event) then notify("could not register " .. event) end
    end
    events:SetScript("OnEvent", function(_, event, unit)
        if event == "NEW_RECIPE_LEARNED" then
            if not secret(unit) and type(unit) == "number" then
                for _, group in ipairs(poisonGroups) do
                    for _, rank in ipairs(group.ranks) do
                        if rank.recipe == unit and poisonRanks[group.key] then
                            poisonRanks[group.key] = nil
                            layoutPoisons()
                            if Module.poisonEditor and Module.poisonEditor:IsShown() then Module.poisonEditor:Refresh() end
                            addon.SaveSettings()
                            notify("open the Poisons profession to refresh learned ranks")
                        end
                    end
                end
            end
        elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" then
            scanPoisonRanks()
        elseif event == "PLAYER_REGEN_ENABLED" or event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD"
            or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
            layout()
            layoutPoisons()
        elseif event ~= "UNIT_AURA" or (not secret(unit) and unit == "player") then
            update()
        end
        if (event == "BAG_UPDATE_DELAYED" or event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED")
            and Module.editor and Module.editor:IsShown() then
            Module.editor:Refresh()
        end
        if event == "BAG_UPDATE_DELAYED" and Module.poisonEditor and Module.poisonEditor:IsShown() then
            Module.poisonEditor:Refresh()
        end
    end)
end

function Module:FinishRestore()
    refreshRuntime()
end

local function setSelection(entry, value, barIndex)
    if type(value) ~= "boolean" then notify("invalid consumable selection") return end
    if entry.key:match("^poison_") then
        selected[entry.key] = value
        layoutPoisons()
    else
        local bar = bars[barIndex or 1]
        if not bar then notify("invalid consumables bar") return end
        bar.selected[entry.key] = value
        layout()
    end
    if Module.editor and Module.editor:IsShown() then Module.editor:Refresh() end
    if Module.poisonEditor and Module.poisonEditor:IsShown() then Module.poisonEditor:Refresh() end
end

function Module:GetOptionsSchema()
    local options = {
        { type = "checkbox", key = "enabled", label = "Show consumable bars", section = "Bars", default = true,
          get = function() return enabled end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid display setting") return end
              enabled = v refreshRuntime()
          end },
        { type = "dropdown", key = "visibility", label = "Show bars when", section = "Visibility",
          default = "group", choices = visibilityChoices, allowWhenDisabled = true,
          get = function() return visibility end, set = function(v)
              for _, choice in ipairs(visibilityChoices) do
                  if v == choice.value then visibility = v layout() return end
              end
              notify("invalid visibility mode")
          end },
        { type = "dropdown", key = "instanceVisibility", label = "Show bars by location", section = "Visibility",
          default = "always", choices = instanceVisibilityChoices, allowWhenDisabled = true,
          get = function() return instanceVisibility end, set = function(v)
              for _, choice in ipairs(instanceVisibilityChoices) do
                  if v == choice.value then instanceVisibility = v layout() return end
              end
              notify("invalid instance visibility mode")
          end, tooltip = "Combines with the group setting. Unlocking the bar temporarily bypasses both filters; battleground hiding still applies." },
        { type = "checkbox", key = "hideBattlegrounds", label = "Hide in battlegrounds", section = "Visibility",
          default = true, allowWhenDisabled = true, get = function() return hideBattlegrounds end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid battleground visibility setting") return end
              hideBattlegrounds = v layout()
          end, tooltip = "Hide the bar and its drag handle in battlegrounds. Changes in combat apply afterwards." },
        { type = "checkbox", key = "showInCities", label = "Always show in capital cities", section = "Visibility",
          default = false, allowWhenDisabled = true, get = function() return showInCities end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid capital city visibility setting") return end
              showInCities = v layout()
          end, tooltip = "Ignore group and instance filters in capital cities, Everlook, Gadgetzan and Powerfuse Port. Battleground hiding still applies." },
        { type = "checkbox", key = "locked", label = "Lock bar 1 position", section = "Bars", default = true, hidden = true,
          allowWhenDisabled = true, get = function() return bars[1].locked end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid lock setting") return end
              bars[1].locked = v layout()
          end, tooltip = "Unlock bar 1 to show its draggable handle. Use Manage consumables to unlock other bars. Move out of combat." },
        { type = "dropdown", key = "confirmation", label = "Confirmation click", section = "Behavior",
          default = "flasks", choices = confirmationChoices, allowWhenDisabled = true,
          get = function() return confirmation end, set = function(v)
              for _, choice in ipairs(confirmationChoices) do
                  if v == choice.value then confirmation = v layout() return end
              end
              notify("invalid confirmation setting")
          end, tooltip = "Click the same icon twice to use it. Moving away cancels confirmation; changes in combat apply afterwards." },
        { type = "checkbox", key = "hideUnavailable", label = "Hide unavailable items", section = "Behavior",
          default = false, allowWhenDisabled = true, get = function() return hideUnavailable end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid unavailable-item setting") return end
              hideUnavailable = v layout()
          end, tooltip = "Hide when the buff is missing and the item count is zero, or a recovery item is out of stock. Active or unknown buffs remain visible. Changes to protected buttons wait until combat ends." },
        { type = "checkbox", key = "poisonEnabled", label = "Show poisons bar", section = "Poisons",
          default = poisonDefault, allowWhenDisabled = true, get = function() return poisonEnabled end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid poisons display setting") return end
              poisonEnabled = v refreshRuntime()
          end, tooltip = "Enabled by default for rogues. The poisons bar is independent of the consumables bar." },
        { type = "checkbox", key = "poisonLocked", label = "Lock poisons bar", section = "Poisons",
          default = true, allowWhenDisabled = true, get = function() return poisonLocked end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid poisons lock setting") return end
              poisonLocked = v layoutPoisons()
          end, tooltip = "Unlock to move the poisons bar out of combat." },
        { type = "checkbox", key = "showPoisonRanks", label = "Show all poison ranks in manager", section = "Poisons",
          default = false, allowWhenDisabled = true, hidden = true, get = function() return showPoisonRanks end, set = function(v)
              if type(v) ~= "boolean" then notify("invalid poison rank display setting") return end
              showPoisonRanks = v
              if Module.poisonEditor and Module.poisonEditor:IsShown() then Module.poisonEditor:Refresh() end
          end },
        { type = "dropdown", key = "mainItem", label = "Main-hand item", section = "Weapons",
          default = "20749", choices = weaponChoices, allowWhenDisabled = true,
          get = function() return weaponItems.main end, set = function(v) Module:SetWeaponItem("main", v) end },
        { type = "dropdown", key = "offItem", label = "Off-hand item", section = "Weapons",
          default = "20749", choices = weaponChoices, allowWhenDisabled = true,
          get = function() return weaponItems.off end, set = function(v) Module:SetWeaponItem("off", v) end },
    }
    for _, entry in ipairs(items) do
        options[#options + 1] = {
            type = "checkbox", key = entry.key, label = entry.label, section = "Bars",
            default = false, allowWhenDisabled = true, hidden = true,
            get = function() return selected[entry.key] == true end,
            set = function(v) setSelection(entry, v) end,
            tooltip = entry.instant and "Tracks bag count, not a buff or cooldown. Click to use this item."
                or entry.hand and "Tracks any temporary enchant or imbue on this hand, not the selected item's identity."
                or entry.sharedEffect and "Other items can share this buff, including different strengths. Click to use this item."
                or "Track this buff and click its icon to use the item.",
        }
    end
    for _, entry in ipairs(poisonEntries) do
        options[#options + 1] = {
            type = "checkbox", key = entry.key, label = entry.label, section = "Poisons",
            default = false, allowWhenDisabled = true, hidden = true,
            get = function() return selected[entry.key] == true end,
            set = function(v) setSelection(entry, v) end,
        }
    end
    return { name = "Consumables", enabledKey = "enabled", options = options,
        fallbackSections = true, fallbackGroups = { "Bars", "Visibility", "Behavior", "Poisons", "Weapons" },
        action = { section = "Bars", label = "Consumable bars", button = "Manage consumables...", run = function() Module:ToggleEditor() end,
            tooltip = "Manage bars and tracked items. Borders: green active, yellow missing, white recovery item in stock, red out of stock, blue or ? unknown." },
        actions = { { section = "Poisons", label = "Tracked poisons", button = "Manage poisons...", run = function() Module:ToggleEditor(true) end,
            tooltip = "Search and select the poisons shown on the separate bar." } } }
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

function Module:ToggleEditor(isPoison)
    local key = isPoison and "poisonEditor" or "editor"
    if not self[key] then self[key] = self:CreateEditor(isPoison) end
    if self[key]:IsShown() then self[key]:Hide() else self[key]:Show() end
end

function Module:CreateEditor(isPoison)
    local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    panel:SetSize(620, 550)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
        insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    panel:SetBackdropColor(0.06, 0.05, 0.04, 1)
    panel:EnableMouse(true)
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, -20)
    title:SetText(isPoison and "Manage poisons" or "Manage consumables")
    if not isPoison then
        panel.activeBar = 1
        panel.barPrevious = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        panel.barPrevious:SetSize(42, 24)
        panel.barPrevious:SetPoint("TOPLEFT", 20, -48)
        panel.barPrevious:SetText("<")
        panel.barPrevious:SetScript("OnClick", function()
            panel.confirmRemove:Hide()
            panel.activeBar = math.max(1, panel.activeBar - 1)
            panel:Refresh()
        end)
        panel.barLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        panel.barLabel:SetPoint("TOPLEFT", 70, -53)
        panel.barLabel:SetWidth(110)
        panel.barNext = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        panel.barNext:SetSize(42, 24)
        panel.barNext:SetPoint("TOPLEFT", 182, -48)
        panel.barNext:SetText(">")
        panel.barNext:SetScript("OnClick", function()
            panel.confirmRemove:Hide()
            panel.activeBar = math.min(#bars, panel.activeBar + 1)
            panel:Refresh()
        end)
        panel.barLock = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        panel.barLock:SetSize(24, 24)
        panel.barLock:SetPoint("TOPLEFT", 250, -48)
        local lockLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lockLabel:SetPoint("LEFT", panel.barLock, "RIGHT", 3, 0)
        lockLabel:SetText("Lock selected bar")
        panel.barLock:SetScript("OnClick", function(self)
            local bar = bars[panel.activeBar]
            bar.locked = self:GetChecked() == true
            layout()
            addon.SaveSettings()
            panel:Refresh()
        end)
        panel.barAdd = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        panel.barAdd:SetSize(80, 24)
        panel.barAdd:SetPoint("TOPRIGHT", -110, -48)
        panel.barAdd:SetText("Add")
        panel.barAdd:SetScript("OnClick", function()
            panel.confirmRemove:Hide()
            createBar()
            panel.activeBar = #bars
            layout()
            panel:Refresh()
            addon.SaveSettings()
        end)
        panel.barRemove = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        panel.barRemove:SetSize(80, 24)
        panel.barRemove:SetPoint("TOPRIGHT", -20, -48)
        panel.barRemove:SetText("Remove")
        panel.barRemove:SetScript("OnClick", function()
            if combat() then notify("bars cannot be removed in combat") return end
            if panel.activeBar == 1 then notify("bar 1 cannot be removed") return end
            panel.confirmRemove.bar = bars[panel.activeBar]
            panel.confirmRemove.message:SetText("Remove bar " .. panel.activeBar .. " and its tracked selections?")
            panel.confirmRemove:Show()
        end)
    end
    local searchY = isPoison and -55 or -82
    local searchLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    searchLabel:SetPoint("TOPLEFT", 20, searchY)
    searchLabel:SetText("Search")
    panel.search = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    panel.search:SetSize(470, 24)
    panel.search:SetPoint("TOPLEFT", 95, searchY + 5)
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
    local filterY = isPoison and -82 or -108
    for index, name in ipairs({ "All", "Tracked", "In bags" }) do
        filterButton(name, 20 + (index - 1) * 95, filterY, 90, panel.viewButtons, "view")
    end
    panel.clearFilters = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    panel.clearFilters:SetSize(115, 24)
    panel.clearFilters:SetPoint("TOPRIGHT", -20, filterY)
    panel.clearFilters:SetText("Clear filters")
    panel.clearFilters:SetScript("OnClick", function()
        panel.view, panel.category = "All", "All"
        panel.search:SetText("")
        panel.scroll:SetVerticalScroll(0)
        panel:Refresh()
    end)
    if not isPoison then
        panel.barReset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        panel.barReset:SetSize(110, 24)
        panel.barReset:SetPoint("TOPRIGHT", -145, filterY)
        panel.barReset:SetText("Reset position")
        panel.barReset:SetScript("OnClick", function()
            if combat() then notify("bar positions cannot be reset in combat") return end
            local bar = bars[panel.activeBar]
            bar.position = { x = 0, y = -160 }
            bar.positionPending = true
            layout()
            addon.SaveSettings()
            panel:Refresh()
        end)
    end
    if not isPoison then
        for index, name in ipairs({ "All", "Flasks", "Elixirs", "Food", "Drinks", "Potions", "Recovery", "Weapons", "Other" }) do
            filterButton(name, 20 + (index - 1) * 64, -138, 60, panel.categoryButtons, "category")
        end
    else
        panel.showRanks = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        panel.showRanks:SetSize(24, 24)
        panel.showRanks:SetPoint("TOPLEFT", 20, -112)
        local label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("LEFT", panel.showRanks, "RIGHT", 3, 0)
        label:SetText("Show all ranks (select individually)")
        panel.showRanks:SetScript("OnClick", function(self)
            showPoisonRanks = self:GetChecked() == true
            panel:Refresh()
            addon.SaveSettings()
        end)
    end

    panel.scroll = CreateFrame("ScrollFrame", isPoison and "SabotonPoisonsEditorScrollFrame" or "SabotonConsumablesEditorScrollFrame", panel, "UIPanelScrollFrameTemplate")
    panel.scroll:SetPoint("TOPLEFT", 20, isPoison and -145 or -171)
    panel.scroll:SetSize(555, isPoison and 355 or 329)
    panel.content = CreateFrame("Frame", nil, panel.scroll)
    panel.content:SetSize(545, 1)
    panel.scroll:SetScrollChild(panel.content)
    panel.empty = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    panel.empty:SetPoint("TOP", 0, -180)
    panel.empty:SetText("No matches. Use Clear filters to see all items.")
    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("BOTTOMLEFT", 20, isPoison and 20 or 32)
    hint:SetText(isPoison and "Automatic families and individual ranks can be tracked independently."
        or "Click a row to track or untrack. Items in bags appear first.")
    if not isPoison then
        panel.movementHint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        panel.movementHint:SetPoint("BOTTOMLEFT", 20, 15)
    end
    panel.rows = {}
    for _, entry in ipairs(isPoison and poisonEntries or items) do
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
            local tracking
            if isPoison then tracking = selected[entry.key]
            else tracking = bars[panel.activeBar].selected[entry.key] end
            setSelection(entry, not tracking, panel.activeBar)
            addon.SaveSettings()
        end)
        row:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. displayItemID(entry))
            if entry.ranks then
                GameTooltip:AddLine("Automatically uses the highest learned rank found in your Poisons profession.", 1, 0.82, 0, true)
                if not itemID(entry) then GameTooltip:AddLine("Learn a recipe and open the Poisons profession to identify the rank.", 1, 0.82, 0, true) end
            elseif entry.hand then
                GameTooltip:AddLine("Tracks any temporary enchant or imbue on this hand, not the selected item's identity.", 1, 0.82, 0, true)
            elseif entry.instant then
                GameTooltip:AddLine("Tracks bag count, not a buff or cooldown.", 1, 0.82, 0, true)
            elseif entry.sharedEffect then
                GameTooltip:AddLine("Other items can share this buff, including different strengths.", 1, 0.82, 0, true)
            end
            local tracking
            if isPoison then tracking = selected[entry.key]
            else tracking = bars[panel.activeBar].selected[entry.key] end
            GameTooltip:AddLine("Click to " .. (tracking and "stop tracking." or "track."), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        panel.rows[#panel.rows + 1] = row
    end

    if not isPoison then
        local confirm = CreateFrame("Frame", nil, panel, "BackdropTemplate")
        confirm:SetSize(360, 120)
        confirm:SetPoint("CENTER")
        confirm:SetFrameLevel(panel:GetFrameLevel() + 20)
        confirm:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
            insets = { left = 6, right = 6, top = 6, bottom = 6 } })
        confirm:SetBackdropColor(0.06, 0.05, 0.04, 1)
        confirm:EnableMouse(true)
        confirm.message = confirm:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        confirm.message:SetPoint("TOP", 0, -22)
        confirm.message:SetWidth(320)
        local remove = CreateFrame("Button", nil, confirm, "UIPanelButtonTemplate")
        remove:SetSize(110, 24)
        remove:SetPoint("BOTTOMLEFT", 55, 20)
        remove:SetText("Remove")
        confirm.remove = remove
        local cancel = CreateFrame("Button", nil, confirm, "UIPanelButtonTemplate")
        cancel:SetSize(110, 24)
        cancel:SetPoint("BOTTOMRIGHT", -55, 20)
        cancel:SetText("Cancel")
        confirm.cancel = cancel
        cancel:SetScript("OnClick", function() confirm:Hide() end)
        remove:SetScript("OnClick", function()
            if combat() then notify("bars cannot be removed in combat") return end
            local index
            for i = 2, #bars do if bars[i] == confirm.bar then index = i break end end
            if not index then notify("selected bar is no longer available") confirm:Hide() return end
            local bar = table.remove(bars, index)
            for _, button in pairs(bar.buttons) do button.active = false end
            bar.locked = true
            if bar.frame then
                bar.frame:Hide()
                addon.TimerBars.RefreshMovable(bar.frame.handle)
            end
            spareBars[#spareBars + 1] = bar
            panel.activeBar = math.min(panel.activeBar, #bars)
            confirm:Hide()
            layout()
            panel:Refresh()
            addon.SaveSettings()
        end)
        confirm:Hide()
        panel.confirmRemove = confirm
    end

    function panel:Refresh()
        local query = self.search:GetText():lower()
        local selection = isPoison and selected or bars[self.activeBar].selected
        local matches = {}
        for _, row in ipairs(self.rows) do
            local entry, label = row.entry, itemLabel(row.entry)
            local id = itemID(entry)
            local count, readable
            if id then count, readable = entryCount(entry) end
            local owned = readable and count > 0
            row:Hide()
            if (not isPoison or entry.ranks or showPoisonRanks)
                and (self.view == "All" or (self.view == "Tracked" and selection[entry.key])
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
            local texture = read(C_Item and C_Item.GetItemIconByID, "item icon", displayItemID(entry))
            row.icon:SetTexture(texture or 134400)
            row.name:SetText(match.label .. (entry.ranks and " (automatic)" or ""))
            row.count:SetText("Bags: " .. (match.readable and tostring(match.count) or "?"))
            row.tracked:SetText(selection[entry.key] and "[x] Tracked" or "[ ] Track")
            row:Show()
        end
        local height = math.max(1, #matches * 36)
        self.content:SetHeight(height)
        self.empty:SetShown(#matches == 0)
        local maxScroll = math.max(0, height - (isPoison and 355 or 329))
        if self.scroll:GetVerticalScroll() > maxScroll then
            self.scroll:SetVerticalScroll(maxScroll)
        end
        for name, button in pairs(self.viewButtons) do
            button:SetText(name == self.view and ("[" .. name .. "]") or name)
        end
        for name, button in pairs(self.categoryButtons) do
            button:SetText(name == self.category and ("[" .. name .. "]") or name)
        end
        if self.showRanks then self.showRanks:SetChecked(showPoisonRanks) end
        if self.barLabel then
            self.barLabel:SetText("Bar " .. self.activeBar .. " of " .. #bars)
            self.barPrevious:SetEnabled(self.activeBar > 1)
            self.barNext:SetEnabled(self.activeBar < #bars)
            self.barLock:SetChecked(bars[self.activeBar].locked)
            self.barRemove:SetEnabled(self.activeBar > 1 and not combat())
            self.barReset:SetEnabled(not combat())
            self.movementHint:SetText(combat() and "Bar changes apply after combat; reset and removal are unavailable."
                or "Drag an unlocked bar by its handle or icons; Alt-drag while locked.")
        end
    end
    panel:Hide()
    panel:SetScript("OnShow", function()
        if panel.confirmRemove then panel.confirmRemove:Hide() end
        panel:Refresh()
    end)
    return panel
end

function Module:GetPersistentState()
    local ranks = {}
    for key, value in pairs(poisonRanks) do ranks[key] = value end
    local savedBars = {}
    for index, bar in ipairs(bars) do
        local selection = {}
        for key, value in pairs(bar.selected) do
            if value == true then selection[key] = true end
        end
        savedBars[index] = {
            position = bar.position and { x = bar.position.x, y = bar.position.y } or nil,
            locked = bar.locked,
            selected = selection,
        }
    end
    return {
        position = bars[1].position and { x = bars[1].position.x, y = bars[1].position.y } or nil,
        bars = savedBars,
        poisonPosition = poisonPosition,
        poisonRanks = ranks,
    }
end

function Module:LoadPersistentState(state)
    if type(state) ~= "table" then return end
    if type(state.poisonRanks) == "table" then
        poisonRanks = {}
        for _, group in ipairs(poisonGroups) do
            for _, rank in ipairs(group.ranks) do
                if state.poisonRanks[group.key] == rank.item then poisonRanks[group.key] = rank.item end
            end
        end
        if poisonFrame then layoutPoisons() end
    end
    local function validPosition(value)
        if type(value) ~= "table" then return nil end
        local x, y = value.x, value.y
        if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y
            or math.abs(x) > 10000 or math.abs(y) > 10000 then return nil end
        return { x = x, y = y }
    end
    if type(state.bars) == "table" then
        for index, savedBar in ipairs(state.bars) do
            if type(savedBar) == "table" then
                while #bars < index do createBar() end
                local bar = bars[index]
                if type(savedBar.locked) == "boolean" then bar.locked = savedBar.locked end
                if type(savedBar.selected) == "table" then
                    for _, entry in ipairs(items) do
                        local value = savedBar.selected[entry.key]
                        bar.selected[entry.key] = type(value) == "boolean" and value or nil
                    end
                end
                bar.position = validPosition(savedBar.position) or bar.position
            end
        end
    end
    local oldPosition, newPoisonPosition = validPosition(state.position), validPosition(state.poisonPosition)
    if oldPosition then bars[1].position = oldPosition
    elseif type(state.bars) == "table" and type(state.bars[1]) == "table" then
        bars[1].position = validPosition(state.bars[1].position) or bars[1].position
    end
    for _, bar in ipairs(bars) do
        if bar.position then
            bar.positionPending = true
            if bar.frame and not combat() then
                bar.frame:ClearAllPoints()
                bar.frame:SetPoint("CENTER", UIParent, "CENTER", bar.position.x, bar.position.y)
                bar.positionPending = false
            end
        end
    end
    if newPoisonPosition then
        poisonPosition, poisonPositionPending = newPoisonPosition, true
        if poisonFrame and not combat() then
            poisonFrame:ClearAllPoints()
            poisonFrame:SetPoint("CENTER", UIParent, "CENTER", poisonPosition.x, poisonPosition.y)
            poisonPositionPending = false
        end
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
