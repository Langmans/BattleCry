-- A simulated WoW client: the API BattleCry and the Ace3 libraries touch, with every value a
-- test may want to vary exposed on the client object. NewClient() resets the globals and loads the
-- .toc's files (Ace3 included) into a fresh namespace, so tests never share state. The load order
-- and the .toc's metadata come from tests/helper.lua (TOC_FILES, TOC_METADATA, TOC_SAVED).

-- What a hidden value looks like to the addon: only issecretvalue tells it apart.
SECRET = setmetatable({}, {
    __tostring = function()
        return "<secret>"
    end,
})

---A file's source as the client gets it: from a release, where the packager comments out every line
---between `--@debug@` and `--@end-debug@`, unless `dev` (a copy straight from the repository).
---The line count stays, so coverage still points at the right lines.
---@type table<string, string>
local packaged = {}
---@param file string
---@param dev boolean
---@return string
function AsPackaged(file, dev)
    local key = (dev and "dev:" or "release:") .. file
    if packaged[key] then return packaged[key] end
    local handle = assert(io.open(file, "rb"))
    local source = handle:read("*a")
    handle:close()
    if dev or not source:find("--@debug@", 1, true) then
        packaged[key] = source
        return source
    end
    local lines, inDebug = {}, false
    for line in (source .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("^%s*%-%-@end%-debug@") then
            inDebug = false
        elseif inDebug then
            line = "--" .. line
        elseif line:match("^%s*%-%-@debug@") then
            inDebug = true
        end
        lines[#lines + 1] = line
    end
    packaged[key] = table.concat(lines, "\n")
    return packaged[key]
end

---Compiled once per run: a file's chunk runs again for every client, each time from the top.
---@type table<string, function>
local chunks = {}
---@param file string
---@param dev boolean
---@return function
function Chunk(file, dev)
    local key = (dev and "dev:" or "release:") .. file
    chunks[key] = chunks[key] or assert(loadstring(AsPackaged(file, dev), "@" .. file))
    return chunks[key]
end

---Packs varargs with their count, nils included (Lua 5.1 has no table.pack).
local function pack(...)
    return { n = select("#", ...), ... }
end

-- WoW's Lua 5.1 passes xpcall's extra arguments on to the function, as Lua 5.2 does; plain 5.1
-- drops them. Ace3 relies on it (AceAddon calls OnInitialize as xpcall(func, handler, addon)).
local plainXpcall = xpcall
function xpcall(func, handler, ...)
    local args = pack(...)
    return plainXpcall(function()
        return func(unpack(args, 1, args.n))
    end, handler)
end

---@class TestClientOptions
---@field saved table? BattleCryDB as the saved file left it
---@field modules fun(addon: BattleCry)? creates test modules after the files load, before login
---@field dev boolean? a copy straight from the repository: `--@debug@` blocks run (the DevProbe)
---@field oldChatAPI boolean? the global SendChatMessage instead of C_ChatInfo's
---@field class string? the player's class file, PALADIN by default
---@field inCombat boolean? in combat from the start, as after a /reload mid-fight
---@field messageQueue boolean? the MessageQueue addon loaded before BattleCry
---@field noGroupFinder boolean? a client without group finder groups or instance chat
---@field loaded string[]? other addons loaded beside BattleCry, by folder name
---@field locale string? the client's language (GetLocale), enUS by default
---@field race string? the player's race file (Dwarf, Scourge, NightElf...), Human by default
---@field client "forever"|"classic"|"sod"|"tbc"|"wrath"? the client: WoW: Forever by default, or Classic Era (its spells, no trait talents), plain or in the Season of Discovery, Burning Crusade Classic, or Wrath Classic

-- The spells the simulated WoW: Forever client knows: id -> name. Two IDs with one name are two
-- ranks. CLASSIC_SPELLS below makes Classic Era's from it.
local FOREVER_SPELLS = {
    -- The pets' spells: a boar's Charge, the warlock's demons'.
    [7371] = "Charge",
    [24450] = "Prowl",
    [23099] = "Dash",
    [24604] = "Furious Howl",
    [24423] = "Demoralizing Screech",
    [26064] = "Shell Shield",
    [24640] = "Scorpid Poison",
    [24844] = "Lightning Breath",
    [26090] = "Thunderstomp",
    [17767] = "Consume Shadows",
    [6358] = "Seduction",
    [7814] = "Lash of Pain",
    [6360] = "Soothing Kiss",
    [7870] = "Lesser Invisibility",
    [2947] = "Fire Shield",
    [4511] = "Phase Shift",
    [7812] = "Sacrifice",
    [17735] = "Suffering",
    [19244] = "Spell Lock",
    [19505] = "Devour Magic",
    -- WoW: Forever's own class spells.
    [1311649] = "Seal of Fury",
    [1310994] = "Swift Judgement",
    [1310222] = "Spearing Strike",
    [402927] = "Victory Rush",
    [1293241] = "Summon Hawk",
    [1317257] = "Strider Kick",
    [1310687] = "Sniper Shot",
    [1310911] = "Light's Vigil",
    [1311015] = "Templar's Bulwark",
    [1310897] = "Voice of Truth",
    [417141] = "Berserk",
    [1310703] = "Venom",
    [399956] = "Mutilate",
    [402174] = "Penance",
    [401859] = "Prayer of Mending",
    [407632] = "Hammer of the Righteous",
    [401502] = "Frostfire Bolt",
    [414644] = "Lacerate",
    [1297659] = "Teleport: Dalaran",
    [1316697] = "Wrack",
    [437169] = "Portal of Summoning",
    [28270] = "Polymorph: Cow",
    [10053] = "Conjure Mana Citrine",
    [10054] = "Conjure Mana Ruby",
    [401937] = "Binding Heal",
    [1277370] = "Divine Grace",
    [1277331] = "Chastise",
    [1277324] = "Dark Sacrifice",
    [1277455] = "Confounding Flash",
    [1277462] = "Contingency Plan",
    [36936] = "Totemic Recall",
    [437009] = "Totemic Projection",
    [408341] = "Fire Nova",
    [408490] = "Lava Burst",
    [408510] = "Water Shield",
    [408521] = "Riptide",
    [425336] = "Rage of the Farseer",
    [1326053] = "Frost Blast",
    [400574] = "Arcane Blast",
    [1326079] = "Arcane Wrath",
    [400640] = "Ice Lance",
    [3552] = "Conjure Mana Jade",
    [713] = "Summon Incubus",
    [1225228] = "Bane of Havoc",
    [412758] = "Incinerate",
    [437138] = "Revive",
    [407995] = "Primal Bite",
    [1322605] = "Shifting Power",
    [408120] = "Wild Growth",
    -- The racials, WoW: Forever's actives.
    [1259718] = "Will to Survive",
    [1259799] = "Elune's Light",
    [1259823] = "Eureka!",
    [1299026] = "Shatter Curse",
    [1260270] = "Rapid Regeneration",
    [1259416] = "Walk on Air",
    [1259705] = "Read Leyline",
    [1259686] = "Skysight",
    [1259918] = "Plainsrunning",
    [20600] = "Perception",
    [20594] = "Stoneform",
    [20580] = "Shadowmeld",
    [20589] = "Escape Artist",
    [20572] = "Blood Fury",
    [7744] = "Will of the Forsaken",
    [20577] = "Cannibalize",
    [20549] = "War Stomp",
    [20554] = "Berserking",
    [20271] = "Judgement",
    [6603] = "Auto Attack",
    [679] = "Holy Strike",
    [635] = "Holy Light",
    [639] = "Holy Light", -- rank 2
    [642] = "Divine Shield",
    [633] = "Lay on Hands",
    [7328] = "Redemption",
    [853] = "Hammer of Justice",
    [879] = "Exorcism",
    [20925] = "Holy Shield",
    [20473] = "Holy Shock",
    [21084] = "Seal of Righteousness",
    [21082] = "Seal of the Crusader",
    [498] = "Divine Protection",
    [5573] = "Divine Protection", -- rank 2
    [8690] = "Hearthstone",
    [19740] = "Blessing of Might",
    [19742] = "Blessing of Wisdom",
    [20217] = "Blessing of Kings",
    [20911] = "Blessing of Sanctuary",
    [1022] = "Blessing of Protection",
    [1044] = "Blessing of Freedom",
    [465] = "Devotion Aura",
    [7294] = "Retribution Aura",
    [19746] = "Concentration Aura",
    [19876] = "Shadow Resistance Aura",
    [1152] = "Purify",
    [19750] = "Flash of Light",
    [20164] = "Seal of Justice",
    [20165] = "Seal of Light",
    [20375] = "Seal of Command",
    [26573] = "Consecration",
    [25780] = "Righteous Fury",
    [5502] = "Sense Undead",
    [2878] = "Turn Undead",
    [19752] = "Divine Intervention",
    [20216] = "Divine Favor",
    [20218] = "Sanctity Aura",
    [20066] = "Repentance",
    [19888] = "Frost Resistance Aura",
    [19891] = "Fire Resistance Aura",
    [20166] = "Seal of Wisdom",
    [13819] = "Summon Warhorse",
    [23214] = "Summon Charger",
    [4987] = "Cleanse",
    [24275] = "Hammer of Wrath",
    [6940] = "Blessing of Sacrifice",
    [2812] = "Holy Wrath",
    [25782] = "Greater Blessing of Might",
    [25894] = "Greater Blessing of Wisdom",
    [25898] = "Greater Blessing of Kings",
    [25899] = "Greater Blessing of Sanctuary",
    -- The hunter's.
    [1130] = "Hunter's Mark",
    [3044] = "Arcane Shot",
    [5116] = "Concussive Shot",
    [2643] = "Multi-Shot",
    [19434] = "Aimed Shot",
    [1510] = "Volley",
    [3045] = "Rapid Fire",
    [20736] = "Distracting Shot",
    [19503] = "Scatter Shot",
    [19801] = "Tranquilizing Shot",
    [1543] = "Flare",
    [1978] = "Serpent Sting",
    [3043] = "Scorpid Sting",
    [3034] = "Viper Sting",
    [19386] = "Wyvern Sting",
    [2973] = "Raptor Strike",
    [1495] = "Mongoose Bite",
    [2974] = "Wing Clip",
    [19306] = "Counterattack",
    [19263] = "Deterrence",
    [781] = "Disengage",
    [5384] = "Feign Death",
    [1499] = "Freezing Trap",
    [13809] = "Frost Trap",
    [13795] = "Immolation Trap",
    [13813] = "Explosive Trap",
    [13165] = "Aspect of the Hawk",
    [13163] = "Aspect of the Monkey",
    [5118] = "Aspect of the Cheetah",
    [13159] = "Aspect of the Pack",
    [13161] = "Aspect of the Beast",
    [20043] = "Aspect of the Wild",
    [19506] = "Trueshot Aura",
    [883] = "Call Pet",
    [2641] = "Dismiss Pet",
    [982] = "Revive Pet",
    [136] = "Mend Pet",
    [1515] = "Tame Beast",
    [1513] = "Scare Beast",
    [1462] = "Beast Lore",
    [1002] = "Eyes of the Beast",
    [19577] = "Intimidation",
    [19574] = "Bestial Wrath",
    [6197] = "Eagle Eye",
    [6991] = "Feed Pet",
    -- The warrior's.
    [2457] = "Battle Stance",
    [71] = "Defensive Stance",
    [2458] = "Berserker Stance",
    [100] = "Charge",
    [20252] = "Intercept",
    [78] = "Heroic Strike",
    [845] = "Cleave",
    [772] = "Rend",
    [1715] = "Hamstring",
    [7384] = "Overpower",
    [5308] = "Execute",
    [1464] = "Slam",
    [6343] = "Thunder Clap",
    [1680] = "Whirlwind",
    [12294] = "Mortal Strike",
    [23881] = "Bloodthirst",
    [12809] = "Concussion Blow",
    [355] = "Taunt",
    [694] = "Mocking Blow",
    [7386] = "Sunder Armor",
    [6572] = "Revenge",
    [72] = "Shield Bash",
    [2565] = "Shield Block",
    [23922] = "Shield Slam",
    [871] = "Shield Wall",
    [12975] = "Last Stand",
    [1161] = "Challenging Shout",
    [676] = "Disarm",
    [6673] = "Battle Shout",
    [1160] = "Demoralizing Shout",
    [5246] = "Intimidating Shout",
    [12323] = "Piercing Howl",
    [6552] = "Pummel",
    [2687] = "Bloodrage",
    [18499] = "Berserker Rage",
    [1719] = "Recklessness",
    [20230] = "Retaliation",
    [12292] = "Sweeping Strikes",
    [12328] = "Death Wish",
    -- The rogue's.
    [1752] = "Sinister Strike",
    [53] = "Backstab",
    [16511] = "Hemorrhage",
    [14278] = "Ghostly Strike",
    [14251] = "Riposte",
    [1776] = "Gouge",
    [1766] = "Kick",
    [2098] = "Eviscerate",
    [5171] = "Slice and Dice",
    [1943] = "Rupture",
    [8647] = "Expose Armor",
    [408] = "Kidney Shot",
    [1784] = "Stealth",
    [1856] = "Vanish",
    [8676] = "Ambush",
    [703] = "Garrote",
    [1833] = "Cheap Shot",
    [6770] = "Sap",
    [921] = "Pick Pocket",
    [1725] = "Distract",
    [14183] = "Premeditation",
    [2983] = "Sprint",
    [5277] = "Evasion",
    [1966] = "Feint",
    [2094] = "Blind",
    [14185] = "Preparation",
    [13877] = "Blade Flurry",
    [13750] = "Adrenaline Rush",
    [14177] = "Cold Blood",
    [1804] = "Pick Lock",
    [1842] = "Disarm Trap",
    [2836] = "Detect Traps",
    -- The mage's.
    [5143] = "Arcane Missiles",
    [1449] = "Arcane Explosion",
    [1459] = "Arcane Intellect",
    [23028] = "Arcane Brilliance",
    [118] = "Polymorph",
    [2139] = "Counterspell",
    [1953] = "Blink",
    [1463] = "Mana Shield",
    [12051] = "Evocation",
    [604] = "Dampen Magic",
    [1008] = "Amplify Magic",
    [475] = "Remove Lesser Curse",
    [130] = "Slow Fall",
    [2855] = "Detect Magic",
    [12043] = "Presence of Mind",
    [12042] = "Arcane Power",
    [133] = "Fireball",
    [2136] = "Fire Blast",
    [2948] = "Scorch",
    [2120] = "Flamestrike",
    [11366] = "Pyroblast",
    [11113] = "Blast Wave",
    [11129] = "Combustion",
    [543] = "Fire Ward",
    [116] = "Frostbolt",
    [122] = "Frost Nova",
    [10] = "Blizzard",
    [120] = "Cone of Cold",
    [11958] = "Ice Block",
    [12472] = "Cold Snap",
    [11426] = "Ice Barrier",
    [6143] = "Frost Ward",
    [168] = "Frost Armor",
    [7302] = "Ice Armor",
    [6117] = "Mage Armor",
    [587] = "Conjure Food",
    [5504] = "Conjure Water",
    [759] = "Conjure Mana Agate",
    [3561] = "Teleport: Stormwind",
    [3562] = "Teleport: Ironforge",
    [3565] = "Teleport: Darnassus",
    [3567] = "Teleport: Orgrimmar",
    [3563] = "Teleport: Undercity",
    [3566] = "Teleport: Thunder Bluff",
    [10059] = "Portal: Stormwind",
    [11416] = "Portal: Ironforge",
    [11419] = "Portal: Darnassus",
    [11417] = "Portal: Orgrimmar",
    [11418] = "Portal: Undercity",
    [11420] = "Portal: Thunder Bluff",
    -- The warlock's.
    [686] = "Shadow Bolt",
    [348] = "Immolate",
    [5676] = "Searing Pain",
    [6353] = "Soul Fire",
    [5740] = "Rain of Fire",
    [1949] = "Hellfire",
    [17962] = "Conflagrate",
    [17877] = "Shadowburn",
    [172] = "Corruption",
    [980] = "Bane of Agony",
    [702] = "Curse of Weakness",
    [704] = "Curse of Recklessness",
    [1714] = "Curse of Tongues",
    [440892] = "Curse of the Elements",
    [17862] = "Curse of Shadow",
    [18223] = "Curse of Exhaustion",
    [603] = "Bane of Doom",
    [18288] = "Amplify Curse",
    [18265] = "Siphon Life",
    [689] = "Drain Life",
    [5138] = "Drain Mana",
    [1120] = "Drain Soul",
    [1454] = "Life Tap",
    [18220] = "Dark Pact",
    [6789] = "Death Coil",
    [5782] = "Fear",
    [5484] = "Howl of Terror",
    [710] = "Banish",
    [1098] = "Subjugate Demon",
    [688] = "Summon Imp",
    [697] = "Summon Voidwalker",
    [712] = "Summon Succubus",
    [691] = "Summon Felhunter",
    [18708] = "Fel Domination",
    [18788] = "Demonic Sacrifice",
    [19028] = "Soul Link",
    [755] = "Health Funnel",
    [1122] = "Inferno",
    [18540] = "Ritual of Doom",
    [5784] = "Summon Felsteed",
    [23161] = "Summon Dreadsteed",
    [698] = "Ritual of Summoning",
    [20707] = "Soulstone Resurrection",
    [20022] = "Create Soulstone",
    [5699] = "Create Healthstone",
    [2362] = "Create Spellstone",
    [17951] = "Create Firestone",
    [687] = "Demon Skin",
    [706] = "Demon Armor",
    [6229] = "Shadow Ward",
    [5697] = "Unending Breath",
    [132] = "Detect Invisibility",
    [126] = "Eye of Kilrogg",
    [5500] = "Sense Demons",
    -- The druid's.
    [5185] = "Healing Touch",
    [774] = "Rejuvenation",
    [8936] = "Regrowth",
    [18562] = "Swiftmend",
    [17116] = "Nature's Swiftness",
    [740] = "Tranquility",
    [20484] = "Rebirth",
    [29166] = "Innervate",
    [2782] = "Remove Curse",
    [8946] = "Cure Poison",
    [2893] = "Abolish Poison",
    [1126] = "Mark of the Wild",
    [21849] = "Gift of the Wild",
    [467] = "Thorns",
    [22812] = "Barkskin",
    [16689] = "Nature's Grasp",
    [5176] = "Wrath",
    [8921] = "Moonfire",
    [2912] = "Starfire",
    [16914] = "Hurricane",
    [5570] = "Insect Swarm",
    [770] = "Faerie Fire",
    [339] = "Entangling Roots",
    [2637] = "Hibernate",
    [2908] = "Soothe Animal",
    [24858] = "Moonkin Form",
    [5487] = "Bear Form",
    [9634] = "Dire Bear Form",
    [768] = "Cat Form",
    [783] = "Travel Form",
    [1066] = "Aquatic Form",
    [18960] = "Teleport: Moonglade",
    [6795] = "Growl",
    [6807] = "Maul",
    [779] = "Swipe",
    [99] = "Demoralizing Roar",
    [5209] = "Challenging Roar",
    [5211] = "Bash",
    [5229] = "Enrage",
    [22842] = "Frenzied Regeneration",
    [16979] = "Feral Charge (Bear)",
    [16857] = "Faerie Fire (Feral)",
    [1082] = "Claw",
    [1822] = "Rake",
    [5221] = "Shred",
    [22568] = "Ferocious Bite",
    [1079] = "Rip",
    [5217] = "Tiger's Fury",
    [1850] = "Dash",
    [8998] = "Cower",
    [5215] = "Prowl",
    [6785] = "Ravage",
    [9005] = "Pounce",
    -- The shaman's.
    [331] = "Healing Wave",
    [8004] = "Lesser Healing Wave",
    [1064] = "Chain Heal",
    [2008] = "Ancestral Spirit",
    [16188] = "Nature's Swiftness",
    [526] = "Cure Poison",
    [2870] = "Cure Disease",
    [370] = "Purge",
    [403] = "Lightning Bolt",
    [421] = "Chain Lightning",
    [8042] = "Earth Shock",
    [8050] = "Flame Shock",
    [8056] = "Frost Shock",
    [324] = "Lightning Shield",
    [16166] = "Elemental Mastery",
    [17364] = "Stormstrike",
    [8017] = "Rockbiter Weapon",
    [8024] = "Flametongue Weapon",
    [8033] = "Frostbrand Weapon",
    [8232] = "Windfury Weapon",
    [2645] = "Ghost Wolf",
    [16190] = "Mana Tide Totem",
    [8143] = "Tremor Totem",
    [8071] = "Stoneskin Totem",
    [2484] = "Earthbind Totem",
    [5730] = "Stoneclaw Totem",
    [8075] = "Strength of Earth Totem",
    [3599] = "Searing Totem",
    [1535] = "Fire Nova Totem",
    [8190] = "Magma Totem",
    [8181] = "Frost Resistance Totem",
    [8227] = "Flametongue Totem",
    [8184] = "Fire Resistance Totem",
    [5394] = "Healing Stream Totem",
    [5675] = "Mana Spring Totem",
    [8166] = "Poison Cleansing Totem",
    [8170] = "Disease Cleansing Totem",
    [8177] = "Grounding Totem",
    [10595] = "Nature Resistance Totem",
    [8512] = "Windfury Totem",
    [6495] = "Sentry Totem",
    [15107] = "Windwall Totem",
    [8835] = "Grace of Air Totem",
    [25908] = "Tranquil Air Totem",
    [6196] = "Far Sight",
    [131] = "Water Breathing",
    [546] = "Water Walking",
    [556] = "Astral Recall",
    -- The priest's.
    [2050] = "Lesser Heal",
    [2054] = "Heal",
    [2060] = "Greater Heal",
    [2061] = "Flash Heal",
    [139] = "Renew",
    [596] = "Prayer of Healing",
    [15237] = "Holy Nova",
    [13908] = "Desperate Prayer",
    [724] = "Lightwell",
    [2006] = "Resurrection",
    [17] = "Power Word: Shield",
    [1243] = "Power Word: Fortitude",
    [21562] = "Prayer of Fortitude",
    [14752] = "Divine Spirit",
    [27681] = "Prayer of Spirit",
    [976] = "Shadow Protection",
    [27683] = "Prayer of Shadow Protection",
    [588] = "Inner Fire",
    [6346] = "Fear Ward",
    [10060] = "Power Infusion",
    [14751] = "Inner Focus",
    [1706] = "Levitate",
    [2651] = "Elune's Grace",
    [13896] = "Feedback",
    [18137] = "Shadowguard",
    [2652] = "Touch of Weakness",
    [527] = "Dispel Magic",
    [528] = "Cure Disease",
    [552] = "Abolish Disease",
    [585] = "Smite",
    [14914] = "Holy Fire",
    [10797] = "Starshards",
    [8129] = "Mana Burn",
    [589] = "Shadow Word: Pain",
    [8092] = "Mind Blast",
    [15407] = "Mind Flay",
    [2944] = "Devouring Plague",
    [9035] = "Hex of Weakness",
    [15286] = "Vampiric Embrace",
    [15473] = "Shadowform",
    [586] = "Fade",
    [8122] = "Psychic Scream",
    [605] = "Mind Control",
    [15487] = "Silence",
    [9484] = "Shackle Undead",
    [453] = "Mind Soothe",
    [2096] = "Mind Vision",
}

-- Classic Era's spells: WoW: Forever's, less the ones it made (false: Classic does not have the ID,
-- or has another spell under it), with Classic's names where they differ, and its own few. As
-- the client data of both builds (1.15.9.70003, 1.60.1.70532) has them.
local CLASSIC_DIFFERENCES = {
    -- WoW: Forever's own.
    [1225228] = false,
    [1259416] = false,
    [1259686] = false,
    [1259705] = false,
    [1259718] = false,
    [1259799] = false,
    [1259823] = false,
    [1259918] = false,
    [1260270] = false,
    [1277324] = false,
    [1277331] = false,
    [1277370] = false,
    [1277455] = false,
    [1277462] = false,
    [1293241] = false,
    [1299026] = false,
    [1310222] = false,
    [1310703] = false,
    [1310994] = false,
    [1311649] = false,
    [1317257] = false,
    [1322605] = false,
    [1326053] = false,
    [1326079] = false,
    [36936] = false,
    [679] = false,
    [1297659] = false,
    [1316697] = false,
    -- Another spell on Classic.
    [407995] = "Mangle",
    [425336] = "Shamanistic Rage",
    [440892] = "Mark of Chaos",
    -- Classic's names.
    [980] = "Curse of Agony",
    [603] = "Curse of Doom",
    [1038] = "Blessing of Salvation",
    [25895] = "Greater Blessing of Salvation",
    [19977] = "Blessing of Light",
    [25890] = "Greater Blessing of Light",
    [132] = "Detect Lesser Invisibility",
    [16979] = "Feral Charge",
    [24423] = "Screech",
    -- Classic's own, and ranks it names apart.
    [1490] = "Curse of the Elements",
    [2481] = "Find Treasure",
    [11730] = "Create Healthstone (Major)",
    -- The Season of Discovery's runes, in the data of every Classic Era client.
    [409433] = "Chimera Shot",
    [409552] = "Explosive Shot",
    [409593] = "Kill Shot",
    [437123] = "Steady Shot",
    [415320] = "Flanking Strike",
    [425711] = "Carve",
    [458436] = "Wyvern Strike",
    [409379] = "Kill Command",
    [428726] = "Focus Fire",
    [409580] = "Heart of the Lion",
    [415423] = "Aspect of the Viper",
    [417141] = "Berserk",
    [414644] = "Lacerate",
    [408124] = "Lifebloom",
    [408247] = "Nourish",
    [407988] = "Savage Roar",
    [410176] = "Skull Bash",
    [429820] = "Starfall",
    [417157] = "Starsurge",
    [414684] = "Sunfire",
    [408024] = "Survival Instincts",
    [439733] = "Tree of Life",
    [400610] = "Arcane Barrage",
    [425124] = "Arcane Surge",
    [428872] = "Balefire Bolt",
    [428739] = "Deep Freeze",
    [428861] = "Displacement",
    [401502] = "Frostfire Bolt",
    [440802] = "Frozen Orb",
    [425121] = "Icy Veins",
    [400613] = "Living Bomb",
    [401556] = "Living Flame",
    [412510] = "Mass Regeneration",
    [428741] = "Molten Armor",
    [401417] = "Regeneration",
    [401462] = "Rewind Time",
    [412532] = "Spellfrost Bolt",
    [428885] = "Temporal Anomaly",
    [407624] = "Aura Mastery",
    [407669] = "Avenger's Shield",
    [407613] = "Beacon of Light",
    [407676] = "Crusader Strike",
    [407778] = "Divine Storm",
    [407632] = "Hammer of the Righteous",
    [407631] = "Hand of Reckoning",
    [462853] = "Hand of Sacrifice",
    [425609] = "Rebuke",
    [412018] = "Sacred Shield",
    [440658] = "Shield of Righteousness",
    [401946] = "Circle of Healing",
    [425294] = "Dispersion",
    [402789] = "Eye of the Void",
    [402799] = "Homunculi",
    [413259] = "Mind Sear",
    [431655] = "Mind Spike",
    [402004] = "Pain Suppression",
    [425205] = "Power Word: Barrier",
    [401859] = "Prayer of Mending",
    [401955] = "Shadow Word: Death",
    [401977] = "Shadowfiend",
    [402668] = "Vampiric Touch",
    [425204] = "Void Plague",
    [431681] = "Void Zone",
    [400009] = "Between the Eyes",
    [400012] = "Blade Dance",
    [436564] = "Blunderbuss",
    [412096] = "Crimson Tempest",
    [399963] = "Envenom",
    [409239] = "Fan of Knives",
    [424919] = "Main Gauche",
    [425012] = "Poisoned Knife",
    [398196] = "Quick Draw",
    [424785] = "Saber Slash",
    [400029] = "Shadowstep",
    [399985] = "Shadowstrike",
    [399986] = "Shuriken Toss",
    [409324] = "Ancestral Guidance",
    [425874] = "Decoy Totem",
    [408514] = "Earth Shield",
    [440580] = "Feral Spirit",
    [415236] = "Healing Rain",
    [408507] = "Lava Lash",
    [425339] = "Molten Blast",
    [408696] = "Spirit of the Alpha",
    [403629] = "Chaos Bolt",
    [425463] = "Demonic Grace",
    [403501] = "Haunt",
    [427725] = "Immolation Aura",
    [440882] = "Infernal Armor",
    [403789] = "Metamorphosis",
    [426320] = "Shadowflame",
    [427733] = "Summon Felguard",
    [427717] = "Unstable Affliction",
    [426195] = "Vengeance",
    [403215] = "Commanding Shout",
    [403196] = "Devastate",
    [402913] = "Enraged Regeneration",
    [412513] = "Gladiator Stance",
    [403338] = "Intervene",
    [429765] = "Quick Strike",
    [402911] = "Raging Blow",
    [426490] = "Rallying Cry",
    [426940] = "Rampage",
    [440488] = "Shockwave",
    [426972] = "Vigilance",
}
local CLASSIC_SPELLS = {}
for id, name in pairs(FOREVER_SPELLS) do
    CLASSIC_SPELLS[id] = name
end
for id, name in pairs(CLASSIC_DIFFERENCES) do
    CLASSIC_SPELLS[id] = name or nil
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    -- Classic Era, plain or in the Season of Discovery: one client, one spell data.
    -- tbc (Burning Crusade Classic) shares them too here: its own names are only checked against the
    -- game's spell data (tests\spelldata_spec.lua).
    local onClassic = opts.client == "classic"
        or opts.client == "sod"
        or opts.client == "tbc"
        or opts.client == "wrath"
        or opts.client == "mists"
    local SPELLS = onClassic and CLASSIC_SPELLS or FOREVER_SPELLS
    local function noop() end
    local client = {
        time = 100,
        serverTime = 1791374580,
        frames = {},
        printed = {},
        errors = {},
        loggedIn = false,
        inCombat = opts.inCombat == true,
    }

    -- math.random gives the numbers in client.rolls first, then the lowest it may: a chance
    -- always hits and the first candidate is picked, unless a test says otherwise.
    client.rolls = {}
    function math.random(m, n)
        if #client.rolls > 0 then return table.remove(client.rolls, 1) end
        if not m then return 0 end
        return n and m or 1
    end

    function GetLocale()
        return opts.locale or "enUS"
    end
    function GetTime()
        return client.time
    end
    function GetServerTime()
        return client.serverTime
    end
    function IsLoggedIn()
        return client.loggedIn
    end
    -- An error the addon or a library reports without raising is kept for the test to check.
    function geterrorhandler()
        return function(err)
            client.errors[#client.errors + 1] = tostring(err)
        end
    end
    function securecallfunction(func, ...)
        return func(...)
    end
    function hooksecurefunc(target, name, hook)
        if type(target) ~= "table" then
            target, name, hook = _G, target, name
        end
        local original = target[name]
        target[name] = function(...)
            local results = pack(original(...))
            hook(...)
            return unpack(results, 1, results.n)
        end
    end
    function InCombatLockdown()
        return client.inCombat
    end
    C_EventUtils = {
        IsEventValid = function()
            return true
        end,
    }
    function issecretvalue(value)
        return value == SECRET
    end
    function canaccessvalue(value)
        return not issecretvalue(value)
    end

    -- The player and the target: client.target is { name, creature, enemy }, nil without a target;
    -- client.mouseover and client.focus likewise. enemy: the player can attack it (UnitCanAttack).
    -- client.members: the names of the player's group members (UnitInParty, UnitInRaid by name).
    client.members = {}
    -- client.pettarget: the pet's target, as client.target is the player's.
    local function unitOf(unit)
        if unit == "target" or unit == "mouseover" or unit == "focus" or unit == "pettarget" then
            return client[unit]
        end
    end
    -- client.sex: the player's (UnitSex: 1 not known, 2 male, 3 female), 1 by default; another
    -- unit's from its table's sex.
    function UnitSex(unit)
        if unit == "player" then return client.sex or 1 end
        local other = unitOf(unit)
        return other and other.sex or 1
    end
    -- client.petFamily: the pet's creature family ID (or SECRET), nil without a pet.
    function UnitCreatureFamily(unit)
        if unit == "pet" and client.petFamily then return "family", client.petFamily end
    end
    -- client.pet: the pet's name (or SECRET), nil without a pet; client.zone, client.level: where the
    -- player is and their level.
    function UnitNameUnmodified(unit)
        if unit == "player" then return "Langmans" end
        if unit == "pet" then return client.pet end
        local other = unitOf(unit)
        if other then return other.name end
    end
    UnitName = UnitNameUnmodified
    function UnitLevel(unit)
        if unit == "player" then return client.level or 10 end
    end
    function GetZoneText()
        return client.zone or "Northshire"
    end
    function UnitCanAttack(_, unit)
        local other = unitOf(unit)
        return other ~= nil and other.enemy == true
    end
    -- A unit's player flag: { name, enemy, player = true } for another player.
    function UnitIsPlayer(unit)
        if unit == "player" then return true end
        local other = unitOf(unit)
        return other ~= nil and other.player == true
    end
    function UnitInParty(name)
        return client.members[name] == true
    end
    function UnitInRaid(name)
        return client.members[name] and 1 or nil
    end
    function UnitCreatureType(unit)
        if unit == "target" and client.target then return client.target.creature end
    end
    function UnitClass()
        local classFile = opts.class or "PALADIN"
        return LOCALIZED_CLASS_NAMES_MALE[classFile] or classFile, classFile
    end

    -- Where the player is. Two groups, as on the client: client.group, the player's own (home)
    -- group, and client.groupFinder, a group the group finder made; each nil, "party" or "raid".
    -- client.instance: "none", "party" or "raid"; client.role as UnitGroupRolesAssigned gives it;
    -- client.resting: in a city or inn. opts.noGroupFinder: a client without group finder groups
    -- (no LE_PARTY_CATEGORY_INSTANCE).
    client.instance, client.role, client.resting = "none", "NONE", false
    LE_PARTY_CATEGORY_HOME = 1
    LE_PARTY_CATEGORY_INSTANCE = not opts.noGroupFinder and 2 or nil
    ---The group of a category; without one, either.
    local function groupOf(category)
        if category == LE_PARTY_CATEGORY_HOME then return client.group end
        if category and category == LE_PARTY_CATEGORY_INSTANCE then return client.groupFinder end
        return client.group or client.groupFinder
    end
    function IsInGroup(category)
        return groupOf(category) ~= nil
    end
    function IsInRaid(category)
        if category then return groupOf(category) == "raid" end
        return client.group == "raid" or client.groupFinder == "raid"
    end
    function IsInInstance()
        return client.instance ~= "none", client.instance
    end
    -- client.stealthed: the player is in stealth (or prowling).
    function IsStealthed()
        return client.stealthed == true
    end
    function UnitGroupRolesAssigned()
        return IsInGroup() and client.role or "NONE"
    end
    function IsResting()
        return client.resting
    end
    -- client.talents: points per talent tree of the active spec, in the client's tree order
    -- (paladin: Holy, Protection, Retribution); client.specIDs: each specialization's ID, as
    -- retail numbers them; client.chosenSpec: the specialization the game says the player has
    -- (an index; 0 for none); client.starterSpec: a starter spec instead (its ID); client.specGroup:
    -- the active spec of a dual spec; client.known: the spell IDs the player knows.
    client.talents, client.specIDs, client.chosenSpec = { 0, 0, 0 }, { 65, 66, 70 }, 0
    client.specGroup, client.known = 1, {}
    -- client.auras: the spell IDs of the buffs and debuffs on the player; client.effectivelyTank:
    -- the client counts one of them as a tank aura (UnitHasEffectivelyTankAura).
    client.auras = {}
    function UnitHasEffectivelyTankAura()
        return client.effectivelyTank == true
    end
    -- client.specSystem: the client's specialization system, a chosen spec as retail has by default.
    Enum = {
        SpecializationSystem = { TalentTab = 0, ChrSpecialization = 1 },
        SpellBookSpellBank = { Player = 0, Pet = 1 },
        SpellBookItemType = { None = 0, Spell = 1, FutureSpell = 2, PetAction = 3, Flyout = 4 },
        SeasonID = { NoSeason = 0, SeasonOfMastery = 1, SeasonOfDiscovery = 2, Hardcore = 3 },
    }
    -- Classic Era's season: the Season of Discovery for opts.client "sod", else none. WoW: Forever
    -- has no C_Seasons.
    C_Seasons = onClassic
            and {
                GetActiveSeason = function()
                    return opts.client == "sod" and Enum.SeasonID.SeasonOfDiscovery or Enum.SeasonID.NoSeason
                end,
            }
        or nil
    -- Mists of Pandaria Classic has specializations, the older Classic clients talent tabs.
    client.specSystem = (onClassic and opts.client ~= "mists") and Enum.SpecializationSystem.TalentTab
        or Enum.SpecializationSystem.ChrSpecialization
    function GetSpecializationSystem()
        return client.specSystem
    end
    -- client.auraStacks: the stacks of a buff on the player by its name (a number, or SECRET);
    -- client:setStacks changes them and fires UNIT_AURA, as the client does.
    client.auraStacks = {}
    C_UnitAuras = {
        GetPlayerAuraBySpellID = function(spellID)
            if client.auras[spellID] then return { spellId = spellID } end
        end,
        GetAuraDataBySpellName = function(unit, name)
            local stacks = unit == "player" and client.auraStacks[name]
            if stacks then return { name = name, applications = stacks } end
        end,
    }
    ---@param name string
    ---@param stacks any a number, SECRET, or nil for the buff gone
    function client:setStacks(name, stacks)
        self.auraStacks[name] = stacks
        return self:fire("UNIT_AURA", "player")
    end
    C_SpecializationInfo = {
        GetActiveSpecGroup = function()
            return client.specGroup
        end,
        GetSpecialization = function()
            if client.starterSpec then return 5 end
            return client.chosenSpec
        end,
        GetSpecializationInfo = function(index)
            if index == 5 and client.starterSpec then return client.starterSpec, "Initiate", "", 0, "DAMAGER", 1, 0 end
            local points = client.talents[index]
            -- A tree the class does not have: every return at its default, as the client gives it.
            if not points then return 0, nil, nil, nil, nil, nil, 0 end
            return client.specIDs[index], "Tree " .. index, "", 0, "DAMAGER", 1, points
        end,
    }
    -- Talents as WoW: Forever keeps them (C_Traits): one trait tree whose nodes lie in three blocks
    -- of four columns, a classic talent tree each (paladin: Holy, Protection, Retribution, left to
    -- right; posX as Forever's tree 1100 has them). client.traits: nil until talents open, else the
    -- nodes, { posX, ranksPurchased } each; client:spendTalents sets them. client.nodeReads counts
    -- C_Traits.GetNodeInfo calls.
    client.nodeReads = 0
    -- Classic Era has no trait talents: points per talent tab only.
    C_ClassTalents = not onClassic
            and {
                GetActiveConfigID = function()
                    return client.traits and 16639388 or nil
                end,
            }
        or nil
    C_Traits = {
        GetConfigInfo = function(configID)
            if configID == 16639388 then return { ID = configID, treeIDs = { 1100 } } end
        end,
        GetTreeNodes = function(treeID)
            local ids = {}
            for id in ipairs(treeID == 1100 and client.traits or {}) do
                ids[#ids + 1] = id
            end
            return ids
        end,
        GetNodeInfo = function(_, nodeID)
            client.nodeReads = client.nodeReads + 1
            local node = client.traits[nodeID]
            return { ID = nodeID, posX = node[1], posY = 2130, ranksPurchased = node[2] }
        end,
    }
    local FOREVER_COLUMNS = { { 1020, 1620, 2220, 2820 }, { 5020, 5620, 6220, 6820 }, { 9080, 9680, 10280, 10880 } }

    ---Spends talent points as Forever keeps them: `points` per tree, in the client's order, on that
    ---tree's first column (the other columns get none), then TRAIT_CONFIG_UPDATED.
    ---@param points number[]
    function client:spendTalents(points)
        self.traits = {}
        for tree, columns in ipairs(FOREVER_COLUMNS) do
            for column, posX in ipairs(columns) do
                self.traits[#self.traits + 1] = { posX, column == 1 and points[tree] or 0 }
            end
        end
        return self:fire("TRAIT_CONFIG_UPDATED", 16639388)
    end

    -- The spellbook: client.spellbook lists the spell IDs in it, as one skill line.
    client.spellbook = {}
    C_SpellBook = {
        IsSpellKnown = function(spellID)
            return client.known[spellID] == true
        end,
        GetNumSpellBookSkillLines = function()
            return 1
        end,
        GetSpellBookSkillLineInfo = function()
            return { itemIndexOffset = 0, numSpellBookItems = #client.spellbook }
        end,
        GetSpellBookItemInfo = function(slot, bank)
            local spellID = client.spellbook[slot]
            if bank ~= Enum.SpellBookSpellBank.Player or not spellID then return nil end
            return {
                name = SPELLS[spellID],
                spellID = spellID,
                itemType = Enum.SpellBookItemType.Spell,
                isPassive = false,
            }
        end,
    }
    local RACE_NAMES = { NightElf = "Night Elf", Scourge = "Undead" }
    function UnitRace()
        local raceFile = opts.race or "Human"
        return RACE_NAMES[raceFile] or raceFile, raceFile, 1
    end
    -- client.faction: the player's faction, Alliance unless a test says Horde.
    -- The player's faction (client.faction, Alliance by default); another unit's from its table
    -- ({ name, faction }), Horde when not given.
    function UnitFactionGroup(unit)
        local faction = client.faction or "Alliance"
        if unit and unit ~= "player" then
            local other = unitOf(unit)
            faction = other and other.faction or "Horde"
        end
        return faction, faction
    end
    function GetRealmName()
        return "Doomhowl"
    end
    function GetCurrentRegion()
        return 3
    end
    function GetCurrentRegionName()
        return "EU"
    end

    C_Spell = {
        GetSpellName = function(id)
            return SPELLS[id]
        end,
        -- A made-up file ID per spell: 1000000 + its ID, the lowest rank's for every rank, as the
        -- ranks of a spell share their icon.
        GetSpellTexture = function(id)
            local name = SPELLS[id]
            if not name then return nil end
            local lowest = id
            for other, otherName in pairs(SPELLS) do
                if otherName == name and other < lowest then lowest = other end
            end
            return 1000000 + lowest
        end,
        -- An ID as it is when the spell exists. A name, whatever its case, only for a spell the
        -- player knows (client.known), as WoW: Forever finds it: its lowest known rank's ID.
        GetSpellIDForSpellIdentifier = function(identifier)
            if type(identifier) == "number" then return SPELLS[identifier] and identifier or nil end
            local found
            for id, name in pairs(SPELLS) do
                local match = name:lower() == identifier:lower() and client.known[id]
                if match and (not found or id < found) then found = id end
            end
            return found
        end,
    }
    -- The spell an item casts when used: the Hearthstone's; any other item has none.
    C_Item = {
        GetItemSpell = function(item)
            if item == 6948 then return "Hearthstone", 8690 end
        end,
    }
    -- The player's cast in progress (client.casting, set by startCast): its times and cast GUID.
    function UnitCastingInfo(unit)
        local cast = client.casting
        if unit ~= "player" or not cast then return nil end
        if cast.seconds == SECRET then return nil, nil, nil, SECRET, SECRET, false, cast.guid end
        local start = cast.at * 1000
        return nil, nil, nil, start, start + cast.seconds * 1000, false, cast.guid
    end
    -- The action bars: client.actions[slot] = { kind, id } as GetActionInfo gives it. UseAction is
    -- what Blizzard's secure action buttons call on a press (SecureTemplates.lua).
    client.actions = {}
    function GetActionInfo(slot)
        local action = client.actions[slot]
        if action then return action[1], action[2] end
    end
    UseAction = noop

    -- WoW's string and table shorthands.
    strmatch, strfind, strsub, strlower, strupper, strlen, format, gsub =
        string.match, string.find, string.sub, string.lower, string.upper, string.len, string.format, string.gsub
    tinsert, tremove, tconcat = table.insert, table.remove, table.concat
    min, max = math.min, math.max
    function strtrim(text, chars)
        chars = chars or " \t\r\n"
        local class = "[" .. chars:gsub("[%]%%%-%^]", "%%%0") .. "]"
        return (text:gsub("^" .. class .. "+", ""):gsub(class .. "+$", ""))
    end
    function strsplit(sep, text, limit)
        local parts, start = {}, 1
        while true do
            if limit and #parts == limit - 1 then break end
            local at = text:find(sep, start, true)
            if not at then break end
            parts[#parts + 1] = text:sub(start, at - 1)
            start = at + #sep
        end
        parts[#parts + 1] = text:sub(start)
        return unpack(parts)
    end
    -- As on the client, a string's split method: ("\001"):split(text) splits text at "\001".
    string.split = strsplit
    -- Characters, not bytes: every byte that does not continue a UTF-8 sequence starts one.
    -- AceDB measures profile names with it.
    function strlenutf8(text)
        return select(2, text:gsub("[^\128-\191]", ""))
    end
    function strjoin(sep, ...)
        return table.concat({ ... }, sep)
    end
    function wipe(tbl)
        for key in pairs(tbl) do
            tbl[key] = nil
        end
        return tbl
    end
    table.wipe = wipe
    -- Blizzard_SharedXMLBase/Mixin.lua, as LibDataGrid uses it.
    function Mixin(object, ...)
        for _, mixin in ipairs({ ... }) do
            for key, value in pairs(mixin) do
                object[key] = value
            end
        end
        return object
    end
    function CreateFromMixins(...)
        return Mixin({}, ...)
    end
    function tostringall(...)
        local out = pack(...)
        for i = 1, out.n do
            out[i] = tostring(out[i])
        end
        return unpack(out, 1, out.n)
    end

    -- Frames: a frame keeps its events, scripts and shown state; any other capitalised method is a
    -- no-op.
    local Region = {}
    Region.__index = function(_, key)
        if Region[key] then return Region[key] end
        if type(key) == "string" and key:match("^%u") then return noop end
    end
    function Region:Show()
        self.shown = true
    end
    -- Hiding a shown frame runs its OnHide script and hooks, as on the client.
    function Region:Hide()
        if not self.shown then return end
        self.shown = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
        for _, hook in ipairs(self.hooks.OnHide or {}) do
            hook(self)
        end
    end
    function Region:SetResizeBounds(minWidth, minHeight)
        self.resizeBounds = { minWidth, minHeight }
    end
    function Region:IsShown()
        return self.shown
    end
    function Region:SetShown(shown)
        if shown then
            self:Show()
        else
            self:Hide()
        end
    end
    function Region:RegisterEvent(event)
        self.events[event] = true
    end
    -- One unit is kept as it is, two as a set: { player = true, pet = true }.
    function Region:RegisterUnitEvent(event, unit, unit2)
        self.events[event] = unit2 and { [unit] = true, [unit2] = true } or unit
    end
    function Region:UnregisterEvent(event)
        self.events[event] = nil
    end
    function Region:UnregisterAllEvents()
        self.events = {}
    end
    function Region:IsEventRegistered(event)
        return self.events[event] ~= nil
    end
    function Region:SetScript(script, handler)
        self.scripts[script] = handler
    end
    function Region:GetScript(script)
        return self.scripts[script]
    end
    function Region:HookScript(script, handler)
        self.hooks[script] = self.hooks[script] or {}
        table.insert(self.hooks[script], handler)
    end
    function Region:EnableKeyboard(on)
        self.keyboard = on
    end
    -- Passing keys on is restricted in combat, as on the client.
    function Region:SetPropagateKeyboardInput(propagate)
        assert(not client.inCombat, "SetPropagateKeyboardInput is restricted in combat")
        self.propagate = propagate
    end
    function Region:GetName()
        return self.name
    end
    function Region:GetParent()
        return self.parent
    end
    -- Sizes and positions: what was set, else a plausible number, so layout code that does
    -- arithmetic on them (AceGUI's) runs.
    function Region:SetWidth(width)
        self.width = width
    end
    function Region:SetHeight(height)
        self.height = height
    end
    function Region:SetSize(width, height)
        self.width, self.height = width, height
    end
    function Region:GetWidth()
        return self.width or 100
    end
    function Region:GetHeight()
        return self.height or 20
    end
    function Region:GetSize()
        return self:GetWidth(), self:GetHeight()
    end
    for _, getter in ipairs({
        "GetTop",
        "GetBottom",
        "GetLeft",
        "GetRight",
        "GetStringWidth",
        "GetStringHeight",
        "GetFrameLevel",
        "GetNumPoints",
    }) do
        Region[getter] = function()
            return 0
        end
    end
    function Region:GetEffectiveScale()
        return 1
    end
    function Region:GetScale()
        return 1
    end
    function Region:GetText()
        return self.text
    end
    function Region:SetText(text)
        self.text = text
    end
    function Region:SetTexture(texture)
        self.texture = texture
    end
    function Region:GetPoint() end
    local function newRegion(fields)
        fields = fields or {}
        fields.shown = true
        fields.events, fields.scripts, fields.hooks = {}, {}, {}
        return setmetatable(fields, Region)
    end
    function Region:CreateTexture()
        return newRegion({ parent = self })
    end
    function Region:CreateFontString()
        return newRegion({ parent = self })
    end
    function Region:CreateAnimationGroup()
        return newRegion()
    end
    function Region:CreateAnimation()
        return newRegion()
    end
    -- A button's textures and label, made on first ask, as AceGUI's widgets style them.
    for _, getter in ipairs({
        "GetNormalTexture",
        "GetPushedTexture",
        "GetHighlightTexture",
        "GetDisabledTexture",
        "GetCheckedTexture",
        "GetFontString",
    }) do
        Region[getter] = function(self)
            local key = "_" .. getter
            if not rawget(self, key) then rawset(self, key, newRegion()) end
            return rawget(self, key)
        end
    end

    -- The named children a template makes ($parentLeft and so on), for templates whose children
    -- Ace3 looks up by global name.
    local TEMPLATE_CHILDREN = {
        UIDropDownMenuTemplate = { "Left", "Middle", "Right", "Button", "Text" },
    }

    function CreateFrame(kind, name, parent, template)
        local frame = newRegion({ kind = kind, name = name, parent = parent, template = template })
        client.frames[#client.frames + 1] = frame
        if name then _G[name] = frame end
        for _, suffix in ipairs(name and TEMPLATE_CHILDREN[template] or {}) do
            _G[name .. suffix] = newRegion({ name = name .. suffix })
        end
        return frame
    end
    UIParent = newRegion()
    WorldFrame = newRegion()
    -- The game's tooltip, which AceGUI's tabs show their descriptions in. client.tooltipLines: the
    -- lines added to it, { text, r, g, b } each.
    GameTooltip = newRegion()
    client.tooltipLines = {}
    function GameTooltip:AddLine(text, r, g, b)
        client.tooltipLines[#client.tooltipLines + 1] = { text = text, r = r, g = g, b = b }
    end
    -- LibDBIcon puts its buttons on the minimap and works out their spot from its size.
    Minimap = newRegion()
    Minimap:SetSize(140, 140)

    -- The chat's colours per chat type, as the client's defaults (ChatTypeInfo); this client has
    -- no group finder chat colour, so a test sees the fallback.
    ChatTypeInfo = {
        SAY = { r = 1, g = 1, b = 1 },
        YELL = { r = 1, g = 0.25, b = 0.25 },
        EMOTE = { r = 1, g = 0.5, b = 0.25 },
        PARTY = { r = 2 / 3, g = 2 / 3, b = 1 },
        RAID = { r = 1, g = 0.5, b = 0 },
    }

    -- Global strings and constants the Ace3 GUI reads.
    FONT_COLOR_CODE_CLOSE, NORMAL_FONT_COLOR_CODE = "|r", "|cffffd200"
    NORMAL_FONT_COLOR = { r = 1, g = 0.82, b = 0 }
    ACCEPT, CANCEL, CLOSE, OKAY, NOT_BOUND = "Accept", "Cancel", "Close", "Okay", "Not Bound"
    WOW_PROJECT_MAINLINE, WOW_PROJECT_CLASSIC, WOW_PROJECT_CAMELOT = 1, 2, 18
    WOW_PROJECT_BURNING_CRUSADE_CLASSIC, WOW_PROJECT_WRATH_CLASSIC, WOW_PROJECT_MISTS_CLASSIC = 5, 11, 19
    WOW_PROJECT_ID = opts.client == "tbc" and WOW_PROJECT_BURNING_CRUSADE_CLASSIC
        or opts.client == "wrath" and WOW_PROJECT_WRATH_CLASSIC
        or opts.client == "mists" and WOW_PROJECT_MISTS_CLASSIC
        or onClassic and WOW_PROJECT_CLASSIC
        or WOW_PROJECT_CAMELOT

    -- The settings window. client.categories: every page added, by ID; client.pageNames: their
    -- names in the order they were added, as the window lists them; client.opened: the IDs
    -- opened. Forever has no C_SettingsUtil, so AceConfigDialog uses the page name as its ID there.
    client.categories, client.pageNames, client.opened = {}, {}, {}
    local nextID = 1
    local function newCategory(frame, name, parent)
        local category = { frame = frame, name = name, parent = parent, ID = nextID }
        nextID = nextID + 1
        function category:GetID()
            return self.ID
        end
        return category
    end
    Settings = {
        RegisterCanvasLayoutCategory = newCategory,
        RegisterCanvasLayoutSubcategory = function(parent, frame, name)
            local category = newCategory(frame, name, parent)
            client.categories[category.ID] = category
            client.pageNames[#client.pageNames + 1] = name
            return category
        end,
        RegisterAddOnCategory = function(category)
            client.categories[category.ID] = category
            client.pageNames[#client.pageNames + 1] = category.name
        end,
        GetCategory = function(id)
            return client.categories[id]
        end,
        OpenToCategory = function(id)
            client.opened[#client.opened + 1] = id
        end,
    }

    -- The client's encoding: Base64 as the game does it; CBOR and Deflate stand-ins that only this
    -- client reads back. Serialize keeps a copy under a token, Compress marks its input, and each
    -- reader raises on what it did not make, as the game's do on bad input.
    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local serialized = {}
    local function deepCopy(value)
        if type(value) ~= "table" then return value end
        local copy = {}
        for k, v in pairs(value) do
            copy[k] = deepCopy(v)
        end
        return copy
    end
    C_EncodingUtil = {
        EncodeBase64 = function(source)
            return (
                (source:gsub(".", function(char)
                    local byte, bits = char:byte(), ""
                    for i = 8, 1, -1 do
                        bits = bits .. (byte % 2 ^ i - byte % 2 ^ (i - 1) > 0 and "1" or "0")
                    end
                    return bits
                end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(bits)
                    if #bits < 6 then return "" end
                    local n = 0
                    for i = 1, 6 do
                        n = n + (bits:sub(i, i) == "1" and 2 ^ (6 - i) or 0)
                    end
                    return B64:sub(n + 1, n + 1)
                end) .. ({ "", "==", "=" })[#source % 3 + 1]
            )
        end,
        DecodeBase64 = function(source)
            if source:find("[^%w%+/=]") then error("not Base64") end
            source = source:gsub("=", "")
            return (
                source
                    :gsub(".", function(char)
                        local n, bits = B64:find(char, 1, true) - 1, ""
                        for i = 6, 1, -1 do
                            bits = bits .. (n % 2 ^ i - n % 2 ^ (i - 1) > 0 and "1" or "0")
                        end
                        return bits
                    end)
                    :gsub("%d%d%d?%d?%d?%d?%d?%d?", function(bits)
                        if #bits ~= 8 then return "" end
                        local n = 0
                        for i = 1, 8 do
                            n = n + (bits:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
                        end
                        return string.char(n)
                    end)
            )
        end,
        CompressString = function(source)
            return "deflated:" .. source
        end,
        DecompressString = function(source)
            local plain = source:match("^deflated:(.*)$")
            if not plain then error("not deflated") end
            return plain
        end,
        SerializeCBOR = function(value)
            serialized[#serialized + 1] = deepCopy(value)
            return "cbor:" .. #serialized
        end,
        DeserializeCBOR = function(source)
            local index = tonumber(source:match("^cbor:(%d+)$"))
            if not index then error("not CBOR") end
            return deepCopy(serialized[index])
        end,
    }
    LOCALIZED_CLASS_NAMES_MALE = { PALADIN = "Paladin", HUNTER = "Hunter", WARRIOR = "Warrior" }
    -- The duel messages, as the English client has them: the winner is %1$s, the loser %2$s.
    DUEL_WINNER_KNOCKOUT = "%1$s has defeated %2$s in a duel"
    DUEL_WINNER_RETREAT = "%2$s has fled from %1$s in a duel"
    -- client.dead: the player is dead or a ghost (UnitIsDeadOrGhost). GUIDs: the player's is
    -- Player-1, another unit's its table's guid.
    -- client.flagged: the player is flagged for PvP (UnitIsPVP).
    function UnitIsPVP(unit)
        return unit == "player" and client.flagged == true
    end
    function UnitIsDeadOrGhost(unit)
        return unit == "player" and client.dead == true
    end
    function UnitGUID(unit)
        if unit == "player" then return "Player-1" end
        local other = client[unit]
        return type(other) == "table" and other.guid or nil
    end

    -- client.timers: pending C_Timer callbacks; client:advance runs the ones that come due.
    client.timers = {}
    C_Timer = {
        After = function(seconds, callback)
            client.timers[#client.timers + 1] = { at = client.time + seconds, callback = callback }
        end,
    }

    -- client.printed: every chat line, whether through print or the default chat frame.
    DEFAULT_CHAT_FRAME = newRegion()
    function DEFAULT_CHAT_FRAME:AddMessage(text)
        client.printed[#client.printed + 1] = text
    end
    function print(...)
        client.printed[#client.printed + 1] = table.concat({ tostringall(...) }, " ")
    end

    -- Other addons loaded beside BattleCry: opts.loaded, their folder names.
    C_AddOns = {
        GetAddOnMetadata = function(name, key)
            if name == "BattleCry" then return TOC_METADATA[key] end
        end,
        IsAddOnLoaded = function(name)
            for _, loaded in ipairs(opts.loaded or {}) do
                if loaded == name then return true, true end
            end
            return false, false
        end,
    }

    -- The game's own emotes done, client.emotesDone: the token, and the target's name after a space
    -- when one was given ("CHARGE Bob"). C_ChatInfo.PerformEmote as retail has it; the older
    -- global DoEmote only with opts.oldChatAPI.
    client.emotesDone = {}
    local function performEmote(token, targetName)
        client.emotesDone[#client.emotesDone + 1] = targetName and (token .. " " .. targetName) or token
        return true
    end
    DoEmote = opts.oldChatAPI and performEmote or nil

    -- Chat sent: client.chatSent records { text, kind }. client.chatError: the next send raises it,
    -- as the client does for a blocked send. opts.oldChatAPI: the global SendChatMessage instead.
    client.chatSent = {}
    local function sendChat(text, kind)
        if client.chatError then
            local err = client.chatError
            client.chatError = nil
            error(err, 0)
        end
        client.chatSent[#client.chatSent + 1] = { text, kind }
    end
    -- client.chatLocked: the client blocks addon chat right now.
    C_ChatInfo = {
        SendChatMessage = not opts.oldChatAPI and sendChat or nil,
        PerformEmote = not opts.oldChatAPI and performEmote or nil,
        InChatMessagingLockdown = function()
            return client.chatLocked == true
        end,
    }
    SendChatMessage = opts.oldChatAPI and sendChat or nil
    -- MessageQueue, when opts.messageQueue says it is loaded: client.enqueued holds the functions
    -- handed to its Enqueue, run by client:runMessageQueue on the next input.
    MessageQueue, client.enqueued = nil, {}
    if opts.messageQueue then
        MessageQueue = {
            Enqueue = function(fn)
                client.enqueued[#client.enqueued + 1] = fn
            end,
        }
    end

    SlashCmdList = {}
    hash_SlashCmdList = {}
    _G[TOC_SAVED] = opts.saved

    -- LibStub keeps its libraries in a global; a fresh client starts without one.
    LibStub = nil
    local ns = {}
    for _, file in ipairs(TOC_FILES) do
        Chunk(file, opts.dev == true)("BattleCry", ns)
    end
    -- client.ns: the namespace the client hands only to BattleCry's files; client.addon: the
    -- public addon object, as other addons reach it through AceAddon.
    client.ns, client.addon = ns, ns.BC
    if opts.modules then opts.modules(client.addon) end

    ---Delivers an event to every frame registered for it; a unit event only to frames registered
    ---for its unit (the first argument).
    function client:fire(event, ...)
        local unit = ...
        for _, frame in ipairs(self.frames) do
            local registered = frame.events[event]
            local forUnit = registered == true
                or registered == unit
                or (type(registered) == "table" and registered[unit] == true)
            if registered and forUnit and frame.scripts.OnEvent then frame.scripts.OnEvent(frame, event, ...) end
        end
        return self
    end

    ---Moves the clock on and runs the C_Timer callbacks that came due.
    function client:advance(seconds)
        self.time = self.time + seconds
        local due = {}
        for i = #self.timers, 1, -1 do
            if self.timers[i].at <= self.time then table.insert(due, 1, table.remove(self.timers, i)) end
        end
        for _, timer in ipairs(due) do
            timer.callback()
        end
        return self
    end

    ---The next frame drawn: every shown frame's OnUpdate runs (AceConfigDialog closes its window
    ---there).
    function client:nextFrame()
        for _, frame in ipairs(self.frames) do
            local onUpdate = frame.scripts.OnUpdate
            if frame.shown and onUpdate then onUpdate(frame, 0.016) end
        end
        return self
    end

    ---What the client does at login: ADDON_LOADED for each addon, then PLAYER_LOGIN.
    function client:login()
        self:fire("ADDON_LOADED", "SomeOtherAddon")
        self:fire("ADDON_LOADED", "BattleCry")
        self.loggedIn = true
        self:fire("PLAYER_LOGIN")
        return self
    end

    ---What the client does at logout: AceDB strips the defaults from the saved table.
    function client:logout()
        return self:fire("PLAYER_LOGOUT")
    end

    function client:enterCombat()
        self.inCombat = true
        return self:fire("PLAYER_REGEN_DISABLED")
    end
    function client:leaveCombat()
        self.inCombat = false
        return self:fire("PLAYER_REGEN_ENABLED")
    end

    ---The pet cast a spell, and it went through.
    ---@param spellID any a number, or SECRET
    function client:petCast(spellID)
        return self:fire("UNIT_SPELLCAST_SUCCEEDED", "pet", "Cast-3-1-1-1-pet", spellID)
    end

    ---A spell the player cast went through (or `event`, such as UNIT_SPELLCAST_FAILED).
    ---@param spellID any a number, or SECRET
    ---@param event string?
    function client:cast(spellID, event)
        return self:fire(event or "UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-3-1-1-1-" .. tostring(spellID), spellID)
    end

    ---UNIT_SPELLCAST_SENT with the target's name; gives the new cast GUID.
    ---@param spellID any
    ---@param target any?
    ---@return string
    function client:sendCast(spellID, target)
        self.castCount = (self.castCount or 0) + 1
        local guid = "Cast-3-1-1-1-" .. self.castCount
        self:fire("UNIT_SPELLCAST_SENT", "player", target or "", guid, spellID)
        return guid
    end

    ---The player casts an instant spell at `target` (a name, "" for none, or SECRET):
    ---UNIT_SPELLCAST_SENT with the target's name, then UNIT_SPELLCAST_SUCCEEDED with the same GUID.
    ---@param spellID any a number, or SECRET
    ---@param target any?
    function client:castAt(spellID, target)
        return self:finishCast(self:sendCast(spellID, target), spellID)
    end

    ---A cast with a cast time begins: UNIT_SPELLCAST_SENT, then UNIT_SPELLCAST_START, with
    ---UnitCastingInfo giving its length. Gives its cast GUID.
    ---@param spellID any
    ---@param target any?
    ---@param seconds any? the cast time, 2.5 when not given; SECRET for a hidden one
    ---@return string
    function client:startCast(spellID, target, seconds)
        local guid = self:sendCast(spellID, target)
        self.casting = { guid = guid, seconds = seconds or 2.5, at = self.time }
        self:fire("UNIT_SPELLCAST_START", "player", guid, spellID)
        return guid
    end

    ---The cast in progress stops before its end (a move, a stun): UNIT_SPELLCAST_INTERRUPTED.
    ---@param spellID any
    function client:interruptCast(spellID)
        local cast = self.casting
        self.casting = nil
        return self:fire("UNIT_SPELLCAST_INTERRUPTED", "player", cast and cast.guid, spellID)
    end

    ---The cast with this GUID goes through: UNIT_SPELLCAST_SUCCEEDED.
    ---@param guid string
    ---@param spellID any
    function client:finishCast(guid, spellID)
        self.casting = nil
        return self:fire("UNIT_SPELLCAST_SUCCEEDED", "player", guid, spellID)
    end

    ---A key pressed: every shown frame that takes the keyboard gets it.
    function client:pressKey()
        for _, frame in ipairs(self.frames) do
            if frame.shown and frame.keyboard and frame.scripts.OnKeyDown then frame.scripts.OnKeyDown(frame, "A") end
        end
        return self
    end

    ---A click in the game world.
    function client:clickWorld()
        for _, hook in ipairs(WorldFrame.hooks.OnMouseDown or {}) do
            hook(WorldFrame, "LeftButton")
        end
        return self
    end

    ---What MessageQueue does on the next input: runs what was handed to it.
    function client:runMessageQueue()
        local queued = self.enqueued
        self.enqueued = {}
        for _, fn in ipairs(queued) do
            fn()
        end
        return self
    end

    ---An action button pressed: the call Blizzard's secure button makes.
    ---@param slot number
    function client:press(slot)
        UseAction(slot, nil, "LeftButton", true)
        return self
    end

    ---Runs a /battlecry line the way the chat box does.
    function client:slash(message)
        SlashCmdList.ACECONSOLE_BATTLECRY(message)
        return self
    end

    function client:printedContains(text)
        for _, line in ipairs(self.printed) do
            if line:find(text, 1, true) then return true end
        end
        return false
    end

    return client
end

function Saved()
    return _G[TOC_SAVED]
end
