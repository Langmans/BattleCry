local _, ns = ...

-- The hunter's starting set: every trainer spell and talent spell (as Classic has them) and the
-- Hearthstone; Feed Pet only without Huntsworn or FeedPetEmotes, which speak for it; not Auto Shot
-- and the tracking spells, cast too often to say anything. Spell IDs are any rank's (every rank counts,
-- matched by name). Every trigger has at least three roleplay lines. Callouts only where the group
-- needs to know: crowd control (a trap, a sting, a scatter, a scare) and a tranquilizing shot.
-- What a hunter casts all the time (shots, stings, aspects) has a low chance. A pet spell's
-- {target} is the pet.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Skyrim = D.Trigger, D.Line, D.DadJoke, D.Skyrim
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local For, ByPet = D.For, D.ByPet
local ForeverOnly, ClassicOnly, SoDOnly, ByClient = D.ForeverOnly, D.ClassicOnly, D.SoDOnly, D.ByClient
local FromTbc, FromWrath, FromMists, OTHER = D.FromTbc, D.FromWrath, D.FromMists, D.OTHER
-- Too long for one line of the set below.
local ARROW_TO_THE_KNEE = "You used to be an adventurer, {target}? Then you took an arrow to the knee."

-- Talent trees in the client's order.
local BEAST_MASTERY, MARKSMANSHIP, SURVIVAL = 1, 2, 3

-- Feed Pet speaks only while neither Huntsworn's Feed Emotes module is on (off by default) nor
-- FeedPetEmotes is loaded: both have feed emotes of their own.
local FeedPet = Trigger(6991, "Feed Pet", SOMETIMES, SOMETIMES_CD, {
    Line("Eat up, {pet}. You earned it.", C.say, ROLEPLAY),
    Line("Dinner time, {target}.", C.say, ROLEPLAY),
    Line("tosses {target} a treat from the pack.", C.emote, ROLEPLAY),
    Line("Eat up, {target}. Long day tomorrow.", C.say, ROLEPLAY),
    Line("watches {target} wolf it down.", C.emote, ROLEPLAY),
})
FeedPet.unlessLoaded = { "Huntsworn:FeedEmotes", "FeedPetEmotes" }

BC.classDefaults.HUNTER = {
    triggers = {
        -- Shots.
        Trigger(1130, "Hunter's Mark", OFTEN, OFTEN_CD, {
            DadJoke(Line("On your mark, {target}. Get set. Oh, you're already marked.", C.say, ROLEPLAY)),
            Line("marks {target} for the hunt.", C.emote, ROLEPLAY),
            Line("You are prey now, {target}.", C.say, ROLEPLAY),
            Line("Nowhere to hide, {target}.", C.say, ROLEPLAY),
            Line("/openfire", C.game, ROLEPLAY),
            Line("narrows {their} eyes at {target}. Marked.", C.emote, ROLEPLAY, For(MARKSMANSHIP)),
        }),
        Trigger(3044, "Arcane Shot", OFTEN, OFTEN_CD, {
            DadJoke(Line("Arcane Shot. Because regular arrows were too mainstream.", C.say, ROLEPLAY)),
            Line("looses an arrow crackling with arcane light at {target}.", C.emote, ROLEPLAY),
            Line("A little something extra on this one.", C.say, ROLEPLAY),
            Line("Quick shot, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(5116, "Concussive Shot", SOMETIMES, SOMETIMES_CD, {
            Skyrim(Line(ARROW_TO_THE_KNEE, C.say, ROLEPLAY)),
            Line("Slow down, {target}.", C.say, ROLEPLAY),
            Line("puts an arrow in {target}'s leg. That will slow {targetthem}.", C.emote, ROLEPLAY),
            Line("You are not running anywhere, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2643, "Multi-Shot", OFTEN, OFTEN_CD, {
            Line("nocks three arrows at once.", C.emote, ROLEPLAY),
            Line("One for each of you.", C.say, ROLEPLAY),
            Line("fans a volley of arrows across the pack.", C.emote, ROLEPLAY),
        }),
        Trigger(19434, "Aimed Shot", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("I'm a big fan of arrows. They always get to the point.", C.say, ROLEPLAY)),
            Line("draws the bowstring all the way back and holds {their} breath.", C.emote, ROLEPLAY),
            Line("Steady... steady...", C.say, ROLEPLAY),
            Line("One shot. One kill, {target}.", C.say, ROLEPLAY),
            Line("lets out a slow breath and releases.", C.emote, ROLEPLAY, For(MARKSMANSHIP)),
        }),
        Trigger(1510, "Volley", SOMETIMES, SOMETIMES_CD, {
            Line("Rain of arrows!", C.yell, SOLO),
            Line("darkens the sky with arrows.", C.emote, ROLEPLAY),
            Line("Look up.", C.say, ROLEPLAY),
        }),
        Trigger(3045, "Rapid Fire", SELDOM, SELDOM_CD, {
            Line("fires faster than the eye can follow.", C.emote, ROLEPLAY),
            Line("Now we hurry.", C.say, ROLEPLAY),
            Line("Keep them coming!", C.yell, SOLO),
        }),
        Trigger(20736, "Distracting Shot", SOMETIMES, SOMETIMES_CD, {
            Line("Over here, {target}!", C.yell, SOLO),
            Line("Eyes on me, {target}.", C.say, ROLEPLAY),
            Line("whistles sharply at {target}.", C.emote, ROLEPLAY),
        }),
        Trigger(19503, "Scatter Shot", SELDOM, SELDOM_CD, {
            Line("Not so close, {target}.", C.say, ROLEPLAY),
            Line("knocks {target} senseless with a blunt arrow.", C.emote, ROLEPLAY),
            Line("Take a moment, {target}.", C.say, ROLEPLAY),
            Line("Scattered {target}", C.smart, CALLOUT),
        }),
        Trigger(19801, "Tranquilizing Shot", SELDOM, SELDOM_CD, {
            Line("Calm down, {target}.", C.say, ROLEPLAY),
            Line("puts {target} to rights with a soothing dart.", C.emote, ROLEPLAY),
            Line("Easy now, big one.", C.say, ROLEPLAY),
            Line("Tranq on {target}", C.smart, CALLOUT),
        }),
        Trigger(1543, "Flare", SOMETIMES, SOMETIMES_CD, {
            Line("fires a flare into the sky.", C.emote, ROLEPLAY),
            Line("Nothing hides from me.", C.say, ROLEPLAY),
            Line("Come out, come out.", C.say, ROLEPLAY),
        }),

        -- Stings.
        Trigger(1978, "Serpent Sting", OFTEN, OFTEN_CD, {
            Line("Feel the venom, {target}.", C.say, ROLEPLAY),
            Line("dips an arrowhead in serpent venom.", C.emote, ROLEPLAY),
            Line("It will not be quick, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(3043, "Scorpid Sting", OFTEN, OFTEN_CD, {
            Line("Your aim will fail you, {target}.", C.say, ROLEPLAY),
            Line("stings {target} with scorpid venom.", C.emote, ROLEPLAY),
            Line("Shaky hands, {target}?", C.say, ROLEPLAY),
        }),
        Trigger(3034, "Viper Sting", SOMETIMES, SOMETIMES_CD, {
            Line("No more spells for you, {target}.", C.say, ROLEPLAY),
            Line("drains {target}'s mana with a viper's bite.", C.emote, ROLEPLAY),
            Line("Casters. Always casters.", C.say, ROLEPLAY),
        }),
        ClassicOnly(Trigger(19386, "Wyvern Sting", SELDOM, SELDOM_CD, {
            Line("Sleep, {target}.", C.say, ROLEPLAY),
            Line("puts {target} to sleep with wyvern venom.", C.emote, ROLEPLAY),
            Line("Sweet dreams, {target}.", C.say, ROLEPLAY),
            Line("Sleeping {target}", C.smart, CALLOUT),
        })),

        -- Melee.
        Trigger(2973, "Raptor Strike", OFTEN, OFTEN_CD, {
            Line("Too close, {target}.", C.say, ROLEPLAY),
            Line("lashes out at {target} with the blade.", C.emote, ROLEPLAY),
            Line("The bow is not my only claw.", C.say, ROLEPLAY, For(SURVIVAL)),
        }),
        Trigger(1495, "Mongoose Bite", SOMETIMES, SOMETIMES_CD, {
            Line("Missed me, {target}. My turn.", C.say, ROLEPLAY),
            Line("strikes back as quick as a mongoose.", C.emote, ROLEPLAY),
            Line("Dodge this.", C.say, ROLEPLAY),
        }),
        Trigger(2974, "Wing Clip", SOMETIMES, SOMETIMES_CD, {
            Line("Stay right there, {target}.", C.say, ROLEPLAY),
            Line("hamstrings {target} and steps back.", C.emote, ROLEPLAY),
            Line("Room to breathe.", C.say, ROLEPLAY),
        }),
        Trigger(19306, "Counterattack", SOMETIMES, SOMETIMES_CD, {
            Line("Not this time, {target}.", C.say, ROLEPLAY),
            Line("turns {target}'s blow aside and strikes back.", C.emote, ROLEPLAY),
            Line("Saw that coming.", C.say, ROLEPLAY),
        }),
        Trigger(19263, "Deterrence", SELDOM, SELDOM_CD, {
            Line("spins aside from every blow.", C.emote, ROLEPLAY),
            Line("Try to hit me. Go on.", C.say, ROLEPLAY),
            Line("Not today.", C.say, ROLEPLAY),
        }),
        Trigger(781, "Disengage", SOMETIMES, SOMETIMES_CD, {
            Line("/flee", C.game, ROLEPLAY),
            Line("slips back out of {target}'s reach.", C.emote, ROLEPLAY),
            Line("Too close for comfort.", C.say, ROLEPLAY),
            Line("You are not my problem, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(5384, "Feign Death", SELDOM, SELDOM_CD, {
            DadJoke(Line("I'm not dead. I'm just resting my eyes.", C.say, ROLEPLAY)),
            Line("/laydown", C.game, ROLEPLAY),
            Line("collapses dramatically. Very convincingly.", C.emote, ROLEPLAY),
            Line("Tell my pet I loved it...", C.say, ROLEPLAY),
            Line("drops to the ground, peeking through one eye.", C.emote, ROLEPLAY),
        }),

        -- Traps.
        Trigger(1499, "Freezing Trap", SELDOM, SELDOM_CD, {
            Line("/wait", C.game, ROLEPLAY),
            Line("sets a freezing trap and steps back carefully.", C.emote, ROLEPLAY),
            Line("Bring them to me.", C.say, ROLEPLAY),
            Line("Mind your feet.", C.say, ROLEPLAY),
            Line("Freezing trap down", C.smart, CALLOUT),
        }),
        Trigger(13809, "Frost Trap", SOMETIMES, SOMETIMES_CD, {
            Line("scatters ice across the ground.", C.emote, ROLEPLAY),
            Line("Slippery out here.", C.say, ROLEPLAY),
            Line("Cold feet, anyone?", C.say, ROLEPLAY),
        }),
        Trigger(13795, "Immolation Trap", SOMETIMES, SOMETIMES_CD, {
            Line("buries a trap that smells of pitch and sulfur.", C.emote, ROLEPLAY),
            Line("Step right up.", C.say, ROLEPLAY),
            Line("This one burns.", C.say, ROLEPLAY),
        }),
        Trigger(13813, "Explosive Trap", SOMETIMES, SOMETIMES_CD, {
            Line("sets a trap and covers {their} ears.", C.emote, ROLEPLAY),
            Line("Stand back.", C.say, ROLEPLAY),
            Line("This is going to be loud.", C.say, ROLEPLAY, For(SURVIVAL)),
            Line("Whoever steps there will not step again.", C.say, ROLEPLAY),
        }),

        -- Aspects.
        Trigger(13165, "Aspect of the Hawk", OFTEN, OFTEN_CD, {
            Line("takes on the eyes of the hawk.", C.emote, ROLEPLAY),
            Line("Sharp eyes, steady hands.", C.say, ROLEPLAY),
            Line("Hunting time.", C.say, ROLEPLAY),
        }),
        Trigger(13163, "Aspect of the Monkey", OFTEN, OFTEN_CD, {
            Line("moves with a monkey's quickness.", C.emote, ROLEPLAY),
            Line("Catch me if you can.", C.say, ROLEPLAY),
            Line("hops lightly from foot to foot.", C.emote, ROLEPLAY),
        }),
        Trigger(5118, "Aspect of the Cheetah", OFTEN, OFTEN_CD, {
            D.Lotr(Line("One does not simply walk. One runs.", C.say, ROLEPLAY)),
            Line("breaks into a cheetah's sprint.", C.emote, ROLEPLAY),
            Line("Road trip.", C.say, ROLEPLAY),
            Line("Keep up, everyone.", C.say, ROLEPLAY),
        }),
        Trigger(13159, "Aspect of the Pack", SOMETIMES, SOMETIMES_CD, {
            Line("Run with the pack!", C.yell, SOLO),
            Line("lends the whole group a cheetah's speed.", C.emote, ROLEPLAY),
            Line("Do not get hit while it lasts.", C.say, ROLEPLAY),
        }),
        Trigger(13161, "Aspect of the Beast", SOMETIMES, SOMETIMES_CD, {
            Line("goes quiet and wild as a beast.", C.emote, ROLEPLAY),
            Line("No one sees the wolf among wolves.", C.say, ROLEPLAY),
            Line("sniffs the air.", C.emote, ROLEPLAY),
        }),
        Trigger(20043, "Aspect of the Wild", SOMETIMES, SOMETIMES_CD, {
            Line("calls on the wild to guard the group.", C.emote, ROLEPLAY),
            Line("Nature has our backs.", C.say, ROLEPLAY),
            Line("Let the wild protect you.", C.say, ROLEPLAY),
        }),
        Trigger(19506, "Trueshot Aura", SELDOM, SELDOM_CD, {
            Line("Aim true, everyone.", C.say, ROLEPLAY),
            Line("steadies every hand around {them}.", C.emote, ROLEPLAY),
            Line("Hit what you aim at.", C.say, ROLEPLAY),
        }),

        -- The pet.
        Trigger(883, "Call Pet", SOMETIMES, SOMETIMES_CD, {
            Line("/whistle", C.game, ROLEPLAY),
            Line("whistles for {their} companion.", C.emote, ROLEPLAY),
            Line("Here, friend!", C.say, ROLEPLAY),
            Line("Who's ready to hunt?", C.say, ROLEPLAY),
        }),
        Trigger(2641, "Dismiss Pet", SOMETIMES, SOMETIMES_CD, {
            Line("Rest now, {pet}. Good work today.", C.say, ROLEPLAY),
            Line("sends {their} companion home.", C.emote, ROLEPLAY),
            Line("Go on, rest. You earned it.", C.say, ROLEPLAY),
            Line("scratches {their} pet behind the ears before it goes.", C.emote, ROLEPLAY),
        }),
        Trigger(982, "Revive Pet", SELDOM, SELDOM_CD, {
            Line("/kneel", C.game, ROLEPLAY),
            Line("Come back to me, {target}.", C.say, ROLEPLAY),
            Line("kneels by {target} and waits for a heartbeat.", C.emote, ROLEPLAY),
            Line("Not yet, old friend. Not yet.", C.say, ROLEPLAY),
            Line("I am not leaving without you, {target}.", C.say, ROLEPLAY, For(BEAST_MASTERY)),
        }),
        FeedPet,
        Trigger(136, "Mend Pet", OFTEN, OFTEN_CD, {
            Line("Hold still, {pet}. Almost done.", C.say, ROLEPLAY),
            Line("Easy, {target}. I have you.", C.say, ROLEPLAY),
            Line("tends to {target}'s wounds.", C.emote, ROLEPLAY),
            Line("Hold still, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(1515, "Tame Beast", SELDOM, SELDOM_CD, {
            Line("/soothe", C.game, ROLEPLAY),
            Line("holds out a hand to {target}, slowly.", C.emote, ROLEPLAY),
            Line("Easy... easy. I won't hurt you.", C.say, ROLEPLAY),
            Line("Come with me, {target}. We will hunt together.", C.say, ROLEPLAY),
        }),
        Trigger(1513, "Scare Beast", SELDOM, SELDOM_CD, {
            Line("/shoo", C.game, ROLEPLAY),
            Line("Shoo!", C.yell, SOLO),
            Line("stares {target} down until it bolts.", C.emote, ROLEPLAY),
            Line("Run along, {target}.", C.say, ROLEPLAY),
            Line("Scared {target}", C.smart, CALLOUT),
        }),
        Trigger(1462, "Beast Lore", SOMETIMES, SOMETIMES_CD, {
            Line("studies {target} closely.", C.emote, ROLEPLAY),
            Line("Interesting, {target}. Very interesting.", C.say, ROLEPLAY),
            Line("Let us see what you are made of, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(1002, "Eyes of the Beast", SOMETIMES, SOMETIMES_CD, {
            Line("Let me see through your eyes, {pet}.", C.say, ROLEPLAY),
            Line("closes {their} eyes and sees through {target}'s.", C.emote, ROLEPLAY),
            Line("Show me, {target}.", C.say, ROLEPLAY),
            Line("goes very still, somewhere else entirely.", C.emote, ROLEPLAY),
        }),
        Trigger(19577, "Intimidation", SELDOM, SELDOM_CD, {
            Line("Show them your teeth, {pet}!", C.say, ROLEPLAY),
            Line("/growl", C.game, ROLEPLAY),
            Line("Get them, {target}!", C.yell, SOLO),
            Line("points, and the pet roars.", C.emote, ROLEPLAY),
            Line("Show them your teeth.", C.say, ROLEPLAY),
            Line("Stunned {target}", C.smart, CALLOUT),
        }),
        Trigger(19574, "Bestial Wrath", SELDOM, SELDOM_CD, {
            Line("Unleash it, {pet}!", C.yell, SOLO),
            Line("/roar", C.game, ROLEPLAY),
            Line("Unleash it!", C.yell, SOLO),
            Line("looses the beast within {their} companion.", C.emote, ROLEPLAY),
            Line("No mercy. Not today.", C.say, ROLEPLAY),
        }),

        -- Utility.
        Trigger(6197, "Eagle Eye", SOMETIMES, SOMETIMES_CD, {
            Line("looks far, far away.", C.emote, ROLEPLAY),
            Line("I see everything from here.", C.say, ROLEPLAY),
            Line("squints at the horizon.", C.emote, ROLEPLAY),
        }),
        -- The pet's own: a boar's Charge, as the boar casts it.
        ByPet(Trigger(7371, "Charge", SOMETIMES, SOMETIMES_CD, {
            Line("Here comes the bacon!", C.yell, SOLO),
            Line("watches {pet} thunder toward {target} like a furry cannonball.", C.emote, ROLEPLAY),
            Line("Pork chop express, coming through!", C.say, ROLEPLAY),
            Line("Nobody stands in front of {pet}. Nobody.", C.say, ROLEPLAY),
        })),
        -- Each family's own. The ones a pet casts on its own all the time (Furious Howl, Screech,
        -- Scorpid Poison, Lightning Breath, Thunderstomp) speak seldom.
        ByPet(Trigger(24450, "Prowl", SOMETIMES, SOMETIMES_CD, {
            Line("Easy, {pet}. Stalk it.", C.say, ROLEPLAY),
            Line("watches {pet} melt into the grass.", C.emote, ROLEPLAY),
            Line("Here, kitty kitty... no, wait. Stay hidden.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(23099, "Dash", SOMETIMES, SOMETIMES_CD, {
            Line("Go, {pet}, go!", C.yell, SOLO),
            Line("loses sight of {pet}, gone in a blur.", C.emote, ROLEPLAY),
            Line("Show-off.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(24604, "Furious Howl", OFTEN, OFTEN_CD, {
            Line("/howl", C.game, ROLEPLAY),
            Line("howls along with {pet}.", C.emote, ROLEPLAY),
            Line("The pack hunts together!", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(24423, ByClient("Demoralizing Screech", "Screech"), OFTEN, OFTEN_CD, {
            Line("Ow. My ears, {pet}.", C.say, ROLEPLAY),
            Line("covers {their} ears as {pet} screeches at {target}.", C.emote, ROLEPLAY),
            Line("Tell them how you really feel, {pet}.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(26064, "Shell Shield", SOMETIMES, SOMETIMES_CD, {
            Line("Hide, {pet}. I'll knock when it's over.", C.say, ROLEPLAY),
            Line("watches {pet} pull into its shell.", C.emote, ROLEPLAY),
            Line("Turtle up!", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(24640, "Scorpid Poison", OFTEN, OFTEN_CD, {
            Line("Sting them, {pet}.", C.say, ROLEPLAY),
            Line("watches {pet} jab {target} with its tail.", C.emote, ROLEPLAY),
            Line("Pointy end first.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(24844, "Lightning Breath", OFTEN, OFTEN_CD, {
            Line("Breathe on them, {pet}!", C.say, ROLEPLAY),
            Line("watches {pet} crackle lightning at {target}.", C.emote, ROLEPLAY),
            Line("Mind the static.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(26090, "Thunderstomp", OFTEN, OFTEN_CD, {
            Line("Stomp them flat, {pet}!", C.yell, SOLO),
            Line("steadies {themself} as {pet} pounds the ground.", C.emote, ROLEPLAY),
            Line("/flex", C.game, ROLEPLAY),
        })),

        -- WoW: Forever's own.
        ForeverOnly(Trigger(1293241, "Summon Hawk", SOMETIMES, SOMETIMES_CD, {
            Line("/whistle", C.game, ROLEPLAY),
            Line("whistles, and a hawk dives at {target}.", C.emote, ROLEPLAY),
            Line("From above, {target}!", C.say, ROLEPLAY),
        })),
        ForeverOnly(Trigger(1317257, "Strider Kick", SOMETIMES, SOMETIMES_CD, {
            Line("Kick and run!", C.say, ROLEPLAY),
            Line("kicks {target} away and sprints off.", C.emote, ROLEPLAY),
            Line("Keep up if you can, {target}.", C.say, ROLEPLAY),
        })),
        ForeverOnly(Trigger(1310687, "Sniper Shot", SOMETIMES, SOMETIMES_CD, {
            Line("From way back here, {target}.", C.say, ROLEPLAY),
            Line("takes careful aim from far, far away at {target}.", C.emote, ROLEPLAY),
            Line("One shot. Make it count.", C.say, ROLEPLAY, For(MARKSMANSHIP)),
        })),

        -- The Season of Discovery's runes, those cast by hand; the passive ones say nothing. Heart
        -- of the Lion is no rune any more, but the client still has the spell.
        -- Shots.
        SoDOnly(Trigger(409433, "Chimera Shot", OFTEN, OFTEN_CD, {
            Line("Two heads, one arrow, {target}.", C.say, ROLEPLAY),
            Line("looses a shot that wakes the sting already in {target}.", C.emote, ROLEPLAY),
            Line("The venom remembers you, {target}.", C.say, ROLEPLAY),
            Line("Every shot counts double.", C.say, ROLEPLAY, For(MARKSMANSHIP)),
        })),
        SoDOnly(Trigger(409552, "Explosive Shot", OFTEN, OFTEN_CD, {
            DadJoke(Line("This one's a real blast, {target}.", C.say, ROLEPLAY)),
            Line("Fire in the hole!", C.yell, SOLO),
            Line("sends an arrow into {target} that bursts into flame.", C.emote, ROLEPLAY),
            Line("Hold still, {target}. It's about to go off.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(409593, "Kill Shot", SOMETIMES, SOMETIMES_CD, {
            Line("This ends now, {target}.", C.say, ROLEPLAY),
            Line("draws slowly and puts {target} out of {targettheir} misery.", C.emote, ROLEPLAY),
            Line("One last arrow, {target}.", C.say, ROLEPLAY),
            Line("The hunt is over.", C.say, ROLEPLAY, For(MARKSMANSHIP)),
        })),
        SoDOnly(Trigger(437123, "Steady Shot", OFTEN, OFTEN_CD, {
            Line("Breathe in. Breathe out. Loose.", C.say, ROLEPLAY),
            Line("steadies {their} aim and fires at {target}.", C.emote, ROLEPLAY),
            Line("Slow and steady, {target}.", C.say, ROLEPLAY),
        })),
        -- Melee.
        SoDOnly(Trigger(415320, "Flanking Strike", SOMETIMES, SOMETIMES_CD, {
            Line("From both sides, {pet}!", C.say, ROLEPLAY),
            Line("strikes {target} as {pet} goes for the flank.", C.emote, ROLEPLAY),
            Line("Two of us, one of you, {target}.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425711, "Carve", OFTEN, OFTEN_CD, {
            Line("Back off, all of you!", C.say, ROLEPLAY),
            Line("swings a wide arc through everything in reach.", C.emote, ROLEPLAY),
            Line("Who's next for the carving?", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(458436, "Wyvern Strike", SOMETIMES, SOMETIMES_CD, {
            Line("Feel the wyvern's bite, {target}.", C.say, ROLEPLAY),
            Line("strikes {target} with a venom-coated blade.", C.emote, ROLEPLAY),
            Line("That sting will linger, {target}.", C.say, ROLEPLAY),
            Line("The wyvern bites deep.", C.say, ROLEPLAY, For(SURVIVAL)),
        })),
        -- The pet.
        SoDOnly(Trigger(409379, "Kill Command", OFTEN, OFTEN_CD, {
            Line("Get {targetthem}, {pet}!", C.say, ROLEPLAY),
            Line("points at {target}, and {pet} lunges.", C.emote, ROLEPLAY),
            Line("Sic 'em, {pet}!", C.yell, SOLO),
            Line("{pet}, kill.", C.say, ROLEPLAY, For(BEAST_MASTERY)),
        })),
        SoDOnly(Trigger(428726, "Focus Fire", SOMETIMES, SOMETIMES_CD, {
            Line("Focus, {pet}. All of it.", C.say, ROLEPLAY),
            Line("calls {pet}'s frenzy into {their} own aim.", C.emote, ROLEPLAY),
            Line("Your fury is mine now, {pet}.", C.say, ROLEPLAY),
        })),
        -- Aspects.
        SoDOnly(Trigger(409580, "Heart of the Lion", SOMETIMES, SOMETIMES_CD, {
            Line("The heart of the lion beats in all of us!", C.say, ROLEPLAY),
            Line("lets out a low roar, and everyone near stands taller.", C.emote, ROLEPLAY),
            Line("/roar", C.game, ROLEPLAY),
        })),
        SoDOnly(Trigger(415423, "Aspect of the Viper", OFTEN, OFTEN_CD, {
            Line("Patience of the viper.", C.say, ROLEPLAY),
            Line("calms {their} breathing like a coiled snake.", C.emote, ROLEPLAY),
            Line("A moment to gather myself.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(34477, "Misdirection", SOMETIMES, SOMETIMES_CD, {
            Line("Over there, everyone. Look at {target}.", C.say, ROLEPLAY, OTHER),
            Line("points every eye in the fight at {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Here comes trouble, {target}. All of it.", C.say, ROLEPLAY, OTHER),
            Line("Misdirection on {target}", C.smart, CALLOUT, OTHER),
        })),
        FromTbc(Trigger(34600, "Snake Trap", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Why does it have to be snakes? Because it's my trap.", C.say, ROLEPLAY)),
            Line("drops a basket that is very much full of snakes.", C.emote, ROLEPLAY),
            Line("Don't step there.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(34490, "Silencing Shot", SOMETIMES, SOMETIMES_CD, {
            Line("Shh, {target}.", C.say, ROLEPLAY),
            Line("cuts {target} off mid-spell with an arrow.", C.emote, ROLEPLAY),
            Line("Not another word, {target}.", C.say, ROLEPLAY, For(MARKSMANSHIP)),
        })),
        FromTbc(Trigger(23989, "Readiness", SELDOM, SELDOM_CD, {
            Line("Again!", C.yell, SOLO),
            Line("shakes off the fatigue and draws again.", C.emote, ROLEPLAY),
            Line("Reloaded. Everything.", C.say, ROLEPLAY),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(53271, "Master's Call", SOMETIMES, SOMETIMES_CD, {
            Line("Go, {pet}! Free {targetthem}!", C.say, ROLEPLAY, OTHER),
            Line("sends {pet} to tear {target} loose.", C.emote, ROLEPLAY, OTHER),
            Line("Nothing holds my friends.", C.say, ROLEPLAY),
        })),
        FromWrath(Trigger(60192, "Freezing Arrow", SOMETIMES, SOMETIMES_CD, {
            Line("Chill out, {target}.", C.say, ROLEPLAY),
            Line("fires a trap from the bow, and the ice blooms.", C.emote, ROLEPLAY),
            Line("Trap from range. Easy.", C.say, ROLEPLAY),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(77767, "Cobra Shot", OFTEN, OFTEN_CD, {
            Line("Strike like the cobra, {target}.", C.say, ROLEPLAY),
            Line("looses a quick, venomous shot at {target}.", C.emote, ROLEPLAY),
            Line("Keep the venom flowing.", C.say, ROLEPLAY, For(BEAST_MASTERY)),
        })),
        FromMists(Trigger(3674, "Black Arrow", SOMETIMES, SOMETIMES_CD, {
            Line("This one's cursed, {target}.", C.say, ROLEPLAY),
            Line("fires a black, smoking arrow into {target}.", C.emote, ROLEPLAY),
            Line("Darkness in the shaft.", C.say, ROLEPLAY, For(SURVIVAL)),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time to go home. The pet's hungry anyway.", C.say, ROLEPLAY),
            Line("rubs the hearthstone and thinks of a warm fire and a full bowl.", C.emote, ROLEPLAY),
            Line("That's enough hunting for one day.", C.say, ROLEPLAY),
        }),
    },
}

D.MarkHiding(BC.classDefaults.HUNTER, "Feign Death", "Prowl")

D.AlsoTbc(BC.classDefaults.HUNTER, {
    ["Steady Shot"] = 34120,
    ["Kill Command"] = 34026,
    ["Aspect of the Viper"] = 34074,
})

D.AlsoWrath(BC.classDefaults.HUNTER, { ["Chimera Shot"] = 53209, ["Explosive Shot"] = 53301, ["Kill Shot"] = 53351 })
-- Wrath gave the pets' spells new IDs.
D.OnWrath(BC.classDefaults.HUNTER, {
    Charge = { spell = 61685 },
    Dash = { spell = 61684 },
    Screech = { name = "Demoralizing Screech" },
    Thunderstomp = { spell = 63900 },
})

-- Mists of Pandaria Classic: the spells its hunter no longer has, and the new names and IDs.
D.OnMists(BC.classDefaults.HUNTER, {
    ["Aspect of the Beast"] = { spell = 124415 },
    ["Aspect of the Monkey"] = false,
    ["Aspect of the Viper"] = false,
    ["Aspect of the Wild"] = false,
    ["Call Pet"] = { name = "Call Pet 1", spell = 883 },
    Counterattack = false,
    ["Eyes of the Beast"] = false,
    ["Freezing Arrow"] = false,
    ["Frost Trap"] = { name = "Ice Trap", spell = 13809 },
    ["Mongoose Bite"] = false,
    ["Raptor Strike"] = false,
    Readiness = false,
    ["Scorpid Sting"] = false,
    ["Steady Shot"] = { spell = 56641 },
    ["Viper Sting"] = false,
    Volley = false,
    ["Wing Clip"] = false,
})

BC.classTrees.HUNTER = { ["beast mastery"] = BEAST_MASTERY, marksmanship = MARKSMANSHIP, survival = SURVIVAL }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.HUNTER = {
    [BEAST_MASTERY] = "Interface\\Icons\\Ability_Hunter_BeastTaming",
    [MARKSMANSHIP] = "Interface\\Icons\\Ability_Marksmanship",
    [SURVIVAL] = "Interface\\Icons\\Ability_Hunter_SwiftStrike",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give. Every hunter is a damage dealer, so a group role tells nothing.
BC.classSpecTrees.HUNTER = { [253] = BEAST_MASTERY, [254] = MARKSMANSHIP, [255] = SURVIVAL }
BC.classTreeSpells.HUNTER = {
    [BEAST_MASTERY] = { 19577, 19574 }, -- Intimidation, Bestial Wrath
    -- Scatter Shot, Trueshot Aura; Classic's talent Aimed Shot too (a trainer spell in WoW: Forever).
    [MARKSMANSHIP] = ByClient({ 19503, 19506 }, { 19503, 19506, 19434 }),
    -- Counterattack, Deterrence; Classic's Wyvern Sting too.
    [SURVIVAL] = ByClient({ 19306, 19263 }, { 19306, 19263, 19386 }),
}
