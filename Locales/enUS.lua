-- English strings, also the fallback for every other client language. Every string has a comment
-- saying where it appears and what each placeholder holds, for translators.
local L = LibStub("AceLocale-3.0"):NewLocale("BattleCry", "enUS", true)

-- One string per line, however long.
-- stylua: ignore start

-- Settings window, BattleCry's page: the text at the top.
L.GENERAL_DESC = "BattleCry says a line in chat when you cast a spell. Callouts tell your group what it needs to know and always go out; roleplay lines come now and then."
-- Settings window, BattleCry's page: the switch for every roleplay line (say, yell, emote).
L.ROLEPLAY = "Roleplay lines"
L.ROLEPLAY_DESC = "Off: only the callouts to your group's chat go out, for raiding."
-- Settings window, BattleCry's page: no roleplay lines in a city or an inn.
L.QUIET_RESTING = "Quiet while resting"
L.QUIET_RESTING_DESC = "No roleplay lines in a city or an inn."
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
L.DEBUG = "OAP Debug"
L.DEBUG_LEVEL = "Send to OAP Debug"
L.DEBUG_DESC = "How much goes to OAP Debug's window (metrics: timings and counts)."
L.DEBUG_MISSING = "Not installed: nothing is sent."
L.DEBUG_ERRORS = "Errors only"
L.DEBUG_NORMAL = "Normal"
L.DEBUG_METRICS = "Normal and metrics"
L.DEBUG_DETAILED = "Detailed"

-- Chat, /battlecry: what the options command does.
L.HELP_OPTIONS = "open the options"

-- stylua: ignore end
