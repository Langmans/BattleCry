local _, ns = ...

-- The rogue's starting set: every trainer spell and talent spell (as Classic has them) and the
-- Hearthstone; not the poisons, which are items put on a weapon. Spell IDs are any rank's (every
-- rank counts, matched by name). Every trigger has at least three roleplay lines. Callouts only
-- where the group needs to know: crowd control (Sap, Blind) and a stun (Kidney Shot). What a rogue
-- does all the time (strikes, finishers) has a low chance; a quiet one stays quiet in stealth.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Skyrim = D.Trigger, D.Line, D.DadJoke, D.Skyrim
local Comics, Lotr = D.Comics, D.Lotr
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local For = D.For
local ForeverOnly, ForeverAndSoD, SoDOnly, FromTbc = D.ForeverOnly, D.ForeverAndSoD, D.SoDOnly, D.FromTbc
local FromWrath, FromMists, OTHER = D.FromWrath, D.FromMists, D.OTHER
local DUEL, EvenInStealth = D.DUEL, D.EvenInStealth

-- Talent trees in the client's order.
local ASSASSINATION, COMBAT, SUBTLETY = 1, 2, 3

BC.classDefaults.ROGUE = {
    triggers = {
        -- Strikes.
        Trigger(1752, "Sinister Strike", OFTEN, OFTEN_CD, {
            Comics(Line("Baby knife!", C.say, ROLEPLAY)),
            Line("Quick and dirty.", C.say, ROLEPLAY),
            Line("slashes at {target} with a wicked grin.", C.emote, ROLEPLAY),
            Line("Hold still, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(53, "Backstab", OFTEN, OFTEN_CD, {
            DadJoke(Line("I always get my point across.", C.say, ROLEPLAY)),
            Line("Surprise, {target}.", C.say, ROLEPLAY),
            Line("slips a blade between {target}'s ribs.", C.emote, ROLEPLAY),
            Line("Never turn your back on me.", C.say, ROLEPLAY),
        }),
        Trigger(16511, "Hemorrhage", SOMETIMES, SOMETIMES_CD, {
            Line("Bleed for me, {target}.", C.say, ROLEPLAY),
            Line("opens a wound on {target} that will not close.", C.emote, ROLEPLAY),
            Line("That will not stop on its own.", C.say, ROLEPLAY),
        }),
        Trigger(14278, "Ghostly Strike", SOMETIMES, SOMETIMES_CD, {
            Line("strikes and is gone again.", C.emote, ROLEPLAY),
            Line("Now you see me.", C.say, ROLEPLAY),
            Line("Over here. No, here.", C.say, ROLEPLAY),
        }),
        Trigger(14251, "Riposte", SOMETIMES, SOMETIMES_CD, {
            Line("Too slow, {target}.", C.say, ROLEPLAY),
            Line("turns {target}'s blade and answers it.", C.emote, ROLEPLAY),
            Line("Parry, and thank you.", C.say, ROLEPLAY),
        }),
        Trigger(1776, "Gouge", SOMETIMES, SOMETIMES_CD, {
            Line("Eyes on the floor, {target}.", C.say, ROLEPLAY),
            Line("jabs a thumb at {target}'s eye.", C.emote, ROLEPLAY),
            Line("Dirty? Yes. Effective? Also yes.", C.say, ROLEPLAY),
        }),
        Trigger(1766, "Kick", SOMETIMES, SOMETIMES_CD, {
            Line("Not today, {target}.", C.say, ROLEPLAY),
            Line("kicks {target} mid-word.", C.emote, ROLEPLAY),
            Line("Spell interrupted. You're welcome.", C.say, ROLEPLAY),
        }),

        -- Finishers.
        Trigger(2098, "Eviscerate", OFTEN, OFTEN_CD, {
            Comics(Line("I'm the best there is at what I do.", C.say, ROLEPLAY)),
            Line("/gloat", C.game, ROLEPLAY),
            Line("And that's the end of that.", C.say, ROLEPLAY),
            Line("opens {target} up like a letter.", C.emote, ROLEPLAY),
            Line("Nothing personal, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(5171, "Slice and Dice", OFTEN, OFTEN_CD, {
            Line("Faster now.", C.say, ROLEPLAY),
            Line("picks up the pace.", C.emote, ROLEPLAY),
            Line("Slice, and dice.", C.say, ROLEPLAY),
        }),
        Trigger(1943, "Rupture", OFTEN, OFTEN_CD, {
            Line("That one goes deep, {target}.", C.say, ROLEPLAY),
            Line("twists the blade in {target}.", C.emote, ROLEPLAY),
            Line("Take your time dying, {target}.", C.say, ROLEPLAY, For(ASSASSINATION)),
        }),
        Trigger(8647, "Expose Armor", SOMETIMES, SOMETIMES_CD, {
            Line("cuts the straps of {target}'s armor.", C.emote, ROLEPLAY),
            Line("Let's see what is under there.", C.say, ROLEPLAY),
            Line("Your armor is mine now, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(408, "Kidney Shot", SELDOM, SELDOM_CD, {
            Line("That one's for the kidneys, {target}.", C.say, ROLEPLAY),
            Line("drives a fist into {target}'s side.", C.emote, ROLEPLAY),
            Line("Sit down, {target}.", C.say, ROLEPLAY),
            Line("Kidney on {target}", C.smart, CALLOUT),
        }),

        -- From the shadows. A spell that leaves the rogue in stealth speaks in stealth too, but only
        -- out of PvP (EvenInStealth): the mobs around do not read chat. The openers end stealth.
        Trigger(1784, "Stealth", SOMETIMES, SOMETIMES_CD, {
            DadJoke(EvenInStealth(Line("I'm not hiding. I'm just very good at being ignored.", C.say, ROLEPLAY))),
            Skyrim(EvenInStealth(Line("Sneak 100. Don't mind me.", C.say, ROLEPLAY))),
            EvenInStealth(Line("/shy", C.game, SOLO)),
            EvenInStealth(Line("melts into the shadows.", C.emote, SOLO)),
            EvenInStealth(Line("pulls up {their} hood.", C.emote, SOLO)),
            EvenInStealth(Line("is not here. Was never here.", C.emote, SOLO)),
        }),
        Trigger(1856, "Vanish", SELDOM, SELDOM_CD, {
            DadJoke(EvenInStealth(Line("Now you see me. Now you owe me.", C.say, ROLEPLAY))),
            EvenInStealth(Line("/bye", C.game, ROLEPLAY)),
            EvenInStealth(Line("Poof.", C.say, ROLEPLAY)),
            EvenInStealth(Line("vanishes in a puff of smoke.", C.emote, ROLEPLAY)),
            EvenInStealth(Line("You never saw me.", C.say, ROLEPLAY)),
        }),
        Trigger(921, "Pick Pocket", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Your pocket, my pocket. Same thing, really.", C.say, ROLEPLAY)),
            Skyrim(Line("Let me guess, {target}. Someone stole your sweetroll.", C.say, ROLEPLAY)),
            Lotr(Line("My precious.", C.say, ROLEPLAY)),
            EvenInStealth(Line("/grin", C.game, SOLO)),
            EvenInStealth(Line("lifts something shiny from {target}.", C.emote, SOLO)),
            EvenInStealth(Line("Finders keepers.", C.say, SOLO)),
            EvenInStealth(Line("pats {target}'s pockets. Empty now.", C.emote, SOLO)),
        }),
        Trigger(8676, "Ambush", SOMETIMES, SOMETIMES_CD, {
            Line("Boo.", C.say, ROLEPLAY),
            Line("drops out of the shadows onto {target}.", C.emote, ROLEPLAY),
            Line("Didn't see that coming, {target}?", C.say, ROLEPLAY),
        }),
        Trigger(703, "Garrote", SOMETIMES, SOMETIMES_CD, {
            Line("Shh, {target}. Shh.", C.say, ROLEPLAY),
            Line("loops a wire around {target}'s neck.", C.emote, ROLEPLAY),
            Line("Not a sound, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(1833, "Cheap Shot", SOMETIMES, SOMETIMES_CD, {
            Line("Cheap? Me? Always.", C.say, ROLEPLAY),
            Line("hits {target} where it hurts.", C.emote, ROLEPLAY),
            Line("Fair fights are for warriors.", C.say, ROLEPLAY),
        }),
        Trigger(6770, "Sap", SELDOM, SELDOM_CD, {
            -- For the one sapped, only in a duel, where they know who it is anyway: even in stealth.
            -- Never in world PvP or a battleground, where an emote would give the rogue away.
            D.EvenHidden(Line("/bonk", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/yawn", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/poke", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/tickle", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/violin", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/pity", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/rasp", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/snicker", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/golfclap", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/pat", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/laugh", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/giggle", C.game, ROLEPLAY, DUEL)),
            D.EvenHidden(Line("/chuckle", C.game, ROLEPLAY, DUEL)),
            Line("Sapped {target}", C.smart, CALLOUT),
        }),
        Trigger(1725, "Distract", SOMETIMES, SOMETIMES_CD, {
            Line("/whistle", C.game, ROLEPLAY),
            Line("tosses a pebble the other way.", C.emote, ROLEPLAY),
            Line("Look over there!", C.say, ROLEPLAY),
        }),
        Trigger(14183, "Premeditation", SOMETIMES, SOMETIMES_CD, {
            Line("plans every cut in advance.", C.emote, ROLEPLAY),
            Line("I've thought about this.", C.say, ROLEPLAY),
            Line("Everything is going to plan, {target}.", C.say, ROLEPLAY),
        }),

        -- Getting out.
        Trigger(2983, "Sprint", SOMETIMES, SOMETIMES_CD, {
            Skyrim(Line("No lollygaggin'!", C.say, ROLEPLAY)),
            Lotr(Line("One does not simply walk out of here.", C.say, ROLEPLAY)),
            Line("/flee", C.game, ROLEPLAY),
            Line("bolts.", C.emote, ROLEPLAY),
            Line("Gotta go!", C.say, ROLEPLAY),
        }),
        Trigger(5277, "Evasion", SELDOM, SELDOM_CD, {
            DadJoke(Line("I'm not avoiding you, {target}. I'm evading you. Big difference.", C.say, ROLEPLAY)),
            Line("/duck", C.game, ROLEPLAY),
            Line("dodges everything.", C.emote, ROLEPLAY),
            Line("Missed. Missed again.", C.say, ROLEPLAY),
        }),
        Trigger(1966, "Feint", OFTEN, OFTEN_CD, {
            Line("/cower", C.game, ROLEPLAY),
            Line("fakes left.", C.emote, ROLEPLAY),
            Line("Not me. Him.", C.say, ROLEPLAY),
        }),
        Trigger(2094, "Blind", SELDOM, SELDOM_CD, {
            Line("throws a pinch of powder in {target}'s face.", C.emote, ROLEPLAY),
            Line("Can't see, {target}?", C.say, ROLEPLAY),
            Line("Mind your eyes, {target}.", C.say, ROLEPLAY),
            Line("Blinded {target}", C.smart, CALLOUT),
        }),
        Trigger(14185, "Preparation", SELDOM, SELDOM_CD, {
            Line("resets everything with a deep breath.", C.emote, ROLEPLAY),
            Line("Let's do that again.", C.say, ROLEPLAY),
            Line("Round two.", C.say, ROLEPLAY),
        }),

        -- Cooldowns.
        Trigger(13877, "Blade Flurry", SELDOM, SELDOM_CD, {
            Line("lets both blades fly.", C.emote, ROLEPLAY),
            Line("Everyone gets a cut.", C.say, ROLEPLAY),
            Line("Two blades, twice the fun.", C.say, ROLEPLAY, For(COMBAT)),
        }),
        Trigger(13750, "Adrenaline Rush", SELDOM, SELDOM_CD, {
            Line("Here we go!", C.yell, SOLO),
            Line("moves in a blur.", C.emote, ROLEPLAY),
            Line("Can't stop now.", C.say, ROLEPLAY),
        }),
        Trigger(14177, "Cold Blood", SELDOM, SELDOM_CD, {
            Line("goes very, very calm.", C.emote, ROLEPLAY),
            Line("Nothing personal. Just business.", C.say, ROLEPLAY),
            Line("This one counts, {target}.", C.say, ROLEPLAY),
        }),

        -- Utility.
        Trigger(1804, "Pick Lock", SOMETIMES, SOMETIMES_CD, {
            Line("works the lock with a bent pin.", C.emote, ROLEPLAY),
            Line("No lock keeps me out.", C.say, ROLEPLAY),
            Line("Click. There we go.", C.say, ROLEPLAY),
        }),
        Trigger(1842, "Disarm Trap", SOMETIMES, SOMETIMES_CD, {
            Line("cuts a wire, very carefully.", C.emote, ROLEPLAY),
            Line("Hold your breath.", C.say, ROLEPLAY),
            Line("Red wire or blue wire?", C.say, ROLEPLAY),
        }),
        Trigger(2836, "Detect Traps", SOMETIMES, SOMETIMES_CD, {
            Line("watches the ground closely.", C.emote, ROLEPLAY),
            Line("Step where I step.", C.say, ROLEPLAY),
            Line("Somebody's been busy here.", C.say, ROLEPLAY),
        }),

        -- WoW: Forever's own.
        ForeverOnly(Trigger(1310703, "Venom", SOMETIMES, SOMETIMES_CD, {
            Line("Feel the poison bite, {target}.", C.say, ROLEPLAY),
            Line("twists the blade and lets the venom run.", C.emote, ROLEPLAY),
            Line("Every drop counts.", C.say, ROLEPLAY, For(ASSASSINATION)),
        })),
        -- A talent; any rank's ID will do (399956 is rank 2).
        ForeverAndSoD(Trigger(399956, "Mutilate", OFTEN, OFTEN_CD, {
            Line("Two daggers, {target}. Twice the trouble.", C.say, ROLEPLAY),
            Line("stabs {target} with both daggers at once.", C.emote, ROLEPLAY),
            Line("Hold still, {target}.", C.say, ROLEPLAY),
        })),

        -- The Season of Discovery's runes, those cast by hand. In stealth they stay quiet, as
        -- every roleplay line does.
        SoDOnly(Trigger(399963, "Envenom", OFTEN, OFTEN_CD, {
            Line("A little something extra in the blade, {target}.", C.say, ROLEPLAY),
            Line("drives every last drop of poison into {target}.", C.emote, ROLEPLAY),
            Line("Feeling sick, {target}?", C.say, ROLEPLAY, For(ASSASSINATION)),
        })),
        SoDOnly(Trigger(424785, "Saber Slash", OFTEN, OFTEN_CD, {
            Line("En garde, {target}!", C.say, ROLEPLAY),
            Line("slashes at {target} with a flourish.", C.emote, ROLEPLAY),
            Line("Another cut, and another.", C.say, ROLEPLAY, For(COMBAT)),
        })),
        SoDOnly(Trigger(424919, "Main Gauche", OFTEN, OFTEN_CD, {
            Line("Left hand, {target}. Didn't see that coming.", C.say, ROLEPLAY),
            Line("parries with the off-hand blade and strikes back at {target}.", C.emote, ROLEPLAY),
            Line("Two blades, two chances.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(400012, "Blade Dance", SOMETIMES, SOMETIMES_CD, {
            Line("Dance with me, {target}.", C.say, ROLEPLAY),
            Line("whirls into a blur of steel.", C.emote, ROLEPLAY),
            Line("/dance", C.game, ROLEPLAY),
        })),
        SoDOnly(Trigger(400009, "Between the Eyes", SOMETIMES, SOMETIMES_CD, {
            Line("Right between the eyes, {target}.", C.say, ROLEPLAY),
            Line("draws a pistol and takes aim at {target}'s forehead.", C.emote, ROLEPLAY),
            Line("Bang.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(398196, "Quick Draw", OFTEN, OFTEN_CD, {
            Line("Fastest draw in Azeroth, {target}.", C.say, ROLEPLAY),
            Line("draws and fires at {target} in one smooth motion.", C.emote, ROLEPLAY),
            Line("Too slow, {target}.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(436564, "Blunderbuss", SOMETIMES, SOMETIMES_CD, {
            Line("Say hello to my big friend, {target}!", C.say, ROLEPLAY),
            Line("blasts {target} with a roaring blunderbuss.", C.emote, ROLEPLAY),
            Line("Ears ringing yet?", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(399985, "Shadowstrike", OFTEN, OFTEN_CD, {
            Line("Surprise, {target}.", C.say, ROLEPLAY),
            Line("steps out of the dark straight into {target}'s back.", C.emote, ROLEPLAY),
            Line("You never saw me, {target}.", C.say, ROLEPLAY, For(SUBTLETY)),
        })),
        SoDOnly(Trigger(400029, "Shadowstep", SOMETIMES, SOMETIMES_CD, {
            Line("Behind you, {target}.", C.say, ROLEPLAY),
            Line("steps through the shadows and appears behind {target}.", C.emote, ROLEPLAY),
            Line("Nothing is far in the dark.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(399986, "Shuriken Toss", OFTEN, OFTEN_CD, {
            Line("Catch, {target}!", C.say, ROLEPLAY),
            Line("flicks a spinning star at {target}.", C.emote, ROLEPLAY),
            Line("Sharp edges, all around.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425012, "Poisoned Knife", OFTEN, OFTEN_CD, {
            Line("Here, {target}. Keep it.", C.say, ROLEPLAY),
            Line("throws a poisoned knife at {target}.", C.emote, ROLEPLAY),
            Line("A little gift, coated in venom.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(409239, "Fan of Knives", SOMETIMES, SOMETIMES_CD, {
            Line("Knives for everyone!", C.yell, SOLO),
            Line("spins and sends knives flying in every direction.", C.emote, ROLEPLAY),
            Line("Plenty to go around.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(412096, "Crimson Tempest", SOMETIMES, SOMETIMES_CD, {
            Line("Bleed, all of you.", C.say, ROLEPLAY),
            Line("lets a crimson storm of blades loose around {themself}.", C.emote, ROLEPLAY),
            Line("A red storm is coming.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(31224, "Cloak of Shadows", SELDOM, SELDOM_CD, {
            Line("Magic? Not on me.", C.say, ROLEPLAY),
            Line("wraps {themself} in a cloak of living shadow.", C.emote, ROLEPLAY),
            Line("Your spells slide right off.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(5938, "Shiv", OFTEN, OFTEN_CD, {
            Line("Just a little poke, {target}.", C.say, ROLEPLAY),
            Line("flicks a poisoned off-hand blade into {target}.", C.emote, ROLEPLAY),
            Line("A taste of the good stuff.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(26679, "Deadly Throw", SOMETIMES, SOMETIMES_CD, {
            Line("Catch, {target}.", C.say, ROLEPLAY),
            Line("hurls a blade that drags {target} to a crawl.", C.emote, ROLEPLAY),
            Line("You're not going anywhere, {target}.", C.say, ROLEPLAY),
        })),

        -- Wrath of the Lich King Classic's own. In stealth these stay quiet, as every roleplay line does.
        FromWrath(Trigger(57933, "Tricks of the Trade", SOMETIMES, SOMETIMES_CD, {
            Line("All yours, {target}. Make it count.", C.say, ROLEPLAY, OTHER),
            Line("passes a few dirty tricks to {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Trade secrets, {target}. Don't tell anyone.", C.say, ROLEPLAY, OTHER),
            Line("Tricks on {target}", C.smart, CALLOUT, OTHER),
        })),
        FromWrath(Trigger(51713, "Shadow Dance", SELDOM, SELDOM_CD, {
            Line("/dance", C.game, ROLEPLAY),
            Line("dances in and out of the shadows.", C.emote, ROLEPLAY),
            Line("Now you see me.", C.say, ROLEPLAY, For(SUBTLETY)),
        })),
        FromWrath(Trigger(51690, "Killing Spree", SELDOM, SELDOM_CD, {
            Line("Who's next? All of you!", C.yell, SOLO),
            Line("blinks from foe to foe in a blur of blades.", C.emote, ROLEPLAY),
            Line("Can't catch me.", C.say, ROLEPLAY, For(COMBAT)),
        })),
        FromWrath(Trigger(51722, "Dismantle", SOMETIMES, SOMETIMES_CD, {
            Line("Lose something, {target}?", C.say, ROLEPLAY),
            Line("twists the weapon right out of {target}'s hands.", C.emote, ROLEPLAY),
            Line("Finders keepers.", C.say, ROLEPLAY),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(84617, "Revealing Strike", OFTEN, OFTEN_CD, {
            Line("Found your weak spot, {target}.", C.say, ROLEPLAY),
            Line("cuts {target} where the armour gaps.", C.emote, ROLEPLAY),
            Line("Now I see it.", C.say, ROLEPLAY, For(COMBAT)),
        })),
        FromMists(Trigger(111240, "Dispatch", SOMETIMES, SOMETIMES_CD, {
            Line("Time to go, {target}.", C.say, ROLEPLAY),
            Line("finishes {target} with a quick, quiet stab.", C.emote, ROLEPLAY),
            Line("Dispatched.", C.say, ROLEPLAY, For(ASSASSINATION)),
        })),
        FromMists(Trigger(79140, "Vendetta", SELDOM, SELDOM_CD, {
            Line("This is personal, {target}.", C.say, ROLEPLAY),
            Line("marks {target} for a very personal vendetta.", C.emote, ROLEPLAY),
            Line("You won't get away, {target}.", C.say, ROLEPLAY),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time to count the loot.", C.say, ROLEPLAY),
            Line("slips the hearthstone out of a hidden pocket.", C.emote, ROLEPLAY),
            Line("Nobody saw me leave.", C.say, ROLEPLAY, For(SUBTLETY)),
        }),
    },
}

D.MarkHiding(BC.classDefaults.ROGUE, "Stealth", "Vanish")

D.AlsoTbc(BC.classDefaults.ROGUE, { Mutilate = 1329, Envenom = 32645, Shadowstep = 36554 })

D.AlsoWrath(BC.classDefaults.ROGUE, { ["Fan of Knives"] = 51723 })

D.OnMists(BC.classDefaults.ROGUE, { ["Cold Blood"] = false, ["Ghostly Strike"] = false, Riposte = false })

BC.classTrees.ROGUE = { assassination = ASSASSINATION, combat = COMBAT, subtlety = SUBTLETY }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.ROGUE = {
    [ASSASSINATION] = "Interface\\Icons\\Ability_Rogue_Eviscerate",
    [COMBAT] = "Interface\\Icons\\Ability_BackStab",
    [SUBTLETY] = "Interface\\Icons\\Ability_Stealth",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give. Every rogue deals damage, so a group role tells nothing.
BC.classSpecTrees.ROGUE = { [259] = ASSASSINATION, [260] = COMBAT, [261] = SUBTLETY }
BC.classTreeSpells.ROGUE = {
    [ASSASSINATION] = { 14177 }, -- Cold Blood
    [COMBAT] = { 13877, 13750, 14251 }, -- Blade Flurry, Adrenaline Rush, Riposte
    [SUBTLETY] = { 14278, 16511, 14185, 14183 }, -- Ghostly Strike, Hemorrhage, Preparation, Premeditation
}
