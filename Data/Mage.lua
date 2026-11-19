local _, ns = ...

-- The mage's starting set: every trainer spell and talent spell (as Classic has them, every city's
-- teleport and portal) and the Hearthstone. Spell IDs are any rank's (every rank counts, matched
-- by name). Every trigger has at least three roleplay lines. Callouts only where the group needs
-- to know: Polymorph and a portal going up. What a mage casts all the time (bolts, armors) has a
-- low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke = D.Trigger, D.Line, D.DadJoke
local Comics, Lotr, Meme = D.Comics, D.Lotr, D.Meme
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local OTHER, SELF = D.OTHER, D.SELF
local For = D.For
local ForeverOnly, ClassicOnly, ForeverAndSoD, SoDOnly = D.ForeverOnly, D.ClassicOnly, D.ForeverAndSoD, D.SoDOnly
local Until = D.Until
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists
local ByClient = D.ByClient

-- Talent trees in the client's order.
local ARCANE, FIRE, FROST = 1, 2, 3

---A teleport to a city: the same lines for each, the city named.
---@param spell number
---@param city string
---@return BattleCryTrigger
local function Teleport(spell, city)
    return Trigger(spell, "Teleport: " .. city, SELDOM, SELDOM_CD, {
        Line("/wave", C.game, ROLEPLAY),
        Line("Off to " .. city .. ". Don't wait up.", C.say, ROLEPLAY),
        Line("folds space and steps through to " .. city .. ".", C.emote, ROLEPLAY),
        Line("Walking is for other people.", C.say, ROLEPLAY),
        Lotr(Line("A wizard is never late. I arrive precisely when I mean to.", C.say, ROLEPLAY)),
    })
end

---A portal to a city: the group needs to know it is up.
---@param spell number
---@param city string
---@return BattleCryTrigger
local function Portal(spell, city)
    return Trigger(spell, "Portal: " .. city, SELDOM, SELDOM_CD, {
        Line("/beckon", C.game, ROLEPLAY),
        Line("Portal to " .. city .. ". Step in, mind the edges.", C.say, ROLEPLAY),
        Line("tears open a shimmering door to " .. city .. ".", C.emote, ROLEPLAY),
        Line("No refunds.", C.say, ROLEPLAY),
        Line("Portal to " .. city .. " up", C.smart, CALLOUT),
    })
end

BC.classDefaults.MAGE = {
    triggers = {
        -- Arcane.
        Trigger(5143, "Arcane Missiles", OFTEN, OFTEN_CD, {
            Line("sends a stream of arcane bolts at {target}.", C.emote, ROLEPLAY),
            Line("Pew pew pew.", C.say, ROLEPLAY),
            Line("Hold still, {target}. This takes a moment.", C.say, ROLEPLAY),
        }),
        Trigger(1449, "Arcane Explosion", OFTEN, OFTEN_CD, {
            Meme(Line("More dots! More dots! Oh wait, wrong class.", C.say, ROLEPLAY)),
            Line("goes off like a firework.", C.emote, ROLEPLAY),
            Line("Everyone back!", C.say, ROLEPLAY),
            Line("Boom.", C.say, ROLEPLAY),
        }),
        Trigger(1459, "Arcane Intellect", OFTEN, OFTEN_CD, {
            Line("Think faster, {target}.", C.say, ROLEPLAY, OTHER),
            Line("taps {target} on the forehead. Smarter now.", C.emote, ROLEPLAY, OTHER),
            Line("A little light reading for the mind.", C.say, ROLEPLAY),
        }),
        Trigger(23028, "Arcane Brilliance", SOMETIMES, SOMETIMES_CD, {
            Line("Smart pills for everyone.", C.say, ROLEPLAY),
            Line("brightens every mind in the group.", C.emote, ROLEPLAY),
            Line("You're welcome.", C.say, ROLEPLAY),
        }),
        Trigger(118, "Polymorph", SELDOM, SELDOM_CD, {
            DadJoke(Line("Ewe look different, {target}.", C.say, ROLEPLAY)),
            Line("/chicken", C.game, ROLEPLAY),
            Line("Baa, {target}.", C.say, ROLEPLAY),
            Line("turns {target} into something woolly.", C.emote, ROLEPLAY),
            Line("You look better this way, {target}.", C.say, ROLEPLAY),
            Line("Sheep on {target}", C.smart, CALLOUT),
        }),
        Trigger(2139, "Counterspell", SOMETIMES, SOMETIMES_CD, {
            Line("/no", C.game, ROLEPLAY),
            Line("I don't think so, {target}.", C.say, ROLEPLAY),
            Line("snaps the spell out of {target}'s hands.", C.emote, ROLEPLAY),
            Line("That one was mine to cast.", C.say, ROLEPLAY),
        }),
        Trigger(1953, "Blink", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Blink and you'll miss me.", C.say, ROLEPLAY)),
            Line("/flee", C.game, ROLEPLAY),
            Line("blinks out and back a few yards away.", C.emote, ROLEPLAY),
            Line("Now I'm here.", C.say, ROLEPLAY),
            Line("Personal space, please.", C.say, ROLEPLAY),
        }),
        Trigger(1463, "Mana Shield", SOMETIMES, SOMETIMES_CD, {
            Line("wraps {themself} in crackling mana.", C.emote, ROLEPLAY),
            Line("Hit me. It just costs me.", C.say, ROLEPLAY),
            Line("Mana well spent.", C.say, ROLEPLAY),
        }),
        Trigger(12051, "Evocation", SELDOM, SELDOM_CD, {
            Line("/ponder", C.game, ROLEPLAY),
            Line("Give me a minute. Literally.", C.say, ROLEPLAY),
            Line("breathes in the arcane around {them}.", C.emote, ROLEPLAY),
            Line("Recharging.", C.say, ROLEPLAY),
        }),
        Trigger(604, "Dampen Magic", SOMETIMES, SOMETIMES_CD, {
            Line("Quiet down, magic.", C.say, ROLEPLAY),
            Line("dims the magic around {target}.", C.emote, ROLEPLAY),
            Line("Less boom, please.", C.say, ROLEPLAY),
        }),
        Trigger(1008, "Amplify Magic", SOMETIMES, SOMETIMES_CD, {
            Line("Turn it up, {target}.", C.say, ROLEPLAY, OTHER),
            Line("makes the magic around {target} louder.", C.emote, ROLEPLAY),
            Line("More boom, please.", C.say, ROLEPLAY),
        }),
        Trigger(475, "Remove Lesser Curse", OFTEN, OFTEN_CD, {
            Line("Let me get that, {target}.", C.say, ROLEPLAY, OTHER),
            Line("unpicks the curse on {target}.", C.emote, ROLEPLAY),
            Line("Curses are just bad spellwork.", C.say, ROLEPLAY),
        }),
        Trigger(130, "Slow Fall", SOMETIMES, SOMETIMES_CD, {
            Line("Like a feather, {target}.", C.say, ROLEPLAY, OTHER),
            Line("drifts down gently.", C.emote, ROLEPLAY, SELF),
            Line("Gravity is a suggestion.", C.say, ROLEPLAY),
        }),
        ClassicOnly(Trigger(2855, "Detect Magic", SOMETIMES, SOMETIMES_CD, {
            Line("squints at {target}.", C.emote, ROLEPLAY),
            Line("Let's see what you're hiding, {target}.", C.say, ROLEPLAY),
            Line("Oh, that's interesting.", C.say, ROLEPLAY),
        })),
        Trigger(12043, "Presence of Mind", SELDOM, SELDOM_CD, {
            Line("casts without a moment's pause.", C.emote, ROLEPLAY),
            Line("Instant gratification.", C.say, ROLEPLAY),
            Line("No time to think. Good.", C.say, ROLEPLAY),
        }),
        Trigger(12042, "Arcane Power", SELDOM, SELDOM_CD, {
            Line("crackles with raw arcane power.", C.emote, ROLEPLAY),
            Line("Unlimited power!", C.yell, SOLO),
            Line("Everything, all at once.", C.say, ROLEPLAY, For(ARCANE)),
        }),

        -- Fire.
        Trigger(133, "Fireball", OFTEN, OFTEN_CD, {
            DadJoke(Line("Fireball: this season's hottest trend.", C.say, ROLEPLAY)),
            Line("Catch, {target}!", C.say, ROLEPLAY),
            Line("hurls a ball of fire at {target}.", C.emote, ROLEPLAY),
            Line("Hot hot hot.", C.say, ROLEPLAY),
        }),
        Trigger(2136, "Fire Blast", OFTEN, OFTEN_CD, {
            Line("flicks fire at {target}.", C.emote, ROLEPLAY),
            Line("Warm enough, {target}?", C.say, ROLEPLAY),
            Line("Pop.", C.say, ROLEPLAY),
        }),
        Trigger(2948, "Scorch", OFTEN, OFTEN_CD, {
            Line("singes {target}.", C.emote, ROLEPLAY),
            Line("Just a little toasty, {target}.", C.say, ROLEPLAY),
            Line("Medium rare.", C.say, ROLEPLAY, For(FIRE)),
        }),
        Trigger(2120, "Flamestrike", SOMETIMES, SOMETIMES_CD, {
            Line("calls a pillar of fire down.", C.emote, ROLEPLAY),
            Line("Stand there. Please.", C.say, ROLEPLAY),
            Line("Burn!", C.yell, SOLO),
        }),
        Trigger(11366, "Pyroblast", SOMETIMES, SOMETIMES_CD, {
            Line("/flex", C.game, ROLEPLAY),
            Line("winds up a ball of fire the size of a cart.", C.emote, ROLEPLAY),
            Line("This is going to hurt, {target}.", C.say, ROLEPLAY),
            Line("Big one coming!", C.yell, SOLO),
        }),
        Trigger(11113, "Blast Wave", SOMETIMES, SOMETIMES_CD, {
            Line("Back off!", C.yell, SOLO),
            Line("blows everything away in a ring of fire.", C.emote, ROLEPLAY),
            Line("Personal space!", C.say, ROLEPLAY),
        }),
        Trigger(11129, "Combustion", SELDOM, SELDOM_CD, {
            Line("/cackle", C.game, ROLEPLAY),
            Line("Let it all burn.", C.say, ROLEPLAY),
            Line("bursts into flame, grinning.", C.emote, ROLEPLAY),
        }),
        Trigger(543, "Fire Ward", SOMETIMES, SOMETIMES_CD, {
            Line("Fire? Not on me.", C.say, ROLEPLAY),
            Line("raises a ward against the flames.", C.emote, ROLEPLAY),
            Line("I've played with fire. I know.", C.say, ROLEPLAY),
        }),

        -- Frost.
        Trigger(116, "Frostbolt", OFTEN, OFTEN_CD, {
            Line("Chill, {target}.", C.say, ROLEPLAY),
            Line("hurls a shard of ice at {target}.", C.emote, ROLEPLAY),
            Line("Slow down, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(122, "Frost Nova", SOMETIMES, SOMETIMES_CD, {
            Lotr(Line("You shall not pass!", C.yell, SOLO)),
            DadJoke(Line("Ice to meet you. Now stay.", C.say, ROLEPLAY)),
            Line("/laugh", C.game, ROLEPLAY),
            Line("Chill out.", C.say, ROLEPLAY),
            Line("freezes everything around {them} in place.", C.emote, ROLEPLAY),
            Line("Stay frosty.", C.say, ROLEPLAY, For(FROST)),
        }),
        Trigger(10, "Blizzard", SOMETIMES, SOMETIMES_CD, {
            Meme(Line("Many whelps! Handle it!", C.yell, SOLO)),
            Line("calls down a storm of ice.", C.emote, ROLEPLAY),
            Line("Winter is here.", C.say, ROLEPLAY),
            Line("Bundle up!", C.say, ROLEPLAY),
        }),
        Trigger(120, "Cone of Cold", SOMETIMES, SOMETIMES_CD, {
            Line("breathes a cone of frost.", C.emote, ROLEPLAY),
            Line("Cold, isn't it?", C.say, ROLEPLAY),
            Line("Ice to meet you.", C.say, ROLEPLAY),
        }),
        -- Burning Crusade Classic gave Ice Block and Cold Snap other IDs; its 11958 is Cold Snap.
        Trigger(ByClient(11958, 11958, 45438), "Ice Block", SELDOM, SELDOM_CD, {
            DadJoke(Line("Just chilling. Don't mind me.", C.say, ROLEPLAY)),
            Line("/cold", C.game, ROLEPLAY),
            Line("freezes solid. Nope.", C.emote, ROLEPLAY),
            Line("I'll be in here.", C.say, ROLEPLAY),
            Line("Can't touch this.", C.say, ROLEPLAY),
        }),
        Trigger(ByClient(12472, 12472, 11958), "Cold Snap", SELDOM, SELDOM_CD, {
            Comics(Line("Perfectly balanced, as all things should be.", C.say, ROLEPLAY)),
            Line("snaps {their} fingers. Everything resets.", C.emote, ROLEPLAY),
            Line("Again!", C.say, ROLEPLAY),
            Line("Let's do that twice.", C.say, ROLEPLAY),
        }),
        Trigger(11426, "Ice Barrier", SOMETIMES, SOMETIMES_CD, {
            Line("wraps {themself} in a shell of ice.", C.emote, ROLEPLAY),
            Line("Go ahead. Hit the ice.", C.say, ROLEPLAY),
            Line("Cool as ice.", C.say, ROLEPLAY),
        }),
        Trigger(6143, "Frost Ward", SOMETIMES, SOMETIMES_CD, {
            Line("Frost? I invented frost.", C.say, ROLEPLAY),
            Line("raises a ward against the cold.", C.emote, ROLEPLAY),
            Line("Bring the cold.", C.say, ROLEPLAY),
        }),

        -- Armors.
        Trigger(168, "Frost Armor", OFTEN, OFTEN_CD, {
            Line("frosts over.", C.emote, ROLEPLAY),
            Line("Touch me and freeze.", C.say, ROLEPLAY),
            Line("Bit nippy.", C.say, ROLEPLAY),
        }),
        Trigger(7302, "Ice Armor", OFTEN, OFTEN_CD, {
            Line("wears a coat of ice.", C.emote, ROLEPLAY),
            Line("Ice armor. Very fashionable.", C.say, ROLEPLAY),
            Line("Cold suits me.", C.say, ROLEPLAY),
        }),
        Trigger(6117, "Mage Armor", OFTEN, OFTEN_CD, {
            Line("shimmers with protective runes.", C.emote, ROLEPLAY),
            Line("Robes are armor too.", C.say, ROLEPLAY),
            Line("Ready.", C.say, ROLEPLAY),
        }),

        -- Conjured goods.
        Trigger(587, "Conjure Food", SOMETIMES, SOMETIMES_CD, {
            Lotr(Line("Po-tay-toes! Boil 'em, mash 'em, conjure 'em.", C.say, ROLEPLAY)),
            Line("/eat", C.game, ROLEPLAY),
            Line("pulls bread out of thin air.", C.emote, ROLEPLAY),
            Line("Free food. Don't ask what's in it.", C.say, ROLEPLAY),
        }),
        Trigger(5504, "Conjure Water", SOMETIMES, SOMETIMES_CD, {
            Comics(Line("This drink, I like it. Another!", C.say, ROLEPLAY)),
            DadJoke(Line("Water you all looking at? Grab a bottle.", C.say, ROLEPLAY)),
            Line("/drink", C.game, ROLEPLAY),
            Line("No, I am not a vending machine.", C.say, ROLEPLAY),
            Line("conjures a flask of water. Again.", C.emote, ROLEPLAY),
            Line("Water's up. Form a line.", C.say, ROLEPLAY),
        }),
        Trigger(759, "Conjure Mana Agate", SOMETIMES, SOMETIMES_CD, {
            Line("crystallizes a little mana for later.", C.emote, ROLEPLAY),
            Line("Saving for a rainy day.", C.say, ROLEPLAY),
            Line("Mana in a stone. Handy.", C.say, ROLEPLAY),
        }),

        -- Travel.
        Teleport(3561, "Stormwind"),
        Teleport(3562, "Ironforge"),
        Teleport(3565, "Darnassus"),
        Teleport(3567, "Orgrimmar"),
        Teleport(3563, "Undercity"),
        Teleport(3566, "Thunder Bluff"),
        Portal(10059, "Stormwind"),
        Portal(11416, "Ironforge"),
        Portal(11419, "Darnassus"),
        Portal(11417, "Orgrimmar"),
        Portal(11418, "Undercity"),
        Portal(11420, "Thunder Bluff"),

        -- WoW: Forever's own.
        ForeverOnly(Trigger(1326053, "Frost Blast", OFTEN, OFTEN_CD, {
            Line("Chill out, {target}.", C.say, ROLEPLAY),
            Line("flicks a quick blast of frost at {target}.", C.emote, ROLEPLAY),
            Line("Slow down there, {target}.", C.say, ROLEPLAY, For(FROST)),
        })),
        ForeverAndSoD(Trigger(400574, "Arcane Blast", OFTEN, OFTEN_CD, {
            Line("Arcane, unfiltered.", C.say, ROLEPLAY),
            Line("blasts {target} with raw arcane power.", C.emote, ROLEPLAY),
            Line("More. More!", C.say, ROLEPLAY, For(ARCANE)),
        })),
        ForeverOnly(Trigger(1326079, "Arcane Wrath", SOMETIMES, SOMETIMES_CD, {
            Line("Feel the wrath of the arcane, {target}!", C.yell, SOLO),
            Line("gathers a slow, crackling orb of arcane wrath.", C.emote, ROLEPLAY),
            Line("This one's going to hurt, {target}.", C.say, ROLEPLAY),
        })),
        -- A talent; any rank's ID will do (400640 is rank 2).
        ForeverAndSoD(Trigger(400640, "Ice Lance", OFTEN, OFTEN_CD, {
            Line("Shatter, {target}.", C.say, ROLEPLAY),
            Line("hurls a shard of ice at {target}.", C.emote, ROLEPLAY),
            Line("Frozen things break easily.", C.say, ROLEPLAY, For(FROST)),
        })),
        -- Both clients'; WoW: Forever teaches it earlier.
        Trigger(3552, "Conjure Mana Jade", SOMETIMES, SOMETIMES_CD, {
            Line("crystallizes a little jade-green mana for later.", C.emote, ROLEPLAY),
            Line("A gem for a rainy day.", C.say, ROLEPLAY),
            Line("Mana in a stone. Green, this time.", C.say, ROLEPLAY),
        }),
        Trigger(10053, "Conjure Mana Citrine", SOMETIMES, SOMETIMES_CD, {
            Line("crystallizes a bright yellow gem of mana.", C.emote, ROLEPLAY),
            Line("Citrine. For the long fights.", C.say, ROLEPLAY),
            Line("Mana in a stone. Yellow, now.", C.say, ROLEPLAY),
        }),
        Trigger(10054, "Conjure Mana Ruby", SOMETIMES, SOMETIMES_CD, {
            Line("crystallizes a deep red gem of mana.", C.emote, ROLEPLAY),
            Line("The ruby. Saved for when it counts.", C.say, ROLEPLAY),
            Line("Mana in a stone. The good stuff.", C.say, ROLEPLAY),
        }),
        -- A book on Classic Era and WoW: Forever; TBC Classic has no Cow.
        Until(
            Trigger(28270, "Polymorph: Cow", SELDOM, SELDOM_CD, {
                Line("/moo", C.game, ROLEPLAY),
                Line("Moo, {target}.", C.say, ROLEPLAY),
                Line("turns {target} into a very confused cow.", C.emote, ROLEPLAY),
                DadJoke(Line("Don't have a cow, {target}. Oh, too late.", C.say, ROLEPLAY)),
                Line("Cow on {target}", C.smart, CALLOUT),
            }),
            BC.clients.classic
        ),
        ForeverOnly(Teleport(1297659, "Dalaran")),

        -- The Season of Discovery's runes, those cast by hand.
        -- Arcane.
        SoDOnly(Trigger(400610, "Arcane Barrage", OFTEN, OFTEN_CD, {
            Line("Take all of it, {target}.", C.say, ROLEPLAY),
            Line("lets loose a barrage of arcane missiles at {target}.", C.emote, ROLEPLAY),
            Line("Arcane, rapid fire.", C.say, ROLEPLAY, For(ARCANE)),
        })),
        SoDOnly(Trigger(425124, "Arcane Surge", SOMETIMES, SOMETIMES_CD, {
            Line("Every last drop of mana, {target}!", C.yell, SOLO),
            Line("pours {their} whole reserve of mana into one surge.", C.emote, ROLEPLAY),
            Line("I'll need a drink after this.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(401556, "Living Flame", SOMETIMES, SOMETIMES_CD, {
            Line("Go on, little flame. Find {targetthem}.", C.say, ROLEPLAY),
            Line("sets a living flame drifting toward {target}.", C.emote, ROLEPLAY),
            Line("It has a mind of its own.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(428861, "Displacement", SOMETIMES, SOMETIMES_CD, {
            Line("I was never here.", C.say, ROLEPLAY),
            Line("steps back through a fold in space.", C.emote, ROLEPLAY),
            Line("Back to where I was. Much better.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(401462, "Rewind Time", SELDOM, SELDOM_CD, {
            Line("Let's try that again, {target}.", C.say, ROLEPLAY, OTHER),
            Line("turns the clock back on {target}'s wounds.", C.emote, ROLEPLAY, OTHER),
            Line("Time is on our side.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(428885, "Temporal Anomaly", SOMETIMES, SOMETIMES_CD, {
            Line("Time bends here. Stand in it.", C.say, ROLEPLAY),
            Line("tears a shimmering hole in time.", C.emote, ROLEPLAY),
            Line("A moment borrowed from tomorrow.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(401417, "Regeneration", OFTEN, OFTEN_CD, {
            Line("Hold still, {target}. Arcane mending.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in threads of arcane light.", C.emote, ROLEPLAY, OTHER),
            Line("Who says mages can't heal?", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(412510, "Mass Regeneration", SOMETIMES, SOMETIMES_CD, {
            Line("Everyone, closer. Mending for all.", C.say, ROLEPLAY),
            Line("spreads threads of arcane light over the whole group.", C.emote, ROLEPLAY),
            Line("Arcane healing. Don't tell the priests.", C.say, ROLEPLAY),
        })),
        -- Fire.
        SoDOnly(Trigger(400613, "Living Bomb", OFTEN, OFTEN_CD, {
            DadJoke(Line("You're the bomb, {target}. Literally.", C.say, ROLEPLAY)),
            Line("Tick, tock, {target}.", C.say, ROLEPLAY),
            Line("plants a smouldering curse in {target}.", C.emote, ROLEPLAY),
            Line("Three, two, one...", C.say, ROLEPLAY, For(FIRE)),
        })),
        SoDOnly(Trigger(428741, "Molten Armor", OFTEN, OFTEN_CD, {
            Line("Touch me and burn.", C.say, ROLEPLAY),
            Line("wraps {themself} in a shell of molten fire.", C.emote, ROLEPLAY),
            Line("Warm, isn't it?", C.say, ROLEPLAY),
        })),
        -- WoW: Forever teaches the rune's spell, the same ID.
        ForeverAndSoD(Trigger(401502, "Frostfire Bolt", OFTEN, OFTEN_CD, {
            Line("Fire and ice, {target}. Pick one. Too late.", C.say, ROLEPLAY),
            Line("hurls a bolt that burns and freezes at once at {target}.", C.emote, ROLEPLAY),
            Line("Hot and cold.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(428872, "Balefire Bolt", SOMETIMES, SOMETIMES_CD, {
            Line("Balefire, {target}. It burns more than flesh.", C.say, ROLEPLAY),
            Line("hurls a sickly green bolt of balefire at {target}.", C.emote, ROLEPLAY),
            Line("This costs me too.", C.say, ROLEPLAY),
        })),
        -- Frost.
        SoDOnly(Trigger(412532, "Spellfrost Bolt", OFTEN, OFTEN_CD, {
            Line("Frost and arcane, {target}.", C.say, ROLEPLAY),
            Line("looses a glittering bolt of spellfrost at {target}.", C.emote, ROLEPLAY),
            Line("Cold as starlight.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(428739, "Deep Freeze", SOMETIMES, SOMETIMES_CD, {
            Line("Chill out, {target}.", C.say, ROLEPLAY),
            Line("locks {target} in solid ice.", C.emote, ROLEPLAY),
            Line("Frozen to the core, {target}.", C.say, ROLEPLAY, For(FROST)),
        })),
        SoDOnly(Trigger(440802, "Frozen Orb", SOMETIMES, SOMETIMES_CD, {
            Line("Roll on, little orb.", C.say, ROLEPLAY),
            Line("sends a whirling orb of frost rolling forward.", C.emote, ROLEPLAY),
            Line("Anyone want to build a snowman?", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(425121, "Icy Veins", SELDOM, SELDOM_CD, {
            Line("Ice in my veins.", C.say, ROLEPLAY),
            Line("goes cold and casts faster than the eye can follow.", C.emote, ROLEPLAY),
            Line("Winter is here!", C.yell, SOLO),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(30449, "Spellsteal", SOMETIMES, SOMETIMES_CD, {
            Line("I'll be taking that, {target}.", C.say, ROLEPLAY),
            Line("plucks the magic right off {target}.", C.emote, ROLEPLAY),
            Line("Finders keepers, {target}.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(66, "Invisibility", SELDOM, SELDOM_CD, {
            Line("fades slowly out of sight.", C.emote, ROLEPLAY),
            Line("Now you see me...", C.say, ROLEPLAY),
            Line("Nobody saw that. Nobody saw me.", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(31687, "Summon Water Elemental", SOMETIMES, SOMETIMES_CD, {
            Line("Rise from the deep, old friend.", C.say, ROLEPLAY),
            Line("calls a water elemental up out of thin air.", C.emote, ROLEPLAY),
            Line("Freeze them, will you?", C.say, ROLEPLAY, For(FROST)),
        })),
        FromTbc(Trigger(31661, "Dragon's Breath", SOMETIMES, SOMETIMES_CD, {
            Line("Breathe fire? Of course I can.", C.say, ROLEPLAY),
            Line("breathes a cone of dragonfire.", C.emote, ROLEPLAY),
            Line("Mind your eyebrows!", C.yell, SOLO),
        })),
        FromTbc(Trigger(31589, "Slow", SOMETIMES, SOMETIMES_CD, {
            Line("Slow... down... {target}.", C.say, ROLEPLAY),
            Line("drags time itself around {target}.", C.emote, ROLEPLAY),
            Line("What's the hurry, {target}?", C.say, ROLEPLAY),
        })),
        FromTbc(Trigger(43987, "Ritual of Refreshment", SELDOM, SELDOM_CD, {
            Line("Dinner is served. Help yourselves.", C.say, ROLEPLAY),
            Line("conjures a table heavy with food and water.", C.emote, ROLEPLAY),
            Line("Two clicks, I need two helpers.", C.say, ROLEPLAY),
            Line("Refreshment table up: two clicks please", C.smart, CALLOUT),
        })),
        FromTbc(Teleport(33690, "Shattrath")),
        FromTbc(Portal(33691, "Shattrath")),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(55342, "Mirror Image", SELDOM, SELDOM_CD, {
            Line("splits into three.", C.emote, ROLEPLAY),
            Line("Which one of us is real? Guess.", C.say, ROLEPLAY),
            Line("More of me. Exactly what this fight needed.", C.say, ROLEPLAY),
        })),
        FromWrath(Trigger(54646, "Focus Magic", SOMETIMES, SOMETIMES_CD, {
            Line("Think sharper, {target}.", C.say, ROLEPLAY, OTHER),
            Line("links {their} mind to {target}'s.", C.emote, ROLEPLAY, OTHER),
            Line("We crit together, {target}.", C.say, ROLEPLAY, OTHER),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(108853, "Inferno Blast", SOMETIMES, SOMETIMES_CD, {
            Line("Spread, flames!", C.yell, SOLO),
            Line("blasts {target}, and the fire leaps to everything near.", C.emote, ROLEPLAY),
            Line("Share the warmth, {target}.", C.say, ROLEPLAY, For(FIRE)),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("A hearthstone? How quaint.", C.say, ROLEPLAY),
            Line("sighs and uses the hearthstone like a commoner.", C.emote, ROLEPLAY),
            Line("Could've teleported, but fine.", C.say, ROLEPLAY),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.MAGE, {
    ["Arcane Blast"] = 30451,
    ["Ice Lance"] = 30455,
    ["Molten Armor"] = 30482,
    ["Icy Veins"] = 12472,
})

D.AlsoWrath(BC.classDefaults.MAGE, {
    ["Arcane Barrage"] = 44425,
    ["Deep Freeze"] = 44572,
    ["Frostfire Bolt"] = 44614,
    ["Living Bomb"] = 44457,
})
-- Wrath has one Conjure Mana Gem for every rank of the old gems.
D.OnWrath(BC.classDefaults.MAGE, {
    ["Conjure Mana Agate"] = { name = "Conjure Mana Gem" },
    ["Conjure Mana Jade"] = false,
    ["Conjure Mana Citrine"] = false,
    ["Conjure Mana Ruby"] = false,
    ["Remove Lesser Curse"] = { name = "Remove Curse" },
})

-- Mists of Pandaria Classic: the spells its mage no longer has, and the new names and IDs.
D.OnMists(BC.classDefaults.MAGE, {
    ["Amplify Magic"] = false,
    ["Arcane Brilliance"] = false,
    ["Arcane Intellect"] = { name = "Arcane Brilliance", spell = 1459 },
    ["Conjure Food"] = false,
    ["Conjure Water"] = false,
    ["Dampen Magic"] = false,
    ["Detect Magic"] = false,
    ["Fire Ward"] = false,
    ["Focus Magic"] = false,
    ["Frost Armor"] = false,
    ["Frost Ward"] = false,
    ["Ice Armor"] = { name = "Frost Armor", spell = 7302 },
    ["Mana Shield"] = false,
    ["Ritual of Refreshment"] = { name = "Conjure Refreshment Table", spell = 43987 },
})

BC.classTrees.MAGE = { arcane = ARCANE, fire = FIRE, frost = FROST }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.MAGE = {
    [ARCANE] = "Interface\\Icons\\Spell_Holy_MagicalSentry",
    [FIRE] = "Interface\\Icons\\Spell_Fire_FireBolt02",
    [FROST] = "Interface\\Icons\\Spell_Frost_FrostBolt02",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give. Every mage deals damage, so a group role tells nothing.
BC.classSpecTrees.MAGE = { [62] = ARCANE, [63] = FIRE, [64] = FROST }
BC.classTreeSpells.MAGE = {
    [ARCANE] = { 12042, 12043 }, -- Arcane Power, Presence of Mind
    [FIRE] = { 11129, 11113, 11366 }, -- Combustion, Blast Wave, Pyroblast
    [FROST] = { 11426, 11958, 12472 }, -- Ice Barrier, Ice Block, Cold Snap
}
