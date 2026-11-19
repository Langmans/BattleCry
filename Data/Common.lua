local _, ns = ...

-- What every class says: the Hearthstone's lines for anyone, and each race's active racials (WoW:
-- Forever gives most races two, some of them its own). A class's set gets these on top of its own (Sayings.lua): a spell
-- both have, as the Hearthstone, speaks with the lines of both, at the class's chance and cooldown.
--
-- A line marked with Races, or a trigger with Racial, goes only to a player of that race. Per class
-- and race works the same way inside a class's own file.

---@type BattleCry
local BC = ns.BC
local D = ns.data
local C, R = BC.channels, BC.races
local Trigger, Line, Races, Racial, EvenInStealth = D.Trigger, D.Line, D.Races, D.Racial, D.EvenInStealth
local OnStacks, OnEvent = D.OnStacks, D.OnEvent
local ForeverOnly, ClassicOnly, FromTbc, OTHER = D.ForeverOnly, D.ClassicOnly, D.FromTbc, D.OTHER
local FromMists = D.FromMists
local Dialects = D.Dialects
local Comics, Lotr, Meme = D.Comics, D.Lotr, D.Meme
local E = BC.events
local ROLEPLAY, SOLO = D.ROLEPLAY, D.SOLO
local SOMETIMES, SOMETIMES_CD, SELDOM, SELDOM_CD = D.SOMETIMES, D.SOMETIMES_CD, D.SELDOM, D.SELDOM_CD
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD

BC.commonDefaults = {
    triggers = {
        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Lotr(Line("Fly, you fools!", C.yell, SOLO)),
            Meme(Line("Job's done!", C.say, ROLEPLAY)),
            Line("/wave", C.game, ROLEPLAY),
            Dialects(Line("Right, that's me done. See you all tomorrow.", C.say, ROLEPLAY), {
                [R.Troll] = "Dat be me done, mon. See ya tomorrow.",
                [R.Dwarf] = "Right, that's me done, lads. The ale's waitin'.",
                [R.Orc] = "Enough for today. Lok'tar, until tomorrow.",
                [R.Scourge] = "That's enough for one night. The dark calls me home.",
            }),
            Line("holds the hearthstone up and closes {their} eyes.", C.emote, ROLEPLAY),
            Races(Line("Back to Ironforge. The first round is mine.", C.say, ROLEPLAY), R.Dwarf),
            Races(Line("Stormwind's bells are calling. Home.", C.say, ROLEPLAY), R.Human),
            Races(Line("Darnassus. The trees will be glad to see me.", C.say, ROLEPLAY), R.NightElf),
            Races(Line("Off to Ironforge. Mind the Tinker Town gears.", C.say, ROLEPLAY), R.Gnome),
            Races(Line("Orgrimmar. Lok'tar.", C.say, ROLEPLAY), R.Orc),
            Races(Line("Back to Thunder Bluff. The Earth Mother waits.", C.say, ROLEPLAY), R.Tauren),
            Races(Line("Time to go home, mon. Stay away from da voodoo.", C.say, ROLEPLAY), R.Troll),
            Races(Line("The Undercity. Somewhere nice and dark.", C.say, ROLEPLAY), R.Scourge),
            Races(Line("Back to the Exodar. The Naaru will be glad.", C.say, ROLEPLAY), R.Draenei),
            Races(Line("Silvermoon awaits. Somewhere civilised, at last.", C.say, ROLEPLAY), R.BloodElf),
            Races(Line("Home to the Wandering Isle. The brew should be ready.", C.say, ROLEPLAY), R.Pandaren),
        }),

        -- Events instead of casts.
        OnEvent(E.levelUp, "Level up", SELDOM, SELDOM_CD, {
            Line("Ding! Level {level}.", C.say, ROLEPLAY),
            Line("/cheer", C.game, ROLEPLAY),
            Line("glows with new strength. Level {level}!", C.emote, ROLEPLAY),
            Dialects(Line("Level {level}. The world had better watch out.", C.say, ROLEPLAY), {
                [R.Troll] = "Level {level}, mon. Da world better watch out.",
                [R.Dwarf] = "Level {level}! The world had better hold on tae its beard.",
                [R.Orc] = "Level {level}. Stronger. The Horde grows stronger.",
                [R.Scourge] = "Level {level}. Death made me stronger, it seems.",
            }),
            Line("Ding!", C.yell, SOLO),
        }),
        OnEvent(E.death, "Death", SOMETIMES, SOMETIMES_CD, {
            Lotr(Line("Fool of a Took!", C.say, ROLEPLAY)),
            Meme(Line("At least I have chicken.", C.say, ROLEPLAY)),
            Meme(Line("Fifty DKP minus!", C.say, ROLEPLAY)),
            Line("Tell my mother... I died doing what I loved.", C.say, ROLEPLAY),
            Line("collapses in a heap.", C.emote, ROLEPLAY),
            Dialects(Line("That went well.", C.say, ROLEPLAY), {
                [R.Troll] = "Dat went well, mon.",
                [R.Dwarf] = "Well, that didnae go tae plan.",
                [R.Orc] = "A warrior's death. Almost.",
                [R.Scourge] = "Dead again. How very familiar.",
            }),
            Line("I meant to do that.", C.say, ROLEPLAY),
        }),
        OnEvent(E.resurrected, "Back to life", SELDOM, SELDOM_CD, {
            Line("Thanks, {target}! I owe you one.", C.say, ROLEPLAY),
            Line("/thank", C.game, ROLEPLAY),
            Line("blinks and pats {themself} down. Still in one piece.", C.emote, ROLEPLAY),
            Dialects(Line("Back from the dead. Did I miss anything?", C.say, ROLEPLAY), {
                [R.Troll] = "Back from da dead, mon. What I miss?",
                [R.Dwarf] = "Back on me feet! Did I miss the drinkin'?",
                [R.Orc] = "I return! The fight is not over.",
                [R.Scourge] = "Back from the dead. Again. I'm getting good at this.",
            }),
            Line("Death? Merely a setback.", C.say, ROLEPLAY),
        }),
        OnEvent(E.duelWon, "Duel won", SELDOM, SELDOM_CD, {
            Dialects(Line("Good fight, {target}.", C.say, ROLEPLAY), {
                [R.Troll] = "Good fight, {target}, mon.",
                [R.Dwarf] = "Good scrap, {target}! First round's on you.",
                [R.Orc] = "You fought with honor, {target}.",
                [R.Scourge] = "Good fight, {target}. You'll live. For now.",
            }),
            Line("/bow", C.game, ROLEPLAY),
            Line("offers {target} a hand up.", C.emote, ROLEPLAY),
            Line("Best two out of three, {target}?", C.say, ROLEPLAY),
        }),
        OnEvent(E.duelLost, "Duel lost", SELDOM, SELDOM_CD, {
            Line("Well fought, {target}. Next time.", C.say, ROLEPLAY),
            Line("/salute", C.game, ROLEPLAY),
            Line("dusts {themself} off with what pride is left.", C.emote, ROLEPLAY),
            Line("I let you win, {target}. Obviously.", C.say, ROLEPLAY),
        }),
        OnEvent(E.killingBlow, "Killing blow", OFTEN, OFTEN_CD, {
            Lotr(Line("That still only counts as one!", C.say, ROLEPLAY)),
            Dialects(Line("And stay down, {target}.", C.say, ROLEPLAY), {
                [R.Troll] = "An' stay down, {target}, mon.",
                [R.Dwarf] = "An' stay down, {target}, ye great lump.",
                [R.Orc] = "Stay down, {target}. Weakling.",
                [R.Scourge] = "Stay down, {target}. You'll be joining us soon.",
            }),
            Line("/victory", C.game, ROLEPLAY),
            Line("stands over {target} for a moment.", C.emote, ROLEPLAY),
            Line("Next!", C.say, ROLEPLAY),
        }),

        -- Human
        ForeverOnly(Racial(
            Trigger(1259718, "Will to Survive", SOMETIMES, SOMETIMES_CD, {
                Line("You won't hold me that easily.", C.say, ROLEPLAY),
                Line("shrugs off the hold and gets back to it.", C.emote, ROLEPLAY),
                Line("Humans don't stay down.", C.say, ROLEPLAY),
            }),
            R.Human
        )),
        Racial(
            Trigger(20600, "Perception", SELDOM, SELDOM_CD, {
                Line("I know you're there. Come out.", C.say, ROLEPLAY),
                Line("narrows {their} eyes and scans the shadows.", C.emote, ROLEPLAY),
                Line("Something's watching us.", C.say, ROLEPLAY),
            }),
            R.Human
        ),

        -- Dwarf
        Racial(
            Trigger(20594, "Stoneform", SOMETIMES, SOMETIMES_CD, {
                Comics(Line("I am Iron Man. Well, stone. Close enough.", C.say, ROLEPLAY)),
                Line("Hard as the mountain!", C.yell, SOLO),
                Line("turns grey as granite.", C.emote, ROLEPLAY),
                Line("Go on, hit me. I'm made of rock.", C.say, ROLEPLAY),
                Line("/flex", C.game, ROLEPLAY),
            }),
            R.Dwarf
        ),
        ClassicOnly(Racial(
            Trigger(2481, "Find Treasure", SELDOM, SELDOM_CD, {
                Line("I smell gold. Somewhere close.", C.say, ROLEPLAY),
                Line("sniffs the air like a prospector.", C.emote, ROLEPLAY),
                Line("A dwarf always knows where the treasure is.", C.say, ROLEPLAY),
            }),
            R.Dwarf
        )),

        -- Night Elf
        ForeverOnly(Racial(
            Trigger(1259799, "Elune's Light", SOMETIMES, SOMETIMES_CD, {
                Line("Elune, guide my hand.", C.say, ROLEPLAY),
                Line("shines with a pale silver light.", C.emote, ROLEPLAY),
                Line("By the light of the moon!", C.yell, SOLO),
            }),
            R.NightElf
        )),
        -- Cast while seen, ends in stealth: as the rogue's Vanish, never in PvP.
        Racial(
            Trigger(20580, "Shadowmeld", SOMETIMES, SOMETIMES_CD, {
                EvenInStealth(Line("fades into the shadows.", C.emote, ROLEPLAY)),
                EvenInStealth(Line("You never saw me.", C.say, ROLEPLAY)),
                EvenInStealth(Line("Hush. Let them pass.", C.say, ROLEPLAY)),
            }),
            R.NightElf
        ),

        -- Gnome
        Racial(
            Trigger(20589, "Escape Artist", SOMETIMES, SOMETIMES_CD, {
                Line("Ha! Can't hold a gnome!", C.say, ROLEPLAY),
                Line("wriggles free with a smug grin.", C.emote, ROLEPLAY),
                Line("Small, and slippery with it.", C.say, ROLEPLAY),
            }),
            R.Gnome
        ),
        ForeverOnly(Racial(
            Trigger(1259823, "Eureka!", SOMETIMES, SOMETIMES_CD, {
                Line("Eureka!", C.yell, SOLO),
                Line("snaps {their} fingers. Got it!", C.emote, ROLEPLAY),
                Line("Of course! Why didn't I think of that sooner?", C.say, ROLEPLAY),
            }),
            R.Gnome
        )),

        -- Orc
        Racial(
            Trigger(20572, "Blood Fury", SOMETIMES, SOMETIMES_CD, {
                Line("Blood and thunder!", C.yell, SOLO),
                Line("roars as the blood rage takes hold.", C.emote, ROLEPLAY),
                Line("/roar", C.game, ROLEPLAY),
            }),
            R.Orc
        ),
        ForeverOnly(Racial(
            Trigger(1299026, "Shatter Curse", SOMETIMES, SOMETIMES_CD, {
                Line("Your curses mean nothing to me.", C.say, ROLEPLAY),
                Line("shakes off the curse like water.", C.emote, ROLEPLAY),
                Line("An orc's will is not so easily bent.", C.say, ROLEPLAY),
            }),
            R.Orc
        )),

        -- Tauren
        Racial(
            Trigger(20549, "War Stomp", SOMETIMES, SOMETIMES_CD, {
                Line("Feel the earth shake!", C.yell, SOLO),
                Line("stamps a hoof and the ground trembles.", C.emote, ROLEPLAY),
                Line("Stay down.", C.say, ROLEPLAY),
            }),
            R.Tauren
        ),

        -- Plainsrunning is passive: it speaks at full speed, 30 stacks of its buff (1% each five
        -- seconds of running, as the beta guides had it; to be checked in the game).
        ForeverOnly(Racial(
            OnStacks(
                Trigger(1259918, "Plainsrunning", SELDOM, SELDOM_CD, {
                    Line("/train", C.game, ROLEPLAY),
                    Line("thunders across the plains at full gallop.", C.emote, ROLEPLAY),
                    Line("Nothing stops a stampede!", C.yell, SOLO),
                    Line("The plains are wide, and I am fast.", C.say, ROLEPLAY),
                }),
                30
            ),
            R.Tauren
        )),

        -- Troll
        Racial(
            Trigger(20554, "Berserking", SOMETIMES, SOMETIMES_CD, {
                Line("Da berserker rage!", C.yell, SOLO),
                Line("works {themself} into a wild frenzy.", C.emote, ROLEPLAY),
                Line("You gonna get it now, mon!", C.say, ROLEPLAY),
            }),
            R.Troll
        ),
        ForeverOnly(Racial(
            Trigger(1260270, "Rapid Regeneration", SOMETIMES, SOMETIMES_CD, {
                Line("Dis? Dis just a scratch, mon.", C.say, ROLEPLAY),
                Line("watches the wounds close on their own.", C.emote, ROLEPLAY),
                Line("Trolls always come back.", C.say, ROLEPLAY),
            }),
            R.Troll
        )),

        -- Undead
        Racial(
            Trigger(7744, "Will of the Forsaken", SOMETIMES, SOMETIMES_CD, {
                Line("My will is my own!", C.yell, SOLO),
                Line("shakes off the hold with a dry rattle.", C.emote, ROLEPLAY),
                Line("No one controls me. Not anymore.", C.say, ROLEPLAY),
            }),
            R.Scourge
        ),
        Racial(
            Trigger(20577, "Cannibalize", SELDOM, SELDOM_CD, {
                Line("Waste not.", C.say, ROLEPLAY),
                Line("kneels over the corpse and starts to eat.", C.emote, ROLEPLAY),
                Line("Don't look at me like that.", C.say, ROLEPLAY),
                Line("/eat", C.game, ROLEPLAY),
            }),
            R.Scourge
        ),

        -- Burning Crusade Classic's Draenei and Blood Elves.
        FromTbc(Racial(
            Trigger(28880, "Gift of the Naaru", SOMETIMES, SOMETIMES_CD, {
                Line("The Naaru's gift to you, {target}.", C.say, ROLEPLAY, OTHER),
                Line("bathes {target} in the soft light of the Naaru.", C.emote, ROLEPLAY, OTHER),
                Line("The Light mends.", C.say, ROLEPLAY),
            }),
            R.Draenei
        )),
        FromTbc(Racial(
            Trigger(25046, "Arcane Torrent", SOMETIMES, SOMETIMES_CD, {
                Line("Silence. All of you.", C.say, ROLEPLAY),
                Line("releases a burst of stolen arcane power.", C.emote, ROLEPLAY),
                Line("Magic is our birthright.", C.say, ROLEPLAY),
            }),
            R.BloodElf
        )),
        FromTbc(Racial(
            Trigger(28734, "Mana Tap", SOMETIMES, SOMETIMES_CD, {
                Line("Your mana, {target}. Mine now.", C.say, ROLEPLAY),
                Line("draws a thread of mana out of {target}.", C.emote, ROLEPLAY),
                Line("Just a little sip.", C.say, ROLEPLAY),
            }),
            R.BloodElf
        )),

        -- Mists of Pandaria Classic's pandaren.
        FromMists(Racial(
            Trigger(107079, "Quaking Palm", SOMETIMES, SOMETIMES_CD, {
                Line("Sleep now, {target}.", C.say, ROLEPLAY),
                Line("taps {target} on a pressure point, and {targetthey} drops.", C.emote, ROLEPLAY),
                Line("An old monk's trick.", C.say, ROLEPLAY),
            }),
            R.Pandaren
        )),

        -- Skyborne, both factions. Its race file is a guess until seen in the game (Core\Enums.lua).
        ForeverOnly(Racial(
            Trigger(1259416, "Walk on Air", SOMETIMES, SOMETIMES_CD, {
                Line("The wind will catch me.", C.say, ROLEPLAY),
                Line("drifts down as light as a feather.", C.emote, ROLEPLAY),
                Line("Falling is for the earthbound.", C.say, ROLEPLAY),
            }),
            R.Skyborne
        )),
        -- Alliance only (High Order); a Horde Skyborne cannot cast it.
        ForeverOnly(Racial(
            Trigger(1259705, "Read Leyline", SOMETIMES, SOMETIMES_CD, {
                Line("The ley lines run strong here.", C.say, ROLEPLAY),
                Line("traces the ley line with a finger.", C.emote, ROLEPLAY),
                Line("Mana flows where you know to look.", C.say, ROLEPLAY),
            }),
            R.Skyborne
        )),
        -- Horde only (Windshaper).
        ForeverOnly(Racial(
            Trigger(1259686, "Skysight", SOMETIMES, SOMETIMES_CD, {
                Line("I see the way from up here.", C.say, ROLEPLAY),
                Line("looks to the sky and quickens {their} step.", C.emote, ROLEPLAY),
                Line("The winds show me the path.", C.say, ROLEPLAY),
            }),
            R.Skyborne
        )),
    },
}
D.MarkHiding(BC.commonDefaults, "Shadowmeld")
D.OnWrath(BC.commonDefaults, { Berserking = { spell = 26297 }, Shadowmeld = { spell = 58984 } })
D.OnMists(BC.commonDefaults, { Perception = false })
