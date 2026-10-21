local _, ns = ...

-- Each race's accent, by UnitRace's race file. The lines stay English in the data; a said or
-- yelled line takes the player's race's accent as it goes out (Modules\Sayings\Accent.lua):
--
-- - words: swapped whole, whatever their case ("The" gives "Da"); keys in lower case, with an
--   apostrophe where the word has one;
-- - extras: now and then (chance, in percent) one of them, unless the line has it already:
--   - Tag: put before the line's closing punctuation ("Stay down, mon.");
--   - Before: a cry in front of the line;
--   - After: a cry behind it.
--
-- A race without an entry (Human) speaks as written.

---@type BattleCry
local BC = ns.BC
local R = BC.races

---@param text string
---@return BattleCryAccentExtra
local function Tag(text)
    return { kind = "tag", text = text }
end
---@param text string
---@return BattleCryAccentExtra
local function Before(text)
    return { kind = "before", text = text }
end
---@param text string
---@return BattleCryAccentExtra
local function After(text)
    return { kind = "after", text = text }
end

---@type table<string, BattleCryAccent>
BC.accents = {
    [R.Troll] = {
        chance = 50,
        words = {
            the = "da",
            this = "dis",
            that = "dat",
            these = "dese",
            those = "dose",
            them = "dem",
            they = "dey",
            there = "dere",
            ["then"] = "den",
            with = "wit",
            ["you're"] = "ya",
            you = "ya",
            is = "be",
            are = "be",
        },
        extras = { Tag(", mon"), After("Stay away from da voodoo.") },
    },
    [R.Dwarf] = {
        chance = 30,
        words = {
            you = "ye",
            your = "yer",
            the = "tha",
            yes = "aye",
            no = "nae",
            ["don't"] = "dinnae",
            ["can't"] = "cannae",
            ["isn't"] = "isnae",
            little = "wee",
            my = "me",
        },
        extras = { Tag(", lad"), Before("By me beard!"), After("Light be with ye.") },
    },
    [R.Orc] = {
        chance = 30,
        words = {},
        -- Lok'tar ogar: victory or death. Dabu: as you wish.
        extras = { Before("Zug zug."), After("Lok'tar ogar!"), After("Dabu."), After("Blood and thunder!") },
    },
    [R.Tauren] = {
        chance = 30,
        words = {},
        extras = {
            After("The ancestors watch over us."),
            Before("Ancestors, guide me."),
            After("Earth Mother willing."),
            After("Walk with the Earth Mother."),
        },
    },
    [R.Gnome] = {
        chance = 30,
        words = {},
        extras = {
            Before("Fascinating!"),
            After("Simple engineering!"),
            After("By my calculations, anyway."),
            After("For Gnomeregan!"),
        },
    },
    [R.Scourge] = {
        chance = 30,
        words = {},
        extras = {
            After("Not that I care."),
            Before("How... delightful."),
            After("Death is only the beginning."),
            After("The Dark Lady watches over us."),
            After("Our time will come."),
        },
    },
    [R.NightElf] = {
        chance = 30,
        words = {},
        -- Ishnu-alah: good fortune to you. Elune-adore: Elune be with you.
        extras = { Before("Ishnu-alah."), Before("Elune-adore."), After("Elune be with us.") },
    },
}
