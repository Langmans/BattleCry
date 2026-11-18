-- A line's conditions (Modules\Sayings\Pick.lua): the talent tree as /battlecry tree decides it,
-- the group role (from the group, a tank aura or the tree; a hybrid tree by the spell), a buff as
-- the cast starts, a known spell. Any value within a kind, every kind named must hold.

local H = require("tests.sayings_helpers")
local JUDGEMENT, HOLY_SHIELD, HOLY_SHOCK = H.JUDGEMENT, H.HOLY_SHIELD, H.HOLY_SHOCK
local HEARTHSTONE, DIVINE_SHIELD, DIVINE_PROTECTION = H.HEARTHSTONE, H.DIVINE_SHIELD, H.DIVINE_PROTECTION
local RIGHTEOUS_FURY, BEAR_FORM = H.RIGHTEOUS_FURY, H.BEAR_FORM
local HOLY, PROTECTION, RETRIBUTION = H.HOLY, H.PROTECTION, H.RETRIBUTION
local ALL = H.ALL
local trigger, with, withoutGlobal, said = H.trigger, H.with, H.withoutGlobal, H.said

describe("the sayings", function()
    describe("conditions", function()
        it("talent tree: the tree with the most points", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Protection.", channel = "say", where = ALL, conditions = { tree = { PROTECTION } } },
                }),
            })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "no points, no tree")
            client.talents = { 5, 11, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Protection.", "SAY" } }, said(client))
        end)

        it("talent tree: on Forever, the points per block of columns of its one trait tree", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Retribution.", channel = "say", where = ALL, conditions = { tree = { RETRIBUTION } } },
                }),
            })
            client.talents = { 0, 9, 0 } -- what the old per-tab answer would say; Forever's has none
            client:spendTalents({ 3, 0, 5 })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Retribution.", "SAY" } }, said(client))
            client:spendTalents({ 8, 0, 5 })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "counted again when the talents change")
        end)

        it("talent tree: Forever's trait tree is counted when it changes, not on every cast", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                }),
            })
            client:spendTalents({ 3, 0, 0 })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
            local reads = client.nodeReads
            client:castAt(JUDGEMENT, "Bob"):castAt(JUDGEMENT, "Bob")
            assert.are.equal(reads, client.nodeReads, "not read again")
        end)

        it("talent tree: one the player fixes for this spec goes before the points", function()
            local client, sayings = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Retribution.", channel = "say", where = ALL, conditions = { tree = { RETRIBUTION } } },
                }),
            })
            client.talents = { 11, 0, 4 } -- a retribution paladin at 20, its points in Holy
            client:slash("tree Retribution")
            assert.is_true(client:printedContains("Talent tree of spec 1 fixed to Retribution."))
            assert.are.equal(RETRIBUTION, sayings.db.char.trees[1])
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Retribution.", "SAY" } }, said(client))
            client:slash("tree points")
            assert.is_true(client:printedContains("Talent tree of spec 1 from its talent points."))
            assert.are.equal("points", sayings.db.char.trees[1])
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client))
        end)

        it("talent tree: auto takes a tree's own spell, else the group role, else the points", function()
            local client, sayings = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Protection.", channel = "say", where = ALL, conditions = { tree = { PROTECTION } } },
                    { text = "Retribution.", channel = "say", where = ALL, conditions = { tree = { RETRIBUTION } } },
                }),
            })
            client.talents = { 11, 0, 4 }
            client:slash("tree retribution"):slash("tree auto")
            assert.is_true(
                client:printedContains(
                    "Talent tree of spec 1: auto (a tree's own spell, else your role, else the points)."
                )
            )
            assert.is_nil(sayings.db.char.trees[1], "auto is the default")
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "nothing else to go by: the points")
            client.group, client.role = "party", "DAMAGER"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Retribution.", "SAY" } }, said(client), "the group role")
            client.known[HOLY_SHIELD] = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Protection.", "SAY" } }, said(client), "a tree's own spell goes before the role")
            client.chosenSpec = RETRIBUTION
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Retribution.", "SAY" } }, said(client), "the game's chosen spec goes first")
            client:slash("tree points")
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "points: only the points")
        end)

        it("talent tree: auto passes over a starter spec and a spec the class data does not know", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Protection.", channel = "say", where = ALL, conditions = { tree = { PROTECTION } } },
                }),
            })
            client.talents, client.starterSpec = { 3, 0, 0 }, 1486
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "a starter spec: the points")
            client.starterSpec, client.specIDs, client.chosenSpec = nil, { 65, 999, 70 }, PROTECTION
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "an unknown ID: the points")
        end)

        it("talent tree: auto trusts a chosen spec only where the client has chosen specs", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Protection.", channel = "say", where = ALL, conditions = { tree = { PROTECTION } } },
                }),
            })
            client.talents, client.chosenSpec = { 3, 0, 0 }, PROTECTION
            client.specSystem = Enum.SpecializationSystem.TalentTab
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "talent tabs: the points")
            client.specSystem = Enum.SpecializationSystem.ChrSpecialization
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Protection.", "SAY" } }, said(client))
        end)

        it("group role: tank from a tank aura, solo too, unless the group gave another role", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Tanking.", channel = "say", where = ALL, conditions = { role = { "TANK" } } },
                    { text = "Hitting.", channel = "say", where = ALL, conditions = { role = { "DAMAGER" } } },
                }),
            })
            client:slash("tree points")
            client.auras[RIGHTEOUS_FURY] = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "Righteous Fury, solo")
            client.auras[RIGHTEOUS_FURY], client.auras[BEAR_FORM] = nil, true
            client.group = "party"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "Bear Form, no role given")
            client.role = "DAMAGER"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client), "the group's role goes first")
            client.group, client.auras[BEAR_FORM], client.effectivelyTank = nil, nil, true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "an aura the client calls a tank aura")
        end)

        it("group role: tank from the class's tank spells, all of them known (a bear druid in cat form)", function()
            local PRIMAL_BITE, NATURAL_REACTION = 407995, 417051
            local client, sayings = H.with({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Tanking.", channel = "say", where = ALL, conditions = { role = { "TANK" } } },
                }),
            }, { class = "DRUID", race = "NightElf" })
            sayings.db.profile.globalCooldown, sayings.db.profile.accent = 0, false
            client:slash("tree points")
            client.known[PRIMAL_BITE] = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "Primal Bite alone: any feral druid")
            client.known[NATURAL_REACTION] = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "and Natural Reaction: a bear tank")
            client.group, client.role = "party", "HEALER"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "the group's role goes first")
        end)

        it("talent tree: each spec of a dual spec keeps its own", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Retribution.", channel = "say", where = ALL, conditions = { tree = { RETRIBUTION } } },
                }),
            })
            client.talents = { 11, 0, 4 }
            client:slash("tree retribution")
            client.specGroup = 2
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Holy.", "SAY" } }, said(client), "spec 2 goes by its points")
            client.specGroup = 1
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Retribution.", "SAY" } }, said(client))
        end)

        it("talent tree: the command names the class's trees, or says it knows none", function()
            local client = with({})
            client:slash("tree shadow")
            assert.is_true(client:printedContains("/battlecry tree auto | points | holy | protection | retribution"))
            client = NewClient({ class = "DEATHKNIGHT" }):login() -- a class BattleCry has no data for
            client:slash("tree blood")
            assert.is_true(client:printedContains("No talent trees known for your class."))
        end)

        it("buff: any of them on the player, as the cast starts", function()
            local client = withoutGlobal({
                trigger(HEARTHSTONE, "Hearthstone", {
                    {
                        text = "Bubble, then home.",
                        channel = "say",
                        where = ALL,
                        conditions = { aura = { DIVINE_SHIELD, DIVINE_PROTECTION } },
                    },
                    { text = "Home.", channel = "say", where = ALL },
                }),
            })
            client:castAt(HEARTHSTONE, "")
            assert.are.same({ { "Home.", "SAY" } }, said(client), "no buff")
            client.auras[DIVINE_PROTECTION] = true
            client:startCast(HEARTHSTONE, "", 10)
            client:advance(7)
            client.auras[DIVINE_PROTECTION] = nil -- the shield runs out during the ten second cast
            client:advance(1)
            assert.are.same({ { "Bubble, then home.", "SAY" } }, said(client))
        end)

        it("buff: a cast without its start seen takes the buffs at its end", function()
            local client = withoutGlobal({
                trigger(HEARTHSTONE, "Hearthstone", {
                    {
                        text = "Bubble, then home.",
                        channel = "say",
                        where = ALL,
                        conditions = { aura = { DIVINE_SHIELD } },
                    },
                }),
            })
            client.auras[DIVINE_SHIELD] = true
            client:finishCast("Cast-unseen", HEARTHSTONE)
            assert.are.same({ { "Bubble, then home.", "SAY" } }, said(client))
            client:slash("test hearthstone")
            assert.is_true(client:printedContains("[Say] Bubble, then home."))
        end)

        it("known spell: any of them will do", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    {
                        text = "Shielded.",
                        channel = "say",
                        where = ALL,
                        conditions = { spell = { HOLY_SHIELD, HOLY_SHOCK } },
                    },
                }),
            })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client))
            client.known[HOLY_SHOCK] = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
        end)

        it("group role: every kind named must hold", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    {
                        text = "Tanking.",
                        channel = "say",
                        where = ALL,
                        conditions = { tree = { PROTECTION }, role = { "TANK" } },
                    },
                }),
            })
            client.talents, client.role, client.group = { 0, 11, 0 }, "TANK", "party"
            -- The tree from the points only: auto would take it from the role as well.
            client:slash("tree points")
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client))
            client.talents = { 11, 0, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "role without the tree")
        end)

        it("group role: without one from the group or a tank aura, the one the talent tree means", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Tanking.", channel = "say", where = ALL, conditions = { role = { "TANK" } } },
                    { text = "Healing.", channel = "say", where = ALL, conditions = { role = { "HEALER" } } },
                    { text = "Hitting.", channel = "say", where = ALL, conditions = { role = { "DAMAGER" } } },
                }),
            })
            client:slash("tree points")
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "no tree known, no role")
            client.talents = { 0, 11, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "Protection, solo")
            client.talents = { 11, 0, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Healing.", "SAY" } }, said(client), "Holy, solo")
            client.group = "party" -- a group that gave no role
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Healing.", "SAY" } }, said(client), "Holy, in a group without roles")
            client.role = "DAMAGER"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client), "the group's role goes first")
        end)

        it("group role: a hybrid tree (Discipline) heals on a healing spell, else deals damage", function()
            local FLASH_HEAL, SMITE = 2061, 585
            local lines = {
                { text = "Healing.", channel = "say", where = ALL, conditions = { role = { "HEALER" } } },
                { text = "Hitting.", channel = "say", where = ALL, conditions = { role = { "DAMAGER" } } },
            }
            local client = with({
                trigger(FLASH_HEAL, "Flash Heal", lines, { heals = true }),
                trigger(SMITE, "Smite", lines),
            }, { class = "PRIEST" })
            client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
            client.talents = { 11, 0, 0 } -- Discipline
            client:slash("tree points")
            client:castAt(FLASH_HEAL, "Bob")
            assert.are.same({ { "Healing.", "SAY" } }, said(client))
            client:castAt(SMITE, "Hogger")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client))
            -- A healing spell at an enemy (Penance, Holy Nova hit too): damage.
            client.target = { name = "Hogger", enemy = true }
            client:castAt(FLASH_HEAL, "Hogger")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client), "a heal at an enemy")
            client.target = nil
            client.group, client.role = "party", "HEALER"
            client:castAt(SMITE, "Hogger")
            assert.are.same({ { "Healing.", "SAY" } }, said(client), "the group's role goes first")
            local smite = client.addon:GetModule("Sayings"):ClassSet().triggers[2]
            local heals = client.addon:GetOptionsTable().args.triggers.args.t2.args.heals
            assert.is_false(heals.get())
            heals.set({}, true)
            assert.is_true(smite.heals, "ticked on its page")
            heals.set({}, false)
            assert.is_nil(smite.heals)
        end)

        it("group role: a feral druid tanks in bear form only, else deals damage", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Tanking.", channel = "say", where = ALL, conditions = { role = { "TANK" } } },
                    { text = "Hitting.", channel = "say", where = ALL, conditions = { role = { "DAMAGER" } } },
                }),
            })
            client.addon.classHybridTrees.PALADIN = client.addon.classHybridTrees.DRUID
            client.addon.classTreeRoles.PALADIN = client.addon.classTreeRoles.DRUID
            client.talents = { 0, 11, 0 } -- Feral, the druid's second tree
            client:slash("tree points")
            client:castAt(JUDGEMENT, "Hogger")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client), "cat form")
            client.auras[BEAR_FORM] = true
            client:castAt(JUDGEMENT, "Hogger")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client), "bear form")
        end)

        it("group role: the priest's healing spells are marked in the data", function()
            local priest = NewClient({ class = "PRIEST" }):login()
            local heals = {}
            for _, t in ipairs(priest.addon:GetModule("Sayings"):ClassSet().triggers) do
                heals[t.name] = t.heals
            end
            assert.is_true(heals["Flash Heal"])
            assert.is_true(heals["Penance"])
            assert.is_true(heals["Resurrection"])
            assert.is_nil(heals["Smite"])
        end)

        it("group role: a tree no role names means damage", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Healing.", channel = "say", where = ALL, conditions = { role = { "HEALER" } } },
                    { text = "Hitting.", channel = "say", where = ALL, conditions = { role = { "DAMAGER" } } },
                }),
            })
            client.addon.classTreeRoles.PALADIN = { HEALER = HOLY }
            client.talents = { 0, 0, 11 }
            client:slash("tree points")
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Hitting.", "SAY" } }, said(client))
        end)
    end)
end)
