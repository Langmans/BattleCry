local _, ns = ...

-- The paladin's starting set: every trainer spell and talent spell (as Classic has them), the
-- mounts and the Hearthstone. The player changes, removes and adds triggers and lines from here.
-- Spell IDs are any rank's (every rank counts, matched by name); `name` is the English name, for a
-- client that does not know the ID. Every trigger has at least three roleplay lines, so no line
-- comes back too soon. Callouts only where the group needs to know: a cooldown spent on someone, a
-- stun, a rez. What a paladin casts all the time has a low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Skyrim, Comics = D.Trigger, D.Line, D.DadJoke, D.Skyrim, D.Comics
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF, FRIEND, ENEMY = D.OTHER, D.SELF, D.FRIEND, D.ENEMY
local ForeverOnly, ClassicOnly, SoDOnly, FromTbc = D.ForeverOnly, D.ClassicOnly, D.SoDOnly, D.FromTbc
local ForeverAndSoD = D.ForeverAndSoD
local FromWrath, FromMists = D.FromWrath, D.FromMists

-- Talent trees in the client's order.
local HOLY, PROTECTION, RETRIBUTION = 1, 2, 3
local ON = BC.castOn
local For = D.For

-- While a bubble is up: Divine Protection (a full bubble in Classic) or Divine Shield. Durations
-- as Classic has them; a Hearthstone's 10 s cast outlasts most, hence the check at cast start.
local BUBBLED = {
    aura = {
        498, -- Divine Protection rank 1, 6 s
        5573, -- Divine Protection rank 2, 8 s
        642, -- Divine Shield rank 1, 10 s
        1020, -- Divine Shield rank 2, 12 s
    },
}

BC.classDefaults.PALADIN = {
    triggers = {
        -- Healing.
        Trigger(635, "Holy Light", OFTEN, OFTEN_CD, {
            DadJoke(Line("Holy Light: now with zero calories.", C.say, ROLEPLAY)),
            Line("Be healed, {target}.", C.say, ROLEPLAY, OTHER),
            Line("The Light mends what is broken.", C.say, ROLEPLAY),
            Line("bathes {target} in holy light.", C.emote, ROLEPLAY, OTHER),
            Line("calls on the Light to close {their} own wounds.", C.emote, ROLEPLAY, SELF),
            Line("Rest easy, {target}. I have you.", C.say, ROLEPLAY, For(HOLY, ON.other)),
            Line("tends to {target} with patient light.", C.emote, ROLEPLAY, For(HOLY, ON.other)),
            Line("Just a scratch.", C.say, ROLEPLAY, For(PROTECTION, ON.self)),
            Line("Fine. One heal. Then back to it.", C.say, ROLEPLAY, For(RETRIBUTION, ON.self)),
            Line("Patch up, {target}. We are not done.", C.say, ROLEPLAY, For(RETRIBUTION, ON.other)),
            Line("Untouchable, and mending. Take your time.", C.say, ROLEPLAY, BUBBLED),
        }),
        Trigger(19750, "Flash of Light", OFTEN, OFTEN_CD, {
            Line("Quickly now, {target}. The Light is with you.", C.say, ROLEPLAY, OTHER),
            Line("A flash of light, and the pain is gone.", C.say, ROLEPLAY),
            Line("flicks a quick blessing at {target}.", C.emote, ROLEPLAY, OTHER),
            Line("keeps the light flowing to {target} without missing a beat.", C.emote, ROLEPLAY, For(HOLY, ON.other)),
            Line("Still standing.", C.say, ROLEPLAY, For(PROTECTION, ON.self)),
            Line("Light, keep me on my feet. I am not finished.", C.say, ROLEPLAY, For(RETRIBUTION, ON.self)),
        }),
        Trigger(633, "Lay on Hands", SELDOM, SELDOM_CD, {
            DadJoke(Line("I've got you, {target}. Hands down the best spell I have.", C.say, ROLEPLAY)),
            Line("/kneel", C.game, ROLEPLAY),
            Line("Rise, {target}. Your time has not yet come.", C.say, ROLEPLAY, OTHER),
            Line("Not on my watch, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays hands on {themself}. The Light provides.", C.emote, ROLEPLAY, SELF),
            Line("The Light is not done with us yet.", C.say, ROLEPLAY),
            Line("pours every last drop of Light into {target}.", C.emote, ROLEPLAY, For(HOLY, ON.other)),
            Line("Last resort. The Light still answers.", C.say, ROLEPLAY, For(PROTECTION, ON.self)),
            Line("Do not make me do that again, {target}.", C.say, ROLEPLAY, For(RETRIBUTION, ON.other)),
            Line("Lay on Hands on {target}", C.smart, CALLOUT),
        }),
        Trigger(1152, "Purify", SOMETIMES, SOMETIMES_CD, {
            Line("Be cleansed, {target}.", C.say, ROLEPLAY, OTHER),
            Line("No poison, no plague. Not while I stand.", C.say, ROLEPLAY),
            Line("draws the sickness out of {target}.", C.emote, ROLEPLAY, OTHER),
        }),
        D.LightworkRez(D.SmartResRez(Trigger(7328, "Redemption", SELDOM, SELDOM_CD, {
            Skyrim(Line("Hey, {target}. You're finally awake.", C.say, ROLEPLAY)),
            Line("/pray", C.game, ROLEPLAY),
            Line("Return to us, {target}.", C.say, ROLEPLAY),
            Line("The Light is not done with you, {target}.", C.say, ROLEPLAY),
            Line("Up you get, {target}. Walk it off.", C.say, ROLEPLAY),
            Line("The Light does not abandon its own, {target}.", C.say, ROLEPLAY),
            Line("Rezzing {target}", C.smart, CALLOUT),
        }))),
        Trigger(20216, "Divine Favor", SOMETIMES, SOMETIMES_CD, {
            Line("Light, lend me your favor.", C.say, ROLEPLAY),
            Line("bows {their} head as the Light gathers in {their} hands.", C.emote, ROLEPLAY),
            Line("This one will count.", C.say, ROLEPLAY),
        }),
        Trigger(20473, "Holy Shock", OFTEN, OFTEN_CD, {
            Line("The Light strikes like lightning.", C.say, ROLEPLAY),
            Line("snaps a bolt of holy light at {target}.", C.emote, ROLEPLAY),
            Line("Quick as a prayer, {target}.", C.say, ROLEPLAY),
            -- Holy Shock heals a friend and hurts an enemy.
            Line("Light, mend {target}. Now.", C.say, ROLEPLAY, FRIEND),
            Line("sends a jolt of healing light into {target}.", C.emote, ROLEPLAY, FRIEND),
            Line("Taste the Light, {target}!", C.say, ROLEPLAY, ENEMY),
            Line("hurls a crackling bolt of holy light at {target}.", C.emote, ROLEPLAY, ENEMY),
        }),
        Trigger(4987, "Cleanse", OFTEN, OFTEN_CD, {
            Line("Be cleansed, {target}. All of it.", C.say, ROLEPLAY, OTHER),
            Line("washes the taint from {target} with clean light.", C.emote, ROLEPLAY, OTHER),
            Line("Whatever clings to you, let it go.", C.say, ROLEPLAY),
            Line("burns the sickness out of {their} own blood.", C.emote, ROLEPLAY, SELF),
        }),

        -- Seals and Judgement.
        Trigger(20271, "Judgement", OFTEN, 60, {
            DadJoke(Line("I'm not judging you, {target}. Okay, I am.", C.say, ROLEPLAY)),
            Line("/point", C.game, ROLEPLAY),
            Line("By the Light, {target}, you are judged!", C.yell, SOLO),
            Line("The Light has weighed you, {target}. You are found wanting.", C.say, ROLEPLAY),
            Line("Judgement comes for all, {target}.", C.say, ROLEPLAY),
            Line("points at {target}. Judged.", C.emote, ROLEPLAY),
            Line("For the Light, and for Lordaeron!", C.yell, SOLO),
            Line("I will do what must be done, {target}. Even this.", C.say, ROLEPLAY),
            Line("holds the line and passes judgement on {target}.", C.emote, ROLEPLAY, For(PROTECTION)),
            Line("Your sentence is carried out, {target}.", C.say, ROLEPLAY, For(RETRIBUTION)),
            Line("Even mercy has its limits, {target}.", C.say, ROLEPLAY, For(HOLY)),
            Line("You cannot touch me, {target}. I can touch you.", C.say, ROLEPLAY, BUBBLED),
        }),
        -- WoW: Forever's melee strike, the paladin's most cast spell: the lowest chance.
        ForeverOnly(Trigger(679, "Holy Strike", OFTEN, OFTEN_CD, {
            Line("Feel the Light, {target}!", C.say, ROLEPLAY),
            Line("brings down a blow wreathed in holy light on {target}.", C.emote, ROLEPLAY),
            Line("Light, lend weight to my arm.", C.say, ROLEPLAY),
            Line("strikes {target} with a hammer's honest weight.", C.emote, ROLEPLAY),
            Line("Stand down, {target}. This is your last warning.", C.say, ROLEPLAY, For(PROTECTION)),
            Line("Every blow a prayer, {target}.", C.say, ROLEPLAY, For(RETRIBUTION)),
        })),
        Trigger(21084, "Seal of Righteousness", OFTEN, OFTEN_CD, {
            Line("Righteousness, guide my hand.", C.say, ROLEPLAY),
            Line("raises a weapon glowing with steady holy light.", C.emote, ROLEPLAY),
            Line("murmurs a prayer over the blade.", C.emote, ROLEPLAY),
            Line("A paladin's strength is the people behind them.", C.say, ROLEPLAY),
        }),
        Trigger(21082, "Seal of the Crusader", OFTEN, OFTEN_CD, {
            Line("/forthe{faction}", C.game, ROLEPLAY),
            Line("For the crusade!", C.say, ROLEPLAY),
            Line("For the {faction}!", C.yell, SOLO),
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
        Trigger(20166, "Seal of Wisdom", OFTEN, OFTEN_CD, {
            Line("Wisdom in every blow.", C.say, ROLEPLAY),
            Line("seals the blade with quiet wisdom.", C.emote, ROLEPLAY),
            Line("Strike, and be renewed.", C.say, ROLEPLAY),
        }),

        -- Combat.
        Trigger(853, "Hammer of Justice", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Stop, {target}. Hammer time.", C.say, ROLEPLAY)),
            Line("/threaten", C.game, ROLEPLAY),
            Line("Hold still, {target}.", C.say, ROLEPLAY),
            Line("brings the hammer down on {target}.", C.emote, ROLEPLAY),
            Line("Justice is swift, {target}.", C.say, ROLEPLAY),
            Line("Stunned {target}", C.smart, CALLOUT),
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
            Line("/shoo", C.game, ROLEPLAY),
            Line("Flee, {target}. Flee from the Light.", C.say, ROLEPLAY),
            Line("raises a holy symbol at {target}.", C.emote, ROLEPLAY),
            Line("The dead do not belong here.", C.say, ROLEPLAY),
            Line("Turned {target}", C.smart, CALLOUT),
        }),
        Trigger(26573, "Consecration", OFTEN, OFTEN_CD, {
            D.Meme(Line("Many whelps! Handle it!", C.yell, SOLO)),
            Line("This ground is hallowed.", C.say, ROLEPLAY),
            Line("drives the Light into the ground underfoot.", C.emote, ROLEPLAY),
            Line("Stand on holy ground, if you dare.", C.say, ROLEPLAY),
            Line("Even a healer can set the ground alight.", C.say, ROLEPLAY, For(HOLY)),
            Line("Stay on the holy ground. All of you.", C.say, ROLEPLAY, For(PROTECTION)),
            Line("Burn.", C.say, ROLEPLAY, For(RETRIBUTION)),
        }),
        Trigger(25780, "Righteous Fury", SOMETIMES, 120, {
            Line("/roar", C.game, ROLEPLAY),
            Line("Come at me. All of you.", C.say, ROLEPLAY),
            Line("blazes with righteous fury.", C.emote, ROLEPLAY),
            Line("Face me, not them!", C.say, ROLEPLAY),
        }),
        Trigger(5502, "Sense Undead", SOMETIMES, 120, {
            Line("I feel the dead nearby.", C.say, ROLEPLAY),
            Line("sniffs the air. Something rotten walks here.", C.emote, ROLEPLAY),
            Line("The Light shows me where they hide.", C.say, ROLEPLAY),
        }),
        Trigger(24275, "Hammer of Wrath", SOMETIMES, SOMETIMES_CD, {
            Line("Your end has come, {target}.", C.say, ROLEPLAY),
            Line("hurls a hammer of pure wrath at {target}.", C.emote, ROLEPLAY),
            Line("Fall, {target}!", C.yell, SOLO),
            Line("It is finished, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2812, "Holy Wrath", SOMETIMES, SOMETIMES_CD, {
            Line("Feel the wrath of the Light!", C.yell, SOLO),
            Line("Unclean things, burn!", C.say, ROLEPLAY),
            Line("lets holy wrath roll out like thunder.", C.emote, ROLEPLAY),
        }),
        Trigger(20066, "Repentance", SOMETIMES, SOMETIMES_CD, {
            Line("Repent, {target}.", C.say, ROLEPLAY),
            Line("Kneel and think on what you have done, {target}.", C.say, ROLEPLAY),
            Line("brings {target} to {targettheir} knees in quiet repentance.", C.emote, ROLEPLAY),
            Line("Repentance on {target}", C.smart, CALLOUT),
        }),

        -- Protection.
        Trigger(498, "Divine Protection", 50, 60, {
            DadJoke(Line("Protection? Divine. Thanks for asking.", C.say, ROLEPLAY)),
            Line("/flex", C.game, ROLEPLAY),
            Line("The Light shields me!", C.say, ROLEPLAY),
            Line("is wrapped in a shimmer of holy light.", C.emote, ROLEPLAY),
            Line("steadies {themself} behind a veil of Light.", C.emote, ROLEPLAY),
        }),
        Trigger(642, "Divine Shield", SELDOM, SELDOM_CD, {
            DadJoke(Line("I'm in my bubble era.", C.say, ROLEPLAY)),
            DadJoke(Line("Can't touch this. No, really, you can't.", C.say, ROLEPLAY)),
            Line("/dance", C.game, ROLEPLAY),
            Line("is wrapped in a golden bubble. Not today.", C.emote, ROLEPLAY),
            Line("You cannot touch me.", C.say, ROLEPLAY),
            Line("Can't touch this.", C.say, ROLEPLAY),
            Line("hums a familiar bassline inside the bubble.", C.emote, ROLEPLAY),
            Line("glows with holy light, untouchable.", C.emote, ROLEPLAY),
            Line("The Light will not let me fall here.", C.say, ROLEPLAY),
            Line("I cannot heal you if I fall. Hold on.", C.say, ROLEPLAY, For(HOLY)),
            Line("...that was a mistake, wasn't it.", C.say, ROLEPLAY, For(PROTECTION)),
            Line("Bubble up. The hearthstone is already warm.", C.say, ROLEPLAY, For(RETRIBUTION)),
            Line("Divine Shield up", C.smart, CALLOUT),
        }),
        Trigger(1022, "Blessing of Protection", SELDOM, SELDOM_CD, {
            Line("Under my protection, {target}.", C.say, ROLEPLAY, OTHER),
            Line("No blade will touch you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("They can't touch this, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a shield of Light.", C.emote, ROLEPLAY, OTHER),
            Line("BoP on {target}", C.smart, CALLOUT, OTHER),
        }),
        Trigger(1044, "Blessing of Freedom", SOMETIMES, SOMETIMES_CD, {
            Line("Go, {target}. Nothing holds you now.", C.say, ROLEPLAY, OTHER),
            Line("breaks the chains on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("No snare can hold the faithful.", C.say, ROLEPLAY),
            Line("Freedom on {target}", C.smart, CALLOUT),
        }),
        Trigger(19752, "Divine Intervention", SELDOM, SELDOM_CD, {
            Line("/salute", C.game, ROLEPLAY),
            Line("Go with the Light, {target}. I will hold here.", C.say, ROLEPLAY),
            Line("gives {their} life to the Light so {target} may live.", C.emote, ROLEPLAY),
            Line("Remember me, {target}.", C.say, ROLEPLAY),
            Line("Divine Intervention on {target}, rez me after", C.smart, CALLOUT),
        }),
        Trigger(20925, "Holy Shield", OFTEN, OFTEN_CD, {
            Line("Break yourselves on this shield.", C.say, ROLEPLAY),
            Line("raises a shield blazing with holy light.", C.emote, ROLEPLAY),
            Line("The Light is my wall.", C.say, ROLEPLAY),
        }),
        Trigger(6940, "Blessing of Sacrifice", SELDOM, SELDOM_CD, {
            Line("Your pain is mine, {target}.", C.say, ROLEPLAY, OTHER),
            Line("takes {target}'s wounds upon {themself}.", C.emote, ROLEPLAY, OTHER),
            Line("Lean on me, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Sacrifice on {target}", C.smart, CALLOUT, OTHER),
        }),

        -- Blessings.
        Trigger(19740, "Blessing of Might", OFTEN, 120, {
            DadJoke(Line("I'd tell you a joke about Might, but it might not land.", C.say, ROLEPLAY)),
            Line("/flex", C.game, ROLEPLAY),
            Line("Strength to your arm, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with might.", C.emote, ROLEPLAY, OTHER),
            Line("Hit them hard, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {their} own arm. Time to work.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(19742, "Blessing of Wisdom", OFTEN, 120, {
            Line("May the Light keep your mind clear, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with wisdom.", C.emote, ROLEPLAY, OTHER),
            Line("Think well, act well, {target}.", C.say, ROLEPLAY, OTHER),
            Line("takes a moment to pray for clarity.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(20217, "Blessing of Kings", OFTEN, 120, {
            Line("/bow", C.game, ROLEPLAY),
            Line("Stand tall, {target}. The kings of old are with you.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} in the name of the kings.", C.emote, ROLEPLAY, OTHER),
            Line("For the kings, {target}.", C.say, ROLEPLAY, OTHER),
        }),
        -- WoW: Forever's live client has neither Salvation nor Blessing of Light.
        ClassicOnly(Trigger(1038, "Blessing of Salvation", OFTEN, 120, {
            Line("Easy now, {target}. Let them look elsewhere.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a quiet calm.", C.emote, ROLEPLAY, OTHER),
            Line("Fewer eyes on you, {target}.", C.say, ROLEPLAY, OTHER),
        })),
        ClassicOnly(Trigger(20911, "Blessing of Sanctuary", OFTEN, 120, {
            Line("Find sanctuary in the Light, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with sanctuary.", C.emote, ROLEPLAY, OTHER),
            Line("Let their blows break on you, {target}.", C.say, ROLEPLAY, OTHER),
        })),
        ClassicOnly(Trigger(19977, "Blessing of Light", OFTEN, 120, {
            Line("May the Light find you easily, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with light.", C.emote, ROLEPLAY, OTHER),
            Line("Let every heal land true on you, {target}.", C.say, ROLEPLAY, OTHER),
        })),
        Trigger(25782, "Greater Blessing of Might", OFTEN, 300, {
            Line("Strength to all of you!", C.say, ROLEPLAY),
            Line("raises a hand and blesses a whole company with might.", C.emote, ROLEPLAY),
            Line("Might for everyone. Use it well.", C.say, ROLEPLAY),
        }),
        Trigger(25894, "Greater Blessing of Wisdom", OFTEN, 300, {
            Line("Clear minds, all of you.", C.say, ROLEPLAY),
            Line("blesses a whole company with wisdom.", C.emote, ROLEPLAY),
            Line("Wisdom for every caster here.", C.say, ROLEPLAY),
        }),
        Trigger(25898, "Greater Blessing of Kings", OFTEN, 300, {
            Line("Stand tall, every one of you.", C.say, ROLEPLAY),
            Line("blesses a whole company in the name of the kings.", C.emote, ROLEPLAY),
            Line("The kings of old march with us.", C.say, ROLEPLAY),
        }),
        ClassicOnly(Trigger(25895, "Greater Blessing of Salvation", OFTEN, 300, {
            Line("Quiet now, all of you.", C.say, ROLEPLAY),
            Line("wraps a whole company in calm.", C.emote, ROLEPLAY),
            Line("Let the tank keep their eyes.", C.say, ROLEPLAY),
        })),
        ClassicOnly(Trigger(25890, "Greater Blessing of Light", OFTEN, 300, {
            Line("Light for every one of you.", C.say, ROLEPLAY),
            Line("blesses a whole company with light.", C.emote, ROLEPLAY),
            Line("Healers, they are ready for you.", C.say, ROLEPLAY),
        })),
        ClassicOnly(Trigger(25899, "Greater Blessing of Sanctuary", OFTEN, 300, {
            Line("Sanctuary for all of you.", C.say, ROLEPLAY),
            Line("blesses a whole company with sanctuary.", C.emote, ROLEPLAY),
            Line("Let them break on all of us.", C.say, ROLEPLAY),
        })),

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
            Line("holds back the dark around {them}.", C.emote, ROLEPLAY),
            Line("Stay close. The dark is cold.", C.say, ROLEPLAY),
        }),
        Trigger(19888, "Frost Resistance Aura", 50, 60, {
            Line("The cold will not bite us.", C.say, ROLEPLAY),
            Line("glows with a warmth that holds back the frost.", C.emote, ROLEPLAY),
            Line("Keep your hands warm, friends.", C.say, ROLEPLAY),
        }),
        Trigger(19891, "Fire Resistance Aura", 50, 60, {
            Line("The flames will not take us.", C.say, ROLEPLAY),
            Line("glows with a cool light against the heat.", C.emote, ROLEPLAY),
            Line("Walk through the fire. I have you.", C.say, ROLEPLAY),
        }),
        ClassicOnly(Trigger(20218, "Sanctity Aura", 50, 60, {
            Line("Holy ground walks with me.", C.say, ROLEPLAY),
            Line("radiates a fierce, sanctified light.", C.emote, ROLEPLAY),
            Line("Strike with the Light behind you.", C.say, ROLEPLAY),
        })),

        -- Away.
        Trigger(13819, "Summon Warhorse", SOMETIMES, 300, {
            Line("To me, old friend.", C.say, ROLEPLAY),
            Line("whistles, and a warhorse answers.", C.emote, ROLEPLAY),
            Line("Ride with me. The road is long.", C.say, ROLEPLAY),
        }),
        Trigger(23214, "Summon Charger", SOMETIMES, 300, {
            Line("Rise, noble charger.", C.say, ROLEPLAY),
            Line("calls a charger wreathed in holy light.", C.emote, ROLEPLAY),
            Line("We ride for the Light.", C.say, ROLEPLAY),
        }),
        -- WoW: Forever's own.
        ForeverOnly(Trigger(1311649, "Seal of Fury", SOMETIMES, SOMETIMES_CD, {
            Line("Fury of the Light, fill my blade.", C.say, ROLEPLAY),
            Line("seals {their} weapon with righteous fury.", C.emote, ROLEPLAY),
            Line("Shield up, blade bright.", C.say, ROLEPLAY, For(PROTECTION)),
        })),
        ForeverOnly(Trigger(1310994, "Swift Judgement", SOMETIMES, SOMETIMES_CD, {
            Line("Judged twice, {target}.", C.say, ROLEPLAY),
            Line("judges again before the first verdict has cooled.", C.emote, ROLEPLAY),
            Line("The Light does not wait.", C.say, ROLEPLAY),
        })),
        ForeverOnly(Trigger(1310911, "Light's Vigil", SOMETIMES, SOMETIMES_CD, {
            Line("I'll keep watch over you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("sets a vigil of light over {target} and {targettheir} friends.", C.emote, ROLEPLAY, OTHER),
            Line("The Light keeps vigil.", C.say, ROLEPLAY, For(HOLY)),
        })),
        ForeverOnly(Trigger(1311015, "Templar's Bulwark", SELDOM, SELDOM_CD, {
            Line("A templar does not break.", C.say, ROLEPLAY),
            Line("raises a bulwark of holy light around {themself}.", C.emote, ROLEPLAY),
            Line("Hit me all you like.", C.say, ROLEPLAY, For(PROTECTION)),
        })),
        ForeverOnly(Trigger(1310897, "Voice of Truth", SELDOM, SELDOM_CD, {
            Line("You cannot silence the truth.", C.say, ROLEPLAY),
            Line("speaks with a voice no spell can stop.", C.emote, ROLEPLAY),
            Line("I will be heard.", C.yell, SOLO),
        })),

        -- The Season of Discovery's runes, those cast by hand. Callouts where the group needs to
        -- know: Beacon of Light, Hand of Sacrifice and Aura Mastery.
        SoDOnly(Trigger(407676, "Crusader Strike", OFTEN, OFTEN_CD, {
            Line("For the Light, {target}!", C.say, ROLEPLAY),
            Line("strikes {target} with a crusader's conviction.", C.emote, ROLEPLAY),
            Line("Every strike a prayer.", C.say, ROLEPLAY),
            Line("Hold still, {target}. This is for your own good.", C.say, ROLEPLAY, For(RETRIBUTION)),
        })),
        SoDOnly(Trigger(407778, "Divine Storm", SOMETIMES, SOMETIMES_CD, {
            Line("Light, sweep them away!", C.yell, SOLO),
            Line("spins with a blade wreathed in holy light.", C.emote, ROLEPLAY),
            Line("The storm heals my friends and judges my foes.", C.say, ROLEPLAY),
        })),
        -- WoW: Forever teaches the rune's spell, the same ID.
        ForeverAndSoD(Trigger(407632, "Hammer of the Righteous", OFTEN, OFTEN_CD, {
            DadJoke(Line("Hammer time, {target}.", C.say, ROLEPLAY)),
            Line("brings the hammer down on {target} and everyone near.", C.emote, ROLEPLAY),
            Line("Stand together, fall together.", C.say, ROLEPLAY),
            Line("The righteous do not yield.", C.say, ROLEPLAY, For(PROTECTION)),
        })),
        SoDOnly(Trigger(407669, "Avenger's Shield", SOMETIMES, SOMETIMES_CD, {
            Comics(Line("I can do this all day, {target}.", C.say, ROLEPLAY)),
            Line("hurls {their} shield at {target}, and it bounces on.", C.emote, ROLEPLAY),
            Line("Catch, {target}!", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(440658, "Shield of Righteousness", OFTEN, OFTEN_CD, {
            Line("Meet my shield, {target}.", C.say, ROLEPLAY),
            Line("slams {target} with a shield blazing with light.", C.emote, ROLEPLAY),
            Line("The best defence is a shield to the face.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(407631, "Hand of Reckoning", SOMETIMES, SOMETIMES_CD, {
            Line("/taunt", C.game, ROLEPLAY),
            Line("Face me, {target}.", C.say, ROLEPLAY),
            Line("points at {target}. Your reckoning is with me.", C.emote, ROLEPLAY),
        })),
        SoDOnly(Trigger(425609, "Rebuke", SOMETIMES, SOMETIMES_CD, {
            Line("Silence, {target}.", C.say, ROLEPLAY),
            Line("cuts {target}'s words short with a sharp rebuke.", C.emote, ROLEPLAY),
            Line("Not on my watch, {target}.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(412018, "Sacred Shield", OFTEN, OFTEN_CD, {
            Line("The Light shields you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("raises a ward of holy light around {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Let it take the blow for you.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(407613, "Beacon of Light", SOMETIMES, SOMETIMES_CD, {
            Line("You shine for all of us, {target}.", C.say, ROLEPLAY, OTHER),
            Line("sets a beacon of light over {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Every heal of mine finds you too, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Beacon on {target}", C.smart, CALLOUT, OTHER),
        })),
        SoDOnly(Trigger(462853, "Hand of Sacrifice", SELDOM, SELDOM_CD, {
            Line("Your pain is mine, {target}.", C.say, ROLEPLAY, OTHER),
            Line("takes part of {target}'s suffering on {their} own shoulders.", C.emote, ROLEPLAY, OTHER),
            Line("Lean on me, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Hand of Sacrifice on {target}", C.smart, CALLOUT, OTHER),
        })),
        SoDOnly(Trigger(407624, "Aura Mastery", SELDOM, SELDOM_CD, {
            Line("Stand in the Light, all of you!", C.yell, SOLO),
            Line("lets {their} aura blaze over the whole group.", C.emote, ROLEPLAY),
            Line("Hold on. The Light holds us.", C.say, ROLEPLAY),
            Line("Aura Mastery up", C.smart, CALLOUT),
        })),

        -- Burning Crusade Classic's own. Seal of Vengeance is the Alliance's, Seal of Blood the Horde's.
        FromTbc(Trigger(31884, "Avenging Wrath", SELDOM, SELDOM_CD, {
            Line("By the Light, I will have vengeance!", C.yell, SOLO),
            Line("unfurls wings of blazing light.", C.emote, ROLEPLAY),
            Line("The Light's wrath walks with me.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(31789, "Righteous Defense", SOMETIMES, SOMETIMES_CD, {
            Line("Leave {target} be. Face me.", C.say, ROLEPLAY, OTHER),
            Line("steps up to shield {target} and pulls every eye.", C.emote, ROLEPLAY, OTHER),
            Line("You'll have to go through me.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(31801, "Seal of Vengeance", OFTEN, OFTEN_CD, {
            Line("Vengeance, fill my blade.", C.say, ROLEPLAY),
            Line("seals {their} weapon with holy vengeance.", C.emote, ROLEPLAY),
            Line("Every blow will be remembered.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(31892, "Seal of Blood", OFTEN, OFTEN_CD, {
            Line("Blood for the Light.", C.say, ROLEPLAY),
            Line("seals {their} weapon in crimson light.", C.emote, ROLEPLAY),
            Line("It costs me too. Worth it.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(32223, "Crusader Aura", SOMETIMES, SOMETIMES_CD, {
            Line("Ride on, all of you.", C.say, ROLEPLAY),
            Line("radiates a light that quickens every step.", C.emote, ROLEPLAY),
            Line("The road is faster in the Light.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(31842, "Divine Illumination", SELDOM, SELDOM_CD, {
            Line("The Light pours through me.", C.say, ROLEPLAY),
            Line("glows with an inner light that costs nothing.", C.emote, ROLEPLAY),
            Line("Heals for everyone. On the house.", C.say, ROLEPLAY, For(HOLY)),
        })),
        FromTbc(Trigger(10326, "Turn Evil", SOMETIMES, SOMETIMES_CD, {
            Line("Begone, foul thing!", C.yell, SOLO),
            Line("turns the Light on {target} until it flees.", C.emote, ROLEPLAY),
            Line("Back to the dark, {target}.", C.say, ROLEPLAY),
            Line("Turning {target}", C.smart, CALLOUT),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(54428, "Divine Plea", SOMETIMES, SOMETIMES_CD, {
            Line("Light, a little more. Please.", C.say, ROLEPLAY),
            Line("bows {their} head and asks the Light for strength.", C.emote, ROLEPLAY),
            Line("/pray", C.game, ROLEPLAY),
        })),
        FromWrath(Trigger(64205, "Divine Sacrifice", SELDOM, SELDOM_CD, {
            Line("Your pain is mine, all of you.", C.say, ROLEPLAY),
            Line("takes the group's wounds on {their} own shoulders.", C.emote, ROLEPLAY),
            Line("Hold on. I've got this.", C.say, ROLEPLAY),
            Line("Divine Sacrifice up", C.smart, CALLOUT),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(85256, "Templar's Verdict", OFTEN, OFTEN_CD, {
            Line("The verdict is in, {target}.", C.say, ROLEPLAY),
            Line("brings a judging blow down on {target}.", C.emote, ROLEPLAY),
            Line("Guilty, {target}.", C.say, ROLEPLAY, For(RETRIBUTION)),
        })),
        FromMists(Trigger(85222, "Light of Dawn", SOMETIMES, SOMETIMES_CD, {
            Line("Dawn breaks for all of you.", C.say, ROLEPLAY),
            Line("sends a wave of morning light over the group.", C.emote, ROLEPLAY),
            Line("Rise with the sun.", C.say, ROLEPLAY, For(HOLY)),
        })),
        FromMists(Trigger(82327, "Holy Radiance", OFTEN, OFTEN_CD, {
            Line("Shine, {target}. Shine on all of us.", C.say, ROLEPLAY, OTHER),
            Line("bathes {target} and everyone near in radiant light.", C.emote, ROLEPLAY),
            Line("The Light spills over.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(86669, "Guardian of Ancient Kings", SELDOM, SELDOM_CD, {
            Line("Kings of old, stand with me!", C.yell, SOLO),
            Line("calls a guardian of the ancient kings to {their} side.", C.emote, ROLEPLAY),
            Line("The old kings have not forgotten us.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(31850, "Ardent Defender", SELDOM, SELDOM_CD, {
            Line("I will not fall.", C.say, ROLEPLAY),
            Line("braces behind {their} shield as the Light holds {them} up.", C.emote, ROLEPLAY),
            Line("Not today.", C.say, ROLEPLAY, For(PROTECTION)),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time to go home. The Light will keep.", C.say, ROLEPLAY),
            D.Races(Line("The Light and a cold ale. Ironforge has both.", C.say, ROLEPLAY), BC.races.Dwarf),
            Line("rubs the hearthstone and thinks of a warm hearth.", C.emote, ROLEPLAY),
            Line("A strategic retreat. The Light understands.", C.say, SOLO),
            Line("Home, then. The Order can spare me for one night.", C.say, ROLEPLAY),
            Line("Bubble, then home. The oldest trick in the Order.", C.say, SOLO, BUBBLED),
            Line("glows golden and calmly reaches for the hearthstone.", C.emote, ROLEPLAY, BUBBLED),
            Line("This is not running. This is a holy tactical withdrawal.", C.say, ROLEPLAY, BUBBLED),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.PALADIN, { ["Crusader Strike"] = 35395, ["Avenger's Shield"] = 31935 })

D.AlsoWrath(BC.classDefaults.PALADIN, {
    ["Aura Mastery"] = 31821,
    ["Beacon of Light"] = 53563,
    ["Divine Storm"] = 53385,
    ["Hammer of the Righteous"] = 53595,
    ["Hand of Reckoning"] = 62124,
    ["Sacred Shield"] = 53601,
    ["Shield of Righteousness"] = 53600,
})
-- Wrath turned the single blessings into Hands, split Judgement in three (Light keeps its ID) and
-- dropped the rest.
D.OnWrath(BC.classDefaults.PALADIN, {
    ["Blessing of Freedom"] = { name = "Hand of Freedom" },
    ["Blessing of Protection"] = { name = "Hand of Protection" },
    ["Blessing of Sacrifice"] = { name = "Hand of Sacrifice" },
    ["Blessing of Salvation"] = { name = "Hand of Salvation" },
    Judgement = { name = "Judgement of Light" },
    ["Summon Warhorse"] = { name = "Warhorse" },
    ["Summon Charger"] = { name = "Charger" },
    ["Blessing of Light"] = false,
    ["Greater Blessing of Light"] = false,
    ["Greater Blessing of Salvation"] = false,
    ["Sanctity Aura"] = false,
    ["Seal of the Crusader"] = false,
    ["Turn Undead"] = false,
})

-- Mists of Pandaria Classic: the spells its paladin no longer has, and the new names and IDs. Its
-- 20925 is Sacred Shield, no longer Holy Shield.
D.OnMists(BC.classDefaults.PALADIN, {
    ["Aura Mastery"] = { name = "Devotion Aura", spell = 31821 },
    ["Blessing of Sanctuary"] = false,
    ["Blessing of Wisdom"] = false,
    Charger = { name = "Summon Charger", spell = 23214 },
    ["Concentration Aura"] = false,
    ["Crusader Aura"] = false,
    ["Devotion Aura"] = false,
    ["Divine Favor"] = { spell = 31842 },
    ["Divine Illumination"] = false,
    ["Divine Intervention"] = false,
    ["Divine Sacrifice"] = false,
    ["Fire Resistance Aura"] = false,
    ["Frost Resistance Aura"] = false,
    ["Greater Blessing of Kings"] = false,
    ["Greater Blessing of Might"] = false,
    ["Greater Blessing of Sanctuary"] = false,
    ["Greater Blessing of Wisdom"] = false,
    ["Hand of Reckoning"] = { name = "Reckoning", spell = 62124 },
    ["Holy Shield"] = false,
    ["Holy Wrath"] = { spell = 55110 },
    ["Judgement of Light"] = { name = "Judgment", spell = 20271 },
    Purify = false,
    ["Retribution Aura"] = false,
    ["Sacred Shield"] = { spell = 20925 },
    ["Seal of Blood"] = { spell = 58246 },
    ["Seal of Command"] = { spell = 105361 },
    ["Seal of Light"] = { name = "Seal of Insight", spell = 20165 },
    ["Seal of Righteousness"] = { spell = 20154 },
    ["Seal of Vengeance"] = { name = "Seal of Truth", spell = 31801 },
    ["Seal of Wisdom"] = false,
    ["Sense Undead"] = false,
    ["Shadow Resistance Aura"] = false,
    ["Shield of Righteousness"] = { name = "Shield of the Righteous", spell = 53600 },
    Warhorse = { name = "Summon Warhorse", spell = 13819 },
})

BC.classTrees.PALADIN = { holy = HOLY, protection = PROTECTION, retribution = RETRIBUTION }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.PALADIN = {
    [HOLY] = "Interface\\Icons\\Spell_Holy_HolyBolt",
    [PROTECTION] = "Interface\\Icons\\Spell_Holy_DevotionAura",
    [RETRIBUTION] = "Interface\\Icons\\Spell_Holy_AuraOfLight",
}

-- The automatic tree: the game's chosen specialization (its ID as retail and LibSpecialization
-- number it; a starter spec is not here), else a spell only that tree's talents give, else the
-- group role.
BC.classSpecTrees.PALADIN = { [65] = HOLY, [66] = PROTECTION, [70] = RETRIBUTION }
BC.classTreeSpells.PALADIN = {
    [HOLY] = { 20473, 1310911 }, -- Holy Shock; WoW: Forever's Light's Vigil
    [PROTECTION] = { 20925, 1311015 }, -- Holy Shield; WoW: Forever's Templar's Bulwark
    [RETRIBUTION] = { 20375 }, -- Seal of Command
}
BC.classTreeRoles.PALADIN = {
    [BC.roles.healer] = HOLY,
    [BC.roles.tank] = PROTECTION,
    [BC.roles.damager] = RETRIBUTION,
}
