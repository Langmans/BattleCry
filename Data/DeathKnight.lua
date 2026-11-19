local _, ns = ...

-- The death knight's starting set, for the clients that have the class: Wrath (Titan Reforged)
-- and Mists. Every spell cast by hand, talents included; not the passives or the runes put on a
-- weapon. Spell IDs are Wrath's, any rank's (every rank counts, matched by name); OnMists below
-- gives Mists its own names and IDs. Every trigger has at least three roleplay lines. Callouts
-- only where the group needs to know: a pull, a silence, a battle rez, a raid cooldown.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Comics, Lotr = D.Trigger, D.Line, D.DadJoke, D.Comics, D.Lotr
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local For, FromMists = D.For, D.FromMists

-- Talent trees in the client's order.
local BLOOD, FROST, UNHOLY = 1, 2, 3

BC.classDefaults.DEATHKNIGHT = {
    triggers = {
        -- Blood.
        Trigger(45902, "Blood Strike", OFTEN, OFTEN_CD, {
            Line("Your blood is mine, {target}.", C.say, ROLEPLAY),
            Line("drives a runeblade deep into {target}.", C.emote, ROLEPLAY),
            Line("Bleed.", C.say, ROLEPLAY),
        }),
        Trigger(55050, "Heart Strike", OFTEN, OFTEN_CD, {
            Line("Straight for the heart, {target}.", C.say, ROLEPLAY),
            Line("cleaves through {target} and whatever stands beside it.", C.emote, ROLEPLAY),
            Line("The blood answers me.", C.say, ROLEPLAY, For(BLOOD)),
        }),
        Trigger(48721, "Blood Boil", OFTEN, OFTEN_CD, {
            Line("Feel your blood boil.", C.say, ROLEPLAY),
            Line("makes the blood of every foe nearby seethe.", C.emote, ROLEPLAY),
            DadJoke(Line("Things are heating up.", C.say, ROLEPLAY)),
        }),
        Trigger(47541, "Death Coil", OFTEN, OFTEN_CD, {
            Line("Death comes for you, {target}.", C.say, ROLEPLAY),
            Line("hurls a coil of sickly green death at {target}.", C.emote, ROLEPLAY),
            Line("A little death, {target}. To start.", C.say, ROLEPLAY),
        }),
        Trigger(45529, "Blood Tap", SOMETIMES, SOMETIMES_CD, {
            Line("A little of my own blood. Worth it.", C.say, ROLEPLAY),
            Line("cuts {their} own palm to wake a rune.", C.emote, ROLEPLAY),
            Line("Pain is fuel.", C.say, ROLEPLAY),
        }),
        Trigger(48982, "Rune Tap", SOMETIMES, SOMETIMES_CD, {
            Line("The runes keep me standing.", C.say, ROLEPLAY),
            Line("draws life back out of a glowing rune.", C.emote, ROLEPLAY),
            Line("Not done yet.", C.say, ROLEPLAY, For(BLOOD)),
        }),
        Trigger(49005, "Mark of Blood", SOMETIMES, SOMETIMES_CD, {
            Line("Every blow you land, {target}, heals them.", C.say, ROLEPLAY),
            Line("brands {target} with a mark of blood.", C.emote, ROLEPLAY),
            Line("Go on, hit them. See what happens.", C.say, ROLEPLAY),
        }),
        Trigger(49016, "Unholy Frenzy", SOMETIMES, SOMETIMES_CD, {
            Line("Go wild, {target}. It will cost you.", C.say, ROLEPLAY),
            Line("drives {target} into a bloody frenzy.", C.emote, ROLEPLAY),
            Line("Faster, {target}. Bleed faster.", C.say, ROLEPLAY),
            Line("Frenzy on {target}", C.smart, CALLOUT),
        }),
        Trigger(55233, "Vampiric Blood", SELDOM, SELDOM_CD, {
            Line("My blood runs thicker now.", C.say, ROLEPLAY),
            Line("swells with stolen, borrowed blood.", C.emote, ROLEPLAY),
            Line("You'll need more than that.", C.say, ROLEPLAY, For(BLOOD)),
        }),
        Trigger(49028, "Dancing Rune Weapon", SELDOM, SELDOM_CD, {
            Line("Dance, blade.", C.say, ROLEPLAY),
            Line("sets a runeblade fighting on its own beside {them}.", C.emote, ROLEPLAY),
            Line("Two blades, {target}. Count them.", C.say, ROLEPLAY),
        }),
        Trigger(50842, "Pestilence", SOMETIMES, SOMETIMES_CD, {
            Line("Share the sickness.", C.say, ROLEPLAY),
            Line("spreads {target}'s plagues to everything nearby.", C.emote, ROLEPLAY),
            Line("Everyone gets some.", C.say, ROLEPLAY),
        }),
        Trigger(47476, "Strangulate", SOMETIMES, SOMETIMES_CD, {
            Line("Not another word, {target}.", C.say, ROLEPLAY),
            Line("closes an unseen fist around {target}'s throat.", C.emote, ROLEPLAY),
            Line("Silence suits you.", C.say, ROLEPLAY),
            Line("Strangulate on {target}", C.smart, CALLOUT),
        }),
        Trigger(56222, "Dark Command", OFTEN, OFTEN_CD, {
            Line("You answer to me now, {target}.", C.say, ROLEPLAY),
            Line("bends {target}'s will toward {them}.", C.emote, ROLEPLAY),
            Line("Look at me, {target}!", C.yell, SOLO),
        }),
        Trigger(48743, "Death Pact", SELDOM, SELDOM_CD, {
            Line("Your service is over.", C.say, ROLEPLAY),
            Line("consumes {their} own minion to mend {their} wounds.", C.emote, ROLEPLAY),
            Line("It was dead anyway.", C.say, ROLEPLAY),
        }),
        Trigger(48266, "Blood Presence", SELDOM, SELDOM_CD, {
            Line("Blood calls to blood.", C.say, ROLEPLAY),
            Line("is wreathed in a crimson presence.", C.emote, ROLEPLAY),
            Line("I smell it already.", C.say, ROLEPLAY),
        }),

        -- Frost.
        Trigger(45477, "Icy Touch", OFTEN, OFTEN_CD, {
            Line("Feel the cold, {target}.", C.say, ROLEPLAY),
            Line("touches {target} with frost that sinks to the bone.", C.emote, ROLEPLAY),
            Line("Winter is in you now.", C.say, ROLEPLAY),
        }),
        Trigger(49020, "Obliterate", OFTEN, OFTEN_CD, {
            Line("Nothing left of you, {target}.", C.say, ROLEPLAY),
            Line("obliterates {target} with both blades.", C.emote, ROLEPLAY),
            Line("Shatter.", C.say, ROLEPLAY, For(FROST)),
        }),
        Trigger(49143, "Frost Strike", OFTEN, OFTEN_CD, {
            Line("Frostmourne hungers.", C.say, ROLEPLAY),
            Line("strikes {target} with a blade sheathed in ice.", C.emote, ROLEPLAY),
            Line("Cold steel, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(49184, "Howling Blast", OFTEN, OFTEN_CD, {
            Line("Hear the north wind howl.", C.say, ROLEPLAY),
            Line("unleashes a howling blast of frost.", C.emote, ROLEPLAY),
            Line("Freeze, all of you.", C.say, ROLEPLAY, For(FROST)),
        }),
        Trigger(45524, "Chains of Ice", SOMETIMES, SOMETIMES_CD, {
            Line("Going somewhere, {target}?", C.say, ROLEPLAY),
            Line("binds {target}'s legs in chains of ice.", C.emote, ROLEPLAY),
            Line("You can't outrun the cold.", C.say, ROLEPLAY),
        }),
        Trigger(47528, "Mind Freeze", SOMETIMES, SOMETIMES_CD, {
            Line("Your thoughts freeze, {target}.", C.say, ROLEPLAY),
            Line("freezes the spell right out of {target}'s mind.", C.emote, ROLEPLAY),
            Line("Forget it.", C.say, ROLEPLAY),
        }),
        Trigger(57330, "Horn of Winter", OFTEN, OFTEN_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("sounds a horn that rattles with frost.", C.emote, ROLEPLAY),
            Line("Winter's horn. Stand strong.", C.say, ROLEPLAY),
            Lotr(Line("Sound the horn, and let them come.", C.say, ROLEPLAY)),
        }),
        Trigger(48792, "Icebound Fortitude", SELDOM, SELDOM_CD, {
            Line("Ice in my veins.", C.say, ROLEPLAY),
            Line("hardens into a shell of ice.", C.emote, ROLEPLAY),
            Line("Hit harder.", C.say, ROLEPLAY),
        }),
        Trigger(47568, "Empower Rune Weapon", SELDOM, SELDOM_CD, {
            Line("Wake, runes. All of you.", C.say, ROLEPLAY),
            Line("floods {their} runeblade with power.", C.emote, ROLEPLAY),
            Line("Again!", C.yell, SOLO),
        }),
        Trigger(48263, "Frost Presence", SELDOM, SELDOM_CD, {
            Line("The cold settles on me.", C.say, ROLEPLAY),
            Line("is wreathed in a freezing presence.", C.emote, ROLEPLAY),
            Line("Come at me, then.", C.say, ROLEPLAY),
        }),
        Trigger(3714, "Path of Frost", SELDOM, SELDOM_CD, {
            Line("The water won't stop us.", C.say, ROLEPLAY),
            Line("freezes a path across the water.", C.emote, ROLEPLAY),
            Comics(Line("Who needs a boat?", C.say, ROLEPLAY)),
        }),
        Trigger(49203, "Hungering Cold", SOMETIMES, SOMETIMES_CD, {
            Line("Stay frozen. All of you.", C.say, ROLEPLAY),
            Line("lets a hungering cold lock every foe nearby in ice.", C.emote, ROLEPLAY),
            Line("Hold still for me.", C.say, ROLEPLAY),
            Line("Hungering Cold, don't break the ice", C.smart, CALLOUT),
        }),
        Trigger(51271, "Unbreakable Armor", SELDOM, SELDOM_CD, {
            Line("Unbreakable.", C.say, ROLEPLAY),
            Line("encases {their} armour in a layer of ice.", C.emote, ROLEPLAY),
            Line("Your turn to hurt, {target}.", C.say, ROLEPLAY, For(FROST)),
        }),
        Trigger(49039, "Lichborne", SELDOM, SELDOM_CD, {
            Line("Fear? I gave that up when I died.", C.say, ROLEPLAY),
            Line("takes on the cold stillness of the undead.", C.emote, ROLEPLAY),
            Line("Death is not the end.", C.say, ROLEPLAY),
        }),
        Trigger(49796, "Deathchill", SELDOM, SELDOM_CD, {
            Line("This one will hurt.", C.say, ROLEPLAY),
            Line("lets a deathly chill gather in {their} blade.", C.emote, ROLEPLAY),
            Line("Cold. Certain.", C.say, ROLEPLAY),
        }),
        Trigger(56815, "Rune Strike", OFTEN, OFTEN_CD, {
            Line("Too slow, {target}.", C.say, ROLEPLAY),
            Line("answers {target}'s blow with a runed strike.", C.emote, ROLEPLAY),
            Line("My turn.", C.say, ROLEPLAY),
        }),
        -- Titan Reforged's own.
        Trigger(1314847, "Death From Above", SELDOM, SELDOM_CD, {
            Line("Sindragosa's children, to me!", C.yell, SOLO),
            Line("calls down a frost wyrm that breathes death on {target}.", C.emote, ROLEPLAY),
            Line("Look up, {target}.", C.say, ROLEPLAY, For(FROST)),
        }),

        -- Unholy.
        Trigger(45462, "Plague Strike", OFTEN, OFTEN_CD, {
            Line("Catch this, {target}.", C.say, ROLEPLAY),
            Line("infects {target} with a festering plague.", C.emote, ROLEPLAY),
            Line("You'll feel it tomorrow.", C.say, ROLEPLAY),
        }),
        Trigger(49998, "Death Strike", OFTEN, OFTEN_CD, {
            Line("Your death is my life.", C.say, ROLEPLAY),
            Line("strikes {target} and drinks the wound.", C.emote, ROLEPLAY),
            Line("Thank you, {target}. I needed that.", C.say, ROLEPLAY),
        }),
        Trigger(55090, "Scourge Strike", OFTEN, OFTEN_CD, {
            Line("For the Scourge.", C.say, ROLEPLAY),
            Line("tears into {target} with a shadow-wreathed blade.", C.emote, ROLEPLAY),
            Line("Rot, {target}.", C.say, ROLEPLAY, For(UNHOLY)),
        }),
        Trigger(43265, "Death and Decay", OFTEN, OFTEN_CD, {
            Line("Rot beneath you.", C.say, ROLEPLAY),
            Line("corrupts the ground with death and decay.", C.emote, ROLEPLAY),
            Line("Mind your step.", C.say, ROLEPLAY),
        }),
        Trigger(49576, "Death Grip", SOMETIMES, SOMETIMES_CD, {
            Line("Get over here, {target}!", C.yell, SOLO),
            Line("yanks {target} across the ground with an unseen hand.", C.emote, ROLEPLAY),
            Line("Come to me, {target}.", C.say, ROLEPLAY),
            Line("Gripping {target}", C.smart, CALLOUT),
        }),
        Trigger(46584, "Raise Dead", SOMETIMES, SOMETIMES_CD, {
            Line("Rise, and serve.", C.say, ROLEPLAY),
            Line("drags a ghoul up out of the earth.", C.emote, ROLEPLAY),
            Line("Good ghoul.", C.say, ROLEPLAY, For(UNHOLY)),
        }),
        Trigger(42650, "Army of the Dead", SELDOM, SELDOM_CD, {
            Line("Rise, my army! Rise!", C.yell, SOLO),
            Line("calls a host of the dead up from the ground.", C.emote, ROLEPLAY),
            Line("You have no idea how many of us there are.", C.say, ROLEPLAY),
            Line("Army of the Dead up", C.smart, CALLOUT),
        }),
        Trigger(48707, "Anti-Magic Shell", SOMETIMES, SOMETIMES_CD, {
            Line("Your magic has no hold on me.", C.say, ROLEPLAY),
            Line("wraps {themself} in a dark green shell.", C.emote, ROLEPLAY),
            Line("Spells? Cute.", C.say, ROLEPLAY),
        }),
        Trigger(51052, "Anti-Magic Zone", SELDOM, SELDOM_CD, {
            Line("Stand with me. The magic won't reach you.", C.say, ROLEPLAY),
            Line("raises a dome that swallows magic.", C.emote, ROLEPLAY),
            Line("In the zone. Literally.", C.say, ROLEPLAY),
            Line("Anti-Magic Zone up, stand in it", C.smart, CALLOUT),
        }),
        Trigger(49222, "Bone Shield", SOMETIMES, SOMETIMES_CD, {
            Line("Bones of the fallen, guard me.", C.say, ROLEPLAY),
            Line("is circled by whirling bones.", C.emote, ROLEPLAY),
            DadJoke(Line("I've got a bone to pick with you, {target}.", C.say, ROLEPLAY)),
        }),
        Trigger(49158, "Corpse Explosion", SOMETIMES, SOMETIMES_CD, {
            Line("Waste not.", C.say, ROLEPLAY),
            Line("makes a corpse burst in a spray of gore.", C.emote, ROLEPLAY),
            Line("That one had more to give.", C.say, ROLEPLAY),
        }),
        Trigger(49206, "Summon Gargoyle", SELDOM, SELDOM_CD, {
            Line("Descend, gargoyle!", C.yell, SOLO),
            Line("calls a gargoyle down from the sky.", C.emote, ROLEPLAY),
            Line("Tear {target} apart.", C.say, ROLEPLAY, For(UNHOLY)),
        }),
        Trigger(63560, "Ghoul Frenzy", OFTEN, OFTEN_CD, {
            Line("Feast, my pet.", C.say, ROLEPLAY),
            Line("whips {their} ghoul into a frenzy.", C.emote, ROLEPLAY),
            Line("Faster. Hungrier.", C.say, ROLEPLAY),
        }),
        Trigger(48265, "Unholy Presence", SELDOM, SELDOM_CD, {
            Line("Death moves quickly.", C.say, ROLEPLAY),
            Line("is wreathed in an unholy presence.", C.emote, ROLEPLAY),
            Line("Keep up.", C.say, ROLEPLAY),
        }),
        D.SmartResRez(Trigger(61999, "Raise Ally", SELDOM, SELDOM_CD, {
            Line("Rise, {target}. You still serve.", C.say, ROLEPLAY),
            Line("drags {target} back from death as a ghoul.", C.emote, ROLEPLAY),
            Line("Death doesn't get you yet, {target}.", C.say, ROLEPLAY),
            Line("Battle rez on {target}", C.smart, CALLOUT),
        })),

        -- Travel and the forge.
        Trigger(50977, "Death Gate", SELDOM, SELDOM_CD, {
            Line("/wave", C.game, ROLEPLAY),
            Line("Back to Acherus. Don't wait up.", C.say, ROLEPLAY),
            Line("tears open a gate to the Ebon Hold.", C.emote, ROLEPLAY),
            Line("The Ebon Hold calls.", C.say, ROLEPLAY),
        }),
        Trigger(53428, "Runeforging", SELDOM, SELDOM_CD, {
            Line("A new rune for an old blade.", C.say, ROLEPLAY),
            Line("carves a fresh rune into {their} weapon.", C.emote, ROLEPLAY),
            Line("Sharper. Colder.", C.say, ROLEPLAY),
        }),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(77575, "Outbreak", OFTEN, OFTEN_CD, {
            Line("Both plagues, {target}. No waiting.", C.say, ROLEPLAY),
            Line("spits both plagues onto {target} at once.", C.emote, ROLEPLAY),
            Line("Outbreak.", C.say, ROLEPLAY, For(UNHOLY)),
        })),
        FromMists(Trigger(85948, "Festering Strike", OFTEN, OFTEN_CD, {
            Line("Let it fester, {target}.", C.say, ROLEPLAY),
            Line("drives the rot in {target} deeper.", C.emote, ROLEPLAY),
            Line("It only gets worse.", C.say, ROLEPLAY, For(UNHOLY)),
        })),
        FromMists(Trigger(73975, "Necrotic Strike", SOMETIMES, SOMETIMES_CD, {
            Line("No healing for you, {target}.", C.say, ROLEPLAY),
            Line("leaves {target} with a wound that will not close.", C.emote, ROLEPLAY),
            Line("Heal that. I dare you.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(77606, "Dark Simulacrum", SELDOM, SELDOM_CD, {
            Line("Your next spell is mine, {target}.", C.say, ROLEPLAY),
            Line("binds a shadow of {target} to steal its next spell.", C.emote, ROLEPLAY),
            Line("Go on. Cast something.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(130735, "Soul Reaper", OFTEN, OFTEN_CD, {
            Line("Your soul is due, {target}.", C.say, ROLEPLAY),
            Line("marks {target}'s soul for the reaping.", C.emote, ROLEPLAY),
            Line("Five seconds, {target}.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(108200, "Remorseless Winter", SELDOM, SELDOM_CD, {
            Line("Winter has no mercy.", C.say, ROLEPLAY),
            Line("lets a remorseless winter swirl around {them}.", C.emote, ROLEPLAY),
            Line("Stay close and freeze.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(108199, "Gorefiend's Grasp", SELDOM, SELDOM_CD, {
            Line("All of you. Here. Now.", C.yell, SOLO),
            Line("drags every foe nearby to {target} with shadowy tendrils.", C.emote, ROLEPLAY),
            Line("Gather round.", C.say, ROLEPLAY),
            Line("Grasp on {target}, AoE now", C.smart, CALLOUT),
        })),
        FromMists(Trigger(108201, "Desecrated Ground", SELDOM, SELDOM_CD, {
            Line("Nothing holds me on this ground.", C.say, ROLEPLAY),
            Line("desecrates the ground at {their} feet.", C.emote, ROLEPLAY),
            Line("Fear doesn't stick here.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(108194, "Asphyxiate", SOMETIMES, SOMETIMES_CD, {
            Line("Breathe, {target}. Oh, you can't.", C.say, ROLEPLAY),
            Line("lifts {target} off the ground by an unseen throat.", C.emote, ROLEPLAY),
            Line("Hold your breath.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(108196, "Death Siphon", OFTEN, OFTEN_CD, {
            Line("Your life, {target}. Mine now.", C.say, ROLEPLAY),
            Line("siphons the life out of {target}.", C.emote, ROLEPLAY),
            Line("Just a sip.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(119975, "Conversion", SELDOM, SELDOM_CD, {
            Line("Power into flesh.", C.say, ROLEPLAY),
            Line("burns runic power to knit {their} wounds.", C.emote, ROLEPLAY),
            Line("Spend it all.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(123693, "Plague Leech", SOMETIMES, SOMETIMES_CD, {
            Line("I'll take those back, {target}.", C.say, ROLEPLAY),
            Line("leeches the plagues out of {target} to refresh {their} runes.", C.emote, ROLEPLAY),
            Line("Recycled sickness.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(115989, "Unholy Blight", SOMETIMES, SOMETIMES_CD, {
            Line("Breathe deep.", C.say, ROLEPLAY),
            Line("is surrounded by a cloud of unholy blight.", C.emote, ROLEPLAY),
            Line("Catch it, all of you.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(111673, "Control Undead", SELDOM, SELDOM_CD, {
            Line("You serve me now, {target}.", C.say, ROLEPLAY),
            Line("seizes the will of {target}.", C.emote, ROLEPLAY),
            Line("The dead obey the dead.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(96268, "Death's Advance", SELDOM, SELDOM_CD, {
            Line("Death does not slow down.", C.say, ROLEPLAY),
            Line("strides forward, unstoppable.", C.emote, ROLEPLAY),
            Line("Out of my way.", C.say, ROLEPLAY),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Even the dead need rest.", C.say, ROLEPLAY),
            Line("grips the hearthstone in a cold, armoured hand.", C.emote, ROLEPLAY),
            Line("Acherus can wait. Home first.", C.say, ROLEPLAY),
        }),
    },
}

-- The class came with Wrath, so the set is Wrath's and the later clients'.
for _, trigger in ipairs(BC.classDefaults.DEATHKNIGHT.triggers) do
    if not trigger.clients then D.FromWrath(trigger) end
end

-- Mists of Pandaria Classic: the spells its death knight no longer has, the new names, and the
-- presences, whose IDs it swapped.
D.OnMists(BC.classDefaults.DEATHKNIGHT, {
    ["Mark of Blood"] = false,
    ["Hungering Cold"] = false,
    Deathchill = false,
    ["Corpse Explosion"] = false,
    ["Death From Above"] = false,
    ["Unbreakable Armor"] = { name = "Pillar of Frost" },
    ["Ghoul Frenzy"] = { name = "Dark Transformation" },
    ["Blood Presence"] = { spell = 48263 },
    ["Frost Presence"] = { spell = 48266 },
})

BC.classTrees.DEATHKNIGHT = { blood = BLOOD, frost = FROST, unholy = UNHOLY }
-- The talent tabs' icons: each tree's presence; the options mark a line with them.
BC.classTreeIcons.DEATHKNIGHT = {
    [BLOOD] = "Interface\\Icons\\Spell_Deathknight_BloodPresence",
    [FROST] = "Interface\\Icons\\Spell_Deathknight_FrostPresence",
    [UNHOLY] = "Interface\\Icons\\Spell_Deathknight_UnholyPresence",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give, else the group role: Blood is the tank tree, as Mists has it.
BC.classSpecTrees.DEATHKNIGHT = { [250] = BLOOD, [251] = FROST, [252] = UNHOLY }
BC.classTreeSpells.DEATHKNIGHT = {
    [BLOOD] = { 55050, 49028, 55233 }, -- Heart Strike, Dancing Rune Weapon, Vampiric Blood
    [FROST] = { 49143, 49184 }, -- Frost Strike, Howling Blast
    [UNHOLY] = { 55090, 49206 }, -- Scourge Strike, Summon Gargoyle
}
BC.classTreeRoles.DEATHKNIGHT = { [BC.roles.tank] = BLOOD }
