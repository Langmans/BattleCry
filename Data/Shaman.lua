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
local Trigger, Line, DadJoke, Skyrim = D.Trigger, D.Line, D.DadJoke, D.Skyrim
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF = D.OTHER, D.SELF
local For = D.For
local ForeverOnly, ClassicOnly, ForeverAndSoD, SoDOnly = D.ForeverOnly, D.ClassicOnly, D.ForeverAndSoD, D.SoDOnly
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists
local ByClient = D.ByClient

-- Talent trees in the client's order.
local ELEMENTAL, ENHANCEMENT, RESTORATION = 1, 2, 3

-- Per element, what a totem of it says besides its own words: an emote and a call to its spirits.
local ELEMENTS = {
    earth = { "plants a heavy stone totem in the ground.", "Earth, hold fast." },
    fire = { "sets down a totem that smoulders at the top.", "Fire, burn for me." },
    water = { "places a totem that drips with clear water.", "Water, flow through us." },
    air = { "plants a totem that hums in the wind.", "Air, carry us." },
}

---A totem: its own words, and its element's emote and call.
---@param spell number
---@param name string
---@param element "earth"|"fire"|"water"|"air"
---@param words string what the shaman says with it
---@return BattleCryTrigger
local function Totem(spell, name, element, words)
    local lines = ELEMENTS[element]
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line(words, C.say, ROLEPLAY),
        Line(lines[1], C.emote, ROLEPLAY),
        Line(lines[2], C.say, ROLEPLAY),
    })
end

---A weapon imbue: the same kind of lines for each, the element named.
---@param spell number
---@param name string
---@param element string
---@return BattleCryTrigger
local function Imbue(spell, name, element)
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line("calls " .. element .. " into {their} weapon.", C.emote, ROLEPLAY),
        Line("Spirits of " .. element .. ", guide my arm.", C.say, ROLEPLAY),
        Line("Sharper now.", C.say, ROLEPLAY),
    })
end

BC.classDefaults.SHAMAN = {
    triggers = {
        -- Healing.
        Trigger(331, "Healing Wave", OFTEN, OFTEN_CD, {
            DadJoke(Line("Don't forget to wave back.", C.say, ROLEPLAY)),
            Line("Spirits, mend {target}.", C.say, ROLEPLAY, OTHER),
            Line("washes {target} in a wave of healing water.", C.emote, ROLEPLAY, OTHER),
            Line("The water heals.", C.say, ROLEPLAY),
            Line("calls the waters to close {their} own wounds.", C.emote, ROLEPLAY, SELF),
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
        D.LightworkRez(D.SmartResRez(Trigger(2008, "Ancestral Spirit", SELDOM, SELDOM_CD, {
            Skyrim(Line("Hey, {target}. You're finally awake.", C.say, ROLEPLAY)),
            Line("/pray", C.game, ROLEPLAY),
            Line("The ancestors call you back, {target}.", C.say, ROLEPLAY),
            Line("kneels by {target} and calls on the ancestors.", C.emote, ROLEPLAY),
            Line("Not yet, {target}. The spirits say not yet.", C.say, ROLEPLAY),
            Line("Rezzing {target}", C.smart, CALLOUT),
        }))),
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
            DadJoke(Line("Shocking, isn't it, {target}?", C.say, ROLEPLAY)),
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
            Line("pulls the elements tight around {them}.", C.emote, ROLEPLAY),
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
            DadJoke(Line("I'm not running late. I'm just howl-ing along.", C.say, ROLEPLAY)),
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
        -- Earth.
        Totem(8071, "Stoneskin Totem", "earth", "Skin of stone for all."),
        Totem(2484, "Earthbind Totem", "earth", "The earth holds you. Stay."),
        Totem(5730, "Stoneclaw Totem", "earth", "Hit the rock, not me."),
        Totem(8075, "Strength of Earth Totem", "earth", "The earth makes you strong."),
        -- Fire.
        Totem(3599, "Searing Totem", "fire", "Burn them, little one."),
        -- WoW: Forever's Fire Nova is a spell around a fire totem instead.
        ClassicOnly(Totem(1535, "Fire Nova Totem", "fire", "Stand back from that one.")),
        Totem(8190, "Magma Totem", "fire", "The ground burns."),
        Totem(8181, "Frost Resistance Totem", "fire", "No more chill."),
        Totem(8227, "Flametongue Totem", "fire", "Fire in every blade."),
        -- Water.
        Totem(8184, "Fire Resistance Totem", "water", "The fire will not touch you."),
        Totem(5394, "Healing Stream Totem", "water", "The stream will heal you."),
        Totem(5675, "Mana Spring Totem", "water", "Drink from the spring."),
        Totem(8166, "Poison Cleansing Totem", "water", "No poison here."),
        Totem(8170, "Disease Cleansing Totem", "water", "No sickness here."),
        -- Air.
        Totem(8177, "Grounding Totem", "air", "Spells, come to the totem."),
        Totem(10595, "Nature Resistance Totem", "air", "Nature will not harm you."),
        Totem(8512, "Windfury Totem", "air", "Wind in every blade."),
        Totem(6495, "Sentry Totem", "air", "A spirit on watch."),
        Totem(15107, "Windwall Totem", "air", "The wind will turn their arrows."),
        Totem(8835, "Grace of Air Totem", "air", "Light on your feet, all of you."),
        ClassicOnly(Totem(25908, "Tranquil Air Totem", "air", "Calm air. Quiet threat.")),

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
        -- WoW: Forever's own; most a Season of Discovery rune teaches too.
        ForeverOnly(Trigger(36936, "Totemic Recall", SOMETIMES, SOMETIMES_CD, {
            Line("Come back, little ones.", C.say, ROLEPLAY),
            Line("calls the totems home and pockets them.", C.emote, ROLEPLAY),
            Line("The spirits are done here.", C.say, ROLEPLAY),
        })),
        ForeverAndSoD(Trigger(437009, "Totemic Projection", SOMETIMES, SOMETIMES_CD, {
            Line("Totems, over there.", C.say, ROLEPLAY),
            Line("sends the totems drifting to a new spot.", C.emote, ROLEPLAY),
            Line("Follow the fight, spirits.", C.say, ROLEPLAY),
        })),
        -- Forever's Fire Nova: a burst around the shaman's active fire totem.
        ForeverAndSoD(Trigger(408341, "Fire Nova", SOMETIMES, SOMETIMES_CD, {
            Line("Burst, little flame!", C.say, ROLEPLAY),
            Line("makes the fire totem erupt in a ring of flame.", C.emote, ROLEPLAY),
            Line("Stand back from the totem!", C.yell, SOLO),
        })),
        ForeverAndSoD(Trigger(408490, "Lava Burst", SOMETIMES, SOMETIMES_CD, {
            Line("Molten earth, {target}!", C.say, ROLEPLAY),
            Line("hurls a gout of lava at {target}.", C.emote, ROLEPLAY),
            Line("The mountain's heart burns for me.", C.say, ROLEPLAY, For(ELEMENTAL)),
        })),
        ForeverAndSoD(Trigger(408510, "Water Shield", SOMETIMES, SOMETIMES_CD, {
            Line("Water, guard me.", C.say, ROLEPLAY),
            Line("is circled by orbs of clear water.", C.emote, ROLEPLAY),
            Line("The tide keeps me going.", C.say, ROLEPLAY),
        })),
        ForeverAndSoD(Trigger(408521, "Riptide", OFTEN, OFTEN_CD, {
            Line("The tide lifts you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("washes {target} with a healing tide.", C.emote, ROLEPLAY, OTHER),
            Line("Ride the wave.", C.say, ROLEPLAY, For(RESTORATION)),
        })),
        ForeverAndSoD(Trigger(425336, ByClient("Rage of the Farseer", "Shamanistic Rage"), SELDOM, SELDOM_CD, {
            Line("The spirits' rage is mine!", C.yell, SOLO),
            Line("swings faster as an old fury takes hold.", C.emote, ROLEPLAY),
            Line("Spirits, quicken my arm!", C.say, ROLEPLAY, For(ENHANCEMENT)),
        })),

        -- The Season of Discovery's own runes, those cast by hand.
        SoDOnly(Trigger(408507, "Lava Lash", OFTEN, OFTEN_CD, {
            Line("Hot hands, {target}.", C.say, ROLEPLAY),
            Line("lashes {target} with a blade dripping molten rock.", C.emote, ROLEPLAY),
            Line("Fire on the off-hand.", C.say, ROLEPLAY, For(ENHANCEMENT)),
        })),
        SoDOnly(Trigger(425339, "Molten Blast", SOMETIMES, SOMETIMES_CD, {
            Line("Get back, all of you!", C.say, ROLEPLAY),
            Line("blasts the ground before {themself} with molten fire.", C.emote, ROLEPLAY),
            Line("The mountain's breath!", C.yell, SOLO),
        })),
        SoDOnly(Trigger(440580, "Feral Spirit", SELDOM, SELDOM_CD, {
            Line("Spirit wolves, to me!", C.yell, SOLO),
            Line("calls two ghostly wolves from the spirit world.", C.emote, ROLEPLAY),
            Line("/howl", C.game, ROLEPLAY),
        })),
        SoDOnly(Trigger(408696, "Spirit of the Alpha", SOMETIMES, SOMETIMES_CD, {
            Line("Lead the pack, {target}.", C.say, ROLEPLAY, OTHER),
            Line("calls the spirit of the alpha wolf onto {target}.", C.emote, ROLEPLAY, OTHER),
            Line("The pack follows me.", C.say, ROLEPLAY, SELF),
        })),
        SoDOnly(Trigger(408514, "Earth Shield", OFTEN, OFTEN_CD, {
            Line("The earth guards you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a shield of spinning stones.", C.emote, ROLEPLAY, OTHER),
            Line("Solid as bedrock, {target}.", C.say, ROLEPLAY, OTHER),
            Line("The earth keeps me standing.", C.say, ROLEPLAY, SELF),
        })),
        SoDOnly(Trigger(415236, "Healing Rain", SOMETIMES, SOMETIMES_CD, {
            Line("Let it rain.", C.say, ROLEPLAY),
            Line("calls a soft, healing rain down on the group.", C.emote, ROLEPLAY),
            Line("Stand in the rain, everyone.", C.say, ROLEPLAY, For(RESTORATION)),
        })),
        SoDOnly(Trigger(409324, "Ancestral Guidance", SELDOM, SELDOM_CD, {
            Line("Ancestors, guide my hand.", C.say, ROLEPLAY),
            Line("lets the ancestors turn every strike into healing.", C.emote, ROLEPLAY),
            Line("The old ones walk with us.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425874, "Decoy Totem", SOMETIMES, SOMETIMES_CD, {
            Line("Look over there!", C.say, ROLEPLAY),
            Line("plants a totem that draws every eye.", C.emote, ROLEPLAY),
            Line("Hit the totem, not me.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own. Bloodlust is the Horde's, Heroism the Alliance's.
        FromTbc(Trigger(2825, "Bloodlust", SELDOM, SELDOM_CD, {
            Line("Blood and thunder!", C.yell, SOLO),
            Line("lets out a war cry, and everyone fights faster.", C.emote, ROLEPLAY),
            Line("Now! Everything you've got!", C.say, ROLEPLAY),
            Line("Bloodlust up", C.smart, CALLOUT),
        })),
        FromTbc(Trigger(32182, "Heroism", SELDOM, SELDOM_CD, {
            Line("For glory!", C.yell, SOLO),
            Line("raises a heroic cry, and everyone fights faster.", C.emote, ROLEPLAY),
            Line("Now! Everything you've got!", C.say, ROLEPLAY),
            Line("Heroism up", C.smart, CALLOUT),
        })),
        FromTbc(Totem(2062, "Earth Elemental Totem", "earth", "The mountain walks with us.")),
        FromTbc(Totem(2894, "Fire Elemental Totem", "fire", "Burn, great one. Burn it all.")),
        FromTbc(Totem(3738, "Wrath of Air Totem", "air", "Let the storm speed your spells.")),
        FromTbc(Totem(30706, "Totem of Wrath", "fire", "The spirits' wrath is with us.")),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(51514, "Hex", SELDOM, SELDOM_CD, {
            Line("Ribbit, {target}.", C.say, ROLEPLAY),
            Line("turns {target} into a very confused frog.", C.emote, ROLEPLAY),
            Line("Hop along, {target}.", C.say, ROLEPLAY),
            Line("Hexed {target}", C.smart, CALLOUT),
        })),
        FromWrath(Trigger(51490, "Thunderstorm", SOMETIMES, SOMETIMES_CD, {
            Line("Thunder, clear the way!", C.yell, SOLO),
            Line("calls down a crack of thunder that hurls everything back.", C.emote, ROLEPLAY),
            Line("The sky has a temper.", C.say, ROLEPLAY, For(ELEMENTAL)),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(61882, "Earthquake", SOMETIMES, SOMETIMES_CD, {
            Line("Feel the earth shake!", C.yell, SOLO),
            Line("makes the ground heave and crack.", C.emote, ROLEPLAY),
            Line("Mind your footing.", C.say, ROLEPLAY, For(ELEMENTAL)),
        })),
        FromMists(Totem(98008, "Spirit Link Totem", "air", "Our spirits share the pain.")),
        FromMists(Trigger(58875, "Spirit Walk", SOMETIMES, SOMETIMES_CD, {
            Line("Nothing holds a spirit.", C.say, ROLEPLAY),
            Line("steps half into the spirit world.", C.emote, ROLEPLAY),
            Line("Walk with the spirits.", C.say, ROLEPLAY),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time to rest the totems.", C.say, ROLEPLAY),
            Line("packs up the totems and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("The spirits can wait till tomorrow.", C.say, ROLEPLAY),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.SHAMAN, {
    ["Water Shield"] = 24398,
    ["Earth Shield"] = 974,
    ["Shamanistic Rage"] = 30823,
})

D.AlsoWrath(BC.classDefaults.SHAMAN, {
    ["Feral Spirit"] = 51533,
    ["Fire Nova"] = 1535,
    ["Lava Burst"] = 51505,
    ["Lava Lash"] = 60103,
    Riptide = 61295,
    ["Totemic Recall"] = 36936,
})
D.OnWrath(BC.classDefaults.SHAMAN, {
    ["Cure Poison"] = { name = "Cure Toxins" },
    ["Disease Cleansing Totem"] = { name = "Cleansing Totem" },
    ["Cure Disease"] = false,
    ["Fire Nova Totem"] = false,
    ["Grace of Air Totem"] = false,
    ["Poison Cleansing Totem"] = false,
    ["Tranquil Air Totem"] = false,
    ["Windwall Totem"] = false,
})

-- Mists of Pandaria Classic: the spells its shaman no longer has, and the new names and IDs.
D.OnMists(BC.classDefaults.SHAMAN, {
    ["Cleansing Totem"] = false,
    ["Cure Toxins"] = false,
    ["Fire Resistance Totem"] = false,
    ["Flametongue Totem"] = false,
    ["Frost Resistance Totem"] = false,
    ["Lesser Healing Wave"] = { name = "Healing Surge", spell = 8004 },
    ["Mana Spring Totem"] = false,
    ["Nature Resistance Totem"] = false,
    ["Nature's Swiftness"] = false,
    ["Sentry Totem"] = false,
    ["Stoneclaw Totem"] = false,
    ["Stoneskin Totem"] = false,
    ["Strength of Earth Totem"] = false,
    ["Totem of Wrath"] = false,
    ["Water Breathing"] = false,
    ["Water Shield"] = { spell = 52127 },
    ["Windfury Totem"] = false,
    ["Wrath of Air Totem"] = false,
})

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
