local _, ns = ...

-- The fixed sets of values a trigger or line uses, so data and code name them instead of writing
-- bare strings. Constants only.

---@type BattleCry
local BC = ns.BC
local SelfKeyedEnum = ns.SelfKeyedEnum

-- The clients the data knows: WoW: Forever, Classic Era (WOW_PROJECT_CLASSIC), Classic Era in the
-- Season of Discovery, whose runes teach some of the spells Forever has under the same IDs, and
-- Burning Crusade Classic (Anniversary), Wrath of the Lich King Classic (Titan Reforged) and Mists of
-- Pandaria Classic. A spell
-- or racial not every one of them has is marked so in the data (Data\Helpers.lua), and left out on
-- the others.
BC.clients = SelfKeyedEnum({ "forever", "classic", "sod", "tbc", "wrath", "mists" }) --[[@as BattleCryClients]]

---The client the addon runs on.
---@return string
local function RunningClient()
    if WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC then return BC.clients.tbc end
    if WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC then return BC.clients.wrath end
    if WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC then return BC.clients.mists end
    if WOW_PROJECT_ID ~= WOW_PROJECT_CLASSIC then return BC.clients.forever end
    local seasons = rawget(_G, "C_Seasons") --[[@as { GetActiveSeason: fun(): number? }?]]
    if seasons and seasons.GetActiveSeason() == Enum.SeasonID.SeasonOfDiscovery then return BC.clients.sod end
    return BC.clients.classic
end
BC.client = RunningClient()

-- Where a line goes: say, yell or emote are roleplay; the rest are callouts to a group's chat.
-- smart picks the chat as the game's chat box does; party, raid and instance are that chat only.
-- game: one of the game's own emotes (/charge, /openfire), its command as the line's text.
BC.channels = SelfKeyedEnum({ "say", "yell", "emote", "game", "smart", "party", "raid", "instance" }) --[[@as BattleCryChannels]]
-- What BC:SendOnInput takes for a game emote instead of a chat type: it calls DoEmote.
BC.GAME_EMOTE = "DOEMOTE"

-- The callout channels, as a set.
BC.callouts = { smart = true, party = true, raid = true, instance = true }

-- Where the player is.
BC.places = SelfKeyedEnum({ "solo", "group", "instance" }) --[[@as BattleCryPlaces]]

-- Group roles, as UnitGroupRolesAssigned names them.
BC.roles = { tank = "TANK", healer = "HEALER", damager = "DAMAGER" }

-- The races, by UnitRace's race file (the Forsaken are Scourge), for the data's Races and Racial
-- marks and the accents. Skyborne is WoW: Forever's; its race file is a guess until seen. Draenei and
-- BloodElf are Burning Crusade Classic's, Pandaren Mists Classic's.
-- raceOrder: the same, in the order the options list them.
BC.raceOrder = {
    "Human",
    "Dwarf",
    "NightElf",
    "Gnome",
    "Draenei",
    "Orc",
    "Scourge",
    "Tauren",
    "Troll",
    "BloodElf",
    "Pandaren",
    "Skyborne",
}
BC.races = SelfKeyedEnum(BC.raceOrder) --[[@as BattleCryRaces]]

-- The pets' creature families, by the ID UnitCreatureFamily gives as its second return (the same
-- in every client language). As the client's CreatureFamily table numbers them; to be checked in
-- WoW: Forever, the Incubus above all.
BC.petFamilies = {
    wolf = 1,
    cat = 2,
    spider = 3,
    bear = 4,
    boar = 5,
    crocolisk = 6,
    carrionBird = 7,
    crab = 8,
    gorilla = 9,
    raptor = 11,
    tallstrider = 12,
    felhunter = 15,
    voidwalker = 16,
    succubus = 17,
    scorpid = 20,
    turtle = 21,
    imp = 23,
    bat = 24,
    hyena = 25,
    owl = 26,
    windSerpent = 27,
}
-- Per class file, the families its pets can be, in the order the options list them.
BC.classPetFamilies = {
    WARLOCK = { "imp", "voidwalker", "succubus", "felhunter" },
    HUNTER = {
        "bat",
        "bear",
        "boar",
        "carrionBird",
        "cat",
        "crab",
        "crocolisk",
        "gorilla",
        "hyena",
        "owl",
        "raptor",
        "scorpid",
        "spider",
        "tallstrider",
        "turtle",
        "windSerpent",
        "wolf",
    },
}

-- What a trigger may speak on instead of a cast (Modules\Sayings\Events.lua), and the icon each has
-- in the Triggers list.
BC.events = SelfKeyedEnum({ "levelUp", "death", "resurrected", "duelWon", "duelLost", "killingBlow" }) --[[@as table<string, string>]]
BC.eventIcons = {
    levelUp = "Interface\\Icons\\Spell_Holy_SurgeOfLight",
    death = "Interface\\Icons\\Ability_Rogue_FeignDeath",
    resurrected = "Interface\\Icons\\Spell_Holy_Resurrection",
    duelWon = "Interface\\Icons\\Ability_DualWield",
    duelLost = "Interface\\Icons\\Ability_Rogue_Feint",
    killingBlow = "Interface\\Icons\\Ability_Rogue_Eviscerate",
}

-- Kinds of line a player can switch off as a whole on the General page, in the order it lists them.
BC.lineTagOrder = { "dadJoke", "skyrim", "comics", "lotr", "memes" }
BC.lineTags = SelfKeyedEnum(BC.lineTagOrder) --[[@as table<string, string>]]

-- Whom a cast went to.
-- duel: an attackable player of the player's own faction outside a battleground or arena, which
-- in Classic is the duel's opponent.
BC.castOn = SelfKeyedEnum({ "self", "other", "friend", "enemy", "duel" }) --[[@as BattleCryCastOnValues]]

-- Per class file, from Data\<Class>.lua: its set of triggers; its talent trees by name (index in
-- the client's order); for the automatic tree, the tree each of the game's specialization IDs
-- means, per tree the spells only that tree gives, and per group role the tree it means; per tree
-- its talent tab's icon.
BC.classDefaults = {}
-- What every class says, from Data\Common.lua: the Hearthstone, the racials.
BC.commonDefaults = { triggers = {} }
-- Each race's accent by race file, from Data\Accents.lua.
BC.accents = {}
BC.classTrees = {}
BC.classSpecTrees = {}
BC.classTreeSpells = {}
BC.classTreeRoles = {}
-- Per class file, spells that together make the player a tank, in any form: all of them known.
BC.classTankSpells = {}
-- Per class file, the trees that heal and deal damage alike (Discipline): their role is healer on a
-- spell marked heals, damage on any other.
BC.classHybridTrees = {}
BC.classTreeIcons = {}
