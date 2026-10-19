local _, ns = ...

-- The paladin's starting set: the player changes, removes and adds triggers and lines from here.
-- Spell IDs are any rank's (every rank counts, matched by name); `name` is the English name, for a
-- client that does not know the ID. Roleplay triggers have at least three roleplay lines, so no
-- line comes back too soon.

---@type BattleCry
local BC = ns

local C, R, ON = BC.channels, BC.roles, BC.castOn

-- Talent trees in the client's order.
local HOLY, PROTECTION, RETRIBUTION = 1, 2, 3

local JUDGEMENT = 20271
local SEAL_OF_RIGHTEOUSNESS = 21084
local HAMMER_OF_JUSTICE = 853
local EXORCISM = 879
local LAY_ON_HANDS = 633
local REDEMPTION = 7328
local DIVINE_PROTECTION = 498
local DIVINE_SHIELD = 642
local HEARTHSTONE = 8690

-- Where lines may go: roleplay alone and in groups, callouts in groups and instances.
local ROLEPLAY = { solo = true, group = true }
local SOLO = { solo = true }
local CALLOUT = { group = true, instance = true }

BC.classDefaults.PALADIN = {
    triggers = {
        {
            spell = JUDGEMENT,
            name = "Judgement",
            chance = 10,
            cooldown = 60,
            lines = {
                { text = "By the Light, {target}, you are judged!", channel = C.yell, where = SOLO },
                {
                    text = "The Light has weighed you, {target}. You are found wanting.",
                    channel = C.say,
                    where = ROLEPLAY,
                },
                { text = "Judgement comes for all, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "points at {target}. Judged.", channel = C.emote, where = ROLEPLAY },
                { text = "For the Light, and for Lordaeron!", channel = C.yell, where = SOLO },
                { text = "I will do what must be done, {target}. Even this.", channel = C.say, where = ROLEPLAY },
                {
                    text = "holds the line and passes judgement on {target}.",
                    channel = C.emote,
                    where = ROLEPLAY,
                    conditions = { tree = { PROTECTION } },
                },
                {
                    text = "Your sentence is carried out, {target}.",
                    channel = C.say,
                    where = ROLEPLAY,
                    conditions = { tree = { RETRIBUTION } },
                },
            },
        },
        {
            spell = SEAL_OF_RIGHTEOUSNESS,
            name = "Seal of Righteousness",
            chance = 10,
            cooldown = 120,
            lines = {
                { text = "Righteousness, guide my hand.", channel = C.say, where = ROLEPLAY },
                { text = "raises a weapon glowing with steady holy light.", channel = C.emote, where = ROLEPLAY },
                { text = "murmurs a prayer over the blade.", channel = C.emote, where = ROLEPLAY },
                { text = "A paladin's strength is the people behind him.", channel = C.say, where = ROLEPLAY },
            },
        },
        {
            spell = HAMMER_OF_JUSTICE,
            name = "Hammer of Justice",
            chance = 30,
            cooldown = 30,
            lines = {
                { text = "Hold still, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "brings the hammer down on {target}.", channel = C.emote, where = ROLEPLAY },
                { text = "Justice is swift, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "Stunned {target}", channel = C.group, where = CALLOUT },
            },
        },
        {
            spell = EXORCISM,
            name = "Exorcism",
            chance = 30,
            cooldown = 30,
            lines = {
                { text = "Begone, foul thing!", channel = C.yell, where = SOLO },
                { text = "Return to the grave, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "The Light burns you, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "calls down holy fire on {target}.", channel = C.emote, where = ROLEPLAY },
                { text = "Be cleansed of this darkness, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "The power of the Light compels you, {target}!", channel = C.say, where = ROLEPLAY },
            },
        },
        {
            spell = LAY_ON_HANDS,
            name = "Lay on Hands",
            chance = 100,
            cooldown = 0,
            ignoreGlobal = true,
            lines = {
                {
                    text = "Rise, {target}. Your time has not yet come.",
                    channel = C.say,
                    where = ROLEPLAY,
                    conditions = { on = { ON.other } },
                },
                {
                    text = "Not on my watch, {target}.",
                    channel = C.say,
                    where = ROLEPLAY,
                    conditions = { on = { ON.other } },
                },
                {
                    text = "lays hands on themself. The Light provides.",
                    channel = C.emote,
                    where = ROLEPLAY,
                    conditions = { on = { ON.self } },
                },
                { text = "The Light is not done with us yet.", channel = C.say, where = ROLEPLAY },
                { text = "Lay on Hands on {target}", channel = C.group, where = CALLOUT },
                {
                    text = "Tank used Lay on Hands on {target}",
                    channel = C.group,
                    where = CALLOUT,
                    conditions = { role = { R.tank } },
                },
            },
        },
        {
            spell = REDEMPTION,
            name = "Redemption",
            chance = 100,
            cooldown = 0,
            ignoreGlobal = true,
            lines = {
                { text = "Return to us, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "The Light is not done with you, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "Up you get, {target}. Walk it off.", channel = C.say, where = ROLEPLAY },
                { text = "The Light does not abandon its own, {target}.", channel = C.say, where = ROLEPLAY },
                { text = "Rezzing {target}", channel = C.group, where = CALLOUT },
            },
        },
        {
            spell = DIVINE_PROTECTION,
            name = "Divine Protection",
            chance = 50,
            cooldown = 60,
            lines = {
                { text = "The Light shields me!", channel = C.say, where = ROLEPLAY },
                { text = "is wrapped in a shimmer of holy light.", channel = C.emote, where = ROLEPLAY },
                { text = "steadies themself behind a veil of Light.", channel = C.emote, where = ROLEPLAY },
            },
        },
        {
            spell = DIVINE_SHIELD,
            name = "Divine Shield",
            chance = 100,
            cooldown = 0,
            ignoreGlobal = true,
            lines = {
                { text = "is wrapped in a golden bubble. Not today.", channel = C.emote, where = ROLEPLAY },
                { text = "You cannot touch me.", channel = C.say, where = ROLEPLAY },
                { text = "glows with holy light, untouchable.", channel = C.emote, where = ROLEPLAY },
                { text = "The Light will not let me fall here.", channel = C.say, where = ROLEPLAY },
                { text = "Divine Shield up", channel = C.group, where = CALLOUT },
            },
        },
        {
            spell = HEARTHSTONE,
            name = "Hearthstone",
            chance = 100,
            cooldown = 0,
            lines = {
                { text = "Time to go home. The Light will keep.", channel = C.say, where = ROLEPLAY },
                { text = "rubs the hearthstone and thinks of a warm hearth.", channel = C.emote, where = ROLEPLAY },
                { text = "A strategic retreat. The Light understands.", channel = C.say, where = SOLO },
                { text = "Home, then. The Order can spare me for one night.", channel = C.say, where = ROLEPLAY },
            },
        },
    },
}

-- The trees by name, for the player's own lines.
BC.paladinTrees = { holy = HOLY, protection = PROTECTION, retribution = RETRIBUTION }
