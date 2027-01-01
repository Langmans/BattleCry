local _, ns = ...

-- The warlock's starting set: every trainer spell and talent spell (as Classic has them), using a
-- soulstone on someone, and the Hearthstone. Spell IDs are any rank's (every rank counts, matched
-- by name). Every trigger has at least three roleplay lines. Callouts only where the group needs
-- to know: a soulstone, a summon, crowd control (Banish, Fear, Enslave) and a fear that scatters
-- the pull. What a warlock casts all the time (bolts, curses, dots) has a low chance.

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
local For, ByPet = D.For, D.ByPet
local ForeverOnly, ClassicOnly, ForeverAndSoD, SoDOnly = D.ForeverOnly, D.ClassicOnly, D.ForeverAndSoD, D.SoDOnly
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists
local ByClient = D.ByClient
local P = BC.petFamilies

-- Talent trees in the client's order.
local AFFLICTION, DEMONOLOGY, DESTRUCTION = 1, 2, 3

---A curse: the same kind of lines for each, the curse's own words.
---@param spell number
---@param name string
---@param words string what the warlock says with it
---@return BattleCryTrigger
local function Curse(spell, name, words)
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line(words, C.say, ROLEPLAY),
        Line("mutters a curse at {target}.", C.emote, ROLEPLAY),
        Line("Cursed, {target}. Enjoy.", C.say, ROLEPLAY),
    })
end

---A bane: WoW: Forever's second slot beside the one curse a warlock may keep on a target, so a
---bane goes on top of it.
---@param spell number
---@param name string
---@param words string its own say line
---@return BattleCryTrigger
local function Bane(spell, name, words)
    return Trigger(spell, name, OFTEN, OFTEN_CD, {
        Line(words, C.say, ROLEPLAY),
        Line("lays a bane on {target}, on top of everything else.", C.emote, ROLEPLAY),
        Line("A curse and a bane, {target}. Lucky you.", C.say, ROLEPLAY),
    })
end

BC.classDefaults.WARLOCK = {
    triggers = {
        -- Shadow and fire.
        Trigger(686, "Shadow Bolt", OFTEN, OFTEN_CD, {
            DadJoke(Line("Things are looking pretty dark for you, {target}.", C.say, ROLEPLAY)),
            Line("Darkness, take {target}.", C.say, ROLEPLAY),
            Line("hurls a bolt of shadow at {target}.", C.emote, ROLEPLAY),
            Line("Feel the void, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(348, "Immolate", OFTEN, OFTEN_CD, {
            Line("Burn, {target}.", C.say, ROLEPLAY),
            Line("sets {target} alight with fel fire.", C.emote, ROLEPLAY),
            Line("Smells like victory.", C.say, ROLEPLAY),
        }),
        Trigger(5676, "Searing Pain", OFTEN, OFTEN_CD, {
            Line("That stings, doesn't it, {target}?", C.say, ROLEPLAY),
            Line("sears {target} with a flick of the wrist.", C.emote, ROLEPLAY),
            Line("Hot.", C.say, ROLEPLAY),
        }),
        Trigger(6353, "Soul Fire", SELDOM, SELDOM_CD, {
            Line("Your soul will burn, {target}.", C.say, ROLEPLAY),
            Line("burns a sliver of soul into a ball of fire.", C.emote, ROLEPLAY),
            Line("Worth every shard.", C.say, ROLEPLAY),
        }),
        Trigger(5740, "Rain of Fire", SOMETIMES, SOMETIMES_CD, {
            Line("calls fire down from the sky.", C.emote, ROLEPLAY),
            Line("Bring an umbrella.", C.say, ROLEPLAY),
            Line("Let it rain!", C.yell, SOLO),
        }),
        Trigger(1949, "Hellfire", SOMETIMES, SOMETIMES_CD, {
            Line("burns with hellfire, {themself} included.", C.emote, ROLEPLAY),
            Line("It hurts me too. Worth it.", C.say, ROLEPLAY),
            Line("Welcome to my hell.", C.say, ROLEPLAY),
        }),
        Trigger(17962, "Conflagrate", SOMETIMES, SOMETIMES_CD, {
            Line("feeds the fire on {target} until it bursts.", C.emote, ROLEPLAY),
            Line("Boom, {target}.", C.say, ROLEPLAY),
            Line("All of it. At once.", C.say, ROLEPLAY, For(DESTRUCTION)),
        }),
        Trigger(17877, "Shadowburn", SOMETIMES, SOMETIMES_CD, {
            Comics(Line("I am inevitable.", C.say, ROLEPLAY)),
            Line("Your soul is mine, {target}.", C.say, ROLEPLAY),
            Line("snuffs {target} out with a burst of shadow.", C.emote, ROLEPLAY),
            Line("Goodbye, {target}.", C.say, ROLEPLAY),
        }),

        -- Affliction.
        Trigger(172, "Corruption", OFTEN, OFTEN_CD, {
            Line("Rot from within, {target}.", C.say, ROLEPLAY),
            Line("lets corruption seep into {target}.", C.emote, ROLEPLAY),
            Line("Slowly. Very slowly.", C.say, ROLEPLAY, For(AFFLICTION)),
        }),
        -- WoW: Forever's banes are Classic's Curse of Agony and Curse of Doom, the same spell IDs.
        ForeverOnly(Bane(980, "Bane of Agony", "Agony, {target}. Lots of it.")),
        ClassicOnly(Curse(980, "Curse of Agony", "Agony, {target}. Lots of it.")),
        Curse(702, "Curse of Weakness", "Weak arms, {target}."),
        Curse(704, "Curse of Recklessness", "Go on, {target}. Charge in."),
        Curse(1714, "Curse of Tongues", "Mind your tongue, {target}."),
        -- Classic's 440892 is another spell (Mark of Chaos).
        Curse(ByClient(440892, 1490), "Curse of the Elements", "Every element will hurt you, {target}."),
        ClassicOnly(Curse(17862, "Curse of Shadow", "Shadow loves you now, {target}.")),
        Curse(18223, "Curse of Exhaustion", "Tired already, {target}?"),
        ForeverOnly(Bane(603, "Bane of Doom", "Doom is coming, {target}. Count the seconds.")),
        ClassicOnly(Curse(603, "Curse of Doom", "Doom is coming, {target}. Count the seconds.")),
        Trigger(18288, "Amplify Curse", SOMETIMES, SOMETIMES_CD, {
            Line("Louder, curse.", C.say, ROLEPLAY),
            Line("whispers a curse into a scream.", C.emote, ROLEPLAY),
            Line("Twice the misery.", C.say, ROLEPLAY),
        }),
        Trigger(18265, "Siphon Life", OFTEN, OFTEN_CD, {
            Line("Your life is mine, {target}.", C.say, ROLEPLAY),
            Line("siphons the life out of {target}.", C.emote, ROLEPLAY),
            Line("Mmm. Fresh.", C.say, ROLEPLAY),
        }),
        Trigger(689, "Drain Life", OFTEN, OFTEN_CD, {
            Line("Give me your life, {target}.", C.say, ROLEPLAY),
            Line("draws the life out of {target}.", C.emote, ROLEPLAY),
            Line("Delicious.", C.say, ROLEPLAY),
        }),
        Trigger(5138, "Drain Mana", SOMETIMES, SOMETIMES_CD, {
            Line("Your mana is mine, {target}.", C.say, ROLEPLAY),
            Line("drinks {target}'s mana dry.", C.emote, ROLEPLAY),
            Line("Thirsty work.", C.say, ROLEPLAY),
        }),
        Trigger(1120, "Drain Soul", SOMETIMES, SOMETIMES_CD, {
            Line("/gloat", C.game, ROLEPLAY),
            Line("Your soul belongs to me, {target}.", C.say, ROLEPLAY),
            Line("pulls the soul out of {target}.", C.emote, ROLEPLAY),
            Line("Another for the collection.", C.say, ROLEPLAY),
        }),
        Trigger(1454, "Life Tap", OFTEN, OFTEN_CD, {
            Line("/bleed", C.game, ROLEPLAY),
            Line("bleeds a little for power.", C.emote, ROLEPLAY),
            Line("Health is just mana you have not spent.", C.say, ROLEPLAY),
            Line("Healer? A little help?", C.say, ROLEPLAY),
        }),
        -- Not in WoW: Forever, kept for Classic.
        -- Trigger(18220, "Dark Pact", SOMETIMES, SOMETIMES_CD, {
        --     Line("Your mana, pet. Now.", C.say, ROLEPLAY),
        --     Line("drains their demon's power.", C.emote, ROLEPLAY),
        --     Line("A deal is a deal.", C.say, ROLEPLAY),
        -- }),
        Trigger(6789, "Death Coil", SELDOM, SELDOM_CD, {
            Line("/cackle", C.game, ROLEPLAY),
            Line("Run, {target}!", C.yell, SOLO),
            Line("sends a screaming skull at {target}.", C.emote, ROLEPLAY),
            Line("Your fear feeds me, {target}.", C.say, ROLEPLAY),
        }),

        -- Control.
        Trigger(5782, "Fear", SELDOM, SELDOM_CD, {
            DadJoke(Line("Fear not, {target}. Actually, no, do fear.", C.say, ROLEPLAY)),
            Line("/cackle", C.game, ROLEPLAY),
            Line("Run, little {target}.", C.say, ROLEPLAY),
            Line("fills {target}'s head with nightmares.", C.emote, ROLEPLAY),
            Line("Boo.", C.say, ROLEPLAY),
            Line("Fearing {target}", C.smart, CALLOUT),
        }),
        Trigger(5484, "Howl of Terror", SELDOM, SELDOM_CD, {
            Line("howls a howl that is not of this world.", C.emote, ROLEPLAY),
            Line("Scatter!", C.yell, SOLO),
            Line("Run. All of you.", C.say, ROLEPLAY),
            Line("Fearing, mind the adds", C.smart, CALLOUT),
        }),
        Trigger(710, "Banish", SELDOM, SELDOM_CD, {
            Comics(Line("{target}, I've come to bargain.", C.say, ROLEPLAY)),
            Line("/shoo", C.game, ROLEPLAY),
            Line("Back to the Nether, {target}.", C.say, ROLEPLAY),
            Line("banishes {target} halfway out of this world.", C.emote, ROLEPLAY),
            Line("Time out, {target}.", C.say, ROLEPLAY),
            Line("Banished {target}", C.smart, CALLOUT),
        }),
        Trigger(1098, "Subjugate Demon", SELDOM, SELDOM_CD, {
            Line("/threaten", C.game, ROLEPLAY),
            Line("You serve me now, {target}.", C.say, ROLEPLAY),
            Line("binds {target} with a fel chain.", C.emote, ROLEPLAY),
            Line("Kneel, {target}.", C.say, ROLEPLAY),
            Line("Enslaving {target}", C.smart, CALLOUT),
        }),

        -- Demons.
        Trigger(688, "Summon Imp", SOMETIMES, SOMETIMES_CD, {
            Line("/sigh", C.game, ROLEPLAY),
            Line("summons an imp. It is already complaining.", C.emote, ROLEPLAY),
            Line("Yes, yes, you're very important.", C.say, ROLEPLAY),
        }),
        Trigger(697, "Summon Voidwalker", SOMETIMES, SOMETIMES_CD, {
            Line("calls a voidwalker out of the dark.", C.emote, ROLEPLAY),
            Line("Go stand in front of things.", C.say, ROLEPLAY),
            Line("Protect me. That's your whole job.", C.say, ROLEPLAY),
        }),
        Trigger(712, "Summon Succubus", SOMETIMES, SOMETIMES_CD, {
            Line("/flirt", C.game, ROLEPLAY),
            Line("summons a succubus. Everyone looks away.", C.emote, ROLEPLAY),
            Line("Behave.", C.say, ROLEPLAY),
        }),
        Trigger(691, "Summon Felhunter", SOMETIMES, SOMETIMES_CD, {
            Line("calls a felhunter to heel.", C.emote, ROLEPLAY),
            Line("Hungry for magic, boy?", C.say, ROLEPLAY),
            Line("Sniff out the casters.", C.say, ROLEPLAY),
        }),
        -- The demons' own spells: they speak as the demon casts them, at its target. Not Firebolt
        -- or Torment, which a demon casts on its own every few seconds.
        ByPet(Trigger(6358, "Seduction", SELDOM, SELDOM_CD, {
            Line("Look into her eyes, {target}. That's it. Relax.", C.say, ROLEPLAY),
            Line("watches {pet} sway toward {target}. Nobody resists her for long.", C.emote, ROLEPLAY),
            Line("{pet}, be gentle with {target}. Or don't.", C.say, ROLEPLAY),
            Line("Don't worry, {target}. She only bites if you ask nicely.", C.say, ROLEPLAY),
            Line(
                "clears {their} throat as {pet} whispers something to {target} that makes {targetthem} blush.",
                C.emote,
                ROLEPLAY
            ),
            Line("{pet} has that look in her eyes again. Poor {target}.", C.say, ROLEPLAY),
            Line("Take your time, {pet}. {target} isn't going anywhere.", C.say, ROLEPLAY),
            Line("/wink", C.game, ROLEPLAY),
            Line("Seduced {target}", C.smart, CALLOUT),
        })),
        ByPet(Trigger(7814, "Lash of Pain", OFTEN, OFTEN_CD, {
            Line("Harder, {pet}.", C.say, ROLEPLAY),
            Line("watches {pet} crack her whip at {target}. Someone is enjoying this.", C.emote, ROLEPLAY),
            Line("She does love her work.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(6360, "Soothing Kiss", SOMETIMES, SOMETIMES_CD, {
            Line("A kiss to make it all better, {target}?", C.say, ROLEPLAY),
            Line("looks away as {pet} blows {target} a kiss.", C.emote, ROLEPLAY),
            Line("Don't fall for it, {target}.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(7870, "Lesser Invisibility", SOMETIMES, SOMETIMES_CD, {
            Line("Where did she go? Oh, there.", C.say, ROLEPLAY),
            Line("loses sight of {pet}, and smiles.", C.emote, ROLEPLAY),
            Line("Now you see her.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(2947, "Fire Shield", SOMETIMES, SOMETIMES_CD, {
            Line("Keep {target} warm, {pet}.", C.say, ROLEPLAY),
            Line("watches {pet} wrap {target} in flames.", C.emote, ROLEPLAY),
            Line("Don't touch, it's hot.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(4511, "Phase Shift", SOMETIMES, SOMETIMES_CD, {
            Line("Hiding again, {pet}?", C.say, ROLEPLAY),
            Line("rolls {their} eyes as {pet} flickers out of sight.", C.emote, ROLEPLAY),
            Line("Coward.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(7812, "Sacrifice", SELDOM, SELDOM_CD, {
            Line("Your sacrifice is noted, {pet}.", C.say, ROLEPLAY),
            Line("hides behind a shield of void.", C.emote, ROLEPLAY),
            Line("Good. Now protect me.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(17767, "Consume Shadows", SOMETIMES, SOMETIMES_CD, {
            Line("Eat your fill of the dark, {pet}.", C.say, ROLEPLAY),
            Line("watches {pet} drink in the shadows and knit itself back together.", C.emote, ROLEPLAY),
            Line("Patch yourself up. I'm busy.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(17735, "Suffering", SELDOM, SELDOM_CD, {
            Line("Look at the big one, all of you.", C.say, ROLEPLAY),
            Line("watches {pet} draw every eye in the room.", C.emote, ROLEPLAY),
            Line("Suffer, as it should be.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(19244, "Spell Lock", SOMETIMES, SOMETIMES_CD, {
            Line("No spells for you, {target}.", C.say, ROLEPLAY),
            Line("grins as {pet} snaps {target}'s spell in two.", C.emote, ROLEPLAY),
            Line("Good dog.", C.say, ROLEPLAY),
        })),
        ByPet(Trigger(19505, "Devour Magic", SOMETIMES, SOMETIMES_CD, {
            Line("Eat it up, {pet}.", C.say, ROLEPLAY),
            Line("watches {pet} gulp down the magic on {target}.", C.emote, ROLEPLAY),
            Line("Tasty, isn't it?", C.say, ROLEPLAY),
        })),

        Trigger(18708, "Fel Domination", SELDOM, SELDOM_CD, {
            Line("snaps {their} fingers. A demon, now.", C.emote, ROLEPLAY),
            Line("Come. Quickly.", C.say, ROLEPLAY),
            Line("No time for ritual.", C.say, ROLEPLAY),
        }),
        Trigger(18788, "Demonic Sacrifice", SELDOM, SELDOM_CD, {
            Line("Thank you for your service.", C.say, ROLEPLAY),
            Line("drains {their} demon into {themself}.", C.emote, ROLEPLAY),
            Line("Your power is mine now.", C.say, ROLEPLAY, For(DEMONOLOGY)),
        }),
        Trigger(19028, "Soul Link", SOMETIMES, SOMETIMES_CD, {
            Line("Your pain is mine now, {pet}. Try not to waste it.", C.say, ROLEPLAY),
            Line("links {their} soul to {their} demon.", C.emote, ROLEPLAY),
            Line("We share the pain now.", C.say, ROLEPLAY),
            Line("You hurt, I hurt less.", C.say, ROLEPLAY),
        }),
        Trigger(755, "Health Funnel", SOMETIMES, SOMETIMES_CD, {
            Line("Drink, {pet}. Don't get used to it.", C.say, ROLEPLAY),
            Line("Don't look at me like that, {pet}. Just drink.", C.say, ROLEPLAY, { pet = { P.succubus } }),
            Line("Stop whining and drink, {pet}.", C.say, ROLEPLAY, { pet = { P.imp } }),
            Line("Stay with me, {target}.", C.say, ROLEPLAY),
            Line("pours {their} own life into {target}.", C.emote, ROLEPLAY),
            Line("Don't make me summon another one.", C.say, ROLEPLAY),
        }),
        Trigger(1122, "Inferno", SELDOM, SELDOM_CD, {
            Line("/cackle", C.game, ROLEPLAY),
            Line("calls an infernal down from the sky.", C.emote, ROLEPLAY),
            Line("Incoming!", C.yell, SOLO),
        }),
        Trigger(18540, "Ritual of Doom", SELDOM, SELDOM_CD, {
            Line("begins a ritual of doom.", C.emote, ROLEPLAY),
            Line("Someone is going to regret this.", C.say, ROLEPLAY),
            Line("Hold hands, everyone.", C.say, ROLEPLAY),
        }),
        Trigger(5784, "Summon Felsteed", SOMETIMES, SOMETIMES_CD, {
            Line("calls a felsteed wreathed in flame.", C.emote, ROLEPLAY),
            Line("To me, steed.", C.say, ROLEPLAY),
            Line("Ride.", C.say, ROLEPLAY),
        }),
        Trigger(23161, "Summon Dreadsteed", SOMETIMES, SOMETIMES_CD, {
            Line("summons a dreadsteed from the Nether.", C.emote, ROLEPLAY),
            Line("Hard won. Worth it.", C.say, ROLEPLAY),
            Line("Make way.", C.say, ROLEPLAY),
        }),

        -- Utility.
        Trigger(698, "Ritual of Summoning", SELDOM, SELDOM_CD, {
            Comics(Line("Avengers... assemble.", C.say, ROLEPLAY)),
            Line("/beckon", C.game, ROLEPLAY),
            Line("Click the portal, everyone. Please.", C.say, ROLEPLAY),
            Line("opens a ritual circle.", C.emote, ROLEPLAY),
            Line("Who wants to come along?", C.say, ROLEPLAY),
            Line("Summoning, click the portal", C.smart, CALLOUT),
        }),
        D.SmartResRez(Trigger(20707, "Soulstone Resurrection", SELDOM, SELDOM_CD, {
            Line("Your soul is safe with me, {target}.", C.say, ROLEPLAY, OTHER),
            Line("binds {target}'s soul to a stone.", C.emote, ROLEPLAY, OTHER),
            Line("Insurance.", C.say, ROLEPLAY),
            Line("keeps {their} own soul in a stone.", C.emote, ROLEPLAY, SELF),
            Line("Soulstone on {target}", C.smart, CALLOUT),
        })),
        -- The stones by a rank both clients name without "(Minor)" and the like; on Classic the
        -- other ranks match by that name too.
        Trigger(20022, "Create Soulstone", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("This stone has a lot of soul. Funky, even.", C.say, ROLEPLAY)),
            Line("cuts a soul into a stone.", C.emote, ROLEPLAY),
            Line("Who wants to live twice?", C.say, ROLEPLAY),
            Line("A soul, set in stone.", C.say, ROLEPLAY),
        }),
        Trigger(5699, "Create Healthstone", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Cookies, anyone? Only a little soul in each.", C.say, ROLEPLAY)),
            Line("Cookies! Come and get them.", C.say, ROLEPLAY),
            Line("presses a soul into a glowing green stone.", C.emote, ROLEPLAY),
            Line("Healthstones are up.", C.say, ROLEPLAY),
        }),
        Trigger(2362, "Create Spellstone", SOMETIMES, SOMETIMES_CD, {
            Line("binds a little power into a stone.", C.emote, ROLEPLAY),
            Line("For later.", C.say, ROLEPLAY),
            Line("A stone for every occasion.", C.say, ROLEPLAY),
        }),
        Trigger(17951, "Create Firestone", SOMETIMES, SOMETIMES_CD, {
            Line("sets a stone burning.", C.emote, ROLEPLAY),
            Line("Hot to the touch.", C.say, ROLEPLAY),
            Line("Fire in my pocket.", C.say, ROLEPLAY),
        }),
        Trigger(687, "Demon Skin", OFTEN, OFTEN_CD, {
            Line("hardens {their} skin with fel power.", C.emote, ROLEPLAY),
            Line("Thick skin.", C.say, ROLEPLAY),
            Line("A little demon never hurt.", C.say, ROLEPLAY),
        }),
        Trigger(706, "Demon Armor", OFTEN, OFTEN_CD, {
            Line("wears fel power like armor.", C.emote, ROLEPLAY),
            Line("Armored by the Burning Legion. Ironic.", C.say, ROLEPLAY),
            Line("Ready.", C.say, ROLEPLAY),
        }),
        Trigger(6229, "Shadow Ward", SOMETIMES, SOMETIMES_CD, {
            Line("Shadow? On me? Please.", C.say, ROLEPLAY),
            Line("draws a ward against the dark.", C.emote, ROLEPLAY),
            Line("I know shadow. It knows me.", C.say, ROLEPLAY),
        }),
        Trigger(5697, "Unending Breath", SOMETIMES, SOMETIMES_CD, {
            Line("Breathe easy, {target}.", C.say, ROLEPLAY, OTHER),
            Line("gives {target} lungs like a fish.", C.emote, ROLEPLAY, OTHER),
            Line("Who needs air?", C.say, ROLEPLAY),
        }),
        Trigger(
            132,
            ByClient("Detect Invisibility", "Detect Lesser Invisibility", "Detect Invisibility"),
            SOMETIMES,
            SOMETIMES_CD,
            {
                Line("Nothing hides from me, {target}.", C.say, ROLEPLAY),
                Line("narrows {their} eyes and sees the unseen.", C.emote, ROLEPLAY),
                Line("I see you.", C.say, ROLEPLAY),
            }
        ),
        Trigger(126, "Eye of Kilrogg", SOMETIMES, SOMETIMES_CD, {
            Line("sends a floating eye ahead.", C.emote, ROLEPLAY),
            Line("Let's have a look.", C.say, ROLEPLAY),
            Line("goes very still, looking elsewhere.", C.emote, ROLEPLAY),
        }),
        Trigger(5500, "Sense Demons", SOMETIMES, SOMETIMES_CD, {
            Line("sniffs the air for brimstone.", C.emote, ROLEPLAY),
            Line("Demons near. I can tell.", C.say, ROLEPLAY),
            Line("Smell that? Sulfur.", C.say, ROLEPLAY),
        }),

        -- WoW: Forever's own.
        ForeverOnly(Trigger(713, "Summon Incubus", SOMETIMES, SOMETIMES_CD, {
            Line("Come, darling. We have work.", C.say, ROLEPLAY),
            Line("summons an incubus with a crooked smile.", C.emote, ROLEPLAY),
            Line("Don't let his charm fool you.", C.say, ROLEPLAY),
        })),
        ForeverOnly(Bane(1225228, "Bane of Havoc", "Everything I give you, {target}, you get twice.")),
        ForeverAndSoD(Trigger(412758, "Incinerate", OFTEN, OFTEN_CD, {
            Line("Burn, {target}.", C.say, ROLEPLAY),
            Line("incinerates {target} in fel flame.", C.emote, ROLEPLAY),
            Line("Ashes to ashes.", C.say, ROLEPLAY, For(DESTRUCTION)),
        })),
        ForeverOnly(Trigger(1316697, "Wrack", OFTEN, OFTEN_CD, {
            Line("Come apart, {target}. Slowly.", C.say, ROLEPLAY),
            Line("tears at {target} from within with a twist of shadow.", C.emote, ROLEPLAY),
            Line("Every curse hurts more now, {target}.", C.say, ROLEPLAY, For(AFFLICTION)),
        })),
        -- WoW: Forever teaches the rune's spell, the same ID.
        ForeverAndSoD(Trigger(437169, "Portal of Summoning", SELDOM, SELDOM_CD, {
            Line("Two of you, click the portal. Someone's coming.", C.say, ROLEPLAY),
            Line("opens a ritual portal for summoning.", C.emote, ROLEPLAY),
            Line("Who's late this time?", C.say, ROLEPLAY),
            Line("Summoning portal up, two clickers needed", C.smart, CALLOUT),
        })),

        -- The Season of Discovery's own runes, those cast by hand.
        SoDOnly(Trigger(403629, "Chaos Bolt", SOMETIMES, SOMETIMES_CD, {
            Line("Chaos, take {target}!", C.say, ROLEPLAY),
            Line("hurls a bolt of raw chaos at {target}.", C.emote, ROLEPLAY),
            Line("Nothing stops chaos, {target}.", C.say, ROLEPLAY),
            Line("Burn it all.", C.say, ROLEPLAY, For(DESTRUCTION)),
        })),
        SoDOnly(Trigger(426320, "Shadowflame", SOMETIMES, SOMETIMES_CD, {
            Line("Shadow and flame, {target}.", C.say, ROLEPLAY),
            Line("breathes a cone of black fire at {target}.", C.emote, ROLEPLAY),
            Line("Darkness burns too.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(403501, "Haunt", OFTEN, OFTEN_CD, {
            Line("Something follows you now, {target}.", C.say, ROLEPLAY),
            Line("sends a wailing soul to haunt {target}.", C.emote, ROLEPLAY),
            Line("Boo.", C.say, ROLEPLAY),
            Line("You'll never sleep again, {target}.", C.say, ROLEPLAY, For(AFFLICTION)),
        })),
        SoDOnly(Trigger(427717, "Unstable Affliction", OFTEN, OFTEN_CD, {
            Line("Dispel that, {target}. I dare whoever tries.", C.say, ROLEPLAY),
            Line("lays a twitching, unstable curse on {target}.", C.emote, ROLEPLAY),
            Line("Handle with care.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(403789, "Metamorphosis", SELDOM, SELDOM_CD, {
            Line("Behold my true form!", C.yell, SOLO),
            Line("twists and grows into a towering demon.", C.emote, ROLEPLAY),
            Line("You should see your face.", C.say, ROLEPLAY),
            Line("The demon within is out.", C.say, ROLEPLAY, For(DEMONOLOGY)),
        })),
        SoDOnly(Trigger(427725, "Immolation Aura", SOMETIMES, SOMETIMES_CD, {
            Line("Come closer. I'm warm.", C.say, ROLEPLAY),
            Line("bursts into a ring of fel fire.", C.emote, ROLEPLAY),
            Line("Everything near me burns.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(427733, "Summon Felguard", SOMETIMES, SOMETIMES_CD, {
            Line("Rise, Felguard. We have work.", C.say, ROLEPLAY),
            Line("summons a hulking felguard with a wicked axe.", C.emote, ROLEPLAY),
            Line("Mind the axe.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425463, "Demonic Grace", SOMETIMES, SOMETIMES_CD, {
            Line("Try to keep up.", C.say, ROLEPLAY),
            Line("moves with a demon's unnatural grace.", C.emote, ROLEPLAY),
            Line("Light on my feet. Fel on my mind.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(440882, "Infernal Armor", SOMETIMES, SOMETIMES_CD, {
            Line("Hit me. I dare you.", C.say, ROLEPLAY),
            Line("cloaks {themself} in burning infernal stone.", C.emote, ROLEPLAY),
            Line("Hard as an infernal.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(426195, "Vengeance", SELDOM, SELDOM_CD, {
            Line("You'll pay for that.", C.say, ROLEPLAY),
            Line("feeds on {their} own wounds and grows stronger.", C.emote, ROLEPLAY),
            Line("Vengeance is mine!", C.yell, SOLO),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(30283, "Shadowfury", SOMETIMES, SOMETIMES_CD, {
            Line("Down, all of you!", C.yell, SOLO),
            Line("slams a wave of shadowflame into the ground.", C.emote, ROLEPLAY),
            Line("Stay put.", C.say, ROLEPLAY, For(DESTRUCTION)),
        })),
        FromTbc(Trigger(27243, "Seed of Corruption", SOMETIMES, SOMETIMES_CD, {
            Line("Grow, little seed.", C.say, ROLEPLAY),
            Line("plants a seed of corruption deep in {target}.", C.emote, ROLEPLAY),
            Line("When you burst, {target}, take your friends with you.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(28176, "Fel Armor", OFTEN, OFTEN_CD, {
            Line("Fel fire, guard me.", C.say, ROLEPLAY),
            Line("wraps {themself} in green, crackling fel armor.", C.emote, ROLEPLAY),
            Line("Power has a price. I'm paying it.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(29858, "Soulshatter", SELDOM, SELDOM_CD, {
            Line("You didn't see anything.", C.say, ROLEPLAY),
            Line("crushes a soul shard, and every eye turns away.", C.emote, ROLEPLAY),
            Line("Look elsewhere. Please.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(29893, "Ritual of Souls", SELDOM, SELDOM_CD, {
            Line("Cookies, anyone? A whole well of them.", C.say, ROLEPLAY),
            Line("raises a soulwell with grim ceremony.", C.emote, ROLEPLAY),
            Line("Two clicks, I need two helpers.", C.say, ROLEPLAY),
            Line("Soulwell ritual: two clicks please", C.smart, CALLOUT),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(48018, "Demonic Circle: Summon", SOMETIMES, SOMETIMES_CD, {
            Line("draws a glowing circle on the ground.", C.emote, ROLEPLAY),
            Line("A way out. Always have a way out.", C.say, ROLEPLAY),
            Line("Remember this spot.", C.say, ROLEPLAY),
        })),
        FromWrath(Trigger(48020, "Demonic Circle: Teleport", SOMETIMES, SOMETIMES_CD, {
            Line("Not here anymore.", C.say, ROLEPLAY),
            Line("vanishes and reappears in {their} circle.", C.emote, ROLEPLAY),
            Line("Told you. Always a way out.", C.say, ROLEPLAY),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(105174, "Hand of Gul'dan", SOMETIMES, SOMETIMES_CD, {
            Line("Gul'dan's hand, crush {target}!", C.yell, SOLO),
            Line("drops a burning fist of shadow onto {target}.", C.emote, ROLEPLAY),
            Line("A gift from an old master.", C.say, ROLEPLAY, For(DEMONOLOGY)),
        })),
        FromMists(Trigger(80240, "Havoc", SOMETIMES, SOMETIMES_CD, {
            Line("Twice the fire, {target}.", C.say, ROLEPLAY),
            Line("marks {target} to share every spell that follows.", C.emote, ROLEPLAY),
            Line("Let chaos spread.", C.say, ROLEPLAY, For(DESTRUCTION)),
        })),
        FromMists(Trigger(86121, "Soul Swap", SOMETIMES, SOMETIMES_CD, {
            Line("Your curses, {target}. I'll move them.", C.say, ROLEPLAY),
            Line("pulls the afflictions out of {target} with one hand.", C.emote, ROLEPLAY),
            Line("Nothing goes to waste.", C.say, ROLEPLAY, For(AFFLICTION)),
        })),
        FromMists(Trigger(109151, "Demonic Leap", SOMETIMES, SOMETIMES_CD, {
            Line("Out of my way!", C.yell, SOLO),
            Line("leaps across the field on demon legs.", C.emote, ROLEPLAY),
            Line("Hooves are faster.", C.say, ROLEPLAY),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Back to my tower. Don't touch anything.", C.say, ROLEPLAY),
            Line("dismisses the demon and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("Enough souls for one day.", C.say, ROLEPLAY),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.WARLOCK, {
    Incinerate = 29722,
    ["Unstable Affliction"] = 30108,
    ["Summon Felguard"] = 30146,
})

D.AlsoWrath(BC.classDefaults.WARLOCK, {
    ["Chaos Bolt"] = 50796,
    Haunt = 48181,
    Metamorphosis = 47241,
    Shadowflame = 47897,
    ["Immolation Aura"] = 50589,
})
D.OnWrath(BC.classDefaults.WARLOCK, {
    ["Summon Felsteed"] = { name = "Felsteed" },
    ["Summon Dreadsteed"] = { name = "Dreadsteed" },
    ["Curse of Recklessness"] = false,
    ["Curse of Shadow"] = false,
    ["Siphon Life"] = false,
})

-- Mists of Pandaria Classic: the spells its warlock no longer has, and the new names and IDs.
D.OnMists(BC.classDefaults.WARLOCK, {
    ["Amplify Curse"] = false,
    ["Chaos Bolt"] = { spell = 116858 },
    ["Consume Shadows"] = { name = "Shadow Bulwark", spell = 17767 },
    ["Create Firestone"] = false,
    ["Create Healthstone"] = { spell = 6201 },
    ["Create Soulstone"] = false,
    ["Create Spellstone"] = false,
    ["Curse of Agony"] = { name = "Agony", spell = 980 },
    ["Curse of Doom"] = false,
    ["Curse of Tongues"] = false,
    ["Curse of Weakness"] = false,
    ["Death Coil"] = { name = "Mortal Coil", spell = 108396 },
    ["Demon Armor"] = false,
    ["Demon Skin"] = false,
    ["Demonic Sacrifice"] = false,
    ["Detect Invisibility"] = false,
    ["Drain Mana"] = false,
    ["Fel Armor"] = false,
    ["Fel Domination"] = false,
    ["Fire Shield"] = false,
    ["Immolation Aura"] = false,
    Inferno = { name = "Summon Infernal", spell = 1122 },
    Metamorphosis = { spell = 103958 },
    ["Phase Shift"] = false,
    ["Ritual of Doom"] = { name = "Summon Doomguard", spell = 18540 },
    ["Ritual of Souls"] = { name = "Create Soulwell", spell = 29893 },
    ["Searing Pain"] = false,
    ["Sense Demons"] = false,
    ["Shadow Ward"] = { name = "Twilight Ward", spell = 6229 },
    Shadowflame = false,
    ["Soothing Kiss"] = false,
    ["Soul Link"] = false,
    ["Soulstone Resurrection"] = { name = "Soulstone", spell = 20707 },
    ["Spell Lock"] = { spell = 19647 },
})

BC.classTrees.WARLOCK = { affliction = AFFLICTION, demonology = DEMONOLOGY, destruction = DESTRUCTION }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.WARLOCK = {
    [AFFLICTION] = "Interface\\Icons\\Spell_Shadow_DeathCoil",
    [DEMONOLOGY] = "Interface\\Icons\\Spell_Shadow_Metamorphosis",
    [DESTRUCTION] = "Interface\\Icons\\Spell_Shadow_RainOfFire",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give. Every warlock deals damage, so a group role tells nothing.
BC.classSpecTrees.WARLOCK = { [265] = AFFLICTION, [266] = DEMONOLOGY, [267] = DESTRUCTION }
BC.classTreeSpells.WARLOCK = {
    -- Siphon Life, Amplify Curse; Classic's Dark Pact too.
    [AFFLICTION] = ByClient({ 18265, 18288 }, { 18265, 18288, 18220 }),
    [DEMONOLOGY] = { 18708, 18788, 19028 }, -- Fel Domination, Demonic Sacrifice, Soul Link
    [DESTRUCTION] = { 17962, 17877 }, -- Conflagrate, Shadowburn
}
