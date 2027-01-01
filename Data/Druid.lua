local _, ns = ...

-- The druid's starting set: every trainer spell and talent spell (as Classic has them, not the
-- tracking), Teleport: Moonglade and the Hearthstone. Spell IDs are any rank's (every rank counts,
-- matched by name). Every trigger has at least three roleplay lines. Callouts only where the group
-- needs to know: a battle rez, Innervate, Tranquility, crowd control (Hibernate, Entangling Roots),
-- a stun (Bash) and a tank's last resort (Challenging Roar). Prowl speaks in stealth too, but never
-- in PvP. What a druid casts all the time (heals, forms, attacks) has a low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Comics = D.Trigger, D.Line, D.DadJoke, D.Comics
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF = D.OTHER, D.SELF
local For, EvenInStealth = D.For, D.EvenInStealth
local ForeverOnly, ClassicOnly, ForeverAndSoD, SoDOnly = D.ForeverOnly, D.ClassicOnly, D.ForeverAndSoD, D.SoDOnly
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists
local ByClient = D.ByClient

-- Talent trees in the client's order.
local BALANCE, FERAL, RESTORATION = 1, 2, 3

BC.classDefaults.DRUID = {
    triggers = {
        -- Healing.
        Trigger(5185, "Healing Touch", OFTEN, OFTEN_CD, {
            Line("Be whole, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays a hand on {target}; green light follows.", C.emote, ROLEPLAY, OTHER),
            Line("Nature mends.", C.say, ROLEPLAY),
            Line("closes {their} own wounds with a breath of the wild.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(774, "Rejuvenation", OFTEN, OFTEN_CD, {
            DadJoke(Line("Leaf it to me.", C.say, ROLEPLAY)),
            Line("Grow strong, {target}.", C.say, ROLEPLAY, OTHER),
            Line("leaves a soft green glow on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("A little sunlight goes a long way.", C.say, ROLEPLAY),
        }),
        Trigger(8936, "Regrowth", OFTEN, OFTEN_CD, {
            Line("Bloom, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in curling vines.", C.emote, ROLEPLAY, OTHER),
            Line("Like new.", C.say, ROLEPLAY),
        }),
        Trigger(18562, "Swiftmend", SOMETIMES, SOMETIMES_CD, {
            Line("Quickly now, {target}.", C.say, ROLEPLAY, OTHER),
            Line("snaps {target}'s wounds closed.", C.emote, ROLEPLAY, OTHER),
            Line("All at once.", C.say, ROLEPLAY, For(RESTORATION)),
        }),
        Trigger(17116, "Nature's Swiftness", SELDOM, SELDOM_CD, {
            Line("moves with nature's own speed.", C.emote, ROLEPLAY),
            Line("No time to waste.", C.say, ROLEPLAY),
            Line("Now!", C.say, ROLEPLAY),
        }),
        Trigger(740, "Tranquility", SELDOM, SELDOM_CD, {
            Line("Peace. Breathe.", C.say, ROLEPLAY),
            Line("fills the air with a calm, healing hush.", C.emote, ROLEPLAY),
            Line("Stay close to me.", C.say, ROLEPLAY),
            Line("Tranquility, stay close", C.smart, CALLOUT),
        }),
        D.SmartResRez(Trigger(20484, "Rebirth", SELDOM, SELDOM_CD, {
            Line("/pray", C.game, ROLEPLAY),
            Line("Rise, {target}. The fight is not over.", C.say, ROLEPLAY),
            Line("calls {target} back from the dream.", C.emote, ROLEPLAY),
            Line("Not yet, {target}.", C.say, ROLEPLAY),
            Line("Battle rez on {target}", C.smart, CALLOUT),
        })),
        Trigger(29166, "Innervate", SELDOM, SELDOM_CD, {
            DadJoke(Line("Don't get innervous, {target}. It's just mana.", C.say, ROLEPLAY)),
            Line("/bow", C.game, ROLEPLAY),
            Line("Drink deep, {target}.", C.say, ROLEPLAY, OTHER),
            Line("fills {target} with the spirit of the wild.", C.emote, ROLEPLAY, OTHER),
            Line("Mana for you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Innervate on {target}", C.smart, CALLOUT),
        }),
        Trigger(2782, "Remove Curse", OFTEN, OFTEN_CD, {
            Line("Let it go, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lifts the curse off {target}.", C.emote, ROLEPLAY),
            Line("Curses rot. I clean.", C.say, ROLEPLAY),
        }),
        Trigger(8946, "Cure Poison", OFTEN, OFTEN_CD, {
            Line("Spit it out, {target}.", C.say, ROLEPLAY, OTHER),
            Line("draws the poison out of {target}.", C.emote, ROLEPLAY),
            Line("Nature knows its venoms.", C.say, ROLEPLAY),
        }),
        Trigger(2893, "Abolish Poison", OFTEN, OFTEN_CD, {
            Line("The poison will pass, {target}.", C.say, ROLEPLAY, OTHER),
            Line("leaves a cleansing herb-scent on {target}.", C.emote, ROLEPLAY),
            Line("Venom out, health in.", C.say, ROLEPLAY),
        }),

        -- Gifts.
        Trigger(1126, "Mark of the Wild", OFTEN, OFTEN_CD, {
            Line("/hug", C.game, ROLEPLAY),
            Line("The wild protects you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("marks {target} with the sign of the wild.", C.emote, ROLEPLAY, OTHER),
            Line("Stay wild.", C.say, ROLEPLAY),
        }),
        Trigger(21849, "Gift of the Wild", SOMETIMES, SOMETIMES_CD, {
            Line("The wild protects you all.", C.say, ROLEPLAY),
            Line("blesses the whole group with the gift of the wild.", C.emote, ROLEPLAY),
            Line("Paws for applause.", C.say, ROLEPLAY),
        }),
        Trigger(467, "Thorns", OFTEN, OFTEN_CD, {
            Line("Prickly, {target}.", C.say, ROLEPLAY, OTHER),
            Line("grows thorns around {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Touch me, and regret it.", C.say, ROLEPLAY, SELF),
        }),
        Trigger(22812, "Barkskin", SOMETIMES, SOMETIMES_CD, {
            Comics(Line("I am Groot.", C.say, ROLEPLAY)),
            Line("/flex", C.game, ROLEPLAY),
            Line("hardens into bark.", C.emote, ROLEPLAY),
            Line("Tough as an old oak.", C.say, ROLEPLAY),
        }),
        Trigger(16689, "Nature's Grasp", SOMETIMES, SOMETIMES_CD, {
            Line("is wreathed in grasping vines.", C.emote, ROLEPLAY),
            Line("Touch me and stay put.", C.say, ROLEPLAY),
            Line("The roots are waiting.", C.say, ROLEPLAY),
        }),

        -- Balance.
        Trigger(5176, "Wrath", OFTEN, OFTEN_CD, {
            Line("Nature's wrath, {target}.", C.say, ROLEPLAY),
            Line("hurls a bolt of nature at {target}.", C.emote, ROLEPLAY),
            Line("Leave the forest, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(8921, "Moonfire", OFTEN, OFTEN_CD, {
            DadJoke(Line("Fly me to the moon, {target}. Then set you on fire.", C.say, ROLEPLAY)),
            Line("The moon burns, {target}.", C.say, ROLEPLAY),
            Line("calls a beam of moonlight down on {target}.", C.emote, ROLEPLAY),
            Line("Elune sees you, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2912, "Starfire", OFTEN, OFTEN_CD, {
            Line("/point", C.game, ROLEPLAY),
            Line("Starfire!", C.yell, SOLO),
            Line("pulls down the light of a star onto {target}.", C.emote, ROLEPLAY),
            Line("Shine, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(16914, "Hurricane", SOMETIMES, SOMETIMES_CD, {
            Line("calls up a howling storm.", C.emote, ROLEPLAY),
            Line("Hold onto something.", C.say, ROLEPLAY),
            Line("Wind and ice!", C.yell, SOLO),
        }),
        Trigger(5570, "Insect Swarm", SOMETIMES, SOMETIMES_CD, {
            Line("Bugs, {target}. Lots of them.", C.say, ROLEPLAY),
            Line("sends a cloud of insects at {target}.", C.emote, ROLEPLAY),
            Line("Itchy, {target}?", C.say, ROLEPLAY),
        }),
        Trigger(770, "Faerie Fire", OFTEN, OFTEN_CD, {
            Line("Glow, {target}.", C.say, ROLEPLAY),
            Line("lights {target} up with faerie fire.", C.emote, ROLEPLAY),
            Line("Nowhere to hide, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(339, "Entangling Roots", SOMETIMES, SOMETIMES_CD, {
            Line("Stay, {target}.", C.say, ROLEPLAY),
            Line("calls roots up around {target}'s feet.", C.emote, ROLEPLAY),
            Line("Rooted.", C.say, ROLEPLAY),
            Line("Rooted {target}", C.smart, CALLOUT),
        }),
        Trigger(2637, "Hibernate", SELDOM, SELDOM_CD, {
            Line("/sleep", C.game, ROLEPLAY),
            Line("Sleep, {target}.", C.say, ROLEPLAY),
            Line("sings {target} into a deep sleep.", C.emote, ROLEPLAY),
            Line("Hush now, {target}.", C.say, ROLEPLAY),
            Line("Hibernating {target}", C.smart, CALLOUT),
        }),
        Trigger(2908, "Soothe Animal", SOMETIMES, SOMETIMES_CD, {
            Line("Easy, {target}. Easy.", C.say, ROLEPLAY),
            Line("hums softly at {target}.", C.emote, ROLEPLAY),
            Line("No one needs to fight here, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(24858, "Moonkin Form", SELDOM, SELDOM_CD, {
            Line("/dance", C.game, ROLEPLAY),
            Line("becomes a big, feathery moonkin.", C.emote, ROLEPLAY),
            Line("Hoot.", C.say, ROLEPLAY),
            Line("Fear the owl.", C.say, ROLEPLAY, For(BALANCE)),
        }),

        -- Forms.
        Trigger(5487, "Bear Form", OFTEN, OFTEN_CD, {
            DadJoke(Line("I can't bear this any longer. Oh wait, yes I can.", C.say, ROLEPLAY)),
            Line("/roar", C.game, ROLEPLAY),
            Line("shifts into a great bear.", C.emote, ROLEPLAY),
            Line("Grrr.", C.say, ROLEPLAY),
        }),
        Trigger(9634, "Dire Bear Form", OFTEN, OFTEN_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("shifts into a dire bear, all teeth and fur.", C.emote, ROLEPLAY),
            Line("Hit me. Go on.", C.say, ROLEPLAY, For(FERAL)),
        }),
        Trigger(768, "Cat Form", OFTEN, OFTEN_CD, {
            Line("/purr", C.game, ROLEPLAY),
            Line("drops into the shape of a cat.", C.emote, ROLEPLAY),
            Line("Meow.", C.say, ROLEPLAY),
        }),
        Trigger(783, "Travel Form", OFTEN, OFTEN_CD, {
            Line("bounds away as a cheetah.", C.emote, ROLEPLAY),
            Line("Gotta go fast.", C.say, ROLEPLAY),
            Line("Catch you later.", C.say, ROLEPLAY),
        }),
        Trigger(1066, "Aquatic Form", SOMETIMES, SOMETIMES_CD, {
            Line("slips into the water as a seal.", C.emote, ROLEPLAY),
            Line("Water's fine.", C.say, ROLEPLAY),
            Line("Arf.", C.say, ROLEPLAY),
        }),
        Trigger(18960, "Teleport: Moonglade", SELDOM, SELDOM_CD, {
            Line("/wave", C.game, ROLEPLAY),
            Line("Off to Moonglade.", C.say, ROLEPLAY),
            Line("fades into silver moonlight.", C.emote, ROLEPLAY),
        }),

        -- Bear.
        Trigger(6795, "Growl", OFTEN, OFTEN_CD, {
            Line("/growl", C.game, ROLEPLAY),
            Line("Over here, {target}!", C.say, ROLEPLAY),
            Line("growls at {target}.", C.emote, ROLEPLAY),
        }),
        Trigger(6807, "Maul", OFTEN, OFTEN_CD, {
            Line("mauls {target}.", C.emote, ROLEPLAY),
            Line("Claws out, {target}.", C.say, ROLEPLAY),
            Line("Rrrah!", C.say, ROLEPLAY),
        }),
        Trigger(779, "Swipe", OFTEN, OFTEN_CD, {
            Line("swipes at everything in reach.", C.emote, ROLEPLAY),
            Line("All of you. Come on.", C.say, ROLEPLAY),
            Line("Big paws.", C.say, ROLEPLAY),
        }),
        Trigger(99, "Demoralizing Roar", OFTEN, OFTEN_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("lets out a roar that rattles everyone.", C.emote, ROLEPLAY),
            Line("Scared yet?", C.say, ROLEPLAY),
        }),
        Trigger(5209, "Challenging Roar", SELDOM, SELDOM_CD, {
            Line("/threaten", C.game, ROLEPLAY),
            Line("Face me! All of you!", C.yell, SOLO),
            Line("roars a challenge at every enemy near.", C.emote, ROLEPLAY),
            Line("Challenging Roar: all on me", C.smart, CALLOUT),
        }),
        Trigger(5211, "Bash", SOMETIMES, SOMETIMES_CD, {
            Line("Sit down, {target}.", C.say, ROLEPLAY),
            Line("bashes {target} senseless.", C.emote, ROLEPLAY),
            Line("Bonk.", C.say, ROLEPLAY),
            Line("Stunned {target}", C.smart, CALLOUT),
        }),
        Trigger(5229, "Enrage", SOMETIMES, SOMETIMES_CD, {
            Line("works into a bearish rage.", C.emote, ROLEPLAY),
            Line("Getting angry.", C.say, ROLEPLAY),
            Line("RAWR.", C.say, ROLEPLAY),
        }),
        Trigger(22842, "Frenzied Regeneration", SOMETIMES, SOMETIMES_CD, {
            Line("turns rage into fresh hide.", C.emote, ROLEPLAY),
            Line("Bears heal fast.", C.say, ROLEPLAY),
            Line("Not done yet.", C.say, ROLEPLAY),
        }),
        Trigger(16979, ByClient("Feral Charge (Bear)", "Feral Charge"), SOMETIMES, SOMETIMES_CD, {
            Line("crashes into {target} at full speed.", C.emote, ROLEPLAY),
            Line("Here comes the bear!", C.yell, SOLO),
            Line("Stay put, {target}.", C.say, ROLEPLAY),
        }),
        ClassicOnly(Trigger(16857, "Faerie Fire (Feral)", OFTEN, OFTEN_CD, {
            Line("glows {target} up with a swipe of the paw.", C.emote, ROLEPLAY),
            Line("There you are, {target}.", C.say, ROLEPLAY),
            Line("No sneaking, {target}.", C.say, ROLEPLAY),
        })),

        -- Cat.
        Trigger(1082, "Claw", OFTEN, OFTEN_CD, {
            Line("claws at {target}.", C.emote, ROLEPLAY),
            Line("Swipe, swipe.", C.say, ROLEPLAY),
            Line("Mrrow.", C.say, ROLEPLAY),
        }),
        Trigger(1822, "Rake", OFTEN, OFTEN_CD, {
            Line("rakes {target} open.", C.emote, ROLEPLAY),
            Line("Bleed, {target}.", C.say, ROLEPLAY),
            Line("Claws are sharp today.", C.say, ROLEPLAY),
        }),
        Trigger(5221, "Shred", OFTEN, OFTEN_CD, {
            Line("shreds {target} from behind.", C.emote, ROLEPLAY),
            Line("Shredded, {target}.", C.say, ROLEPLAY),
            Line("Never turn your back on a cat.", C.say, ROLEPLAY),
        }),
        Trigger(22568, "Ferocious Bite", SOMETIMES, SOMETIMES_CD, {
            Line("sinks every tooth into {target}.", C.emote, ROLEPLAY),
            Line("Chomp.", C.say, ROLEPLAY),
            Line("That's the end of you, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(1079, "Rip", OFTEN, OFTEN_CD, {
            Line("rips into {target}.", C.emote, ROLEPLAY),
            Line("That will bleed, {target}.", C.say, ROLEPLAY),
            Line("Rip and tear.", C.say, ROLEPLAY),
        }),
        Trigger(5217, "Tiger's Fury", OFTEN, OFTEN_CD, {
            Line("/snarl", C.game, ROLEPLAY),
            Line("bares teeth and fury.", C.emote, ROLEPLAY),
            Line("Hunting time.", C.say, ROLEPLAY),
        }),
        Trigger(1850, "Dash", SOMETIMES, SOMETIMES_CD, {
            Line("/flee", C.game, ROLEPLAY),
            Line("bolts like a streak of fur.", C.emote, ROLEPLAY),
            Line("Zoom.", C.say, ROLEPLAY),
        }),
        Trigger(8998, "Cower", SOMETIMES, SOMETIMES_CD, {
            Line("/cower", C.game, ROLEPLAY),
            Line("flattens {their} ears.", C.emote, ROLEPLAY),
            Line("Not me. I'm just a cat.", C.say, ROLEPLAY),
        }),
        -- Prowl leaves the druid in stealth: its lines go then too, never in PvP. The openers end it.
        Trigger(5215, "Prowl", SOMETIMES, SOMETIMES_CD, {
            EvenInStealth(Line("/shy", C.game, SOLO)),
            EvenInStealth(Line("slinks into the shadows.", C.emote, SOLO)),
            EvenInStealth(Line("goes low and quiet.", C.emote, SOLO)),
            EvenInStealth(Line("is just a shadow in the grass.", C.emote, SOLO)),
        }),
        Trigger(6785, "Ravage", SOMETIMES, SOMETIMES_CD, {
            Line("pounces out of nowhere onto {target}.", C.emote, ROLEPLAY),
            Line("Surprise, {target}!", C.say, ROLEPLAY),
            Line("Mrrrow!", C.yell, SOLO),
        }),
        Trigger(9005, "Pounce", SOMETIMES, SOMETIMES_CD, {
            Line("pounces on {target}.", C.emote, ROLEPLAY),
            Line("Gotcha, {target}.", C.say, ROLEPLAY),
            Line("Pounce!", C.say, ROLEPLAY),
        }),

        -- WoW: Forever's own; some a Season of Discovery rune teaches too.
        D.LightworkRez(ForeverAndSoD(Trigger(437138, "Revive", SELDOM, SELDOM_CD, {
            Line("Wake up, {target}. The forest isn't done with you.", C.say, ROLEPLAY),
            Line("calls {target} back with the green of spring.", C.emote, ROLEPLAY),
            Line("Up you get, {target}.", C.say, ROLEPLAY),
            Line("Reviving {target}", C.smart, CALLOUT),
        }))),
        ForeverAndSoD(Trigger(407995, ByClient("Primal Bite", "Mangle"), OFTEN, OFTEN_CD, {
            Line("growls and sinks {their} teeth into {target}.", C.emote, ROLEPLAY),
            Line("/growl", C.game, ROLEPLAY),
            Line("Look at me, {target}. Only me.", C.say, ROLEPLAY, For(FERAL)),
        })),
        ForeverOnly(Trigger(1322605, "Shifting Power", SOMETIMES, SOMETIMES_CD, {
            Line("Mana to muscle.", C.say, ROLEPLAY),
            Line("turns the last of {their} magic into raw cat energy.", C.emote, ROLEPLAY),
            Line("Nine lives, one more pounce.", C.say, ROLEPLAY),
        })),
        ForeverAndSoD(Trigger(408120, "Wild Growth", SOMETIMES, SOMETIMES_CD, {
            Line("Grow, all of you.", C.say, ROLEPLAY),
            Line("makes healing vines sprout around the group.", C.emote, ROLEPLAY),
            Line("The wild takes care of its own.", C.say, ROLEPLAY, For(RESTORATION)),
        })),

        -- The Season of Discovery's runes, those cast by hand.
        SoDOnly(Trigger(408124, "Lifebloom", OFTEN, OFTEN_CD, {
            Line("Bloom, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a slowly opening flower of light.", C.emote, ROLEPLAY, OTHER),
            Line("Let it grow on you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Spring comes to those who wait.", C.say, ROLEPLAY, For(RESTORATION)),
        })),
        SoDOnly(Trigger(408247, "Nourish", OFTEN, OFTEN_CD, {
            Line("Eat your greens, {target}.", C.say, ROLEPLAY, OTHER),
            Line("feeds {target} with the strength of the soil.", C.emote, ROLEPLAY, OTHER),
            Line("Drink deep, little sapling.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(439733, "Tree of Life", SELDOM, SELDOM_CD, {
            DadJoke(Line("I'm rooting for all of you.", C.say, ROLEPLAY)),
            Line("puts down roots and spreads leafy branches over the group.", C.emote, ROLEPLAY),
            Line("Shelter under my branches.", C.say, ROLEPLAY),
            Line("I am the forest now.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(417157, "Starsurge", OFTEN, OFTEN_CD, {
            Line("Catch a falling star, {target}.", C.say, ROLEPLAY),
            Line("hurls a burst of starlight at {target}.", C.emote, ROLEPLAY),
            Line("The stars answer.", C.say, ROLEPLAY, For(BALANCE)),
        })),
        SoDOnly(Trigger(414684, "Sunfire", OFTEN, OFTEN_CD, {
            Line("Feel the sun, {target}.", C.say, ROLEPLAY),
            Line("calls a ray of the noon sun down on {target}.", C.emote, ROLEPLAY),
            Line("Moon by night, sun by day.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(429820, "Starfall", SOMETIMES, SOMETIMES_CD, {
            Line("Look up!", C.yell, SOLO),
            Line("calls the stars down from the sky.", C.emote, ROLEPLAY),
            Line("Make a wish, all of you.", C.say, ROLEPLAY),
            Line("Elune, rain down your light.", C.say, ROLEPLAY, For(BALANCE)),
        })),
        SoDOnly(Trigger(407988, "Savage Roar", SOMETIMES, SOMETIMES_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("lets out a savage roar and bares {their} fangs.", C.emote, ROLEPLAY),
            Line("Hear me, prey!", C.yell, SOLO),
        })),
        -- WoW: Forever's talent too, under the same ID.
        ForeverAndSoD(Trigger(417141, "Berserk", SELDOM, SELDOM_CD, {
            Line("No more holding back!", C.yell, SOLO),
            Line("goes wild, all claws and teeth.", C.emote, ROLEPLAY),
            Line("The beast is loose.", C.say, ROLEPLAY),
        })),
        -- WoW: Forever teaches the rune's spell, the same ID.
        ForeverAndSoD(Trigger(414644, "Lacerate", OFTEN, OFTEN_CD, {
            Line("rakes {target} with claws that leave deep cuts.", C.emote, ROLEPLAY),
            Line("You'll be feeling that one, {target}.", C.say, ROLEPLAY),
            Line("/growl", C.game, ROLEPLAY),
            Line("Bleed for the pack.", C.say, ROLEPLAY, For(FERAL)),
        })),
        SoDOnly(Trigger(410176, "Skull Bash", SOMETIMES, SOMETIMES_CD, {
            Line("Hush, {target}.", C.say, ROLEPLAY),
            Line("leaps and slams {their} head into {target}.", C.emote, ROLEPLAY),
            Line("Not another word, {target}.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(408024, "Survival Instincts", SELDOM, SELDOM_CD, {
            Line("Not today.", C.say, ROLEPLAY),
            Line("digs in like a cornered animal.", C.emote, ROLEPLAY),
            Line("A wounded beast fights hardest.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(33786, "Cyclone", SELDOM, SELDOM_CD, {
            Line("Go for a spin, {target}.", C.say, ROLEPLAY),
            Line("lifts {target} into a howling cyclone.", C.emote, ROLEPLAY),
            Line("The wind has you now, {target}.", C.say, ROLEPLAY),
            Line("Cyclone on {target}", C.smart, CALLOUT),
        })),
        FromTbc(Trigger(22570, "Maim", SOMETIMES, SOMETIMES_CD, {
            Line("Stay down, {target}.", C.say, ROLEPLAY),
            Line("mauls {target} until {targetthey} can't stand.", C.emote, ROLEPLAY),
            Line("/growl", C.game, ROLEPLAY),
        })),
        FromTbc(Trigger(33876, "Mangle (Cat)", OFTEN, OFTEN_CD, {
            Line("tears into {target} with claws and teeth.", C.emote, ROLEPLAY),
            Line("Fresh meat, {target}.", C.say, ROLEPLAY),
            Line("Bleed for the pride.", C.say, ROLEPLAY, For(FERAL)),
        })),
        FromTbc(Trigger(33878, "Mangle (Bear)", OFTEN, OFTEN_CD, {
            Line("/roar", C.game, ROLEPLAY),
            Line("savages {target} with a crushing bite.", C.emote, ROLEPLAY),
            Line("Look at me, {target}. Only me.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(33943, "Flight Form", SOMETIMES, SOMETIMES_CD, {
            Line("Who needs a gryphon?", C.say, ROLEPLAY),
            Line("spreads {their} wings and takes to the sky.", C.emote, ROLEPLAY),
            Line("See you at the top.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(40120, "Swift Flight Form", SOMETIMES, SOMETIMES_CD, {
            Line("Faster than any flight master.", C.say, ROLEPLAY),
            Line("streaks into the sky on swift wings.", C.emote, ROLEPLAY),
            Line("Try to keep up!", C.yell, SOLO),
        })),
        FromTbc(Trigger(33831, "Force of Nature", SELDOM, SELDOM_CD, {
            Line("Rise, little ones. Fight for the forest.", C.say, ROLEPLAY),
            Line("calls three treants up out of the earth.", C.emote, ROLEPLAY),
            Line("The trees have had enough.", C.say, ROLEPLAY, For(BALANCE)),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(50516, "Typhoon", SOMETIMES, SOMETIMES_CD, {
            Line("Away with you!", C.yell, SOLO),
            Line("summons a roaring typhoon that throws everything back.", C.emote, ROLEPLAY),
            Line("The storm answers.", C.say, ROLEPLAY, For(BALANCE)),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(78675, "Solar Beam", SOMETIMES, SOMETIMES_CD, {
            Line("Quiet in the sunlight, {target}.", C.say, ROLEPLAY),
            Line("calls down a beam of sunlight that silences {target}.", C.emote, ROLEPLAY),
            Line("The sun hushes you.", C.say, ROLEPLAY, For(BALANCE)),
        })),
        FromMists(Trigger(106832, "Thrash", OFTEN, OFTEN_CD, {
            Line("thrashes at everything in reach.", C.emote, ROLEPLAY),
            Line("/roar", C.game, ROLEPLAY),
            Line("Bleed, all of you.", C.say, ROLEPLAY, For(FERAL)),
        })),
        FromMists(Trigger(102342, "Ironbark", SELDOM, SELDOM_CD, {
            Line("Bark as hard as iron, {target}.", C.say, ROLEPLAY, OTHER),
            Line("covers {target}'s skin in tough, living bark.", C.emote, ROLEPLAY, OTHER),
            Line("Stand like an oak, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Ironbark on {target}", C.smart, CALLOUT, OTHER),
        })),
        FromMists(Trigger(112071, "Celestial Alignment", SELDOM, SELDOM_CD, {
            Line("Sun and moon, as one!", C.yell, SOLO),
            Line("glows with the light of sun and moon at once.", C.emote, ROLEPLAY),
            Line("The heavens line up for me.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(88747, "Wild Mushroom", SOMETIMES, SOMETIMES_CD, {
            Line("Grow, little mushroom.", C.say, ROLEPLAY),
            Line("plants a glowing mushroom in the ground.", C.emote, ROLEPLAY),
            Line("Don't step on that.", C.say, ROLEPLAY),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Back to the grove.", C.say, ROLEPLAY),
            Line("shakes the leaves out of {their} hair and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("The wild can wait till tomorrow.", C.say, ROLEPLAY),
        }),
    },
}

D.MarkHiding(BC.classDefaults.DRUID, "Prowl")

D.AlsoTbc(BC.classDefaults.DRUID, { Lifebloom = 33763, ["Tree of Life"] = 33891, Lacerate = 33745 })
D.AlsoWrath(BC.classDefaults.DRUID, {
    Berserk = 50334,
    Nourish = 50464,
    ["Savage Roar"] = 52610,
    Starfall = 48505,
    ["Survival Instincts"] = 50322,
    ["Wild Growth"] = 48438,
    Revive = 50763,
})
D.OnWrath(BC.classDefaults.DRUID, {
    ["Feral Charge"] = { name = "Feral Charge - Bear" },
    Swipe = { name = "Swipe (Bear)" },
})

-- Mists of Pandaria Classic: the spells its druid no longer has, and the new names and IDs; its two
-- Mangles are one.
D.OnMists(BC.classDefaults.DRUID, {
    ["Abolish Poison"] = false,
    Bash = false,
    ["Challenging Roar"] = false,
    Claw = false,
    Cower = false,
    ["Cure Poison"] = false,
    ["Demoralizing Roar"] = false,
    ["Dire Bear Form"] = false,
    ["Faerie Fire (Feral)"] = false,
    ["Feral Charge - Bear"] = false,
    ["Gift of the Wild"] = false,
    ["Mangle (Bear)"] = { name = "Mangle", spell = 33876 },
    ["Mangle (Cat)"] = false,
    ["Nature's Swiftness"] = false,
    ["Remove Curse"] = { name = "Remove Corruption", spell = 2782 },
    -- The one Revive that SmartRes2 announces: its library does not know the other clients' IDs.
    Revive = { spell = 50769, unlessLoaded = { "SmartRes2:Chat:singleResOutput" } },
    ["Soothe Animal"] = { name = "Soothe", spell = 2908 },
    ["Swipe (Bear)"] = { name = "Swipe", spell = 779 },
    Thorns = false,
    ["Tree of Life"] = { name = "Incarnation: Tree of Life", spell = 81098 },
    Typhoon = { spell = 61391 },
})

BC.classTrees.DRUID = { balance = BALANCE, ["feral combat"] = FERAL, restoration = RESTORATION }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.DRUID = {
    [BALANCE] = "Interface\\Icons\\Spell_Nature_StarFall",
    [FERAL] = "Interface\\Icons\\Ability_Racial_BearForm",
    [RESTORATION] = "Interface\\Icons\\Spell_Nature_HealingTouch",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it: Feral and
-- Guardian are one tree here), else a spell only that tree's talents give, else the group role (a
-- tank Feral, a healer Restoration; damage could be Balance or Feral).
BC.classSpecTrees.DRUID = { [102] = BALANCE, [103] = FERAL, [104] = FERAL, [105] = RESTORATION }
BC.classTreeSpells.DRUID = {
    [BALANCE] = { 24858, 5570, 16689 }, -- Moonkin Form, Insect Swarm, Nature's Grasp
    [FERAL] = { 16979 }, -- Feral Charge
    [RESTORATION] = { 18562, 17116 }, -- Swiftmend, Nature's Swiftness
}
BC.classTreeRoles.DRUID = { [BC.roles.tank] = FERAL, [BC.roles.healer] = RESTORATION }
-- WoW: Forever's Primal Bite and the bear talent Natural Reaction: a bear tank, in cat form too.
BC.classTankSpells.DRUID = { 407995, 417051 }
-- Feral tanks and hits alike: a bear's tank aura makes it a tank first; out of bear form it deals
-- damage, or heals on a heal in caster form.
BC.classHybridTrees.DRUID = { [FERAL] = true }

-- The druid's spells that heal or bring back: for a feral druid out of bear form they count as a
-- healer's.
local HEALS = {
    ["Healing Touch"] = true,
    ["Rejuvenation"] = true,
    ["Regrowth"] = true,
    ["Swiftmend"] = true,
    ["Tranquility"] = true,
    ["Rebirth"] = true,
    ["Revive"] = true,
    ["Wild Growth"] = true,
    ["Lifebloom"] = true,
    ["Nourish"] = true,
}
for _, trigger in ipairs(BC.classDefaults.DRUID.triggers) do
    trigger.heals = HEALS[trigger.name]
end
