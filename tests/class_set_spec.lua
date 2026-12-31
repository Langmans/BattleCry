-- A spell with a cast time (it speaks two seconds before its end), the class set the profile keeps
-- (the class's defaults with the common ones for the player's race), and the /battlecry commands.

local H = require("tests.sayings_helpers")
local JUDGEMENT, LAY_ON_HANDS, EXORCISM, HOLY_LIGHT = H.JUDGEMENT, H.LAY_ON_HANDS, H.EXORCISM, H.HOLY_LIGHT
local ALL, GROUPS = H.ALL, H.GROUPS
local trigger, with, withoutGlobal, said = H.trigger, H.with, H.withoutGlobal, H.said

describe("the sayings", function()
    describe("a spell with a cast time", function()
        local function holyLight()
            return withoutGlobal({
                trigger(HOLY_LIGHT, "Holy Light", {
                    { text = "Light, mend {target}.", channel = "say", where = ALL },
                }),
            })
        end

        it("speaks two seconds before its end, so a key press while casting sends it", function()
            local client = holyLight()
            local guid = client:startCast(HOLY_LIGHT, "Bob", 10)
            client:advance(7.9)
            assert.are.same({}, said(client), "not yet")
            client:advance(0.1)
            assert.are.same({ { "Light, mend Bob.", "SAY" } }, said(client), "two seconds before its end")
            client:advance(2)
            client:finishCast(guid, HOLY_LIGHT)
            assert.are.same({}, said(client), "not again as it ends")
        end)

        it("stopped before then, says nothing", function()
            local client = holyLight()
            client:startCast(HOLY_LIGHT, "Bob", 10)
            client:advance(5)
            client:interruptCast(HOLY_LIGHT)
            client:advance(5)
            assert.are.same({}, said(client))
        end)

        it("ending sooner than its timer, speaks as it ends, once", function()
            local client = holyLight()
            local guid = client:startCast(HOLY_LIGHT, "Bob", 10)
            client:advance(3)
            client:finishCast(guid, HOLY_LIGHT)
            client:advance(7)
            assert.are.same({ { "Light, mend Bob.", "SAY" } }, said(client))
        end)

        it("of two seconds or less, or of a hidden length, speaks as it starts", function()
            local client = holyLight()
            local guid = client:startCast(HOLY_LIGHT, "Bob", 1.5)
            assert.are.same({ { "Light, mend Bob.", "SAY" } }, said(client), "as it starts")
            client:finishCast(guid, HOLY_LIGHT)
            assert.are.same({}, said(client), "not again as it ends")
            client:startCast(HOLY_LIGHT, "Bob", SECRET)
            assert.are.equal(1, #said(client), "a hidden length")
        end)
    end)

    describe("the class set", function()
        it("starts from the class's defaults and keeps changes in the profile", function()
            local client = NewClient():login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local set = sayings:ClassSet()
            assert.is_true(#set.triggers > 0)
            set.triggers[1].chance = 42
            client:logout()
            client = NewClient({ saved = Saved() }):login()
            sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            assert.are.equal(42, sayings:ClassSet().triggers[1].chance)
        end)

        ---The index of the set's trigger of this name, nil for none.
        ---@param set BattleCryClassSet
        ---@param name string
        ---@return number?
        local function indexOf(set, name)
            for index, t in ipairs(set.triggers) do
                if t.name == name then return index end
            end
        end

        it("gets the data's new triggers on the next login, and says so; one the player removed stays out", function()
            local client = NewClient():login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local set = sayings:ClassSet()
            assert.is_true(set.seen.Judgement and set.seen.Exorcism, "the defaults it started from")
            -- Exorcism removed by the player; Judgement as if the data got it after the set was saved.
            table.remove(set.triggers, indexOf(set, "Exorcism"))
            table.remove(set.triggers, indexOf(set, "Judgement"))
            set.seen.Judgement = nil
            client:logout()
            client = NewClient({ saved = Saved() }):login()
            sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            set = sayings:ClassSet()
            assert.are.equal(#set.triggers, indexOf(set, "Judgement"), "added at the end")
            assert.is_nil(indexOf(set, "Exorcism"), "removed stays removed")
            assert.is_true(set.seen.Judgement)
            assert.is_true(client:printedContains("Judgement"), "the player hears what came in")
            local count = #set.triggers
            assert.are.equal(count, #sayings:ClassSet().triggers, "once")
        end)

        it("takes the data's word on which addon speaks for a spell, also for a trigger it already had", function()
            local client = NewClient({ class = "PRIEST" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local set = sayings:ClassSet()
            set.triggers[indexOf(set, "Resurrection")].unlessLoaded = nil -- as saved before SmartRes2 support
            client:logout()
            client = NewClient({ class = "PRIEST", saved = Saved() }):login()
            sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            set = sayings:ClassSet()
            assert.are.same(
                { "SmartRes2:Chat:singleResOutput", "Lightwork:Rescues:announce" },
                set.triggers[indexOf(set, "Resurrection")].unlessLoaded
            )
        end)

        it("gives a saved line the data's dialect versions, unless the player changed its text", function()
            local client = NewClient({ race = "Troll" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local set = sayings:ClassSet()
            local lines = set.triggers[indexOf(set, "Hearthstone")].lines
            ---The saved Hearthstone line of this text.
            local function find(text)
                for _, line in ipairs(lines) do
                    if line.text == text then return line end
                end
            end
            local DONE, DEATH = "Right, that's me done. See you all tomorrow.", "That went well."
            -- The player's own text, and the data's line as saved before dialects.
            local own = find(DONE)
            own.text, own.dialects = "My own words.", nil
            lines[#lines + 1] = { text = DONE, channel = "say", where = { solo = true } }
            client:logout()
            client = NewClient({ race = "Troll", saved = Saved() }):login()
            sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            set = sayings:ClassSet()
            lines = set.triggers[indexOf(set, "Hearthstone")].lines
            assert.is_string(find(DONE).dialects.Troll, "same text: the data's versions")
            assert.is_nil(find("My own words.").dialects, "changed by the player: left alone")
            local death = set.triggers[indexOf(set, "Death")].lines
            for _, line in ipairs(death) do
                if line.text == DEATH then assert.is_string(line.dialects.Troll) end
            end
        end)

        it("counts what a set saved before had as seen, and a reset or import sees every default", function()
            local client = NewClient():login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local set = sayings:ClassSet()
            set.seen = nil
            table.remove(set.triggers, indexOf(set, "Exorcism"))
            client:logout()
            client = NewClient({ saved = Saved() }):login()
            sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            assert.is_number(indexOf(sayings:ClassSet(), "Exorcism"), "not in it, so new to it")
            sayings:SetClassSet({ triggers = {} })
            assert.is_true(sayings:ClassSet().seen.Exorcism, "an imported set is the one the player chose")
            assert.are.same({}, sayings:ClassSet().triggers)
        end)

        it("holds only the common triggers for a class without defaults", function()
            local client = NewClient({ class = "EVOKER" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local names = {}
            for i, t in ipairs(sayings:ClassSet().triggers) do
                names[i] = t.name
            end
            assert.are.same({
                "Hearthstone",
                "Level up",
                "Death",
                "Back to life",
                "Duel won",
                "Duel lost",
                "Killing blow",
                "Will to Survive",
                "Perception",
            }, names)
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client))
        end)

        it("takes the common triggers: a spell the class has too gets both their lines", function()
            local client = NewClient():login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local hearthstone
            for _, t in ipairs(sayings:ClassSet().triggers) do
                if t.name == "Hearthstone" then
                    assert.is_nil(hearthstone, "once")
                    hearthstone = t
                end
            end
            local texts = {}
            for _, line in ipairs(hearthstone.lines) do
                texts[line.text] = true
            end
            assert.is_true(texts["/wave"], "a common line")
            assert.is_true(texts["Time to go home. The Light will keep."], "the paladin's own")
            assert.are.equal(0, hearthstone.cooldown, "the class's chance and cooldown")
        end)

        it("takes only the racial of the player's race", function()
            for race, racial in pairs({ Human = "Perception", Dwarf = "Stoneform", Scourge = "Will of the Forsaken" }) do
                local client = NewClient({ race = race }):login()
                local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
                local names = {}
                for _, t in ipairs(sayings:ClassSet().triggers) do
                    names[t.name] = true
                    assert.is_nil(t.races, "the race list stays in the data")
                end
                assert.is_true(names[racial], race)
                for _, other in ipairs({ "Perception", "Stoneform", "Will of the Forsaken", "War Stomp" }) do
                    if other ~= racial then assert.is_nil(names[other], race .. ": " .. other) end
                end
            end
        end)

        ---The names of the set's triggers for this client, class and race.
        ---@param opts TestClientOptions
        ---@return table<string, true>
        local function namesOn(opts)
            local client = NewClient(opts):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            local names = {}
            for _, t in ipairs(sayings:ClassSet().triggers) do
                names[t.name] = true
                assert.is_nil(t.clients, "the client marks stay in the data")
            end
            return names
        end

        it("takes only the spells and racials of the client it runs on", function()
            local forever = namesOn({ class = "WARLOCK", race = "Orc" })
            local classic = namesOn({ class = "WARLOCK", race = "Orc", client = "classic" })
            assert.is_true(forever["Bane of Agony"] and forever.Incinerate and forever["Shatter Curse"])
            assert.is_nil(forever["Curse of Agony"] or forever["Curse of Shadow"])
            assert.is_true(classic["Curse of Agony"] and classic["Curse of Doom"] and classic["Curse of Shadow"])
            assert.is_nil(classic["Bane of Agony"] or classic.Incinerate or classic["Shatter Curse"])
            assert.is_true(
                classic["Detect Lesser Invisibility"] and classic["Blood Fury"],
                "Classic's names, both clients' racial"
            )
        end)

        it("on Burning Crusade Classic, takes Classic's spells, under its own IDs where they moved", function()
            local client = NewClient({ class = "MAGE", race = "Gnome", client = "tbc" }):login()
            assert.are.equal("tbc", client.addon.client)
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            ---@type table<string, number>
            local spells = {}
            for _, t in ipairs(sayings:ClassSet().triggers) do
                spells[t.name] = t.spell
            end
            assert.are.equal(45438, spells["Ice Block"], "TBC's 11958 is Cold Snap")
            assert.are.equal(11958, spells["Cold Snap"])
            assert.is_number(spells["Detect Magic"], "a Classic spell TBC keeps")
            assert.are.equal(30455, spells["Ice Lance"], "Forever's and SoD's, under TBC's ID")
            assert.are.equal(12472, spells["Icy Veins"], "a SoD rune's that TBC has")
            assert.is_nil(spells["Living Bomb"] or spells["Frostfire Bolt"], "SoD runes TBC does not have")
        end)

        it("on Wrath Classic, takes TBC's spells, under Wrath's names and IDs, and drops what it dropped", function()
            local client = NewClient({ class = "PALADIN", race = "Human", client = "wrath" }):login()
            assert.are.equal("wrath", client.addon.client)
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            ---@type table<string, number>
            local spells = {}
            for _, t in ipairs(sayings:ClassSet().triggers) do
                spells[t.name] = t.spell
            end
            assert.are.equal(1044, spells["Hand of Freedom"], "Blessing of Freedom's new name")
            assert.is_nil(spells["Blessing of Freedom"] or spells["Seal of the Crusader"], "renamed or gone")
            assert.are.equal(31884, spells["Avenging Wrath"], "a TBC spell Wrath keeps")
            assert.are.equal(35395, spells["Crusader Strike"], "under TBC's ID")
            assert.are.equal(53385, spells["Divine Storm"], "a SoD rune's that Wrath brought, under Wrath's ID")
            assert.is_nil(spells["Divine Storm"] and namesOn({ class = "PALADIN", client = "tbc" })["Divine Storm"])
            local elf = namesOn({ class = "PRIEST", race = "NightElf", client = "wrath" })
            assert.is_nil(elf["Elune's Grace"] or elf.Starshards, "Wrath dropped the priest racials")
            assert.is_true(elf["Desperate Prayer"] and elf.Shadowmeld, "every priest's now; the racial moved")
        end)

        it("gives Burning Crusade Classic's races their racials, and its priests TBC's racial spells", function()
            local draenei = namesOn({ class = "PRIEST", race = "Draenei", client = "tbc" })
            assert.is_true(draenei["Gift of the Naaru"] and draenei["Symbol of Hope"] and draenei.Chastise)
            assert.is_true(draenei["Fear Ward"], "every priest's in TBC")
            local bloodElf = namesOn({ class = "PRIEST", race = "BloodElf", client = "tbc" })
            assert.is_true(bloodElf["Arcane Torrent"] and bloodElf["Mana Tap"] and bloodElf["Consume Magic"])
            assert.is_true(bloodElf["Touch of Weakness"], "a Blood Elf's too in TBC")
            local human = namesOn({ class = "PRIEST", race = "Human", client = "tbc" })
            assert.is_true(human["Fear Ward"] and human.Feedback)
            assert.is_nil(human.Chastise or human["Gift of the Naaru"] or human["Arcane Torrent"])
            assert.is_nil(namesOn({ class = "PRIEST", race = "Dwarf", client = "classic" }).Chastise, "not on Era")
        end)

        it("on Mists Classic, takes Wrath's spells under Mists' names and IDs, and drops what it dropped", function()
            local client = NewClient({ class = "PALADIN", race = "Human", client = "mists" }):login()
            assert.are.equal("mists", client.addon.client)
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            ---@type table<string, number>
            local spells = {}
            for _, t in ipairs(sayings:ClassSet().triggers) do
                spells[t.name] = t.spell
            end
            assert.are.equal(31801, spells["Seal of Truth"], "Seal of Vengeance's new name")
            assert.are.equal(20271, spells.Judgment, "Wrath's Judgement of Light, renamed again")
            assert.are.equal(1044, spells["Hand of Freedom"], "a Wrath name Mists keeps")
            assert.are.equal(20925, spells["Sacred Shield"], "its 20925 is Sacred Shield, no longer Holy Shield")
            assert.is_nil(spells["Holy Shield"] or spells["Blessing of Wisdom"], "gone in Mists")
            assert.are.equal(31821, spells["Devotion Aura"], "Aura Mastery's ID, once")
        end)

        it("gives WoW: Forever's talent spells whose IDs are known now, and uses them for the tree", function()
            local paladin = namesOn({ class = "PALADIN" })
            assert.is_true(paladin["Voice of Truth"] and paladin["Templar's Bulwark"] and paladin["Light's Vigil"])
            assert.is_true(namesOn({ class = "HUNTER" })["Sniper Shot"])
            assert.is_true(namesOn({ class = "DRUID", race = "NightElf" }).Berserk, "Forever's too, not just SoD's")
            assert.is_nil(namesOn({ class = "PALADIN", client = "classic" })["Voice of Truth"])
            local client = NewClient():login()
            assert.are.same({ 20473, 1310911 }, client.addon.classTreeSpells.PALADIN[1], "Holy Shock, Light's Vigil")
            assert.are.same(
                { 20925, 1311015 },
                client.addon.classTreeSpells.PALADIN[2],
                "Holy Shield, Templar's Bulwark"
            )
        end)

        it("gives WoW: Forever's priests Prayer of Mending, the same talent ID as SoD's rune", function()
            assert.is_true(namesOn({ class = "PRIEST" })["Prayer of Mending"])
            assert.is_nil(namesOn({ class = "PRIEST", client = "classic" })["Prayer of Mending"])
        end)

        it("gives WoW: Forever's spells above level 30, each where its client has it", function()
            assert.is_true(namesOn({ class = "PALADIN" })["Hammer of the Righteous"])
            assert.is_true(namesOn({ class = "DRUID", race = "NightElf" }).Lacerate)
            local mage = namesOn({ class = "MAGE" })
            for _, spell in ipairs({
                "Frostfire Bolt",
                "Teleport: Dalaran",
                "Polymorph: Cow",
                "Conjure Mana Citrine",
                "Conjure Mana Ruby",
            }) do
                assert.is_true(mage[spell], spell)
            end
            local warlock = namesOn({ class = "WARLOCK" })
            assert.is_true(warlock.Wrack and warlock["Portal of Summoning"])

            local era = namesOn({ class = "MAGE", client = "classic" })
            assert.is_true(era["Polymorph: Cow"] and era["Conjure Mana Ruby"])
            assert.is_nil(era["Teleport: Dalaran"] or era["Frostfire Bolt"])
            assert.is_true(namesOn({ class = "WARLOCK", client = "sod" })["Portal of Summoning"])
            assert.is_nil(namesOn({ class = "WARLOCK", client = "classic" })["Portal of Summoning"])
            assert.is_nil(namesOn({ class = "MAGE", client = "tbc" })["Polymorph: Cow"], "TBC has no Cow")
            assert.is_nil(namesOn({ class = "MAGE", client = "wrath" })["Conjure Mana Ruby"], "one Mana Gem")
        end)

        it("gives Wrath's Death Knight a set of every tree, Titan Reforged's own spell too", function()
            local wrath = namesOn({ class = "DEATHKNIGHT", client = "wrath" })
            for _, spell in ipairs({
                "Death Grip",
                "Heart Strike",
                "Obliterate",
                "Scourge Strike",
                "Army of the Dead",
                "Death From Above",
                "Hearthstone",
            }) do
                assert.is_true(wrath[spell], spell)
            end
            local client = NewClient({ class = "DEATHKNIGHT", client = "wrath" }):login()
            assert.are.same({ blood = 1, frost = 2, unholy = 3 }, client.addon.classTrees.DEATHKNIGHT)
            assert.are.same({ [250] = 1, [251] = 2, [252] = 3 }, client.addon.classSpecTrees.DEATHKNIGHT)
        end)

        it("gives Mists Classic's Death Knight its names, its IDs and its own spells", function()
            local mists = namesOn({ class = "DEATHKNIGHT", client = "mists" })
            assert.is_true(mists["Pillar of Frost"] and mists["Dark Transformation"] and mists["Soul Reaper"])
            assert.is_nil(mists["Unbreakable Armor"] or mists["Mark of Blood"] or mists["Death From Above"])
            local client = NewClient({ class = "DEATHKNIGHT", client = "mists" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            for _, t in ipairs(sayings:ClassSet().triggers) do
                if t.name == "Blood Presence" then
                    assert.are.equal(48263, t.spell, "Mists swapped the presences' IDs")
                end
            end
        end)

        it("gives Mists Classic's Monk a set of every specialization, and its trees and roles", function()
            local mists = namesOn({ class = "MONK", race = "Pandaren", client = "mists" })
            for _, spell in ipairs({ "Jab", "Keg Smash", "Soothing Mist", "Fists of Fury", "Leg Sweep", "Hearthstone" }) do
                assert.is_true(mists[spell], spell)
            end
            local client = NewClient({ class = "MONK", race = "Pandaren", client = "mists" }):login()
            assert.are.same({ brewmaster = 1, mistweaver = 2, windwalker = 3 }, client.addon.classTrees.MONK)
            assert.are.same({ [268] = 1, [270] = 2, [269] = 3 }, client.addon.classSpecTrees.MONK)
            assert.are.same(
                { [client.addon.roles.tank] = 1, [client.addon.roles.healer] = 2 },
                client.addon.classTreeRoles.MONK
            )
        end)

        it("gives Mists Classic's Pandaren their racial", function()
            assert.is_true(namesOn({ class = "MONK", race = "Pandaren", client = "mists" })["Quaking Palm"])
            assert.is_nil(namesOn({ class = "MONK", race = "Pandaren", client = "wrath" })["Quaking Palm"])
        end)

        it("gives Mists Classic's own spells only there, to every class", function()
            for class, spell in pairs({
                DRUID = "Solar Beam",
                HUNTER = "Cobra Shot",
                MAGE = "Inferno Blast",
                PALADIN = "Templar's Verdict",
                PRIEST = "Void Shift",
                ROGUE = "Dispatch",
                SHAMAN = "Spirit Link Totem",
                WARLOCK = "Hand of Gul'dan",
                WARRIOR = "Colossus Smash",
            }) do
                local race = (class == "SHAMAN" or class == "WARLOCK") and "Orc" or "Human"
                if class == "DRUID" then race = "NightElf" end
                assert.is_true(namesOn({ class = class, race = race, client = "mists" })[spell], class .. ": " .. spell)
                assert.is_nil(namesOn({ class = class, race = race, client = "wrath" })[spell], class .. ": " .. spell)
                assert.is_nil(namesOn({ class = class, race = race })[spell], class .. ": " .. spell)
            end
        end)

        it("gives Wrath Classic's own spells only there, to every class", function()
            for class, spell in pairs({
                DRUID = "Typhoon",
                HUNTER = "Master's Call",
                MAGE = "Mirror Image",
                PALADIN = "Divine Plea",
                PRIEST = "Guardian Spirit",
                ROGUE = "Tricks of the Trade",
                SHAMAN = "Hex",
                WARLOCK = "Demonic Circle: Teleport",
                WARRIOR = "Bladestorm",
            }) do
                local race = (class == "SHAMAN" or class == "WARLOCK") and "Orc" or "Human"
                if class == "DRUID" then race = "NightElf" end
                assert.is_true(namesOn({ class = class, race = race, client = "wrath" })[spell], class .. ": " .. spell)
                assert.is_nil(namesOn({ class = class, race = race, client = "tbc" })[spell], class .. ": " .. spell)
                assert.is_nil(namesOn({ class = class, race = race })[spell], class .. ": " .. spell)
            end
        end)

        it("gives Burning Crusade Classic's own spells only there, to every class", function()
            for class, spell in pairs({
                DRUID = "Cyclone",
                HUNTER = "Misdirection",
                MAGE = "Spellsteal",
                PALADIN = "Avenging Wrath",
                PRIEST = "Mass Dispel",
                ROGUE = "Cloak of Shadows",
                SHAMAN = "Earth Elemental Totem",
                WARLOCK = "Shadowfury",
                WARRIOR = "Spell Reflection",
            }) do
                local race = (class == "SHAMAN" or class == "WARLOCK") and "Orc" or "Human"
                if class == "DRUID" then race = "NightElf" end
                assert.is_true(namesOn({ class = class, race = race, client = "tbc" })[spell], class .. ": " .. spell)
                assert.is_nil(
                    namesOn({ class = class, race = race, client = "classic" })[spell],
                    class .. ": " .. spell
                )
                assert.is_nil(namesOn({ class = class, race = race })[spell], class .. ": " .. spell)
            end
        end)

        it("in the Season of Discovery, takes Classic's spells and the runes Forever shares", function()
            local sod = namesOn({ class = "WARLOCK", race = "Orc", client = "sod" })
            assert.is_true(sod["Curse of Agony"] and sod["Curse of Shadow"], "Classic's")
            assert.is_true(sod.Incinerate, "a rune's, as Forever has it")
            assert.is_nil(sod["Bane of Agony"] or sod["Bane of Havoc"] or sod["Shatter Curse"], "Forever's only")
            local druid = namesOn({ class = "DRUID", race = "NightElf", client = "sod" })
            assert.is_true(druid.Mangle and druid["Wild Growth"], "the rune's name on SoD")
            assert.is_nil(namesOn({ class = "DRUID", race = "NightElf", client = "classic" })["Wild Growth"])
        end)

        it("gives the Season of Discovery's own runes only there, to every class", function()
            for class, rune in pairs({
                HUNTER = "Chimera Shot",
                DRUID = "Starsurge",
                MAGE = "Living Bomb",
                PALADIN = "Crusader Strike",
                PRIEST = "Void Plague",
                ROGUE = "Saber Slash",
                SHAMAN = "Lava Lash",
                WARLOCK = "Chaos Bolt",
                WARRIOR = "Raging Blow",
            }) do
                local race = (class == "SHAMAN" or class == "WARLOCK") and "Orc" or "Human"
                if class == "DRUID" then race = "NightElf" end
                assert.is_true(namesOn({ class = class, race = race, client = "sod" })[rune], class .. ": " .. rune)
                assert.is_nil(namesOn({ class = class, race = race, client = "classic" })[rune], class .. ": " .. rune)
                assert.is_nil(namesOn({ class = class, race = race })[rune], class .. ": " .. rune)
            end
        end)

        it("gives a class's own racial only to its races, which can differ per client", function()
            local foreverHuman = namesOn({ class = "PRIEST" })
            local classicHuman = namesOn({ class = "PRIEST", client = "classic" })
            local classicDwarf = namesOn({ class = "PRIEST", race = "Dwarf", client = "classic" })
            assert.is_nil(foreverHuman["Desperate Prayer"], "a dwarf's on WoW: Forever")
            assert.is_true(foreverHuman["Fear Ward"] and foreverHuman.Feedback, "every priest's Fear Ward")
            assert.is_nil(foreverHuman["Elune's Grace"], "a night elf's")
            assert.is_true(classicHuman["Desperate Prayer"], "a human's too on Classic")
            assert.is_nil(classicHuman["Fear Ward"], "a dwarf's only on Classic")
            assert.is_true(classicDwarf["Fear Ward"] and classicDwarf["Find Treasure"])
        end)

        it("takes a line marked for a race only for that race, common or the class's own", function()
            local function texts(race)
                local client = NewClient({ race = race }):login()
                local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
                local found = {}
                for _, t in ipairs(sayings:ClassSet().triggers) do
                    if t.name == "Hearthstone" then
                        for _, line in ipairs(t.lines) do
                            found[line.text] = true
                            assert.is_nil(line.races, "the race list stays in the data")
                        end
                    end
                end
                return found
            end
            local dwarf, human = texts("Dwarf"), texts("Human")
            local COMMON_DWARF = "Back to Ironforge. The first round is mine."
            local PALADIN_DWARF = "The Light and a cold ale. Ironforge has both."
            assert.is_true(dwarf[COMMON_DWARF])
            assert.is_true(dwarf[PALADIN_DWARF])
            assert.is_nil(human[COMMON_DWARF])
            assert.is_nil(human[PALADIN_DWARF])
            assert.is_true(human["/wave"] and dwarf["/wave"], "a line for every race")
        end)

        it("leaves the class's own data alone when it adds the common lines", function()
            local client = NewClient():login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            sayings:ClassSet()
            sayings:Reset()
            for _, t in ipairs(client.addon.classDefaults.PALADIN.triggers) do
                if t.name == "Hearthstone" then
                    for _, line in ipairs(t.lines) do
                        assert.are_not.equal("/wave", line.text)
                    end
                end
            end
        end)
    end)

    describe("/battlecry", function()
        it("test shows a fitting line in the player's own chat only", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged, {target}!", channel = "yell", where = ALL } }, {
                    chance = 0,
                }),
            })
            client:slash("test judgement")
            assert.is_true(client:printedContains("[Yell] Judged, Target Dummy!"))
            assert.are.same({}, said(client))
            client:slash("test fireball")
            assert.is_true(client:printedContains("No trigger named fireball."))
        end)

        it("test shows callouts too, in a group", function()
            local client = with({
                trigger(
                    LAY_ON_HANDS,
                    "Lay on Hands",
                    { { text = "LoH on {target}", channel = "smart", where = GROUPS } }
                ),
            })
            client.group = "party"
            client:slash("test lay on hands")
            assert.is_true(client:printedContains("[Smart] LoH on Target Dummy"))
        end)

        it("test says so when no line fits here", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Raid only.", channel = "smart", where = GROUPS } }),
            })
            client:slash("test Judgement")
            assert.is_true(client:printedContains("Judgement: no line fits here."))
        end)

        it("list names the triggers and how many lines each has", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "A.", channel = "say", where = ALL } }),
                trigger(EXORCISM, "Exorcism", {}, { off = true }),
            })
            client:slash("list")
            assert.is_true(client:printedContains("Judgement: 1 line"))
            assert.is_true(client:printedContains("Exorcism: 0 lines (off)"))
        end)

        it("reset brings back the class's defaults", function()
            local client, sayings = with({ trigger(JUDGEMENT, "Judgement", {}) })
            client:slash("reset")
            assert.are.same(sayings.Defaults().triggers, sayings:ClassSet().triggers)
            assert.are_not.equal(sayings.Defaults().triggers, sayings:ClassSet().triggers, "a copy")
            assert.is_true(client:printedContains("Back to the defaults."))
        end)
    end)
end)
