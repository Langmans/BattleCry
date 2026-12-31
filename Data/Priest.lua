local _, ns = ...

-- The priest's starting set: every trainer spell and talent spell (as Classic has them, the racial
-- priest spells too) and the Hearthstone. Spell IDs are any rank's (every rank counts, matched by
-- name). Every trigger has at least three roleplay lines. Callouts only where the group needs to
-- know: a rez, Power Infusion, Fear Ward, a Lightwell, crowd control (Mind Control, Shackle,
-- Silence) and a fear that scatters the pull. What a priest casts all the time (heals, shields,
-- buffs) has a low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C, R = BC.channels, BC.races
local Trigger, Line, DadJoke, Skyrim, Comics = D.Trigger, D.Line, D.DadJoke, D.Skyrim, D.Comics
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF = D.OTHER, D.SELF
local For, Racial = D.For, D.Racial
local ForeverOnly, ForeverAndSoD, SoDOnly, ByClient = D.ForeverOnly, D.ForeverAndSoD, D.SoDOnly, D.ByClient
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists
local ON = BC.castOn

-- Talent trees in the client's order.
local DISCIPLINE, HOLY, SHADOW = 1, 2, 3

BC.classDefaults.PRIEST = {
    triggers = {
        -- Healing.
        Trigger(2050, "Lesser Heal", OFTEN, OFTEN_CD, {
            Line("Hold still, {target}.", C.say, ROLEPLAY, OTHER),
            Line("touches {target}'s wound with gentle light.", C.emote, ROLEPLAY, OTHER),
            Line("A little light goes a long way.", C.say, ROLEPLAY),
        }),
        Trigger(2054, "Heal", OFTEN, OFTEN_CD, {
            Line("Be whole, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays a glowing hand on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("The Light provides.", C.say, ROLEPLAY),
            Line("mends {their} own wounds with a quiet prayer.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(2060, "Greater Heal", OFTEN, OFTEN_CD, {
            Line("By the Light, rise and fight, {target}!", C.say, ROLEPLAY, OTHER),
            Line("pours holy light into {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Hold on. This one takes a moment.", C.say, ROLEPLAY),
            Line("I have you, {target}. Breathe.", C.say, ROLEPLAY, For(HOLY, ON.other)),
        }),
        Trigger(2061, "Flash Heal", OFTEN, OFTEN_CD, {
            Line("Quick, {target}!", C.say, ROLEPLAY, OTHER),
            Line("flashes light at {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Fast as I can.", C.say, ROLEPLAY),
        }),
        Trigger(139, "Renew", OFTEN, OFTEN_CD, {
            DadJoke(Line("Renew? I hardly knew you.", C.say, ROLEPLAY)),
            Line("Be renewed, {target}.", C.say, ROLEPLAY, OTHER),
            Line("leaves a soft glow on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("It will keep you going.", C.say, ROLEPLAY),
        }),
        Trigger(596, "Prayer of Healing", OFTEN, OFTEN_CD, {
            Line("Light, heal us all.", C.say, ROLEPLAY),
            Line("raises both hands and prays for the whole group.", C.emote, ROLEPLAY),
            Line("Everyone, close to me.", C.say, ROLEPLAY),
            Line("/pray", C.game, ROLEPLAY),
        }),
        Trigger(15237, "Holy Nova", SOMETIMES, SOMETIMES_CD, {
            Line("bursts with holy light.", C.emote, ROLEPLAY),
            Line("Light, shine!", C.yell, SOLO),
            Line("Everyone gets some.", C.say, ROLEPLAY),
        }),
        -- The priest racials: WoW: Forever gives some to other races than Classic does, and makes
        -- Fear Ward and Devouring Plague every priest's; Burning Crusade Classic makes Fear Ward every
        -- priest's and gives Touch of Weakness to Blood Elves too.
        Racial(
            Trigger(13908, "Desperate Prayer", SELDOM, SELDOM_CD, {
                Line("/plead", C.game, ROLEPLAY),
                Line("Light, please!", C.yell, SOLO),
                Line("drops to one knee and prays hard.", C.emote, ROLEPLAY),
                Line("Not like this.", C.say, ROLEPLAY),
            }),
            unpack(ByClient({ R.Dwarf }, { R.Human, R.Dwarf }, nil, {}))
        ),
        Trigger(724, "Lightwell", SELDOM, SELDOM_CD, {
            Line("calls a well of light up out of the ground.", C.emote, ROLEPLAY),
            Line("Drink from the Light, everyone.", C.say, ROLEPLAY),
            Line("Click the well. Please. Anyone.", C.say, ROLEPLAY),
            Line("Lightwell down, click it", C.smart, CALLOUT),
        }),
        D.LightworkRez(D.SmartResRez(Trigger(2006, "Resurrection", SELDOM, SELDOM_CD, {
            Skyrim(Line("Hey, {target}. You're finally awake.", C.say, ROLEPLAY)),
            Line("/pray", C.game, ROLEPLAY),
            Line("Come back to us, {target}.", C.say, ROLEPLAY),
            Line("kneels by {target} and prays.", C.emote, ROLEPLAY),
            Line("Your work is not done, {target}.", C.say, ROLEPLAY),
            Line("Rezzing {target}", C.smart, CALLOUT),
        }))),

        -- Shields and buffs.
        Trigger(17, "Power Word: Shield", OFTEN, OFTEN_CD, {
            DadJoke(Line('The power word is "please". The shield is a bonus.', C.say, ROLEPLAY)),
            Line("Shielded, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a shimmering shield.", C.emote, ROLEPLAY, OTHER),
            Line("Nothing gets through this.", C.say, ROLEPLAY),
            Line("covers {themself} in a shield of light.", C.emote, ROLEPLAY, SELF),
        }),
        Trigger(1243, "Power Word: Fortitude", OFTEN, OFTEN_CD, {
            Line("Stand strong, {target}.", C.say, ROLEPLAY, OTHER),
            Line("blesses {target} with fortitude.", C.emote, ROLEPLAY, OTHER),
            Line("Endure.", C.say, ROLEPLAY),
        }),
        Trigger(21562, "Prayer of Fortitude", SOMETIMES, SOMETIMES_CD, {
            Line("Stand strong, all of you.", C.say, ROLEPLAY),
            Line("blesses the whole group with fortitude.", C.emote, ROLEPLAY),
            Line("Buffs up. Do not die now.", C.say, ROLEPLAY),
        }),
        Trigger(14752, "Divine Spirit", OFTEN, OFTEN_CD, {
            Line("Clear your mind, {target}.", C.say, ROLEPLAY, OTHER),
            Line("touches {target}'s brow with light.", C.emote, ROLEPLAY, OTHER),
            Line("Spirit, rise.", C.say, ROLEPLAY),
        }),
        Trigger(27681, "Prayer of Spirit", SOMETIMES, SOMETIMES_CD, {
            Line("Clear minds, all.", C.say, ROLEPLAY),
            Line("lifts the whole group's spirit.", C.emote, ROLEPLAY),
            Line("Think clearly now.", C.say, ROLEPLAY),
        }),
        Trigger(976, "Shadow Protection", OFTEN, OFTEN_CD, {
            Line("Shadow will not touch you, {target}.", C.say, ROLEPLAY, OTHER),
            Line("draws a ward against shadow on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Darkness, keep away.", C.say, ROLEPLAY),
        }),
        Trigger(27683, "Prayer of Shadow Protection", SOMETIMES, SOMETIMES_CD, {
            Line("Shadow will not touch any of you.", C.say, ROLEPLAY),
            Line("wards the whole group against shadow.", C.emote, ROLEPLAY),
            Line("Keep the dark at bay.", C.say, ROLEPLAY),
        }),
        Trigger(588, "Inner Fire", OFTEN, OFTEN_CD, {
            Line("glows with an inner fire.", C.emote, ROLEPLAY),
            Line("Faith is armor.", C.say, ROLEPLAY),
            Line("The Light burns within.", C.say, ROLEPLAY),
        }),
        Racial(
            Trigger(6346, "Fear Ward", SELDOM, SELDOM_CD, {
                Line("/comfort", C.game, ROLEPLAY),
                Line("Fear has no hold on you, {target}.", C.say, ROLEPLAY, OTHER),
                Line("wards {target} against fear.", C.emote, ROLEPLAY, OTHER),
                Line("Be brave. The Light is with you.", C.say, ROLEPLAY),
                Line("Fear Ward on {target}", C.smart, CALLOUT),
            }),
            unpack(ByClient({}, { R.Dwarf }, {}))
        ),
        Trigger(10060, "Power Infusion", SELDOM, SELDOM_CD, {
            Comics(Line("With great power comes great responsibility, {target}.", C.say, ROLEPLAY, OTHER)),
            Line("/cheer", C.game, ROLEPLAY),
            Line("Go, {target}! Burn bright!", C.say, ROLEPLAY, OTHER),
            Line("floods {target} with power.", C.emote, ROLEPLAY, OTHER),
            Line("Make it count, {target}.", C.say, ROLEPLAY, OTHER),
            Line("PI on {target}", C.smart, CALLOUT),
        }),
        Trigger(14751, "Inner Focus", SOMETIMES, SOMETIMES_CD, {
            Line("/ponder", C.game, ROLEPLAY),
            Line("closes {their} eyes and focuses.", C.emote, ROLEPLAY),
            Line("Quiet. I need to think.", C.say, ROLEPLAY),
            Line("breathes in slowly.", C.emote, ROLEPLAY),
        }),
        Trigger(1706, "Levitate", SOMETIMES, SOMETIMES_CD, {
            Line("Look, no feet.", C.say, ROLEPLAY),
            Line("floats gently off the ground.", C.emote, ROLEPLAY),
            Line("Mind the drop, {target}.", C.say, ROLEPLAY, OTHER),
        }),
        Racial(
            Trigger(2651, "Elune's Grace", SOMETIMES, SOMETIMES_CD, {
                Line("Elune, guide my steps.", C.say, ROLEPLAY),
                Line("shimmers in silver moonlight.", C.emote, ROLEPLAY),
                Line("The moon watches over me.", C.say, ROLEPLAY),
            }),
            R.NightElf
        ),
        Racial(
            Trigger(13896, "Feedback", SOMETIMES, SOMETIMES_CD, {
                Line("Your magic will burn you.", C.say, ROLEPLAY),
                Line("hums with a strange feedback.", C.emote, ROLEPLAY),
                Line("Try it. See what happens.", C.say, ROLEPLAY),
            }),
            R.Human
        ),
        Racial(
            Trigger(18137, "Shadowguard", SOMETIMES, SOMETIMES_CD, {
                Line("is wreathed in whispering shadows.", C.emote, ROLEPLAY),
                Line("The shadows guard me.", C.say, ROLEPLAY),
                Line("Touch me and regret it.", C.say, ROLEPLAY),
            }),
            R.Troll
        ),
        Racial(
            Trigger(2652, "Touch of Weakness", SOMETIMES, SOMETIMES_CD, {
                Line("Strike me. You will weaken.", C.say, ROLEPLAY),
                Line("trails a cold, sapping darkness.", C.emote, ROLEPLAY),
                Line("Go on. Hit me.", C.say, ROLEPLAY),
            }),
            unpack(ByClient({ R.Scourge }, { R.Scourge }, { R.Scourge, R.BloodElf }))
        ),

        -- Dispels.
        Trigger(527, "Dispel Magic", OFTEN, OFTEN_CD, {
            Line("Begone, foul magic.", C.say, ROLEPLAY),
            Line("unravels the magic on {target}.", C.emote, ROLEPLAY),
            Line("Let me get that off you, {target}.", C.say, ROLEPLAY, OTHER),
        }),
        Trigger(528, "Cure Disease", OFTEN, OFTEN_CD, {
            Line("Be clean, {target}.", C.say, ROLEPLAY, OTHER),
            Line("burns the sickness out of {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Plague has no place here.", C.say, ROLEPLAY),
        }),
        Trigger(552, "Abolish Disease", OFTEN, OFTEN_CD, {
            Line("The sickness will pass, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays a cleansing prayer on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("No plague survives the Light.", C.say, ROLEPLAY),
        }),

        -- Holy and Discipline damage.
        Trigger(585, "Smite", OFTEN, OFTEN_CD, {
            DadJoke(Line("Smite makes right.", C.say, ROLEPLAY)),
            Line("Smite!", C.yell, SOLO),
            Line("calls down holy wrath on {target}.", C.emote, ROLEPLAY),
            Line("The Light judges you, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(14914, "Holy Fire", SOMETIMES, SOMETIMES_CD, {
            Line("Burn, {target}.", C.say, ROLEPLAY),
            Line("sets {target} ablaze with holy fire.", C.emote, ROLEPLAY),
            Line("Holy fire cleanses all.", C.say, ROLEPLAY),
        }),
        Racial(
            Trigger(10797, "Starshards", SOMETIMES, SOMETIMES_CD, {
                Line("calls the stars down on {target}.", C.emote, ROLEPLAY),
                Line("Elune's wrath, {target}.", C.say, ROLEPLAY),
                Line("Look up, {target}.", C.say, ROLEPLAY),
            }),
            R.NightElf
        ),
        Trigger(8129, "Mana Burn", SOMETIMES, SOMETIMES_CD, {
            Line("Your power is mine to burn, {target}.", C.say, ROLEPLAY),
            Line("burns away {target}'s mana.", C.emote, ROLEPLAY),
            Line("Out of mana already, {target}?", C.say, ROLEPLAY),
        }),

        -- Shadow.
        Trigger(589, "Shadow Word: Pain", OFTEN, OFTEN_CD, {
            Line("Suffer, {target}.", C.say, ROLEPLAY),
            Line("whispers a word of pain at {target}.", C.emote, ROLEPLAY),
            Line("It hurts, doesn't it?", C.say, ROLEPLAY, For(SHADOW)),
        }),
        Trigger(8092, "Mind Blast", OFTEN, OFTEN_CD, {
            Line("Your mind is mine, {target}.", C.say, ROLEPLAY),
            Line("lashes {target}'s mind.", C.emote, ROLEPLAY),
            Line("Think about this, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(15407, "Mind Flay", OFTEN, OFTEN_CD, {
            Line("flays {target}'s mind slowly.", C.emote, ROLEPLAY),
            Line("Shh. Let it happen.", C.say, ROLEPLAY),
            Line("The whispers are louder now, {target}.", C.say, ROLEPLAY),
        }),
        Racial(
            Trigger(2944, "Devouring Plague", SOMETIMES, SOMETIMES_CD, {
                Line("Rot, {target}.", C.say, ROLEPLAY),
                Line("breathes a sickly plague onto {target}.", C.emote, ROLEPLAY),
                Line("Your life feeds mine.", C.say, ROLEPLAY),
            }),
            unpack(ByClient({}, { R.Scourge }))
        ),
        Racial(
            Trigger(9035, "Hex of Weakness", SOMETIMES, SOMETIMES_CD, {
                Line("hexes {target} with a curse of weakness.", C.emote, ROLEPLAY),
                Line("Feel your strength go, {target}.", C.say, ROLEPLAY),
                Line("Weak. So weak.", C.say, ROLEPLAY),
            }),
            R.Troll
        ),
        Trigger(15286, "Vampiric Embrace", SOMETIMES, SOMETIMES_CD, {
            Line("Your pain feeds us, {target}.", C.say, ROLEPLAY),
            Line("drinks {target}'s suffering.", C.emote, ROLEPLAY),
            Line("Share the pain.", C.say, ROLEPLAY),
        }),
        Trigger(15473, "Shadowform", SELDOM, SELDOM_CD, {
            Line("/gloat", C.game, ROLEPLAY),
            Line("melts into living shadow.", C.emote, ROLEPLAY),
            Line("Embrace the shadow.", C.say, ROLEPLAY),
            Line("The Light? It's overrated.", C.say, ROLEPLAY),
        }),
        Trigger(586, "Fade", OFTEN, OFTEN_CD, {
            Line("/shy", C.game, ROLEPLAY),
            Line("fades into the background.", C.emote, ROLEPLAY),
            Line("You did not see me.", C.say, ROLEPLAY),
            Line("Nothing to see here.", C.say, ROLEPLAY),
        }),

        -- Control.
        Trigger(8122, "Psychic Scream", SELDOM, SELDOM_CD, {
            DadJoke(Line("I scream, you scream, everyone runs away screaming.", C.say, ROLEPLAY)),
            Line("/shoo", C.game, ROLEPLAY),
            Line("screams a scream that is not quite sound.", C.emote, ROLEPLAY),
            Line("Get away from me!", C.yell, SOLO),
            Line("Run. All of you.", C.say, ROLEPLAY),
            Line("Fearing, mind the adds", C.smart, CALLOUT),
        }),
        Trigger(605, "Mind Control", SELDOM, SELDOM_CD, {
            Line("/cackle", C.game, ROLEPLAY),
            Line("You belong to me now, {target}.", C.say, ROLEPLAY),
            Line("takes hold of {target}'s mind.", C.emote, ROLEPLAY),
            Line("Dance for me, {target}.", C.say, ROLEPLAY),
            Line("MC on {target}", C.smart, CALLOUT),
        }),
        Trigger(15487, "Silence", SELDOM, SELDOM_CD, {
            Line("Hush, {target}.", C.say, ROLEPLAY),
            Line("presses a finger to {their} lips at {target}.", C.emote, ROLEPLAY),
            Line("Not another word, {target}.", C.say, ROLEPLAY),
            Line("Silenced {target}", C.smart, CALLOUT),
        }),
        Trigger(9484, "Shackle Undead", SELDOM, SELDOM_CD, {
            Line("Be still, {target}.", C.say, ROLEPLAY),
            Line("binds {target} in chains of light.", C.emote, ROLEPLAY),
            Line("Rest. You have walked enough, {target}.", C.say, ROLEPLAY),
            Line("Shackled {target}", C.smart, CALLOUT),
        }),
        Trigger(453, "Mind Soothe", SOMETIMES, SOMETIMES_CD, {
            Line("/soothe", C.game, ROLEPLAY),
            Line("Calm, {target}. Calm.", C.say, ROLEPLAY),
            Line("soothes {target}'s mind.", C.emote, ROLEPLAY),
            Line("Nothing to fight about here, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2096, "Mind Vision", SOMETIMES, SOMETIMES_CD, {
            Line("looks through {target}'s eyes.", C.emote, ROLEPLAY),
            Line("Let me see what you see, {target}.", C.say, ROLEPLAY),
            Line("goes still, eyes far away.", C.emote, ROLEPLAY),
        }),

        -- WoW: Forever's own, both a Season of Discovery rune teaches too.
        ForeverAndSoD(Trigger(402174, "Penance", SOMETIMES, SOMETIMES_CD, {
            Line("Repent, {target}.", C.say, ROLEPLAY, { on = { ON.enemy } }),
            Line("Hold on, {target}. The Light mends.", C.say, ROLEPLAY, { on = { ON.friend } }),
            Line("sends a volley of holy light at {target}.", C.emote, ROLEPLAY),
            Line("Penance, given and taken.", C.say, ROLEPLAY, For(DISCIPLINE)),
        })),
        ForeverAndSoD(Trigger(401937, "Binding Heal", SOMETIMES, SOMETIMES_CD, {
            Line("One for you, {target}, one for me.", C.say, ROLEPLAY, OTHER),
            Line("binds {their} own wounds and {target}'s with one prayer.", C.emote, ROLEPLAY, OTHER),
            Line("We heal together.", C.say, ROLEPLAY),
        })),
        -- WoW: Forever's racial priest spells.
        ForeverOnly(Racial(
            Trigger(1277370, "Divine Grace", SELDOM, SELDOM_CD, {
                Line("Grace, {target}. Hold on.", C.say, ROLEPLAY, OTHER),
                Line("calls down divine grace on {target}.", C.emote, ROLEPLAY, OTHER),
                Line("The Light is merciful.", C.say, ROLEPLAY),
            }),
            R.Human
        )),
        ForeverOnly(Racial(
            Trigger(1277331, "Chastise", SOMETIMES, SOMETIMES_CD, {
                Line("Stay right there, {target}.", C.say, ROLEPLAY),
                Line("chastises {target} with holy fire.", C.emote, ROLEPLAY),
                Line("You've been very bad, {target}.", C.say, ROLEPLAY),
            }),
            R.Dwarf
        )),
        ForeverOnly(Racial(
            Trigger(1277324, "Dark Sacrifice", SOMETIMES, SOMETIMES_CD, {
                Line("Blood for mana. A fair trade.", C.say, ROLEPLAY),
                Line("gives up a little more of {their} unlife.", C.emote, ROLEPLAY),
                Line("I wasn't using it anyway.", C.say, ROLEPLAY),
            }),
            R.Scourge
        )),
        ForeverOnly(Racial(
            Trigger(1277455, "Confounding Flash", SELDOM, SELDOM_CD, {
                Line("Look, a distraction!", C.say, ROLEPLAY),
                Line("sets off a dazzling, confusing flash.", C.emote, ROLEPLAY),
                Line("Which way is up?", C.say, ROLEPLAY),
                Line("Flash: they're disoriented", C.smart, CALLOUT),
            }),
            R.Gnome
        )),
        ForeverOnly(Racial(
            Trigger(1277462, "Contingency Plan", SELDOM, SELDOM_CD, {
                Line("I've planned for this, {target}.", C.say, ROLEPLAY, OTHER),
                Line("wraps {target} in a ward, just in case.", C.emote, ROLEPLAY, OTHER),
                Line("Always have a backup.", C.say, ROLEPLAY),
                Line("Contingency Plan on {target}", C.smart, CALLOUT, OTHER),
            }),
            R.Gnome
        )),

        -- The Season of Discovery's runes, those cast by hand. Callouts where the group needs to
        -- know: Pain Suppression and Power Word: Barrier.
        -- Heals.
        SoDOnly(Trigger(401946, "Circle of Healing", OFTEN, OFTEN_CD, {
            Line("Gather close. The Light is for all.", C.say, ROLEPLAY),
            Line("lets a ring of healing light spread through the group.", C.emote, ROLEPLAY),
            Line("Round and round it goes.", C.say, ROLEPLAY, For(HOLY)),
        })),
        -- WoW: Forever's talent has the rune's ID.
        ForeverAndSoD(Trigger(401859, "Prayer of Mending", OFTEN, OFTEN_CD, {
            Line("When the blow lands, the Light answers, {target}.", C.say, ROLEPLAY, OTHER),
            Line("lays a prayer on {target} that will jump to whoever needs it.", C.emote, ROLEPLAY, OTHER),
            Line("Pass it on.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(402004, "Pain Suppression", SELDOM, SELDOM_CD, {
            Line("Hold on, {target}. I've got you.", C.say, ROLEPLAY, OTHER),
            Line("dulls {target}'s pain with a whispered prayer.", C.emote, ROLEPLAY, OTHER),
            Line("You will not break, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Pain Suppression on {target}", C.smart, CALLOUT, OTHER),
        })),
        SoDOnly(Trigger(425205, "Power Word: Barrier", SELDOM, SELDOM_CD, {
            Line("Inside the barrier, everyone!", C.yell, SOLO),
            Line("raises a dome of holy light.", C.emote, ROLEPLAY),
            Line("Stand in the dome. Nothing gets through.", C.say, ROLEPLAY),
            Line("Barrier down: stand in it", C.smart, CALLOUT),
        })),
        -- Shadow.
        SoDOnly(Trigger(402668, "Vampiric Touch", OFTEN, OFTEN_CD, {
            Line("Your mana feeds us all, {target}.", C.say, ROLEPLAY),
            Line("lays a cold, draining touch on {target}.", C.emote, ROLEPLAY),
            Line("A sip for everyone.", C.say, ROLEPLAY, For(SHADOW)),
        })),
        SoDOnly(Trigger(425204, "Void Plague", OFTEN, OFTEN_CD, {
            Line("The void takes you slowly, {target}.", C.say, ROLEPLAY),
            Line("breathes a plague of shadow onto {target}.", C.emote, ROLEPLAY),
            Line("Rot from the inside.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(431655, "Mind Spike", OFTEN, OFTEN_CD, {
            Line("Headache, {target}?", C.say, ROLEPLAY),
            Line("drives a spike of shadow into {target}'s mind.", C.emote, ROLEPLAY),
            Line("Think about that, {target}.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(413259, "Mind Sear", SOMETIMES, SOMETIMES_CD, {
            Line("All your minds, burning.", C.say, ROLEPLAY),
            Line("sears every mind around {target}.", C.emote, ROLEPLAY),
            Line("Can you hear the whispers?", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(401955, "Shadow Word: Death", SOMETIMES, SOMETIMES_CD, {
            Line("Die, {target}.", C.say, ROLEPLAY),
            Line("speaks a single word of death at {target}.", C.emote, ROLEPLAY),
            Line("One word is enough.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(431681, "Void Zone", SOMETIMES, SOMETIMES_CD, {
            Line("Don't stand in the void.", C.say, ROLEPLAY),
            Line("tears open a patch of hungry darkness.", C.emote, ROLEPLAY),
            Line("The void is patient.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425294, "Dispersion", SELDOM, SELDOM_CD, {
            Line("fades into a cloud of shadow.", C.emote, ROLEPLAY),
            Line("You can't hurt what isn't there.", C.say, ROLEPLAY),
            Line("Give me a moment. I'm scattered.", C.say, ROLEPLAY),
        })),
        -- Summons.
        SoDOnly(Trigger(401977, "Shadowfiend", SOMETIMES, SOMETIMES_CD, {
            Line("Feed, little shadow.", C.say, ROLEPLAY),
            Line("calls a shadowfiend out of the dark.", C.emote, ROLEPLAY),
            Line("My mana, please.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(402799, "Homunculi", SOMETIMES, SOMETIMES_CD, {
            Line("Go on, my little ones.", C.say, ROLEPLAY),
            Line("summons three grinning homunculi.", C.emote, ROLEPLAY),
            Line("Make yourselves useful.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(402789, "Eye of the Void", SOMETIMES, SOMETIMES_CD, {
            Line("The void is watching you, {target}.", C.say, ROLEPLAY),
            Line("opens an eye of the void above {target}.", C.emote, ROLEPLAY),
            Line("It never blinks.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own, its racial priest spells too.
        FromTbc(Racial(
            Trigger(44041, "Chastise", SOMETIMES, SOMETIMES_CD, {
                Line("Stay right there, {target}.", C.say, ROLEPLAY),
                Line("chastises {target} with holy fire.", C.emote, ROLEPLAY),
                Line("You've been very bad, {target}.", C.say, ROLEPLAY),
            }),
            R.Dwarf,
            R.Draenei
        )),
        FromTbc(Racial(
            Trigger(32548, "Symbol of Hope", SELDOM, SELDOM_CD, {
                Line("Take heart, all of you. Hope is not lost.", C.say, ROLEPLAY),
                Line("raises a shining symbol of hope over the group.", C.emote, ROLEPLAY),
                Line("The Naaru remind us: there is always hope.", C.say, ROLEPLAY),
            }),
            R.Draenei
        )),
        FromTbc(Racial(
            Trigger(32676, "Consume Magic", SOMETIMES, SOMETIMES_CD, {
                Line("Waste not.", C.say, ROLEPLAY),
                Line("drinks the magic off {their} own shoulders.", C.emote, ROLEPLAY),
                Line("A little extra mana never hurt anyone.", C.say, ROLEPLAY),
            }),
            R.BloodElf
        )),
        FromTbc(Trigger(32375, "Mass Dispel", SELDOM, SELDOM_CD, {
            Line("All of it. Gone.", C.say, ROLEPLAY),
            Line("sweeps every spell in the area away in a flash of light.", C.emote, ROLEPLAY),
            Line("Let the Light wipe the slate clean.", C.say, ROLEPLAY),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(47788, "Guardian Spirit", SELDOM, SELDOM_CD, {
            Line("You won't fall, {target}. Not on my watch.", C.say, ROLEPLAY, OTHER),
            Line("calls a guardian spirit to watch over {target}.", C.emote, ROLEPLAY, OTHER),
            Line("An angel on your shoulder, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Guardian Spirit on {target}", C.smart, CALLOUT, OTHER),
        })),
        FromWrath(Trigger(64843, "Divine Hymn", SELDOM, SELDOM_CD, {
            Line("Sing with me, all of you.", C.say, ROLEPLAY),
            Line("raises {their} voice in a hymn of healing light.", C.emote, ROLEPLAY),
            Line("Let the Light hear us!", C.yell, SOLO),
        })),
        FromWrath(Trigger(64901, "Hymn of Hope", SELDOM, SELDOM_CD, {
            Line("Hope, for every caster here.", C.say, ROLEPLAY),
            Line("sings a slow, hopeful hymn.", C.emote, ROLEPLAY),
            Line("Drink from the song.", C.say, ROLEPLAY),
            Line("Hymn of Hope up", C.smart, CALLOUT),
        })),
        FromWrath(Trigger(64044, "Psychic Horror", SOMETIMES, SOMETIMES_CD, {
            Line("Look into the void, {target}.", C.say, ROLEPLAY),
            Line("fills {target}'s mind with nightmares.", C.emote, ROLEPLAY),
            Line("Terrified yet, {target}?", C.say, ROLEPLAY, For(SHADOW)),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(88625, "Holy Word: Chastise", SOMETIMES, SOMETIMES_CD, {
            Line("Stop right there, {target}.", C.say, ROLEPLAY),
            Line("speaks a holy word that stuns {target}.", C.emote, ROLEPLAY),
            Line("One word is enough.", C.say, ROLEPLAY, For(HOLY)),
        })),
        FromMists(Trigger(109964, "Spirit Shell", SELDOM, SELDOM_CD, {
            Line("Every heal a shield, for a while.", C.say, ROLEPLAY),
            Line("wraps {their} prayers in a shell of spirit.", C.emote, ROLEPLAY),
            Line("Get ready. Shields incoming.", C.say, ROLEPLAY, For(DISCIPLINE)),
        })),
        FromMists(Trigger(81700, "Archangel", SELDOM, SELDOM_CD, {
            Line("Wings of light!", C.yell, SOLO),
            Line("spreads shining wings for a moment.", C.emote, ROLEPLAY),
            Line("The Light is pleased.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(108968, "Void Shift", SELDOM, SELDOM_CD, {
            Line("Trade places, {target}. Life for life.", C.say, ROLEPLAY, OTHER),
            Line("swaps {their} life with {target}'s through the void.", C.emote, ROLEPLAY, OTHER),
            Line("Your wounds are mine now, {target}.", C.say, ROLEPLAY, OTHER),
            Line("Void Shift on {target}", C.smart, CALLOUT, OTHER),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time for prayers and a warm bed.", C.say, ROLEPLAY),
            Line("bows {their} head and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("May the Light keep you all until next time.", C.say, ROLEPLAY),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.PRIEST, {
    ["Binding Heal"] = 32546,
    ["Circle of Healing"] = 34861,
    ["Prayer of Mending"] = 33076,
    ["Pain Suppression"] = 33206,
    ["Vampiric Touch"] = 34914,
    ["Shadow Word: Death"] = 32379,
    Shadowfiend = 34433,
})

D.AlsoWrath(BC.classDefaults.PRIEST, { Dispersion = 47585, ["Mind Sear"] = 48045, Penance = 47540 })
-- Wrath dropped the racial priest spells; Desperate Prayer became every priest's talent.
D.OnWrath(BC.classDefaults.PRIEST, {
    ["Desperate Prayer"] = { spell = 19236 },
    ["Elune's Grace"] = false,
    Feedback = false,
    ["Hex of Weakness"] = false,
    Shadowguard = false,
    Starshards = false,
    ["Touch of Weakness"] = false,
    Chastise = false,
    ["Consume Magic"] = false,
    ["Symbol of Hope"] = false,
})

-- Mists of Pandaria Classic: the spells its priest no longer has, and the new names and IDs.
D.OnMists(BC.classDefaults.PRIEST, {
    ["Abolish Disease"] = false,
    ["Cure Disease"] = false,
    ["Dispel Magic"] = { name = "Purify", spell = 527 },
    ["Divine Spirit"] = false,
    Heal = false,
    ["Holy Nova"] = { spell = 23455 },
    ["Inner Focus"] = { spell = 89485 },
    ["Lesser Heal"] = { name = "Heal", spell = 2050 },
    ["Mind Control"] = false,
    ["Mind Soothe"] = false,
    ["Power Word: Fortitude"] = false,
    ["Prayer of Fortitude"] = { name = "Power Word: Fortitude", spell = 21562 },
    ["Prayer of Shadow Protection"] = false,
    ["Prayer of Spirit"] = false,
    ["Shadow Protection"] = false,
})

BC.classTrees.PRIEST = { discipline = DISCIPLINE, holy = HOLY, shadow = SHADOW }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.PRIEST = {
    [DISCIPLINE] = "Interface\\Icons\\Spell_Holy_WordFortitude",
    [HOLY] = "Interface\\Icons\\Spell_Holy_HolyBolt",
    [SHADOW] = "Interface\\Icons\\Spell_Shadow_ShadowWordPain",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give, else the group role (a healer Holy, damage Shadow).
BC.classSpecTrees.PRIEST = { [256] = DISCIPLINE, [257] = HOLY, [258] = SHADOW }
BC.classTreeSpells.PRIEST = {
    [DISCIPLINE] = { 10060, 14751, 14752 }, -- Power Infusion, Inner Focus, Divine Spirit
    [HOLY] = { 724, 15237 }, -- Lightwell, Holy Nova
    [SHADOW] = { 15473, 15286, 15487, 15407 }, -- Shadowform, Vampiric Embrace, Silence, Mind Flay
}
BC.classTreeRoles.PRIEST = { [BC.roles.healer] = HOLY, [BC.roles.damager] = SHADOW }
-- Discipline heals and hits alike: healer on the spells below, damage on any other.
BC.classHybridTrees.PRIEST = { [DISCIPLINE] = true }

-- The priest's spells that heal, shield or bring back: for a Discipline priest they count as a
-- healer's.
local HEALS = {
    ["Lesser Heal"] = true,
    ["Heal"] = true,
    ["Greater Heal"] = true,
    ["Flash Heal"] = true,
    ["Renew"] = true,
    ["Prayer of Healing"] = true,
    ["Holy Nova"] = true,
    ["Desperate Prayer"] = true,
    ["Lightwell"] = true,
    ["Resurrection"] = true,
    ["Power Word: Shield"] = true,
    ["Penance"] = true,
    ["Binding Heal"] = true,
    ["Divine Grace"] = true,
    ["Contingency Plan"] = true,
    ["Circle of Healing"] = true,
    ["Prayer of Mending"] = true,
    ["Pain Suppression"] = true,
    ["Power Word: Barrier"] = true,
}
for _, trigger in ipairs(BC.classDefaults.PRIEST.triggers) do
    trigger.heals = HEALS[trigger.name]
end
