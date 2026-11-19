local _, ns = ...

-- The warrior's starting set: every trainer spell and talent spell (as Classic has them) and the
-- Hearthstone. Spell IDs are any rank's (every rank counts, matched by name). Every trigger has at
-- least three roleplay lines. Callouts only where the group needs to know: a tank's cooldowns
-- (Shield Wall, Last Stand, Challenging Shout) and a fear that scatters the pull. What a warrior
-- does all the time (strikes, shouts, stances) has a low chance.

---@type BattleCry
local BC = ns.BC
local D = ns.data

local C = BC.channels
local Trigger, Line, DadJoke, Skyrim = D.Trigger, D.Line, D.DadJoke, D.Skyrim
local Comics, Meme = D.Comics, D.Meme
local ROLEPLAY, SOLO, CALLOUT = D.ROLEPLAY, D.SOLO, D.CALLOUT
local OFTEN, OFTEN_CD = D.OFTEN, D.OFTEN_CD
local SOMETIMES, SOMETIMES_CD = D.SOMETIMES, D.SOMETIMES_CD
local SELDOM, SELDOM_CD = D.SELDOM, D.SELDOM_CD
local For, OTHER = D.For, D.OTHER
local ForeverOnly, ForeverAndSoD, SoDOnly, ByClient = D.ForeverOnly, D.ForeverAndSoD, D.SoDOnly, D.ByClient
local FromTbc, FromWrath, FromMists = D.FromTbc, D.FromWrath, D.FromMists

-- Talent trees in the client's order.
local ARMS, FURY, PROTECTION = 1, 2, 3

BC.classDefaults.WARRIOR = {
    triggers = {
        -- Stances.
        Trigger(2457, "Battle Stance", OFTEN, OFTEN_CD, {
            Line("squares up for battle.", C.emote, ROLEPLAY),
            Line("Right. Let's do this.", C.say, ROLEPLAY),
            Line("rolls {their} shoulders.", C.emote, ROLEPLAY),
        }),
        Trigger(71, "Defensive Stance", OFTEN, OFTEN_CD, {
            Line("raises {their} shield and plants {their} feet.", C.emote, ROLEPLAY),
            Line("Behind me.", C.say, ROLEPLAY),
            Line("Nothing gets past.", C.say, ROLEPLAY, For(PROTECTION)),
        }),
        Trigger(2458, "Berserker Stance", OFTEN, OFTEN_CD, {
            Line("lets the fury take over.", C.emote, ROLEPLAY),
            Line("No more holding back.", C.say, ROLEPLAY),
            Line("bares {their} teeth.", C.emote, ROLEPLAY, For(FURY)),
        }),

        -- Getting there.
        Trigger(100, "Charge", SOMETIMES, SOMETIMES_CD, {
            Meme(Line("LEEEROOOY JENKINS!", C.yell, SOLO)),
            DadJoke(Line("Don't worry, {target}, there's no charge for this.", C.say, ROLEPLAY)),
            Line("Charge!", C.yell, SOLO),
            Line("For the {faction}!", C.yell, SOLO),
            Line("/charge", C.game, ROLEPLAY),
            Line("Here I come, {target}!", C.say, ROLEPLAY),
            Line("lowers {their} shoulder and runs at {target}.", C.emote, ROLEPLAY),
            Line("For glory!", C.yell, SOLO),
        }),
        Trigger(20252, "Intercept", SOMETIMES, SOMETIMES_CD, {
            Line("Going somewhere, {target}?", C.say, ROLEPLAY),
            Line("cuts {target} off.", C.emote, ROLEPLAY),
            Line("Not so fast!", C.yell, SOLO),
            Line("/charge", C.game, ROLEPLAY),
        }),

        -- Strikes.
        Trigger(78, "Heroic Strike", OFTEN, OFTEN_CD, {
            DadJoke(Line("That's what I call a strike of genius.", C.say, ROLEPLAY)),
            Line("puts {their} whole weight into the swing.", C.emote, ROLEPLAY),
            Line("Have at you, {target}!", C.say, ROLEPLAY),
            Line("Hah!", C.say, ROLEPLAY),
        }),
        Trigger(845, "Cleave", OFTEN, OFTEN_CD, {
            Line("swings wide through the lot of them.", C.emote, ROLEPLAY),
            Line("Two for one.", C.say, ROLEPLAY),
            Line("Line up, please.", C.say, ROLEPLAY),
        }),
        Trigger(772, "Rend", OFTEN, OFTEN_CD, {
            Line("opens a deep gash in {target}.", C.emote, ROLEPLAY),
            Line("Bleed for me, {target}.", C.say, ROLEPLAY),
            Line("That one will sting.", C.say, ROLEPLAY),
        }),
        Trigger(1715, "Hamstring", OFTEN, OFTEN_CD, {
            Line("cuts at {target}'s legs.", C.emote, ROLEPLAY),
            Line("You are not running, {target}.", C.say, ROLEPLAY),
            Line("Stay.", C.say, ROLEPLAY),
        }),
        Trigger(7384, "Overpower", SOMETIMES, SOMETIMES_CD, {
            Line("Dodge that, {target}.", C.say, ROLEPLAY),
            Line("punishes {target} for dodging.", C.emote, ROLEPLAY),
            Line("Too slow.", C.say, ROLEPLAY),
        }),
        Trigger(5308, "Execute", SOMETIMES, SOMETIMES_CD, {
            DadJoke(Line("Execute order... ninety-nine percent damage.", C.say, ROLEPLAY)),
            Line("/victory", C.game, ROLEPLAY),
            Line("Finish it!", C.yell, SOLO),
            Line("brings the blade down on {target}. It is over.", C.emote, ROLEPLAY),
            Line("Your time is up, {target}.", C.say, ROLEPLAY),
            Line("It ends here.", C.say, ROLEPLAY, For(ARMS)),
        }),
        Trigger(1464, "Slam", OFTEN, OFTEN_CD, {
            Line("slams {their} weapon into {target}.", C.emote, ROLEPLAY),
            Line("Down you go, {target}.", C.say, ROLEPLAY),
            Line("Heavy, isn't it?", C.say, ROLEPLAY),
        }),
        Trigger(6343, "Thunder Clap", SOMETIMES, SOMETIMES_CD, {
            Line("brings {their} weapon down with a thunderous crack.", C.emote, ROLEPLAY),
            Line("Feel that?", C.say, ROLEPLAY),
            Line("Everyone, slow down.", C.say, ROLEPLAY),
        }),
        Trigger(1680, "Whirlwind", SOMETIMES, SOMETIMES_CD, {
            Line("spins into a whirl of steel.", C.emote, ROLEPLAY),
            Line("Come closer. All of you.", C.say, ROLEPLAY),
            Line("Round and round!", C.yell, SOLO),
        }),
        Trigger(12294, "Mortal Strike", SOMETIMES, SOMETIMES_CD, {
            Comics(Line("SMASH!", C.yell, SOLO)),
            Line("No healing that, {target}.", C.say, ROLEPLAY),
            Line("lands a crippling blow on {target}.", C.emote, ROLEPLAY),
            Line("That will leave a mark.", C.say, ROLEPLAY),
        }),
        Trigger(23881, "Bloodthirst", SOMETIMES, SOMETIMES_CD, {
            Line("More!", C.yell, SOLO),
            Line("drinks deep of the fight.", C.emote, ROLEPLAY),
            Line("I thirst for this.", C.say, ROLEPLAY),
        }),
        Trigger(12809, "Concussion Blow", SELDOM, SELDOM_CD, {
            Line("cracks {target} across the head.", C.emote, ROLEPLAY),
            Line("Seeing stars, {target}?", C.say, ROLEPLAY),
            Line("Sit down, {target}.", C.say, ROLEPLAY),
        }),

        -- Tanking.
        Trigger(355, "Taunt", OFTEN, OFTEN_CD, {
            Line("/chicken", C.game, ROLEPLAY),
            Line("/taunt", C.game, ROLEPLAY),
            Line("Hey, {target}! Over here!", C.yell, SOLO),
            Line("I am the one you want, {target}.", C.say, ROLEPLAY),
            Line("bangs {their} shield at {target}.", C.emote, ROLEPLAY),
        }),
        Trigger(694, "Mocking Blow", SOMETIMES, SOMETIMES_CD, {
            Line("/mock", C.game, ROLEPLAY),
            Line("Is that all, {target}?", C.say, ROLEPLAY),
            Line("laughs at {target}.", C.emote, ROLEPLAY),
            Line("My grandmother hits harder, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(7386, "Sunder Armor", OFTEN, OFTEN_CD, {
            Line("hacks a hole in {target}'s armor.", C.emote, ROLEPLAY),
            Line("Let's see what is under there.", C.say, ROLEPLAY),
            Line("Crack that shell.", C.say, ROLEPLAY),
        }),
        Trigger(6572, "Revenge", OFTEN, OFTEN_CD, {
            Line("My turn, {target}.", C.say, ROLEPLAY),
            Line("answers {target}'s blow with one of {their} own.", C.emote, ROLEPLAY),
            Line("You missed. I won't.", C.say, ROLEPLAY),
        }),
        Trigger(72, "Shield Bash", SOMETIMES, SOMETIMES_CD, {
            Line("No spells, {target}.", C.say, ROLEPLAY),
            Line("smashes {target} in the face with a shield.", C.emote, ROLEPLAY),
            Line("Quiet, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2565, "Shield Block", OFTEN, OFTEN_CD, {
            Comics(Line("I can do this all day.", C.say, ROLEPLAY)),
            DadJoke(Line("I used to hate shields. They grew on me.", C.say, ROLEPLAY)),
            Line("braces behind the shield.", C.emote, ROLEPLAY),
            Line("Hit the shield, not me.", C.say, ROLEPLAY),
            Line("Blocked.", C.say, ROLEPLAY),
        }),
        Trigger(23922, "Shield Slam", SOMETIMES, SOMETIMES_CD, {
            Line("slams the shield into {target}.", C.emote, ROLEPLAY),
            Line("Shields are for hitting too, {target}.", C.say, ROLEPLAY),
            Line("Ha! Take that!", C.yell, SOLO),
        }),
        Trigger(871, "Shield Wall", SELDOM, SELDOM_CD, {
            DadJoke(Line("I'm putting up walls. Emotionally, too.", C.say, ROLEPLAY)),
            Line("/ready", C.game, ROLEPLAY),
            Line("becomes a wall of steel.", C.emote, ROLEPLAY),
            Line("They shall not pass!", C.yell, SOLO),
            Line("Hold. Hold!", C.say, ROLEPLAY),
            Line("Shield Wall up", C.smart, CALLOUT),
        }),
        Trigger(12975, "Last Stand", SELDOM, SELDOM_CD, {
            Line("refuses to fall.", C.emote, ROLEPLAY),
            Line("Not yet. Not today.", C.say, ROLEPLAY),
            Line("I have more in me!", C.yell, SOLO),
            Line("Last Stand up, heal me", C.smart, CALLOUT),
        }),
        Trigger(1161, "Challenging Shout", SELDOM, SELDOM_CD, {
            Line("/threaten", C.game, ROLEPLAY),
            Line("Face me! All of you!", C.yell, SOLO),
            Line("roars a challenge at every enemy in sight.", C.emote, ROLEPLAY),
            Line("Come on, then!", C.say, ROLEPLAY),
            Line("Challenging Shout: all on me", C.smart, CALLOUT),
        }),
        Trigger(676, "Disarm", SOMETIMES, SOMETIMES_CD, {
            Line("/laugh", C.game, ROLEPLAY),
            Line("I'll take that, {target}.", C.say, ROLEPLAY),
            Line("knocks the weapon from {target}'s hands.", C.emote, ROLEPLAY),
            Line("Looking for this, {target}?", C.say, ROLEPLAY),
        }),

        -- Shouts and rage.
        Trigger(6673, "Battle Shout", OFTEN, OFTEN_CD, {
            Line("For the fight!", C.yell, SOLO),
            Line("For the {faction}!", C.yell, SOLO),
            Line("lets out a rousing battle cry.", C.emote, ROLEPLAY),
            Line("On your feet! Swing hard!", C.say, ROLEPLAY),
            Line("/roar", C.game, ROLEPLAY),
        }),
        Trigger(1160, "Demoralizing Shout", OFTEN, OFTEN_CD, {
            Line("/gloat", C.game, ROLEPLAY),
            Line("bellows until the enemy flinches.", C.emote, ROLEPLAY),
            Line("You are all going to lose.", C.say, ROLEPLAY),
            Line("Look at you. Pathetic.", C.say, ROLEPLAY),
        }),
        Trigger(5246, "Intimidating Shout", SELDOM, SELDOM_CD, {
            Skyrim(Line("FUS RO DAH!", C.yell, SOLO)),
            Line("/roar", C.game, ROLEPLAY),
            Line("Run!", C.yell, SOLO),
            Line("roars so loud the enemies scatter.", C.emote, ROLEPLAY),
            Line("BOO.", C.yell, SOLO),
            Line("Fearing, mind the adds", C.smart, CALLOUT),
        }),
        Trigger(12323, "Piercing Howl", SOMETIMES, SOMETIMES_CD, {
            Line("howls until {their} ears ring.", C.emote, ROLEPLAY),
            Line("Slow down, all of you.", C.say, ROLEPLAY),
            Line("AAAARGH!", C.yell, SOLO),
        }),
        Trigger(6552, "Pummel", SOMETIMES, SOMETIMES_CD, {
            Line("No you don't, {target}.", C.say, ROLEPLAY),
            Line("punches {target} mid-spell.", C.emote, ROLEPLAY),
            Line("Shut it, {target}.", C.say, ROLEPLAY),
        }),
        Trigger(2687, "Bloodrage", OFTEN, OFTEN_CD, {
            Comics(Line("That's my secret. I'm always angry.", C.say, ROLEPLAY)),
            Line("works {themself} into a rage.", C.emote, ROLEPLAY),
            Line("Getting angry now.", C.say, ROLEPLAY),
            Line("grits {their} teeth.", C.emote, ROLEPLAY),
        }),
        Trigger(18499, "Berserker Rage", SOMETIMES, SOMETIMES_CD, {
            Line("is far too angry to be afraid.", C.emote, ROLEPLAY),
            Line("Scared? Me? Hah!", C.say, ROLEPLAY),
            Line("RAAAH!", C.yell, SOLO),
        }),
        Trigger(1719, "Recklessness", SELDOM, SELDOM_CD, {
            Line("/flex", C.game, ROLEPLAY),
            Line("throws all caution away.", C.emote, ROLEPLAY),
            Line("Defense is for the weak!", C.yell, SOLO),
            Line("All in.", C.say, ROLEPLAY),
        }),
        Trigger(20230, "Retaliation", SELDOM, SELDOM_CD, {
            Line("Hit me. I dare you.", C.say, ROLEPLAY),
            Line("answers every blow with another.", C.emote, ROLEPLAY),
            Line("Every hit comes back to you.", C.say, ROLEPLAY),
        }),
        -- Burning Crusade Classic swapped the IDs of Sweeping Strikes and Death Wish.
        Trigger(ByClient(12292, 12292, 12328), "Sweeping Strikes", SOMETIMES, SOMETIMES_CD, {
            Line("sweeps the blade wide.", C.emote, ROLEPLAY),
            Line("Plenty to go around.", C.say, ROLEPLAY),
            Line("Who's next?", C.say, ROLEPLAY),
        }),
        Trigger(ByClient(12328, 12328, 12292), "Death Wish", SELDOM, SELDOM_CD, {
            Comics(Line("Maximum effort!", C.yell, SOLO)),
            Line("/forthe{faction}", C.game, ROLEPLAY),
            Line("fights like there is no tomorrow.", C.emote, ROLEPLAY),
            Line("If I go, I go swinging!", C.yell, SOLO),
            Line("Today is a good day to die.", C.say, ROLEPLAY),
        }),

        -- WoW: Forever's own.
        ForeverOnly(Trigger(1310222, "Spearing Strike", SOMETIMES, SOMETIMES_CD, {
            Line("Big ones fall hardest, {target}.", C.say, ROLEPLAY),
            Line("drives the weapon in like a spear.", C.emote, ROLEPLAY),
            Line("Giant-slayer!", C.yell, SOLO, For(ARMS)),
        })),
        ForeverAndSoD(Trigger(402927, "Victory Rush", SOMETIMES, SOMETIMES_CD, {
            Line("Winning feels good.", C.say, ROLEPLAY),
            Line("rushes on, fed by the last victory.", C.emote, ROLEPLAY),
            Line("/flex", C.game, ROLEPLAY),
            Line("Next!", C.yell, SOLO),
        })),

        -- The Season of Discovery's own runes, those cast by hand. A callout for Rallying Cry,
        -- which the group needs to know about.
        SoDOnly(Trigger(402911, "Raging Blow", OFTEN, OFTEN_CD, {
            Line("Rage, {target}! Pure rage!", C.yell, SOLO),
            Line("hammers {target} with a furious blow.", C.emote, ROLEPLAY),
            Line("Angry? Me? Always.", C.say, ROLEPLAY, For(FURY)),
        })),
        SoDOnly(Trigger(429765, "Quick Strike", OFTEN, OFTEN_CD, {
            Line("Quick, {target}. Quicker than you.", C.say, ROLEPLAY),
            Line("lashes out at {target} with a fast two-handed swing.", C.emote, ROLEPLAY),
            Line("Again!", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(426940, "Rampage", SELDOM, SELDOM_CD, {
            Line("Nothing can stop me now!", C.yell, SOLO),
            Line("flies into a rampage.", C.emote, ROLEPLAY),
            Line("/roar", C.game, ROLEPLAY),
        })),
        SoDOnly(Trigger(403196, "Devastate", OFTEN, OFTEN_CD, {
            Line("Break, {target}. Break!", C.say, ROLEPLAY),
            Line("cracks {target}'s armour with a devastating blow.", C.emote, ROLEPLAY),
            Line("Hold the line.", C.say, ROLEPLAY, For(PROTECTION)),
        })),
        SoDOnly(Trigger(440488, "Shockwave", SOMETIMES, SOMETIMES_CD, {
            Line("Down, all of you!", C.yell, SOLO),
            Line("slams the ground and sends a shockwave through {target}.", C.emote, ROLEPLAY),
            Line("Stay down.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(403338, "Intervene", SOMETIMES, SOMETIMES_CD, {
            Line("I've got you, {target}!", C.say, ROLEPLAY, OTHER),
            Line("charges in between {target} and the danger.", C.emote, ROLEPLAY, OTHER),
            Line("Get behind me, {target}.", C.say, ROLEPLAY, OTHER),
        })),
        SoDOnly(Trigger(426972, "Vigilance", SOMETIMES, SOMETIMES_CD, {
            Line("I'll watch your back, {target}.", C.say, ROLEPLAY, OTHER),
            Line("keeps a watchful eye on {target}.", C.emote, ROLEPLAY, OTHER),
            Line("Nobody touches you, {target}.", C.say, ROLEPLAY, OTHER),
        })),
        SoDOnly(Trigger(403215, "Commanding Shout", SOMETIMES, SOMETIMES_CD, {
            Line("Stand strong, all of you!", C.yell, SOLO),
            Line("bellows a shout that steels the whole group.", C.emote, ROLEPLAY),
            Line("Shoulders back! Heads up!", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(426490, "Rallying Cry", SELDOM, SELDOM_CD, {
            Line("Rally to me!", C.yell, SOLO),
            Line("lets out a cry that puts fight back in everyone.", C.emote, ROLEPLAY),
            Line("We are not done yet!", C.say, ROLEPLAY),
            Line("Rallying Cry up", C.smart, CALLOUT),
        })),
        SoDOnly(Trigger(402913, "Enraged Regeneration", SELDOM, SELDOM_CD, {
            Line("Pain only makes me angrier.", C.say, ROLEPLAY),
            Line("turns {their} rage into new strength.", C.emote, ROLEPLAY),
            Line("I'm not done yet.", C.say, ROLEPLAY),
        })),
        SoDOnly(Trigger(412513, "Gladiator Stance", SOMETIMES, SOMETIMES_CD, {
            Line("Are you not entertained?", C.yell, SOLO),
            Line("takes up a gladiator's stance, shield and blade ready.", C.emote, ROLEPLAY),
            Line("The arena never left me.", C.say, ROLEPLAY),
        })),

        -- Burning Crusade Classic's own.
        FromTbc(Trigger(23920, "Spell Reflection", SOMETIMES, SOMETIMES_CD, {
            Line("Right back at you.", C.say, ROLEPLAY),
            Line("raises {their} shield, and the spell comes back.", C.emote, ROLEPLAY),
            Line("Return to sender!", C.yell, SOLO),
        })),

        -- Wrath of the Lich King Classic's own.
        FromWrath(Trigger(46924, "Bladestorm", SELDOM, SELDOM_CD, {
            Line("Spin to win!", C.yell, SOLO),
            Line("becomes a whirlwind of steel.", C.emote, ROLEPLAY),
            Line("Stand back. Way back.", C.say, ROLEPLAY, For(ARMS)),
        })),
        FromWrath(Trigger(64380, "Shattering Throw", SOMETIMES, SOMETIMES_CD, {
            Line("Your shield, {target}? Gone.", C.say, ROLEPLAY),
            Line("hurls {their} weapon and shatters {target}'s protection.", C.emote, ROLEPLAY),
            Line("Bubble's popped.", C.say, ROLEPLAY),
        })),
        FromWrath(Trigger(57755, "Heroic Throw", SOMETIMES, SOMETIMES_CD, {
            Line("Catch, {target}!", C.say, ROLEPLAY),
            Line("hurls {their} weapon at {target}.", C.emote, ROLEPLAY),
            Line("Get over here, {target}.", C.say, ROLEPLAY),
        })),

        -- Mists of Pandaria Classic's own.
        FromMists(Trigger(86346, "Colossus Smash", OFTEN, OFTEN_CD, {
            Line("Armour won't save you, {target}.", C.say, ROLEPLAY),
            Line("smashes straight through {target}'s armour.", C.emote, ROLEPLAY),
            Line("Crack them open!", C.yell, SOLO),
        })),
        FromMists(Trigger(112048, "Shield Barrier", SOMETIMES, SOMETIMES_CD, {
            Line("Come on, then.", C.say, ROLEPLAY),
            Line("turns {their} rage into a wall of force.", C.emote, ROLEPLAY),
            Line("Hit me. I dare you.", C.say, ROLEPLAY, For(PROTECTION)),
        })),
        FromMists(Trigger(118038, "Die by the Sword", SELDOM, SELDOM_CD, {
            Line("Live by the sword...", C.say, ROLEPLAY),
            Line("parries everything with a blur of steel.", C.emote, ROLEPLAY),
            Line("Not one blow gets through.", C.say, ROLEPLAY),
        })),
        FromMists(Trigger(100130, "Wild Strike", OFTEN, OFTEN_CD, {
            Line("Wild and free!", C.yell, SOLO),
            Line("lashes out at {target} with the off-hand weapon.", C.emote, ROLEPLAY),
            Line("Take that, {target}.", C.say, ROLEPLAY, For(FURY)),
        })),

        Trigger(8690, "Hearthstone", SELDOM, SELDOM_CD, {
            Line("Time for an ale. Or five.", C.say, ROLEPLAY),
            Line("wipes the blade clean and reaches for the hearthstone.", C.emote, ROLEPLAY),
            Line("Done fighting. For today.", C.say, ROLEPLAY),
        }),
    },
}

D.AlsoTbc(BC.classDefaults.WARRIOR, {
    ["Victory Rush"] = 34428,
    Rampage = 29801,
    Devastate = 20243,
    Intervene = 3411,
    ["Commanding Shout"] = 469,
})

D.AlsoWrath(BC.classDefaults.WARRIOR, {
    ["Enraged Regeneration"] = 55694,
    Shockwave = 46968,
    Vigilance = 50720,
})

-- Mists of Pandaria Classic: the spells its warrior no longer has. Its 12292 is Bloodbath.
D.OnMists(BC.classDefaults.WARRIOR, {
    Bloodrage = false,
    ["Challenging Shout"] = false,
    ["Concussion Blow"] = false,
    ["Death Wish"] = false,
    Intercept = false,
    ["Mocking Blow"] = false,
    Rampage = false,
    Rend = false,
    Retaliation = false,
    ["Shield Bash"] = false,
    Vigilance = false,
})

BC.classTrees.WARRIOR = { arms = ARMS, fury = FURY, protection = PROTECTION }
-- The talent tabs' icons, as Classic's talent frame shows them; the options mark a line with them.
BC.classTreeIcons.WARRIOR = {
    [ARMS] = "Interface\\Icons\\Ability_Warrior_SavageBlow",
    [FURY] = "Interface\\Icons\\Ability_Warrior_InnerRage",
    [PROTECTION] = "Interface\\Icons\\Ability_Warrior_DefensiveStance",
}

-- The automatic tree: the game's chosen specialization (its ID as retail numbers it), else a spell
-- only that tree's talents give, else the group role (only a tank tells: Arms and Fury both deal
-- damage).
BC.classSpecTrees.WARRIOR = { [71] = ARMS, [72] = FURY, [73] = PROTECTION }
BC.classTreeSpells.WARRIOR = {
    [ARMS] = { 12294, 12292 }, -- Mortal Strike, Sweeping Strikes
    [FURY] = { 23881, 12328 }, -- Bloodthirst, Death Wish
    [PROTECTION] = { 23922, 12809, 12975 }, -- Shield Slam, Concussion Blow, Last Stand
}
BC.classTreeRoles.WARRIOR = { [BC.roles.tank] = PROTECTION }
