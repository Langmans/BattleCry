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
-- A line with its own version for the race (Dialects in Data\Helpers.lua) says that instead.
--
-- A race without an entry (Human) speaks as written.

---@type BattleCry
local BC = ns.BC
local R = BC.races
-- The tags and cries are locale strings (ACCENT_*), so translators can give them in their language.
local L = BC.L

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
        extras = { Tag(L.ACCENT_TROLL_TAG), After(L.ACCENT_TROLL_1) },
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
        extras = { Tag(L.ACCENT_DWARF_TAG), Before(L.ACCENT_DWARF_1), After(L.ACCENT_DWARF_2) },
    },
    [R.Orc] = {
        chance = 30,
        words = {},
        -- Lok'tar ogar: victory or death. Dabu: as you wish.
        extras = { Before(L.ACCENT_ORC_1), After(L.ACCENT_ORC_2), After(L.ACCENT_ORC_3), After(L.ACCENT_ORC_4) },
    },
    [R.Tauren] = {
        chance = 30,
        words = {},
        extras = {
            After(L.ACCENT_TAUREN_1),
            Before(L.ACCENT_TAUREN_2),
            After(L.ACCENT_TAUREN_3),
            After(L.ACCENT_TAUREN_4),
        },
    },
    [R.Gnome] = {
        chance = 30,
        words = {},
        extras = {
            Before(L.ACCENT_GNOME_1),
            After(L.ACCENT_GNOME_2),
            After(L.ACCENT_GNOME_3),
            After(L.ACCENT_GNOME_4),
        },
    },
    [R.Scourge] = {
        chance = 30,
        words = {},
        extras = {
            After(L.ACCENT_SCOURGE_1),
            Before(L.ACCENT_SCOURGE_2),
            After(L.ACCENT_SCOURGE_3),
            After(L.ACCENT_SCOURGE_4),
            After(L.ACCENT_SCOURGE_5),
        },
    },
    [R.NightElf] = {
        chance = 30,
        words = {},
        -- Ishnu-alah: good fortune to you. Elune-adore: Elune be with you.
        extras = { Before(L.ACCENT_NIGHTELF_1), Before(L.ACCENT_NIGHTELF_2), After(L.ACCENT_NIGHTELF_3) },
    },
    -- Burning Crusade Classic's: the draenei formal and devout, the blood elves proud and polished.
    [R.Draenei] = {
        chance = 30,
        words = {},
        extras = { After(L.ACCENT_DRAENEI_1), Before(L.ACCENT_DRAENEI_2), After(L.ACCENT_DRAENEI_3) },
    },
    [R.BloodElf] = {
        chance = 30,
        words = {},
        extras = {
            Before(L.ACCENT_BLOODELF_1),
            After(L.ACCENT_BLOODELF_2),
            After(L.ACCENT_BLOODELF_3),
            Before(L.ACCENT_BLOODELF_4),
        },
    },
    -- Mists Classic's pandaren: calm, fond of proverbs and brew.
    [R.Pandaren] = {
        chance = 30,
        words = {},
        extras = { After(L.ACCENT_PANDAREN_1), After(L.ACCENT_PANDAREN_2), After(L.ACCENT_PANDAREN_3) },
    },
}
