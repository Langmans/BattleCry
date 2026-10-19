local _, ns = ...

-- The paladin's starting set: every trainer spell and talent up to level 30, plus Divine Shield
-- and the Hearthstone. The player changes, removes and adds triggers and lines from here.
-- Spell IDs are any rank's (every rank counts, matched by name); `name` is the English name, for a
-- client that does not know the ID. Every trigger has at least three roleplay lines, so no line
-- comes back too soon. Callouts only where the group needs to know: a cooldown spent on someone, a
-- stun, a rez. What a paladin casts all the time has a low chance.

---@type BattleCry
local BC = ns

local C, R, ON = BC.channels, BC.roles, BC.castOn

-- Talent trees in the client's order.
local HOLY, PROTECTION, RETRIBUTION = 1, 2, 3

-- Where lines may go: roleplay alone and in groups, callouts in groups and instances.
local ROLEPLAY = { solo = true, group = true }
local SOLO = { solo = true }
local CALLOUT = { group = true, instance = true }

-- Chance and cooldown: cast all the time, now and then, or seldom.
local OFTEN, OFTEN_CD = 5, 90
local SOMETIMES, SOMETIMES_CD = 30, 30
local SELDOM, SELDOM_CD = 100, 0

---A trigger's table.
---@param spell number
---@param name string
---@param chance number
---@param cooldown number
---@param lines BattleCryLine[]
---@return BattleCryTrigger
local function Trigger(spell, name, chance, cooldown, lines)
    return { spell = spell, name = name, chance = chance, cooldown = cooldown, lines = lines }
end

---A roleplay or callout line.
---@param text string
---@param channel BattleCryChannel
---@param where table<BattleCryPlace, boolean>
---@param conditions BattleCryConditions?
---@return BattleCryLine
local function Line(text, channel, where, conditions)
    return { text = text, channel = channel, where = where, conditions = conditions }
end

local OTHER, SELF = { on = { ON.other } }, { on = { ON.self } }

BC.classDefaults.PALADIN = {
    triggers = {
        -- Healing.
        Trigger(635, "Holy Light", OFTEN, OFTEN_CD, {
            Line("Be healed, {target}.", C.say, ROLEPLAY, OTHER),
            Line("The Light mends what is broken.", C.say, ROLEPLAY),
            Line("bathes {target} in holy light.", C.emote, ROLEPLAY, OTHER),
            Line("calls on the Light to close their own wounds.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(19750, "Flash of Light", OFTEN, OFTEN_CD, {
            Line("Quickly now, {target}. The Light is with you.", C.say, ROLEPLAY, OTHER),
            Line("A flash of light, and the pain is gone.", C.say, ROLEPLAY),
            Line("flicks a quick blessing at {target}.", C.emote, ROLEPLAY, OTHER),
        }),
        Trigger(633, "Lay on Hands", SELDOM, SELDOM_CD, {
            Line("Rise, {target}. Your time has not yet come.", C.say, ROLEPLAY, OTHER),
            Line("Not on my watch, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays hands on themself. The Light provides.", C.emote, ROLEPLAY, SELF),
            Line("The Light is not done with us yet.", C.say, ROLEPLAY),
            Line("Lay on Hands on {target}", C.group, CALLOUT),
        }),
        Trigger(1152, "Purify", SOMETIMES, SOMETIMES_CD, {
            Line("Be cleansed, {target}.", C.say, ROLEPLAY, OTHER),
            Line("No poison, no plague. Not while I stand.", C.say, ROLEPLAY),
            Line("draws the sickness out of {target}.", C.emote, ROLEPLAY, OTHER),
        }),
        Trigger(7328, "Redemption", SELDOM, SELDOM_CD, {
            Line("Return to us, {target}.", C.say, ROLEPLAY),
            Line("The Light is not done with you, {target}.", C.say, ROLEPLAY),
            Line("Up you get, {target}. Walk it off.", C.say, ROLEPLAY),
            Line("The Light does not abandon its own, {target}.", C.say, ROLEPLAY),
            Line("Rezzing {target}", C.group, CALLOUT),
        }),
        Trigger(20216, "Divine Favor", SOMETIMES, SOMETIMES_CD, {
            Line("Light, lend me your favor.", C.say, ROLEPLAY),
            Line("bows their head as the Light gathers in their hands.", C.emote, ROLEPLAY),
            Line("This one will count.", C.say, ROLEPLAY),
        }),

        -- Seals and Judgement.
        Trigger(20271, "Judgement", OFTEN, 60, {
            Line("By the Light, {target}, you are judged!", C.yell, SOLO),
            Line("The Light has weighed you, {target}. You are found wanting.", C.say, ROLEPLAY),
            Line("Judgement comes for all, {target}.", C.say, ROLEPLAY),
            Line("points at {target}. Judged.", C.emote, ROLEPLAY),
            Line("For the Light, and for Lordaeron!", C.yell, SOLO),
            Line("I will do what must be done, {target}. Even this.", C.say, ROLEPLAY),
            Line("holds the line and passes judgement on {target}.", C.emote, ROLEPLAY, { tree = { PROTECTION } }),
            Line("Your sentence is carried out, {target}.", C.say, ROLEPLAY, { tree = { RETRIBUTION } }),
        }),
        Trigger(21084, "Seal of Righteousness", OFTEN, OFTEN_CD, {
            Line("Righteousness, guide my hand.", C.say, ROLEPLAY),
            Line("raises a weapon glowing with steady holy light.", C.emote, ROLEPLAY),
            Line("murmurs a prayer over the blade.", C.emote, ROLEPLAY),
            Line("A paladin's strength is the people behind them.", C.say, ROLEPLAY),
        }),
        Trigger(21082, "Seal of the Crusader", OFTEN, OFTEN_CD, {
            Line("For the crusade!", C.say, ROLEPLAY),
            Line("burns with crusading zeal.", C.emote, ROLEPLAY),
            Line("feels the fervor of the old crusaders.", C.emote, ROLEPLAY),
        }),
        Trigger(20164, "Seal of Justice", OFTEN, OFTEN_CD, {
            Line("Justice will not let you run.", C.say, ROLEPLAY),
            Line("seals the blade with justice.", C.emote, ROLEPLAY),
            Line("There is no escaping the Light.", C.say, ROLEPLAY),
        }),
        Trigger(20165, "Seal of Light", OFTEN, OFTEN_CD, {
            Line("Every strike a blessing.", C.say, ROLEPLAY),
            Line("lets the Light settle into the weapon.", C.emote, ROLEPLAY),
            Line("Let the Light keep me standing.", C.say, ROLEPLAY),
        }),
        Trigger(20375, "Seal of Command", OFTEN, OFTEN_CD, {
            Line("By my command!", C.say, ROLEPLAY),
            Line("grips the weapon with both hands, eyes burning.", C.emote, ROLEPLAY),
            Line("Strike true. Strike hard.", C.say, ROLEPLAY),
        }),

        -- Combat.
        Trigger(853, "Hammer of Justice", SOMETIMES, SOMETIMES_CD, {
            Line("Hold still, {target}.", C.say, ROLEPLAY),
            Line("brings the hammer down on {target}.", C.emote, ROLEPLAY),
            Line("Justice is swift, {target}.", C.say, ROLEPLAY),
            Line("Stunned {target}", C.group, CALLOUT),
        }),
        Trigger(879, "Exorcism", SOMETIMES, SOMETIMES_CD, {
            Line("Begone, foul thing!", C.yell, SOLO),
            Line("Return to the grave, {target}.", C.say, ROLEPLAY),
            Line("The Light burns you, {target}.", C.say, ROLEPLAY),
            Line("calls down holy fire on {target}.", C.emote, ROLEPLAY),
            Line("Be cleansed of this darkness, {target}.", C.say, ROLEPLAY),
            Line("The power of the Light compels you, {target}!", C.say, ROLEPLAY),
        }),
        Trigger(2878, "Turn Undead", SOMETIMES, SOMETIMES_CD, {
            Line("Flee, {target}. Flee from the Light.", C.say, ROLEPLAY),
            Line("raises a holy symbol at {target}.", C.emote, ROLEPLAY),
            Line("The dead do not belong here.", C.say, ROLEPLAY),
            Line("Turned {target}", C.group, CALLOUT),
        }),
        Trigger(26573, "Consecration", OFTEN, OFTEN_CD, {
            Line("This ground is hallowed.", C.say, ROLEPLAY),
            Line("drives the Light into the ground underfoot.", C.emote, ROLEPLAY),
            Line("Stand on holy ground, if you dare.", C.say, ROLEPLAY),
        }),
        Trigger(25780, "Righteous Fury", SOMETIMES, 120, {
            Line("Come at me. All of you.", C.say, ROLEPLAY),
            Line("blazes with righteous fury.", C.emote, ROLEPLAY),
            Line("Face me, not them!", C.say, ROLEPLAY),
        }),
        Trigger(5502, "Sense Undead", SOMETIMES, 120, {
            Line("I feel the dead nearby.", C.say, ROLEPLAY),
            Line("sniffs the air. Something rotten walks here.", C.emote, ROLEPLAY),
            Line("The Light shows me where they hide.", C.say, ROLEPLAY),
        }),

        -- Protection.
        Trigger(498, "Divine Protection", 50, 60, {
            Line("The Light shields me!", C.say, ROLEPLAY),
            Line("is wrapped in a shimmer of holy light.", C.emote, ROLEPLAY),
            Line("steadies themself behind a veil of Light.", C.emote, ROLEPLAY),
        }),
        Trigger(642, "Divine Shield", SELDOM, SELDOM_CD, {
            Line("is wrapped in a golden bubble. Not today.", C.emote, ROLEPLAY),
            Line("You cannot touch me.", C.say, ROLEPLAY),
            Line("glows with holy light, untouchable.", C.emote, ROLEPLAY),
            Line("The Light will not let me fall here.", C.say, ROLEPLAY),
            Line("Divine Shield up", C.group, CALLOUT),
        }),
        Trigger(1022, "Blessing of Protection", SELDOM, SELDOM_CD, {
            Line("Under my protection, {target}.", C.say, ROLEPLAY, OTHER),
            Line("No blade will touch you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a shield of Light.", C.emote, ROLEPLAY, OTHER),
            Line("BoP on {target}", C.group, CALLOUT, OTHER),
        }),
        Trigger(1044, "Blessing of Freedom", SOMETIMES, SOMETIMES_CD, {
            Line("Go, {target}. Nothing holds you now.", C.say, ROLEPLAY, OTHER),
            Line("breaks the chains on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("No snare can hold the faithful.", C.say, ROLEPLAY),
            Line("Freedom on {target}", C.group, CALLOUT),
        }),
        Trigger(19752, "Divine Intervention", SELDOM, SELDOM_CD, {
            Line("Go with the Light, {target}. I will hold here.", C.say, ROLEPLAY),
            Line("gives their life to the Light so {target} may live.", C.emote, ROLEPLAY),
            Line("Remember me, {target}.", C.say, ROLEPLAY),
            Line("Divine Intervention on {target}, rez me after", C.group, CALLOUT),
        }),

        -- Blessings.
        Trigger(19740, "Blessing of Might", OFTEN, 120, {
            Line("Strength to your arm, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with might.", C.emote, ROLEPLAY, OTHER),
            Line("Hit them hard, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses their own arm. Time to work.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(19742, "Blessing of Wisdom", OFTEN, 120, {
            Line("May the Light keep your mind clear, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with wisdom.", C.emote, ROLEPLAY, OTHER),
            Line("Think well, act well, {target}.", C.say, ROLEPLAY, OTHER),
            Line("takes a moment to pray for clarity.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(20217, "Blessing of Kings", OFTEN, 120, {
            Line("Stand tall, {target}. The kings of old are with you.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} in the name of the kings.", C.emote, ROLEPLAY, OTHER),
            Line("For the kings, {target}.", C.say, ROLEPLAY, OTHER),
        }),
        Trigger(1038, "Blessing of Salvation", OFTEN, 120, {
            Line("Easy now, {target}. Let them look elsewhere.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with a quiet calm.", C.emote, ROLEPLAY, OTHER),
            Line("Fewer eyes on you, {target}.", C.say, ROLEPLAY, OTHER),
        }),
        Trigger(20911, "Blessing of Sanctuary", OFTEN, 120, {
            Line("Find sanctuary in the Light, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with sanctuary.", C.emote, ROLEPLAY, OTHER),
            Line("Let their blows break on you, {target}.", C.say, ROLEPLAY, OTHER),
        }),

        -- Auras.
        Trigger(465, "Devotion Aura", 50, 60, {
            Line("Stand together. The Light protects.", C.say, ROLEPLAY),
            Line("radiates a steady, devoted calm.", C.emote, ROLEPLAY),
            Line("Hold fast, all of you.", C.say, ROLEPLAY),
        }),
        Trigger(7294, "Retribution Aura", 50, 60, {
            Line("Strike me, and regret it.", C.say, ROLEPLAY),
            Line("bristles with holy retribution.", C.emote, ROLEPLAY),
            Line("Every blow comes back to you.", C.say, ROLEPLAY),
        }),
        Trigger(19746, "Concentration Aura", 50, 60, {
            Line("Steady. Focus.", C.say, ROLEPLAY),
            Line("breathes slowly, centered in the Light.", C.emote, ROLEPLAY),
            Line("Nothing breaks our focus now.", C.say, ROLEPLAY),
        }),
        Trigger(19876, "Shadow Resistance Aura", 50, 60, {
            Line("The shadows will not take us.", C.say, ROLEPLAY),
            Line("holds back the dark around them.", C.emote, ROLEPLAY),
            Line("Stay close. The dark is cold.", C.say, ROLEPLAY),
        }),

        -- Away.
        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time to go home. The Light will keep.", C.say, ROLEPLAY),
            Line("rubs the hearthstone and thinks of a warm hearth.", C.emote, ROLEPLAY),
            Line("A strategic retreat. The Light understands.", C.say, SOLO),
            Line("Home, then. The Order can spare me for one night.", C.say, ROLEPLAY),
        }),
    },
}

-- The trees by name, for the player's own lines.
BC.paladinTrees = { holy = HOLY, protection = PROTECTION, retribution = RETRIBUTION }
