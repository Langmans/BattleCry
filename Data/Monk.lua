local _, ns = ...

-- The monk's starting set, for Mists of Pandaria Classic, the only client with the class: every
-- spell cast by hand, talents included; not the passives. Spell IDs and names are Mists' own.
-- Every trigger has at least three roleplay lines. Callouts only where the group needs to know:
-- crowd control, a stun, a raid heal, a battle cooldown on someone else.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Comics = D.Trigger, D.Line, D.DadJoke, D.Comics
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local For, OTHER = D.For, D.OTHER

-- The specializations in the client's order.
local BREWMASTER, MISTWEAVER, WINDWALKER = 1, 2, 3

BC.classDefaults.MONK = {
    triggers = {
        -- Every monk's.
        Trigger(100780, "Jab", OFTEN, OFTEN_CD, {
            Line("Hup!", C.say, ROLEPLAY),
            Line("jabs {target} with quick knuckles.", C.emote, ROLEPLAY),
            Line("Faster than you, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(100787, "Tiger Palm", OFTEN, OFTEN_CD, {
            Line("The tiger strikes.", C.say, ROLEPLAY),
            Line("drives an open palm into {target}.", C.emote, ROLEPLAY),
            Line("Feel the claw, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(100784, "Blackout Kick", OFTEN, OFTEN_CD, {
            Line("Lights out, {target}.", C.say, ROLEPLAY),
            Line("spins into a kick that rattles {target}'s teeth.", C.emote, ROLEPLAY),
            Line("Hi-yah!", C.yell, SOLO),
        }),
        Trigger(101546, "Spinning Crane Kick", OFTEN, OFTEN_CD, {
            Line("Everybody, step back!", C.say, ROLEPLAY),
            Line("whirls like a crane, feet flying.", C.emote, ROLEPLAY),
            Line("Round and round!", C.say, ROLEPLAY),
        }),
        Trigger(115072, "Expel Harm", OFTEN, OFTEN_CD, {
            Line("Breathe out the hurt.", C.say, ROLEPLAY),
            Line("exhales {their} wounds as a burst of chi.", C.emote, ROLEPLAY),
            Line("Better out than in.", C.say, ROLEPLAY),
        }),
        Trigger(115460, "Healing Sphere", SOMETIMES, SOMETIMES_CD, {
            Line("Step on it. Trust me.", C.say, ROLEPLAY),
            Line("leaves a glowing sphere of healing mist on the ground.", C.emote, ROLEPLAY),
            Line("A gift for whoever needs it.", C.say, ROLEPLAY),
        }),
        Trigger(117952, "Crackling Jade Lightning", SOMETIMES, SOMETIMES_CD, {
            Line("Jade lightning, {target}!", C.say, ROLEPLAY),
            Line("lets green lightning crackle from {their} fingers at {target}.", C.emote, ROLEPLAY),
            Line("Bzzt.", C.say, ROLEPLAY),
        }),
        Trigger(109132, "Roll", OFTEN, OFTEN_CD, {
            Line("Tuck and roll!", C.say, ROLEPLAY),
            Line("rolls forward in one smooth tumble.", C.emote, ROLEPLAY),
            DadJoke(Line("Let's roll.", C.say, ROLEPLAY)),
        }),
        Trigger(115546, "Provoke", OFTEN, OFTEN_CD, {
            Line("/taunt", C.game, ROLEPLAY),
            Line("Come and try, {target}.", C.say, ROLEPLAY),
            Line("beckons {target} with two lazy fingers.", C.emote, ROLEPLAY),
            Line("Over here, {target}!", C.yell, SOLO),
        }),
        Trigger(115078, "Paralysis", SOMETIMES, SOMETIMES_CD, {
            Line("Be still, {target}.", C.say, ROLEPLAY),
            Line("taps a pressure point and {target} goes rigid.", C.emote, ROLEPLAY),
            Line("Stay. Good.", C.say, ROLEPLAY),
            Line("Paralysis on {target}", C.smart, CALLOUT),
        }),
        Trigger(115080, "Touch of Death", SELDOM, SELDOM_CD, {
            Line("One touch, {target}.", C.say, ROLEPLAY),
            Line("lays a single finger on {target}. That is enough.", C.emote, ROLEPLAY),
            Comics(Line("You are already dead.", C.say, ROLEPLAY)),
        }),
        Trigger(115921, "Legacy of the Emperor", SELDOM, SELDOM_CD, {
            Line("The Emperor's strength, for all of us.", C.say, ROLEPLAY),
            Line("shares the legacy of the Emperor with the group.", C.emote, ROLEPLAY),
            Line("Shaohao would be proud.", C.say, ROLEPLAY),
        }),
        Trigger(115203, "Fortifying Brew", SELDOM, SELDOM_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("A good brew steadies the body.", C.say, ROLEPLAY),
            Line("downs a fortifying brew and stands firmer.", C.emote, ROLEPLAY),
            Line("Cheers.", C.say, ROLEPLAY),
        }),
        Trigger(116095, "Disable", SOMETIMES, SOMETIMES_CD, {
            Line("Not so fast, {target}.", C.say, ROLEPLAY),
            Line("strikes a nerve in {target}'s leg.", C.emote, ROLEPLAY),
            Line("Walk it off. Slowly.", C.say, ROLEPLAY),
        }),
        Trigger(116705, "Spear Hand Strike", SOMETIMES, SOMETIMES_CD, {
            Line("Hush, {target}.", C.say, ROLEPLAY),
            Line("jabs stiff fingers into {target}'s throat.", C.emote, ROLEPLAY),
            Line("No spells today.", C.say, ROLEPLAY),
        }),
        Trigger(117368, "Grapple Weapon", SOMETIMES, SOMETIMES_CD, {
            Line("I'll take that, {target}.", C.say, ROLEPLAY),
            Line("twists the weapon out of {target}'s grip.", C.emote, ROLEPLAY),
            Line("Fists are better anyway.", C.say, ROLEPLAY),
        }),
        Trigger(115450, "Detox", SOMETIMES, SOMETIMES_CD, {
            Line("Out with the poison, {target}.", C.say, ROLEPLAY, OTHER),
            Line("draws the sickness out of {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Cleansed. Like a good tea.", C.say, ROLEPLAY),
        }),
        Trigger(137562, "Nimble Brew", SELDOM, SELDOM_CD, {
            Line("Can't hold me.", C.say, ROLEPLAY),
            Line("gulps a nimble brew and shakes free.", C.emote, ROLEPLAY),
            Line("Light on my feet.", C.say, ROLEPLAY),
        }),
        Trigger(115176, "Zen Meditation", SELDOM, SELDOM_CD, {
            Line("/sit", C.game, ROLEPLAY),
            Line("Inner peace.", C.say, ROLEPLAY),
            Line("sits in calm meditation while the storm rages.", C.emote, ROLEPLAY),
            Line("Breathe.", C.say, ROLEPLAY),
        }),
        Trigger(101643, "Transcendence", SELDOM, SELDOM_CD, {
            Line("A part of me stays here.", C.say, ROLEPLAY),
            Line("leaves a shimmering echo of {themself} behind.", C.emote, ROLEPLAY),
            Line("I'll be back. Instantly.", C.say, ROLEPLAY),
        }),
        Trigger(119996, "Transcendence: Transfer", SOMETIMES, SOMETIMES_CD, {
            Line("Swap!", C.say, ROLEPLAY),
            Line("trades places with {their} own spirit.", C.emote, ROLEPLAY),
            Line("Was I ever gone?", C.say, ROLEPLAY),
        }),
        Trigger(126892, "Zen Pilgrimage", SELDOM, SELDOM_CD, {
            Line("/bow", C.game, ROLEPLAY),
            Line("Back to the Peak of Serenity.", C.say, ROLEPLAY),
            Line("closes {their} eyes and walks the pilgrim's path home.", C.emote, ROLEPLAY),
            Line("The masters are waiting.", C.say, ROLEPLAY),
        }),
        D.SmartResRez(Trigger(115178, "Resuscitate", SELDOM, SELDOM_CD, {
            Line("Breathe, {target}. Come back.", C.say, ROLEPLAY),
            Line("presses chi back into {target}'s still chest.", C.emote, ROLEPLAY),
            Line("Up you get, {target}.", C.say, ROLEPLAY),
        })),

        -- Brewmaster.
        Trigger(115069, "Stance of the Sturdy Ox", SELDOM, SELDOM_CD, {
            Line("Like the ox. Unmoved.", C.say, ROLEPLAY),
            Line("settles into a broad, sturdy stance.", C.emote, ROLEPLAY),
            Line("Hit me. I'll wait.", C.say, ROLEPLAY),
        }),
        Trigger(121253, "Keg Smash", OFTEN, OFTEN_CD, {
            Line("Have a drink, {target}!", C.say, ROLEPLAY),
            Line("smashes a keg over {target}'s head.", C.emote, ROLEPLAY),
            DadJoke(Line("This one's on the house.", C.say, ROLEPLAY)),
        }),
        Trigger(115181, "Breath of Fire", OFTEN, OFTEN_CD, {
            Line("Hot brew!", C.say, ROLEPLAY),
            Line("takes a swig and breathes it out as fire.", C.emote, ROLEPLAY),
            Line("Spicy, isn't it?", C.say, ROLEPLAY, For(BREWMASTER)),
        }),
        Trigger(115180, "Dizzying Haze", OFTEN, OFTEN_CD, {
            Line("Catch!", C.say, ROLEPLAY),
            Line("lobs a keg that bursts into a dizzying haze.", C.emote, ROLEPLAY),
            Line("Feeling woozy, {target}?", C.say, ROLEPLAY),
        }),
        Trigger(115295, "Guard", SOMETIMES, SOMETIMES_CD, {
            Line("On guard.", C.say, ROLEPLAY),
            Line("raises a shell of swirling chi.", C.emote, ROLEPLAY),
            Line("You'll have to try harder, {target}.", C.say, ROLEPLAY, For(BREWMASTER)),
        }),
        Trigger(115308, "Elusive Brew", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("Can't hit what you can't catch.", C.say, ROLEPLAY),
            Line("sways out of the way, brew in hand.", C.emote, ROLEPLAY),
            Line("Whoops, missed me.", C.say, ROLEPLAY),
        }),
        Trigger(119582, "Purifying Brew", SOMETIMES, SOMETIMES_CD, {
            Line("Clears the head.", C.say, ROLEPLAY),
            Line("downs a purifying brew and shrugs off the hurt.", C.emote, ROLEPLAY),
            Line("Ahh. Better.", C.say, ROLEPLAY),
        }),
        Trigger(115213, "Avert Harm", SELDOM, SELDOM_CD, {
            Line("I'll take your hits.", C.say, ROLEPLAY),
            Line("draws the group's pain onto {themself}.", C.emote, ROLEPLAY),
            Line("Leave them. Hit me.", C.say, ROLEPLAY),
            Line("Avert Harm up, stay close", C.smart, CALLOUT),
        }),
        Trigger(122057, "Clash", SOMETIMES, SOMETIMES_CD, {
            Line("Clash!", C.yell, SOLO),
            Line("charges into {target}, and everything nearby comes along.", C.emote, ROLEPLAY),
            Line("Meet in the middle, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(115315, "Summon Black Ox Statue", SELDOM, SELDOM_CD, {
            Line("Niuzao watches.", C.say, ROLEPLAY),
            Line("sets down a statue of the Black Ox.", C.emote, ROLEPLAY),
            Line("The ox will hold here.", C.say, ROLEPLAY),
        }),

        -- Mistweaver.
        Trigger(115070, "Stance of the Wise Serpent", SELDOM, SELDOM_CD, {
            Line("Like the serpent. Patient.", C.say, ROLEPLAY),
            Line("flows into the stance of the wise serpent.", C.emote, ROLEPLAY),
            Line("Calm, now.", C.say, ROLEPLAY),
        }),
        Trigger(115175, "Soothing Mist", OFTEN, OFTEN_CD, {
            Line("Breathe easy, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a soothing jade mist.", C.emote, ROLEPLAY, OTHER),
            Line("Easy. Easy.", C.say, ROLEPLAY),
        }),
        Trigger(124682, "Enveloping Mist", OFTEN, OFTEN_CD, {
            Line("Wrapped up safe, {target}.", C.say, ROLEPLAY, OTHER),
            Line("envelops {target} in thick, healing mist.", C.emote, ROLEPLAY, OTHER),
            Line("Mist to the rescue.", C.say, ROLEPLAY),
        }),
        Trigger(116694, "Surging Mist", OFTEN, OFTEN_CD, {
            Line("Hold on, {target}!", C.say, ROLEPLAY, OTHER),
            Line("sends a surge of healing mist to {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Surge!", C.say, ROLEPLAY),
        }),
        Trigger(115151, "Renewing Mist", OFTEN, OFTEN_CD, {
            Line("Pass it along.", C.say, ROLEPLAY),
            Line("lets a renewing mist drift from friend to friend.", C.emote, ROLEPLAY),
            Line("The mist finds those who need it.", C.say, ROLEPLAY, For(MISTWEAVER)),
        }),
        Trigger(116670, "Uplift", OFTEN, OFTEN_CD, {
            Line("Rise up, all of you.", C.say, ROLEPLAY),
            Line("lifts every friend in the mist at once.", C.emote, ROLEPLAY),
            Line("Spirits up!", C.say, ROLEPLAY),
        }),
        Trigger(116849, "Life Cocoon", SELDOM, SELDOM_CD, {
            Line("In you go, {target}.", C.say, ROLEPLAY, OTHER),
            Line("wraps {target} in a cocoon of chi.", C.emote, ROLEPLAY, OTHER),
            Line("Safe in there.", C.say, ROLEPLAY),
            Line("Life Cocoon on {target}", C.smart, CALLOUT, OTHER),
        }),
        Trigger(115310, "Revival", SELDOM, SELDOM_CD, {
            Line("Revive, all of you!", C.yell, SOLO),
            Line("releases a wave of mist over everyone at once.", C.emote, ROLEPLAY),
            Line("Not today. None of you.", C.say, ROLEPLAY),
            Line("Revival out", C.smart, CALLOUT),
        }),
        Trigger(116680, "Thunder Focus Tea", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("A strong cup. Focus.", C.say, ROLEPLAY),
            Line("sips a tea that crackles with thunder.", C.emote, ROLEPLAY),
            Line("Now I'm awake.", C.say, ROLEPLAY),
        }),
        Trigger(115294, "Mana Tea", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("Tea time.", C.say, ROLEPLAY),
            Line("savours a steaming cup of mana tea.", C.emote, ROLEPLAY),
            DadJoke(Line("Just my cup of tea.", C.say, ROLEPLAY)),
        }),
        Trigger(115313, "Summon Jade Serpent Statue", SELDOM, SELDOM_CD, {
            Line("Yu'lon watches.", C.say, ROLEPLAY),
            Line("sets down a statue of the Jade Serpent.", C.emote, ROLEPLAY),
            Line("Two healers for the price of one.", C.say, ROLEPLAY),
        }),

        -- Windwalker.
        Trigger(103985, "Stance of the Fierce Tiger", SELDOM, SELDOM_CD, {
            Line("Like the tiger. Fierce.", C.say, ROLEPLAY),
            Line("drops low into the stance of the fierce tiger.", C.emote, ROLEPLAY),
            Line("Ready.", C.say, ROLEPLAY),
        }),
        Trigger(107428, "Rising Sun Kick", OFTEN, OFTEN_CD, {
            Line("Rise and shine, {target}!", C.say, ROLEPLAY),
            Line("kicks {target} up toward the sky.", C.emote, ROLEPLAY),
            Line("The sun rises.", C.say, ROLEPLAY, For(WINDWALKER)),
        }),
        Trigger(113656, "Fists of Fury", SOMETIMES, SOMETIMES_CD, {
            Line("Fists of fury!", C.yell, SOLO),
            Line("unleashes a blur of fists on {target}.", C.emote, ROLEPLAY),
            Line("Ora ora ora!", C.say, ROLEPLAY),
        }),
        Trigger(101545, "Flying Serpent Kick", SOMETIMES, SOMETIMES_CD, {
            Line("Wheee!", C.say, ROLEPLAY),
            Line("flies forward like a serpent, foot first.", C.emote, ROLEPLAY),
            Line("Coming through!", C.yell, SOLO),
        }),
        Trigger(116740, "Tigereye Brew", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("Eye of the tiger.", C.say, ROLEPLAY),
            Line("knocks back a tigereye brew, eyes gleaming.", C.emote, ROLEPLAY),
            Line("Now I'm angry.", C.say, ROLEPLAY),
        }),
        Trigger(115288, "Energizing Brew", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("Wakes you right up.", C.say, ROLEPLAY),
            Line("chugs an energizing brew.", C.emote, ROLEPLAY),
            Line("Again, again!", C.say, ROLEPLAY),
        }),
        Trigger(122470, "Touch of Karma", SELDOM, SELDOM_CD, {
            Line("What goes around, {target}.", C.say, ROLEPLAY),
            Line("binds {target}'s fate to {their} own.", C.emote, ROLEPLAY),
            Line("Hit me. It comes back to you.", C.say, ROLEPLAY),
        }),
        Trigger(115073, "Spinning Fire Blossom", SOMETIMES, SOMETIMES_CD, {
            Line("Blossom!", C.say, ROLEPLAY),
            Line("spins a ball of fire at {target}.", C.emote, ROLEPLAY),
            Line("Pretty, isn't it, {target}?", C.say, ROLEPLAY),
        }),

        -- Talents.
        Trigger(115008, "Chi Torpedo", OFTEN, OFTEN_CD, {
            Line("Torpedo!", C.say, ROLEPLAY),
            Line("shoots forward in a rush of chi.", C.emote, ROLEPLAY),
            Line("Out of the way!", C.yell, SOLO),
        }),
        Trigger(116841, "Tiger's Lust", SOMETIMES, SOMETIMES_CD, {
            Line("Run, {target}!", C.say, ROLEPLAY, OTHER),
            Line("fills {target} with a tiger's speed.", C.emote, ROLEPLAY, OTHER),
            Line("Like the wind.", C.say, ROLEPLAY),
        }),
        Trigger(115098, "Chi Wave", OFTEN, OFTEN_CD, {
            Line("Ride the wave.", C.say, ROLEPLAY),
            Line("sends a wave of chi bouncing between friend and foe.", C.emote, ROLEPLAY),
            Line("Back and forth.", C.say, ROLEPLAY),
        }),
        Trigger(124081, "Zen Sphere", OFTEN, OFTEN_CD, {
            Line("A little sphere of calm, {target}.", C.say, ROLEPLAY),
            Line("sets a sphere of chi circling {target}.", C.emote, ROLEPLAY),
            Line("Round it goes.", C.say, ROLEPLAY),
        }),
        Trigger(123986, "Chi Burst", OFTEN, OFTEN_CD, {
            Line("Burst!", C.say, ROLEPLAY),
            Line("hurls a torrent of chi straight ahead.", C.emote, ROLEPLAY),
            Line("Everything in the way gets some.", C.say, ROLEPLAY),
        }),
        Trigger(115399, "Chi Brew", SOMETIMES, SOMETIMES_CD, {
            Line("/drink", C.game, ROLEPLAY),
            Line("Chi on tap.", C.say, ROLEPLAY),
            Line("brews a quick cup of pure chi.", C.emote, ROLEPLAY),
            Line("Refreshing.", C.say, ROLEPLAY),
        }),
        Trigger(116844, "Ring of Peace", SELDOM, SELDOM_CD, {
            Line("Peace, {target}. Inside the ring, no fighting.", C.say, ROLEPLAY),
            Line("draws a ring of peace around {target}.", C.emote, ROLEPLAY),
            Line("No violence here.", C.say, ROLEPLAY),
            Line("Ring of Peace on {target}", C.smart, CALLOUT),
        }),
        Trigger(119392, "Charging Ox Wave", SELDOM, SELDOM_CD, {
            Line("Stampede!", C.yell, SOLO),
            Line("sends a charging ox of chi through every foe ahead.", C.emote, ROLEPLAY),
            Line("Mind the ox.", C.say, ROLEPLAY),
            Line("Ox Wave, everything in front stunned", C.smart, CALLOUT),
        }),
        Trigger(119381, "Leg Sweep", SOMETIMES, SOMETIMES_CD, {
            Line("Down you go!", C.say, ROLEPLAY),
            Line("sweeps the legs out from under everything nearby.", C.emote, ROLEPLAY),
            Line("Sweep the leg.", C.say, ROLEPLAY),
            Line("Leg Sweep, nearby stunned", C.smart, CALLOUT),
        }),
        Trigger(122278, "Dampen Harm", SELDOM, SELDOM_CD, {
            Line("Soften the blow.", C.say, ROLEPLAY),
            Line("lets the big hits slide off {them}.", C.emote, ROLEPLAY),
            Line("That's all you've got?", C.say, ROLEPLAY),
        }),
        Trigger(122783, "Diffuse Magic", SELDOM, SELDOM_CD, {
            Line("Your magic is yours, {target}. Take it back.", C.say, ROLEPLAY),
            Line("sheds the magic on {them} like water.", C.emote, ROLEPLAY),
            Line("Return to sender.", C.say, ROLEPLAY),
        }),
        Trigger(116847, "Rushing Jade Wind", OFTEN, OFTEN_CD, {
            Line("Feel the wind!", C.say, ROLEPLAY),
            Line("is surrounded by a whirling jade wind.", C.emote, ROLEPLAY),
            Line("Whoosh.", C.say, ROLEPLAY),
        }),
        Trigger(123904, "Invoke Xuen, the White Tiger", SELDOM, SELDOM_CD, {
            Line("Xuen! Lend me your strength!", C.yell, SOLO),
            Line("calls upon Xuen, the White Tiger.", C.emote, ROLEPLAY),
            Line("The White Tiger fights with me.", C.say, ROLEPLAY),
        }),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time for tea at home.", C.say, ROLEPLAY),
            Line("bows to no one in particular and fades home.", C.emote, ROLEPLAY),
            Line("The road can wait.", C.say, ROLEPLAY),
        }),
    },
}

-- Only Mists of Pandaria Classic has the class.
for _, trigger in ipairs(BC.classDefaults.MONK.triggers) do
    D.FromMists(trigger)
end

local HEALS = {
    ["Expel Harm"] = true,
    ["Healing Sphere"] = true,
    ["Detox"] = true,
    ["Resuscitate"] = true,
    ["Soothing Mist"] = true,
    ["Enveloping Mist"] = true,
    ["Surging Mist"] = true,
    ["Renewing Mist"] = true,
    ["Uplift"] = true,
    ["Life Cocoon"] = true,
    ["Revival"] = true,
    ["Thunder Focus Tea"] = true,
    ["Summon Jade Serpent Statue"] = true,
    ["Chi Wave"] = true,
    ["Zen Sphere"] = true,
    ["Chi Burst"] = true,
}
for _, trigger in ipairs(BC.classDefaults.MONK.triggers) do
    trigger.heals = HEALS[trigger.name]
end

BC.classTrees.MONK = { brewmaster = BREWMASTER, mistweaver = MISTWEAVER, windwalker = WINDWALKER }
-- The specializations' icons; the options mark a line with them.
BC.classTreeIcons.MONK = {
    [BREWMASTER] = "Interface\\Icons\\Spell_Monk_Brewmaster_Spec",
    [MISTWEAVER] = "Interface\\Icons\\Spell_Monk_MistWeaver_Spec",
    [WINDWALKER] = "Interface\\Icons\\Spell_Monk_WindWalker_Spec",
}

-- The automatic tree: the game's chosen specialization, else a spell only that one gives, else the
-- group role.
BC.classSpecTrees.MONK = { [268] = BREWMASTER, [270] = MISTWEAVER, [269] = WINDWALKER }
BC.classTreeSpells.MONK = {
    [BREWMASTER] = { 121253, 115295 }, -- Keg Smash, Guard
    [MISTWEAVER] = { 115175, 116670 }, -- Soothing Mist, Uplift
    [WINDWALKER] = { 113656, 107428 }, -- Fists of Fury, Rising Sun Kick
}
BC.classTreeRoles.MONK = { [BC.roles.tank] = BREWMASTER, [BC.roles.healer] = MISTWEAVER }
