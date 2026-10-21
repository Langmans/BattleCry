local _, ns = ...

-- The shaman's starting set: every trainer spell and talent spell (as Classic has them, every
-- totem) and the Hearthstone. Spell IDs are any rank's (every rank counts, matched by name). Every
-- trigger has at least three roleplay lines. Callouts only where the group needs to know: a rez,
-- Mana Tide and Tremor Totem. What a shaman casts all the time (heals, shocks, totems, weapon
-- buffs) has a low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line = D.Trigger, D.Line
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF = D.OTHER, D.SELF
local For = D.For

-- Talent trees in the client's order.
local ELEMENTAL, ENHANCEMENT, RESTORATION = 1, 2, 3

---A totem: the same kind of lines for each, the totem's own words.
---@param spell number
---@param name string
---@param words string what the shaman says with it
---@return BattleCryTrigger
local function Totem(spell, name, words)
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line(words, C.say, ROLEPLAY),
        Line("plants a totem in the ground.", C.emote, ROLEPLAY),
        Line("Spirits, lend a hand.", C.say, ROLEPLAY),
    })
end

---A weapon imbue: the same kind of lines for each, the element named.
---@param spell number
---@param name string
---@param element string
---@return BattleCryTrigger
local function Imbue(spell, name, element)
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line("calls " .. element .. " into their weapon.", C.emote, ROLEPLAY),
        Line("Spirits of " .. element .. ", guide my arm.", C.say, ROLEPLAY),
        Line("Sharper now.", C.say, ROLEPLAY),
    })
end

BC.classDefaults.SHAMAN = {
    triggers = {
        -- Healing.
        Trigger(331, "Healing Wave", OFTEN, OFTEN_CD, {
            Line("Spirits, mend {target}.", C.say, ROLEPLAY, OTHER),
            Line("washes {target} in a wave of healing water.", C.emote, ROLEPLAY, OTHER),
            Line("The water heals.", C.say, ROLEPLAY),
            Line("calls the waters to close their own wounds.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(8004, "Lesser Healing Wave", OFTEN, OFTEN_CD, {
            Line("Quick, {target}.", C.say, ROLEPLAY, OTHER),
            Line("splashes {target} with healing water.", C.emote, ROLEPLAY, OTHER),
            Line("A little splash.", C.say, ROLEPLAY),
        }),
        Trigger(1064, "Chain Heal", OFTEN, OFTEN_CD, {
            Line("Healing for all of you.", C.say, ROLEPLAY),
            Line("sends healing leaping from friend to friend.", C.emote, ROLEPLAY),
            Line("Share it around.", C.say, ROLEPLAY, For(RESTORATION)),
        }),
        Trigger(2008, "Ancestral Spirit", SELDOM, SELDOM_CD, {
            Line("/pray", C.game, ROLEPLAY),
            Line("The ancestors call you back, {target}.", C.say, ROLEPLAY),
            Line("kneels by {target} and calls on the ancestors.", C.emote, ROLEPLAY),
            Line("Not yet, {target}. The spirits say not yet.", C.say, ROLEPLAY),
            Line("Rezzing {target}", C.smart, CALLOUT),
        }),
        Trigger(16188, "Nature's Swiftness", SELDOM, SELDOM_CD, {
            Line("moves with the speed of the storm.", C.emote, ROLEPLAY),
            Line("No time to waste.", C.say, ROLEPLAY),
            Line("Now!", C.say, ROLEPLAY),
        }),
        Trigger(526, "Cure Poison", OFTEN, OFTEN_CD, {
            Line("Spit it out, {target}.", C.say, ROLEPLAY, OTHER),
            Line("draws the poison out of {target}.", C.emote, ROLEPLAY),
            Line("The earth takes the poison.", C.say, ROLEPLAY),
        }),
        Trigger(2870, "Cure Disease", OFTEN, OFTEN_CD, {
            Line("Be clean, {target}.", C.say, ROLEPLAY, OTHER),
            Line("washes the sickness out of {target}.", C.emote, ROLEPLAY),
            Line("The water cleanses.", C.say, ROLEPLAY),
        }),
        Trigger(370, "Purge", SOMETIMES, SOMETIMES_CD, {
            Line("None of that, {target}.", C.say, ROLEPLAY),
            Line("strips the magic off {target}.", C.emote, ROLEPLAY),
            Line("Purged.", C.say, ROLEPLAY),
        }),

        -- Elements.
        Trigger(403, "Lightning Bolt", OFTEN, OFTEN_CD, {
            Line("/point", C.game, ROLEPLAY),
            Line("The storm answers, {target}.", C.say, ROLEPLAY),
            Line("calls a bolt of lightning down on {target}.", C.emote, ROLEPLAY),
            Line("Zap.", C.say, ROLEPLAY),
        }),
        Trigger(421, "Chain Lightning", SOMETIMES, SOMETIMES_CD, {
            Line("/cackle", C.game, ROLEPLAY),
            Line("lightning jumps from foe to foe.", C.emote, ROLEPLAY),
            Line("Share the shock.", C.say, ROLEPLAY),
            Line("Feel the storm!", C.yell, SOLO),
        }),
        Trigger(8042, "Earth Shock", OFTEN, OFTEN_CD, {
            Line("The earth says no, {target}.", C.say, ROLEPLAY),
            Line("shakes the ground under {target}.", C.emote, ROLEPLAY),
            Line("Quiet, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(8050, "Flame Shock", OFTEN, OFTEN_CD, {
            Line("Burn, {target}.", C.say, ROLEPLAY),
            Line("scorches {target} with a burst of flame.", C.emote, ROLEPLAY),
            Line("Fire answers too.", C.say, ROLEPLAY),
        }),
        Trigger(8056, "Frost Shock", OFTEN, OFTEN_CD, {
            Line("Slow down, {target}.", C.say, ROLEPLAY),
            Line("freezes {target}'s legs with a blast of frost.", C.emote, ROLEPLAY),
            Line("Cold, isn't it?", C.say, ROLEPLAY),
        }),
        Trigger(324, "Lightning Shield", OFTEN, OFTEN_CD, {
            Line("crackles with orbs of lightning.", C.emote, ROLEPLAY),
            Line("Touch me. I dare you.", C.say, ROLEPLAY),
            Line("Static, much?", C.say, ROLEPLAY),
        }),
        Trigger(16166, "Elemental Mastery", SELDOM, SELDOM_CD, {
            Line("The elements are mine!", C.yell, SOLO),
            Line("pulls the elements tight around them.", C.emote, ROLEPLAY),
            Line("This one counts.", C.say, ROLEPLAY, For(ELEMENTAL)),
        }),

        -- Enhancement.
        Trigger(17364, "Stormstrike", SOMETIMES, SOMETIMES_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("strikes {target} with the force of the storm.", C.emote, ROLEPLAY),
            Line("Thunder and steel, {target}!", C.say, ROLEPLAY),
        }),
        Imbue(8017, "Rockbiter Weapon", "stone"),
        Imbue(8024, "Flametongue Weapon", "fire"),
        Imbue(8033, "Frostbrand Weapon", "frost"),
        Imbue(8232, "Windfury Weapon", "wind"),
        Trigger(2645, "Ghost Wolf", OFTEN, OFTEN_CD, {
            Line("/growl", C.game, ROLEPLAY),
            Line("becomes a ghostly wolf.", C.emote, ROLEPLAY),
            Line("Run with the spirits.", C.say, ROLEPLAY),
        }),

        -- Totems. A few the group needs to know about.
        Trigger(16190, "Mana Tide Totem", SELDOM, SELDOM_CD, {
            Line("/cheer", C.game, ROLEPLAY),
            Line("Drink up, everyone.", C.say, ROLEPLAY),
            Line("calls the tide in around the group.", C.emote, ROLEPLAY),
            Line("Mana for all.", C.say, ROLEPLAY),
            Line("Mana Tide down, stand close", C.smart, CALLOUT),
        }),
        Trigger(8143, "Tremor Totem", SOMETIMES, SOMETIMES_CD, {
            Line("Fear has no hold here.", C.say, ROLEPLAY),
            Line("plants a totem that hums against fear.", C.emote, ROLEPLAY),
            Line("Stand firm, everyone.", C.say, ROLEPLAY),
            Line("Tremor down", C.smart, CALLOUT),
        }),
        Totem(8071, "Stoneskin Totem", "Skin of stone for all."),
        Totem(2484, "Earthbind Totem", "The earth holds you. Stay."),
        Totem(5730, "Stoneclaw Totem", "Hit the rock, not me."),
        Totem(8075, "Strength of Earth Totem", "The earth makes you strong."),
        Totem(3599, "Searing Totem", "Burn them, little one."),
        Totem(1535, "Fire Nova Totem", "Stand back from that one."),
        Totem(8190, "Magma Totem", "The ground burns."),
        Totem(8181, "Frost Resistance Totem", "No more chill."),
        Totem(8227, "Flametongue Totem", "Fire in every blade."),
        Totem(8184, "Fire Resistance Totem", "The fire will not touch you."),
        Totem(5394, "Healing Stream Totem", "The stream will heal you."),
        Totem(5675, "Mana Spring Totem", "Drink from the spring."),
        Totem(8166, "Poison Cleansing Totem", "No poison here."),
        Totem(8170, "Disease Cleansing Totem", "No sickness here."),
        Totem(8177, "Grounding Totem", "Spells, come to the totem."),
        Totem(10595, "Nature Resistance Totem", "Nature will not harm you."),
        Totem(8512, "Windfury Totem", "Wind in every blade."),
        Totem(6495, "Sentry Totem", "A spirit on watch."),
        Totem(15107, "Windwall Totem", "The wind will turn their arrows."),
        Totem(8835, "Grace of Air Totem", "Light on your feet, all of you."),
        Totem(25908, "Tranquil Air Totem", "Calm air. Quiet threat."),

        -- Utility.
        Trigger(6196, "Far Sight", SOMETIMES, SOMETIMES_CD, {
            Line("looks far, far away through the spirits.", C.emote, ROLEPLAY),
            Line("The spirits show me.", C.say, ROLEPLAY),
            Line("goes very still.", C.emote, ROLEPLAY),
        }),
        Trigger(131, "Water Breathing", SOMETIMES, SOMETIMES_CD, {
            Line("Breathe easy, {target}.", C.say, ROLEPLAY, OTHER),
            Line("gives {target} gills for a while.", C.emote, ROLEPLAY, OTHER),
            Line("Who needs air?", C.say, ROLEPLAY),
        }),
        Trigger(546, "Water Walking", SOMETIMES, SOMETIMES_CD, {
            Line("Walk on water, {target}.", C.say, ROLEPLAY, OTHER),
            Line("steps out onto the water like it is a road.", C.emote, ROLEPLAY),
            Line("Shortcut.", C.say, ROLEPLAY),
        }),
        Trigger(556, "Astral Recall", SELDOM, SELDOM_CD, {
            Line("/wave", C.game, ROLEPLAY),
            Line("The spirits will take me home.", C.say, ROLEPLAY),
            Line("fades into a swirl of spirit light.", C.emote, ROLEPLAY),
        }),
        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("/wave", C.game, ROLEPLAY),
            Line("Time to rest the totems.", C.say, ROLEPLAY),
            Line("packs up the totems and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("The spirits can wait till tomorrow.", C.say, ROLEPLAY),
        }),
    },
}

BC.classTrees.SHAMAN = { elemental = ELEMENTAL, enhancement = ENHANCEMENT, restoration = RESTORATION }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.SHAMAN = {
    [ELEMENTAL] = "Interface\\Icons\\Spell_Nature_Lightning",
    [ENHANCEMENT] = "Interface\\Icons\\Spell_Nature_LightningShield",
    [RESTORATION] = "Interface\\Icons\\Spell_Nature_MagicImmunity",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give, else the group role (a healer Restoration; damage could be either).
BC.classSpecTrees.SHAMAN = { [262] = ELEMENTAL, [263] = ENHANCEMENT, [264] = RESTORATION }
BC.classTreeSpells.SHAMAN = {
    [ELEMENTAL] = { 16166 }, -- Elemental Mastery
    [ENHANCEMENT] = { 17364 }, -- Stormstrike
    [RESTORATION] = { 16190, 16188 }, -- Mana Tide Totem, Nature's Swiftness
}
BC.classTreeRoles.SHAMAN = { [BC.roles.healer] = RESTORATION }
