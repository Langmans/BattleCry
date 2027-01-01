-- English strings, also the fallback for every other client language. Every string has a comment
-- saying where it appears and what each placeholder holds, for translators.
local L = LibStub("AceLocale-3.0"):NewLocale("BattleCry", "enUS", true)

-- One string per line, however long.
-- stylua: ignore start

-- Settings window, BattleCry's page: its title, under BattleCry's name.
L.GENERAL = "General"
-- Settings window, BattleCry's page: the text at the top.
L.GENERAL_DESC = "BattleCry says a line in chat when you cast a spell. Callouts tell your group what it needs to know and always go out; roleplay lines come now and then."
-- Settings window, BattleCry's page: the switch for every roleplay line (say, yell, emote).
L.ROLEPLAY = "Roleplay lines"
L.ROLEPLAY_DESC = "Off: only the callouts to your group's chat go out, for raiding."
-- Settings window, BattleCry's page: no roleplay lines in a city or an inn.
L.QUIET_RESTING = "Quiet while resting"
L.QUIET_RESTING_DESC = "No roleplay lines in a city or an inn."
-- Settings window, BattleCry's page: said and yelled lines in the player's race's dialect.
L.ACCENT = "Speak with your race's accent"
L.ACCENT_DESC = "Said and yelled lines take your race's way of speaking: a troll's \"the\" becomes \"da\", an orc now and then adds \"Zug zug.\" Emotes and callouts stay as written."
-- The accents' tags and cries, said with a line now and then (Data\Accents.lua). A tag goes before
-- the line's closing punctuation (", mon" in "Stay down, mon."); a cry before or after the line.
-- Each race's own words: translate them as that race would say them in your language.
L.ACCENT_TROLL_TAG = ", mon"
L.ACCENT_TROLL_1 = "Stay away from da voodoo."
L.ACCENT_DWARF_TAG = ", lad"
L.ACCENT_DWARF_1 = "By me beard!"
L.ACCENT_DWARF_2 = "Light be with ye."
-- Orcish: Lok'tar ogar is "victory or death", Dabu "as you wish"; keep them as they are.
L.ACCENT_ORC_1 = "Zug zug."
L.ACCENT_ORC_2 = "Lok'tar ogar!"
L.ACCENT_ORC_3 = "Dabu."
L.ACCENT_ORC_4 = "Blood and thunder!"
L.ACCENT_TAUREN_1 = "The ancestors watch over us."
L.ACCENT_TAUREN_2 = "Ancestors, guide me."
L.ACCENT_TAUREN_3 = "Earth Mother willing."
L.ACCENT_TAUREN_4 = "Walk with the Earth Mother."
L.ACCENT_GNOME_1 = "Fascinating!"
L.ACCENT_GNOME_2 = "Simple engineering!"
L.ACCENT_GNOME_3 = "By my calculations, anyway."
L.ACCENT_GNOME_4 = "For Gnomeregan!"
L.ACCENT_SCOURGE_1 = "Not that I care."
L.ACCENT_SCOURGE_2 = "How... delightful."
L.ACCENT_SCOURGE_3 = "Death is only the beginning."
L.ACCENT_SCOURGE_4 = "The Dark Lady watches over us."
L.ACCENT_SCOURGE_5 = "Our time will come."
-- Darnassian: Ishnu-alah is "good fortune to you", Elune-adore "Elune be with you"; keep them.
L.ACCENT_NIGHTELF_1 = "Ishnu-alah."
L.ACCENT_NIGHTELF_2 = "Elune-adore."
L.ACCENT_NIGHTELF_3 = "Elune be with us."
L.ACCENT_DRAENEI_1 = "By the Naaru."
L.ACCENT_DRAENEI_2 = "The Light guides us."
L.ACCENT_DRAENEI_3 = "Archimonde's shadow will not fall on us again."
-- Thalassian: Bal'a dash, malanore is "greetings, traveler", Shorel'aran "farewell"; keep them.
L.ACCENT_BLOODELF_1 = "Bal'a dash, malanore."
L.ACCENT_BLOODELF_2 = "Shorel'aran."
L.ACCENT_BLOODELF_3 = "Glory to the Sin'dorei."
L.ACCENT_BLOODELF_4 = "How tiresome."
L.ACCENT_PANDAREN_1 = "As my grandfather used to say."
L.ACCENT_PANDAREN_2 = "Balance in all things."
L.ACCENT_PANDAREN_3 = "Nothing a good brew won't fix."
-- Settings window, BattleCry's page: kinds of line switched on or off as a whole; a line's box: its kind.
L.TAG_DADJOKE = "Dad jokes"
L.TAG_DADJOKE_DESC = "Lines such as \"I'm not judging you. Okay, I am.\" Off: they never go out."
L.TAG_SKYRIM = "Skyrim references"
L.TAG_SKYRIM_DESC = "Lines such as \"Then you took an arrow to the knee.\" Off: they never go out."
L.TAG_COMICS = "Comic book heroes"
L.TAG_COMICS_DESC = "Lines such as \"Avengers... assemble.\" Off: they never go out."
L.TAG_LOTR = "Lord of the Rings"
L.TAG_LOTR_DESC = "Lines such as \"You shall not pass!\" Off: they never go out."
L.TAG_MEMES = "Old WoW memes"
L.TAG_MEMES_DESC = "Lines such as \"Leeroy Jenkins!\" Off: they never go out."
L.TAG = "Kind"
L.TAG_DESC = "A dad joke or Skyrim reference goes out only while that kind is switched on, on BattleCry's page."
L.TAG_NONE = "Ordinary"
-- Settings window, BattleCry's page: how lines speak of this character ({their}, {them}...).
L.PRONOUNS = "Your character's pronouns"
L.PRONOUNS_DESC = "How emotes speak of this character, as in \"raises {their} shield\". From your character: as the game has them. Kept per character."
L.PRONOUNS_AUTO = "From your character"
L.PRONOUNS_HE = "He / him"
L.PRONOUNS_SHE = "She / her"
L.PRONOUNS_THEY = "They / them"
-- Settings window, BattleCry's page: the least time between two roleplay lines, of any spell.
L.GLOBAL_COOLDOWN = "Global cooldown"
L.GLOBAL_COOLDOWN_DESC = "Seconds between two roleplay lines, whatever spell they belong to. Callouts do not wait for it."

-- Settings window, BattleCry's page: the box deciding which talent tree lines asking for one see.
L.TREES = "Talent tree"
L.TREES_DESC = "Some lines belong to a talent tree. Decide per spec of your dual spec which tree you play."
-- Settings window, the talent tree box: one dropdown per spec of a dual spec. %d: 1 or 2.
L.TREE_SPEC = "Spec %d"
-- Settings window, the talent tree dropdown: decide it from the game's spec, a tree's own spell, the group role, then the points.
L.TREE_AUTO = "Automatic"
L.TREE_AUTO_DESC = "Automatic: the specialization the game says you have, else a spell only one tree gives, else your group role, else the tree with the most points. Most points: only the points. A tree: that tree, whatever the rest says."
-- Settings window, the talent tree dropdown: the tree with the most talent points.
L.TREE_POINTS = "Most points"

-- Settings window, BattleCry's page: the box for OAP Debug (an addon's name, a debug window), the
-- standard setting every OAP addon has: how much BattleCry sends to it.
L.DEBUG = "OAP Debug and _DebugLog"
L.DEBUG_LEVEL = "Send to the debug addons"
L.DEBUG_DESC = "How much goes to the windows of OAP Debug and _DebugLog (metrics: timings and counts, OAP Debug only)."
L.DEBUG_MISSING = "Neither is installed: nothing is sent."
L.DEBUG_ERRORS = "Errors only"
L.DEBUG_NORMAL = "Normal"
L.DEBUG_METRICS = "Normal and metrics"
L.DEBUG_DETAILED = "Detailed"

-- Settings window, the Triggers page (a trigger: a spell that makes you say something): its title
-- and the text at the top.
L.TRIGGERS = "Triggers"
L.TRIGGERS_DESC = "Each spell has its own chance, cooldown and lines. Every rank of a spell counts. Pick a spell on the left to change it."
-- Settings window, the Triggers page: the box that narrows the spell list.
L.FILTER = "Filter"
L.FILTER_DESC = "Shows only the spells whose name or lines hold this text."
-- Settings window, the Triggers page: the box to type a spell into, to add it.
L.ADD_SPELL = "Add a spell"
L.ADD_SPELL_DESC = "Type a spell's name or ID and pick it from the list, or drag a spell or item onto the box."
-- Settings window, the Triggers page: why a spell cannot be added. %s: the spell's name, or what was typed.
L.ADD_THERE = "%s is there already."
L.ADD_UNKNOWN = "No spell called %s. Type its ID, or learn it first."
-- Settings window, the Triggers page: the button that puts the class's own triggers back, and its question.
L.RESTORE = "Restore defaults"
L.RESTORE_CONFIRM = "Put every trigger of your class back as BattleCry gives them? Your own changes are lost."

-- Settings window, the Triggers page: the button that opens the Export / Import tab with every spell.
L.EXPORT_ALL = "Export all"
L.EXPORT_ALL_DESC = "Opens Export / Import with every spell of your class, as a string to copy."
-- Settings window, a trigger's page: the button that opens the Export / Import tab with this spell.
L.EXPORT_DESC = "Opens Export / Import with this spell and its lines, as a string to copy."

-- Settings window, the Quiet spells tab: its title, the text at the top, and what it says when its table is empty.
L.QUIET = "Quiet spells"
L.QUIET_DESC = "The spells of your set that say nothing now, and why. What another addon says is up to its own settings. Any other callout needs a group, and the place you are in ticked for its line."
L.QUIET_NONE = "None: every spell of your set can speak."
-- Settings window, the Quiet spells tab: the columns of its table.
L.QUIET_SPELL = "Spell"
L.QUIET_CALLOUT = "Callout"
L.QUIET_WHY = "Why it stays quiet"
-- Settings window, the Quiet spells tab: why a spell stays quiet. In brackets the setting of that addon, by the name it has there.
L.QUIET_OFF = "Switched off on its page"
L.QUIET_SMARTRES2 = "SmartRes2 announces it (its rez message is not None)"
L.QUIET_LIGHTWORK = "Lightwork announces it (Say in the group's chat whom you resurrect)"
L.QUIET_HUNTSWORN = "Huntsworn speaks for it (Feed Emotes)"
L.QUIET_FEEDPETEMOTES = "FeedPetEmotes speaks for it"
L.QUIET_WINDTOOLS = "WindTools announces it (Announcement, Utility)"

-- Settings window, the Export / Import tab.
L.SHARE ="Export / Import"
L.SHARE_DESC = "Share spells and their lines with other players, or between your own characters of the same class: copy a string here, paste it there."
L.EXPORT = "Export"
L.EXPORT_WHICH = "Spells"
L.EXPORT_ALL_SPELLS = "All spells"
L.EXPORT_TEXT = "String to copy"
L.EXPORT_TEXT_DESC = "Click in the box, select all (Ctrl+A) and copy (Ctrl+C)."
L.IMPORT = "Import"
L.IMPORT_MODE = "A spell you have already"
L.IMPORT_MODE_DESC = "What happens to a spell of the string that you have already. New spells are added either way."
L.IMPORT_ADD = "Add its new lines"
L.IMPORT_REPLACE = "Replace it"
L.IMPORT_TEXT = "String to import"
L.IMPORT_TEXT_DESC = "Paste a BattleCry string (Ctrl+V) and click Accept."
-- Why a string cannot be imported. %s: a class's name.
L.IMPORT_BAD = "This is not a BattleCry string."
L.IMPORT_CLASS = "This string is for %s."
-- Chat, after an import. First %d: spells added; second: lines added, or spells replaced.
L.IMPORTED_ADD = "Imported: %d new spells, %d lines added to spells you had."
L.IMPORTED_REPLACE = "Imported: %d new spells, %d spells replaced."

-- Settings window, a trigger's page: its switch, chance, cooldown and the button removing it.
L.TRIGGER_ON = "On"
L.CHANCE = "Chance"
L.CHANCE_DESC = "Percent of the casts that say a roleplay line. Callouts always go out."
L.COOLDOWN = "Cooldown"
L.COOLDOWN_DESC = "Seconds before this spell says another roleplay line."
-- Settings window, the Triggers list: the triggers on events instead of spells.
L.EVENT_LEVELUP = "Level up"
L.EVENT_DEATH = "Death"
L.EVENT_RESURRECTED = "Back to life"
L.EVENT_DUELWON = "Duel won"
L.EVENT_DUELLOST = "Duel lost"
L.EVENT_KILLINGBLOW = "Killing blow"
-- Settings window, a trigger's page: the pet casts this spell, not the player.
L.BY_PET = "Cast by your pet"
L.BY_PET_DESC = "Speaks when your pet casts the spell (a succubus's Seduction), at your pet's target, not when you do."
-- Settings window, a trigger's page: the spell heals, which makes a Discipline priest a healer on it.
L.HEALS = "Heals"
L.HEALS_DESC = "The spell heals, shields or brings back. A talent tree that heals and hits alike, as Discipline, counts as healer on it and as damage on any other spell."
-- Settings window, a trigger's page: speak when the spell's buff reaches this many stacks instead of on a cast.
L.STACKS = "Stacks"
L.STACKS_DESC = "0: speaks when you cast the spell. More: speaks once when its buff on you reaches this many stacks (Plainsrunning), and again only after they dropped."
L.REMOVE_TRIGGER = "Remove spell"
L.REMOVE_TRIGGER_CONFIRM = "Remove this spell and its lines?"
-- Settings window, a trigger's page: the button adding an empty line.
L.ADD_LINE = "Add a line"

-- Settings window, a line's box: its text, where it goes, and its buttons.
L.TEXT = "Text"
L.TEXT_DESC = "{target}: whom the spell went to. {mytarget}: your own target (another one on a mouseover cast). {pet}: your pet's name. {zone}, {class}, {race}, {level}, {faction} (Horde or Alliance): yours. {their}, {them}, {they}, {themself}: his, him, he, himself or her, she, herself; {targettheir} and so on for the spell's target. A line with {target}, {mytarget} or {pet} waits until there is one. An emote starts after your name: \"raises a shield.\""
L.CHANNEL = "Channel"
L.CHANNEL_DESC = "Say, yell, emote or a game emote (its command as the text, such as /charge): a roleplay line. Smart, party, raid or instance: a callout to your group, which always goes out. Smart picks the group finder's group first, then raid, then party."
L.CHANNEL_SAY = "Say"
L.CHANNEL_YELL = "Yell"
L.CHANNEL_EMOTE = "Emote"
L.CHANNEL_GAME = "Game emote"
L.CHANNEL_SMART = "Smart"
L.CHANNEL_PARTY = "Party"
L.CHANNEL_RAID = "Raid"
L.CHANNEL_INSTANCE = "Instance"
L.WHERE = "Where"
L.PLACE_SOLO = "Solo"
L.PLACE_GROUP = "In a group"
L.PLACE_INSTANCE = "In an instance"
-- Settings window, a line's box: the switch letting it go out where it would give you away.
L.EVEN_HIDDEN = "Also when hidden"
L.EVEN_HIDDEN_DESC = "Goes out even in stealth, a battleground, an arena or a duel, where other lines keep quiet so they do not give you away. For a line meant for your opponent."
-- Settings window, a line's box: the switch letting it go out in stealth, but never in PvP.
L.EVEN_IN_STEALTH = "Also in stealth (PvE)"
L.EVEN_IN_STEALTH_DESC = "Goes out in stealth too, but never in a battleground, an arena or while fighting a player. For a spell cast while seen, as Vanish."
-- Settings window, a line's box: its own version per race. %s: the race.
L.DIALECT_ADD = "Add a version for race"
L.DIALECT_ADD_DESC = "Write how a race says this line, instead of the accent's word swaps. Starts from the line's text."
L.DIALECT = "As a %s says it"
L.DIALECT_DESC = "Said instead of the line while the accent is on. Empty the box to remove this version."
-- The races, as a line's dialect versions name them.
L.RACE_Human = "Human"
L.RACE_Dwarf = "Dwarf"
L.RACE_NightElf = "Night Elf"
L.RACE_Gnome = "Gnome"
L.RACE_Orc = "Orc"
L.RACE_Scourge = "Forsaken"
L.RACE_Tauren = "Tauren"
L.RACE_Troll = "Troll"
L.RACE_Skyborne = "Skyborne"
L.RACE_Draenei = "Draenei"
L.RACE_BloodElf = "Blood Elf"
L.RACE_Pandaren = "Pandaren"
-- Settings window, a line's summary tooltip: a switch that is on.
L.YES = "yes"
L.TEST = "Test"
L.TEST_DESC = "Shows the line in your own chat only."
L.REMOVE_LINE = "Remove line"
-- Settings window, a line's folded summary, for a line without text yet.
L.EMPTY_LINE = "(empty)"
-- Settings window, a line's folded summary: the mark before a roleplay line's channel, as in "[RP Say]".
L.RP = "RP"
-- Settings window, a line's summary tooltip: the kind a channel makes a line, after its name
-- ("Emote (roleplay)"), and the hint at the bottom.
L.KIND_ROLEPLAY = "roleplay"
L.KIND_CALLOUT = "callout"
L.SUMMARY_CLICK = "Click to open or fold."
-- Settings window, a line's summary tooltip: its title. %d: the line's number.
L.LINE_TITLE = "Line %d"

-- Settings window, a line's box: its conditions. Within one kind any ticked value will do; every kind set must hold.
L.CONDITION_TREE = "Talent tree"
L.CONDITION_TREE_DESC = "Only for these trees, as BattleCry's page decides your tree. None ticked: any."
L.CONDITION_ROLE = "Role"
L.CONDITION_ROLE_DESC = "Only in these roles: your group's, or tank while a tank aura such as Righteous Fury is on. None ticked: any."
L.ROLE_TANK = "Tank"
L.ROLE_HEALER = "Healer"
L.ROLE_DAMAGER = "Damage"
-- Settings window, a line's box: the row of the kinds of pet it is for (hunters and warlocks).
L.CONDITION_PET = "Pet"
L.CONDITION_PET_DESC = "Only while this kind of pet is out. None ticked: any pet, or none."
L.PET_IMP = "Imp"
L.PET_VOIDWALKER = "Voidwalker"
L.PET_SUCCUBUS = "Succubus"
L.PET_FELHUNTER = "Felhunter"
L.PET_BAT = "Bat"
L.PET_BEAR = "Bear"
L.PET_BOAR = "Boar"
L.PET_CARRIONBIRD = "Carrion Bird"
L.PET_CAT = "Cat"
L.PET_CRAB = "Crab"
L.PET_CROCOLISK = "Crocolisk"
L.PET_GORILLA = "Gorilla"
L.PET_HYENA = "Hyena"
L.PET_OWL = "Owl"
L.PET_RAPTOR = "Raptor"
L.PET_SCORPID = "Scorpid"
L.PET_SPIDER = "Spider"
L.PET_TALLSTRIDER = "Tallstrider"
L.PET_TURTLE = "Turtle"
L.PET_WINDSERPENT = "Wind Serpent"
L.PET_WOLF = "Wolf"
L.CONDITION_ON = "Cast on"
L.ON_ANY = "Anyone"
L.ON_SELF = "Yourself"
L.ON_OTHER = "Someone else"
L.ON_FRIEND = "A friend"
L.ON_ENEMY = "An enemy"
L.ON_DUEL = "Your duel opponent"
L.CONDITION_SPELL = "Known spell"
L.CONDITION_SPELL_DESC = "Spell IDs, separated by commas: only when you know one of them."
L.CONDITION_AURA = "Buff"
L.CONDITION_AURA_DESC = "Spell IDs of buffs, separated by commas: only when one of them is on you as the cast starts."
-- Settings window, a line's spell or buff box: what was typed is not a number. %s: that part.
L.NOT_SPELL_ID = "Not a spell ID: %s."

-- Data broker (a panel such as Titan Panel, or the minimap button): its tooltip. %d: seconds.
L.BROKER_ROLEPLAY_ON = "Roleplay lines: on"
L.BROKER_ROLEPLAY_OFF = "Roleplay lines: off (callouts only)"
L.BROKER_COOLDOWN = "Global cooldown: %d s"
L.BROKER_CLICK = "Click: options. Right-click: roleplay lines on or off."
-- Settings window, BattleCry's page: the minimap button's switch.
L.BROKER_MINIMAP = "Minimap button"
L.BROKER_MINIMAP_DESC = "A button on the minimap: click for the options, right-click to switch the roleplay lines."

-- Chat, /battlecry: what the options command does. "config" is typed as it is.
L.HELP_OPTIONS = "open or close the options (or: config)"
-- Chat, /battlecry: what each command does. Command words and "Judgement", "auto" are typed as they are.
L.HELP_TEST = "show a line of a trigger in your own chat only: /battlecry test Judgement"
L.HELP_TREE = "how this spec's talent tree is decided: /battlecry tree auto"
L.HELP_LIST = "list your class's triggers"
L.HELP_RESET = "put your class's triggers back to the defaults"
L.HELP_ROLEPLAY = "switch every roleplay line on or off; callouts stay"

-- Chat, /battlecry test: no trigger by that name (%s: what was typed); no line of the spell fits where you are (%s: the spell).
L.NO_TRIGGER = "No trigger named %s."
L.TEST_NONE = "%s: no line fits here."
-- Chat, a line shown by a test: the name {target} becomes.
L.TEST_TARGET = "Target Dummy"
-- Chat, /battlecry list: a spell and how many lines it has; a switched-off spell. %s: the spell, %d: the count; in LIST_OFF %s is the whole entry.
L.LIST_LINE = "%s: %d line"
L.LIST_LINES = "%s: %d lines"
L.LIST_OFF = "%s (off)"
-- Chat, /battlecry roleplay, and right-click on the minimap button.
L.ROLEPLAY_ON = "Roleplay lines on."
L.ROLEPLAY_OFF = "Roleplay lines off; callouts still go out."
-- Chat, /battlecry reset.
L.RESET_DONE = "Back to the defaults."
L.NEW_DEFAULTS = "New in your class's set: %s."
-- Chat, /battlecry tree. %d: the spec of a dual spec (1 or 2), %s: a talent tree's name.
L.TREE_NONE = "No talent trees known for your class."
L.TREE_SET_AUTO = "Talent tree of spec %d: auto (a tree's own spell, else your role, else the points)."
L.TREE_SET_POINTS = "Talent tree of spec %d from its talent points."
L.TREE_SET_FIXED = "Talent tree of spec %d fixed to %s."

-- stylua: ignore end
