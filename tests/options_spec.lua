-- The options: BattleCry's page in the game's settings window (the general settings, a talent tree
-- choice per spec, OAP Debug), its Profiles page, and /battlecry options.

---The options table as AceConfig would get it now.
---@param client table
---@return table
local function optionsOf(client)
    return client.addon:GetOptionsTable()
end

---The sorted keys of a table.
---@param tbl table
---@return string[]
local function keys(tbl)
    local list = {}
    for key in pairs(tbl) do
        list[#list + 1] = key
    end
    table.sort(list)
    return list
end

describe("the options", function()
    local client, sayings

    before_each(function()
        client = NewClient():login()
        sayings = client.addon:GetModule("Sayings")
    end)

    it("pass AceConfig's validation, as AceConfig gets them", function()
        local registered = LibStub("AceConfigRegistry-3.0"):GetOptionsTable("BattleCry", "dialog", "BattleCry-1.0")
        LibStub("AceConfigRegistry-3.0"):ValidateOptionsTable(registered, "BattleCry")
        assert.are.same({}, client.errors)
    end)

    describe("general page", function()
        local function general()
            return optionsOf(client).args.general.args
        end

        it("switches the roleplay lines and quiet while resting", function()
            assert.is_true(general().roleplay.get())
            general().roleplay.set({}, false)
            assert.is_false(sayings.db.profile.roleplay)
            assert.is_true(general().quietResting.get())
            general().quietResting.set({}, false)
            assert.is_false(sayings.db.profile.quietResting)
        end)

        it("sets the global cooldown", function()
            local option = general().globalCooldown
            assert.are.equal("range", option.type)
            assert.are.equal(20, option.get())
            option.set({}, 45)
            assert.are.equal(45, sayings.db.profile.globalCooldown)
        end)

        it("chooses each spec's talent tree: auto, the points, or one of the class's trees", function()
            local spec1, spec2 = general().trees.args.spec1, general().trees.args.spec2
            assert.are.same(
                { "auto", "holy", "points", "protection", "retribution" },
                keys(spec1.values()),
                "the paladin's trees"
            )
            assert.are.equal("auto", spec1.get())
            spec1.set({}, "retribution")
            assert.are.equal(3, sayings.db.char.trees[1])
            assert.are.equal("retribution", spec1.get())
            spec2.set({}, "points")
            assert.are.equal("points", sayings.db.char.trees[2])
            assert.are.equal("points", spec2.get())
            spec1.set({}, "auto")
            assert.is_nil(sayings.db.char.trees[1])
            assert.are.same(
                { "auto", "points", "holy", "protection", "retribution" },
                spec1.sorting(),
                "auto and points first, then the client's tree order"
            )
        end)

        it("hide the tree choice for a class without known trees", function()
            client = NewClient({ class = "DEATHKNIGHT" }):login() -- a class BattleCry has no data for
            assert.is_true(optionsOf(client).args.general.args.trees.hidden())
        end)

        it("sets how much goes to OAP Debug", function()
            local level = general().debug.args.level
            assert.are.same({ "detailed", "errors", "metrics", "normal" }, keys(level.values))
            assert.are.equal("metrics", level.get())
            level.set({}, "errors")
            assert.are.equal("errors", client.addon.db.profile.oapDebug)
            assert.is_truthy(level.desc():find("Not installed"), "says when OAP Debug is missing")
        end)
    end)

    describe("Profiles page", function()
        it("lists every entry of AceDBOptions' own page, and nothing other addons add", function()
            local shared = LibStub("AceDBOptions-3.0"):GetOptionsTable(client.addon.db)
            local own = keys(shared.args)
            shared.args.someoneElses = { type = "execute", name = "Not ours", func = function() end }
            assert.are.same(own, keys(optionsOf(client).args.profiles.args))
        end)
    end)

    describe("in the settings window", function()
        it("has BattleCry's page with its pages under it", function()
            assert.are.same({ "BattleCry", "Triggers", "Export / Import", "Profiles" }, client.pageNames)
        end)

        it("puts a module's own pages under it in their order", function()
            client = NewClient({
                modules = function(addon)
                    local module = addon:NewModule("Pages")
                    function module:AddOptions(root)
                        root.args.second = { type = "group", name = "Second", order = 40, args = {} }
                        root.args.first = { type = "group", name = "First", order = 30, args = {} }
                    end
                end,
            }):login()
            assert.are.same(
                { "BattleCry", "Triggers", "Export / Import", "First", "Second", "Profiles" },
                client.pageNames
            )
        end)

        it("calls BattleCry's own page General", function()
            assert.are.equal("General", optionsOf(client).args.general.name)
        end)
    end)

    it("show their pages as tabs, so the spell list is a tree of its own with the spells on top", function()
        -- AceGUI draws a tree's first level in the normal font and deeper levels small.
        assert.are.equal("tab", optionsOf(client).childGroups)
        assert.are.equal("tree", optionsOf(client).args.triggers.childGroups)
    end)

    it("start with a spell list wide enough for the longest names", function()
        local dialog = LibStub("AceConfigDialog-3.0")
        assert.are.equal(230, dialog:GetStatusTable("BattleCry", { "triggers" }).groups.treewidth)
    end)

    it("open in a window of their own with /battlecry options (or config), which closes it again", function()
        local dialog = LibStub("AceConfigDialog-3.0")
        client:slash("options")
        local frame = dialog.OpenFrames.BattleCry.frame
        assert.are.same({ 760, 500 }, frame.resizeBounds, "no smaller than its rows need")
        client:slash("config"):nextFrame()
        assert.is_nil(dialog.OpenFrames.BattleCry, "closed, by its alias config")
        assert.are.same({ 400, 200 }, frame.resizeBounds, "AceGUI's own bounds back, for whoever reuses it")
        assert.are.same({}, client.errors)
    end)

    describe("Triggers page", function()
        local JUDGEMENT, EXORCISM, HOLY_SHOCK, DIVINE_SHIELD = 20271, 879, 20473, 642
        local ALL = { solo = true, group = true, instance = true }

        before_each(function()
            sayings:SetClassSet({
                triggers = {
                    {
                        spell = JUDGEMENT,
                        name = "Judgement",
                        chance = 100,
                        cooldown = 0,
                        lines = {
                            { text = "Judged, {target}!", channel = "say", where = { solo = true } },
                            {
                                text = "Shocked.",
                                channel = "emote",
                                where = ALL,
                                conditions = { tree = { 1 }, role = { "TANK" }, on = { "other" } },
                            },
                        },
                    },
                },
            })
            sayings.db.profile.globalCooldown = 0
        end)

        local function page()
            return optionsOf(client).args.triggers.args
        end
        local function judgement()
            return page().t1.args
        end
        local function line(index)
            return judgement()["l" .. index].args
        end
        ---What a cast of Judgement at Bob says on the next key press.
        local function judge()
            client:castAt(JUDGEMENT, "Bob"):pressKey()
            local sent = client.chatSent
            client.chatSent = {}
            return sent
        end

        it("lists every trigger as a page named after its spell, with its icon", function()
            assert.are.equal("Triggers", optionsOf(client).args.triggers.name)
            assert.are.equal("Judgement", page().t1.name)
            assert.are.equal(1000000 + JUDGEMENT, page().t1.icon)
            assert.are.equal(1, page().t1.order)
        end)

        it("filters the spell list by a spell's name or its lines' text, beside Add a spell", function()
            page().add.set({}, "879") -- Exorcism, no lines
            local filter = page().filter
            assert.are.equal("input", filter.type)
            assert.is_true(filter.order < page().add.order, "first, Add a spell beside it")
            assert.are.equal("", filter.get())
            filter.set({}, "exo")
            assert.are.equal("exo", page().filter.get())
            assert.is_true(page().t1.hidden(), "Judgement does not match")
            assert.is_false(page().t2.hidden(), "Exorcism does")
            filter.set({}, "SHOCKED")
            assert.is_false(page().t1.hidden(), "a line's text matches, whatever its case")
            assert.is_true(page().t2.hidden())
            filter.set({}, "")
            assert.is_false(page().t2.hidden(), "empty: every spell")
        end)

        it("switches a trigger, and sets its chance and cooldown", function()
            local args = judgement()
            assert.is_true(args.on.get())
            args.on.set({}, false)
            assert.are.same({}, judge(), "switched off")
            args.on.set({}, true)
            args.chance.set({}, 40)
            args.cooldown.set({}, 90)
            local trigger = sayings:ClassSet().triggers[1]
            assert.are.same({ 40, 90 }, { trigger.chance, trigger.cooldown })
            assert.are.same({ 40, 90 }, { args.chance.get(), args.cooldown.get() })
        end)

        it("adds a spell by its ID or name, and says why it cannot", function()
            local add = page().add
            assert.are.equal("", add.get(), "the box starts empty")
            assert.are.equal("Judgement is there already.", add.validate({}, "judgement"))
            assert.are.equal("No spell called Nonsense. Type its ID, or learn it first.", add.validate({}, "Nonsense"))
            assert.is_true(add.validate({}, "879"))
            add.set({}, "879")
            -- The client finds a name only for a spell the player knows.
            client.known[HOLY_SHOCK] = true
            add.set({}, "Holy Shock")
            local triggers = sayings:ClassSet().triggers
            assert.are.same({ EXORCISM, "Exorcism" }, { triggers[2].spell, triggers[2].name })
            assert.are.same({ HOLY_SHOCK, "Holy Shock" }, { triggers[3].spell, triggers[3].name })
            assert.are.same({}, triggers[3].lines, "no lines yet")
            assert.are.equal("Exorcism", page().t2.name)
        end)

        it("reads a spell's link (shift-click) and an item's (dragged from the bags) as their spell", function()
            local add = page().add
            local spellLink = "|cff71d5ff|Hspell:879:0|h[Exorcism]|h|r"
            local itemLink = "|cffffffff|Hitem:6948::::::::10:::::|h[Hearthstone]|h|r"
            assert.is_true(add.validate({}, spellLink))
            add.set({}, spellLink)
            add.set({}, itemLink)
            local triggers = sayings:ClassSet().triggers
            assert.are.same({ 879, "Exorcism" }, { triggers[2].spell, triggers[2].name })
            assert.are.same({ 8690, "Hearthstone" }, { triggers[3].spell, triggers[3].name })
            local noSpell = "|cffffffff|Hitem:2589::::::::10:::::|h[Linen Cloth]|h|r"
            assert.are.equal("No spell called Linen Cloth. Type its ID, or learn it first.", add.validate({}, noSpell))
        end)

        it("finds a spell not learned yet by name in the class's own set", function()
            local add = page().add
            assert.is_true(add.validate({}, "hearthstone"))
            add.set({}, "hearthstone")
            local added = sayings:ClassSet().triggers[2]
            assert.are.same({ 8690, "Hearthstone" }, { added.spell, added.name })
        end)

        it("removes a trigger, and puts the class's defaults back", function()
            judgement().remove.func()
            assert.is_nil(page().t1)
            assert.are.same({}, judge(), "its casts say nothing")
            page().restore.func()
            assert.are.equal(#client.addon.classDefaults.PALADIN.triggers, #sayings:ClassSet().triggers)
        end)

        it("edits a line's text and channel", function()
            line(1).text.set({}, "Down, {target}.")
            line(1).channel.set({}, "yell")
            assert.are.same({ "Down, {target}.", "yell" }, { line(1).text.get(), line(1).channel.get() })
            assert.are.same({ { "Down, Bob.", "YELL" } }, judge())
            assert.are.equal("Yell", line(1).channel.values.yell)
        end)

        it("ticks where a line may go, in a row: solo, group, instance", function()
            local args = line(1)
            assert.is_true(args.where_solo.get())
            assert.is_false(args.where_group.get())
            assert.is_true(args.where_solo.order < args.where_group.order)
            assert.is_true(args.where_group.order < args.where_instance.order)
            args.where_solo.set({}, false)
            assert.are.same({}, judge(), "not solo any more")
        end)

        it("sets a line's conditions, and drops a kind left empty", function()
            local args = line(2)
            assert.is_true(args.tree_holy.get())
            assert.is_false(args.tree_retribution.get())
            assert.is_true(args.tree_holy.order < args.tree_protection.order, "the client's tree order")
            assert.is_true(args.role_TANK.get())
            assert.are.equal("other", args.on.get())
            args.tree_holy.set({}, false)
            args.role_TANK.set({}, false)
            args.on.set({}, "any")
            assert.is_nil(sayings:ClassSet().triggers[1].lines[2].conditions, "no condition left")
            args.spell.set({}, "20473, 20925")
            args.aura.set({}, tostring(DIVINE_SHIELD))
            local conditions = sayings:ClassSet().triggers[1].lines[2].conditions
            assert.are.same({ { 20473, 20925 }, { DIVINE_SHIELD } }, { conditions.spell, conditions.aura })
            assert.are.equal("20473, 20925", args.spell.get())
            assert.are.equal("Holy Shock, Holy Shield", args.spell.desc())
            args.spell.set({}, "")
            args.on.set({}, "self")
            assert.is_nil(conditions.spell)
            assert.are.same({ "self" }, conditions.on)
        end)

        it("marks a line to go out even when hidden, and says so in its tooltip", function()
            local args = line(1)
            assert.is_false(args.evenHidden.get())
            assert.is_falsy(args.summary.desc():find("Also when hidden", 1, true))
            args.evenHidden.set({}, true)
            assert.is_true(sayings:ClassSet().triggers[1].lines[1].evenHidden)
            assert.is_truthy(line(1).summary.desc():find("Also when hidden", 1, true))
            args.evenHidden.set({}, false)
            assert.is_nil(sayings:ClassSet().triggers[1].lines[1].evenHidden)
        end)

        it("marks a line to go out also in stealth, out of PvP", function()
            local args = line(1)
            assert.is_false(args.evenInStealth.get())
            args.evenInStealth.set({}, true)
            assert.is_true(sayings:ClassSet().triggers[1].lines[1].evenInStealth)
            assert.is_truthy(line(1).summary.desc():find("Also in stealth", 1, true))
            args.evenInStealth.set({}, false)
            assert.is_nil(sayings:ClassSet().triggers[1].lines[1].evenInStealth)
        end)

        it("checks the spells of a condition", function()
            assert.are.equal("Not a spell ID: Smite.", line(2).spell.validate({}, "20473, Smite"))
            assert.is_true(line(2).aura.validate({}, ""))
        end)

        it("folds every line to a summary that opens it when clicked", function()
            local args = line(1)
            local summary = args.summary
            assert.are.equal("BattleCry-Summary", summary.dialogControl, "a clickable text, not a button")
            assert.are.equal("full", summary.width)
            assert.is_truthy(summary.name():find("[RP Say]|r Judged, {target}!", 1, true))
            assert.is_truthy(summary.name():find("PlusButton", 1, true), "folded")
            assert.is_false(summary.hidden())
            assert.is_true(args.text.hidden(), "folded")
            assert.is_true(args.where_solo.hidden())
            summary.func()
            assert.is_false(line(1).text.hidden(), "open")
            assert.is_false(line(1).where_solo.hidden())
            assert.is_truthy(line(1).summary.name():find("MinusButton", 1, true))
            assert.is_true(line(2).text.hidden(), "the others stay folded")
            line(1).summary.func()
            assert.is_true(line(1).text.hidden(), "folded again")
        end)

        it("colours a summary's channel as the chat does, and shows its conditions as icons", function()
            assert.is_truthy(line(1).summary.name():find("|cffffffff[RP Say]|r", 1, true), "roleplay, say: white")
            local summary = line(2).summary.name()
            assert.is_truthy(summary:find("|cffff8040[RP Emote]|r", 1, true), "emote: orange")
            assert.is_truthy(summary:find("Spell_Holy_HolyBolt", 1, true), "the Holy tree's icon")
            assert.is_truthy(summary:find("|A:roleicon-tiny-tank:", 1, true), "the tank icon")
            line(2).spell.set({}, "20473")
            line(2).aura.set({}, "642")
            summary = line(2).summary.name()
            assert.is_truthy(summary:find("|T" .. (1000000 + 20473) .. ":", 1, true), "a known spell's icon")
            assert.is_truthy(summary:find("|T" .. (1000000 + 642) .. ":", 1, true), "a buff's icon")
            line(2).channel.set({}, "smart")
            assert.is_truthy(line(2).summary.name():find("|cffaaaaff[Smart]|r", 1, true), "a callout: party blue")
            ChatTypeInfo.PARTY = { r = 0, g = 1, b = 0 }
            assert.is_truthy(line(2).summary.name():find("|cff00ff00[Smart]|r", 1, true), "the player's own colour")
            line(2).channel.set({}, "instance")
            assert.is_truthy(line(2).summary.name():find("|cffffffff[Instance]|r", 1, true), "no such chat: white")
        end)

        it("titles a summary's tooltip with the line's number, through a label of its own", function()
            local summary = line(2).summary
            assert.are.equal("BattleCry-Summary", summary.dialogControl)
            assert.are.equal("custom", summary.descStyle, "AceConfigDialog leaves the tooltip to it")
            assert.are.equal("Line 2", summary.desc():match("^[^\n]+"))
            local dialog = LibStub("AceConfigDialog-3.0")
            dialog.tooltip = GameTooltip
            local label = LibStub("AceGUI-3.0"):Create("BattleCry-Summary")
            label:SetUserData("option", summary)
            client.tooltipLines = {}
            for _, hook in ipairs(label.frame.hooks.OnEnter) do
                hook(label.frame)
            end
            assert.are.equal("Line 2", GameTooltip.text, "the title")
            assert.is_truthy(client.tooltipLines[1].text:find("Channel:", 1, true), "then the rows")
            assert.is_true(GameTooltip.shown)
        end)

        it("lists a line's settings in its summary's tooltip, a row each", function()
            local desc = line(2).summary.desc()
            assert.is_truthy(desc:find("Channel:|r Emote (roleplay)", 1, true), desc)
            assert.is_truthy(desc:find("Where:|r Solo, In a group, In an instance", 1, true))
            assert.is_truthy(desc:find("Talent tree:|r\n   |TInterface\\Icons\\Spell_Holy_HolyBolt:14|t Holy", 1, true))
            assert.is_truthy(desc:find("Role:|r\n   |A:roleicon-tiny-tank:14:14|a Tank", 1, true))
            assert.is_truthy(desc:find("Cast on:|r Someone else", 1, true))
            assert.is_falsy(desc:find("Buff:", 1, true), "no row for what it does not ask")
            line(2).aura.set({}, "498, 5573, 642")
            line(2).channel.set({}, "smart")
            desc = line(2).summary.desc()
            local protection, shield = "|T" .. (1000000 + 498) .. ":14|t ", "|T" .. (1000000 + 642) .. ":14|t "
            local buffs = "Buff:|r\n   " .. protection .. "Divine Protection\n   " .. shield .. "Divine Shield"
            assert.is_truthy(desc:find(buffs, 1, true), "a row per spell, icon first, each name once for all ranks")
            assert.is_truthy(desc:find("Channel:|r Smart (callout)", 1, true))
            assert.is_truthy(desc:find("Click to open or fold.", 1, true))
        end)

        it("shows an icon once in a summary, however many ranks share it", function()
            line(2).aura.set({}, "498, 5573")
            local _, icons = line(2).summary.name():gsub("|T" .. (1000000 + 498) .. ":", "")
            assert.are.equal(1, icons)
        end)

        it("numbers a line in grey before its summary, without a title above its box", function()
            assert.are.equal("", judgement().l2.name)
            assert.are.equal(1, line(2).summary.name():find("|cff808080 2|r", 1, true))
        end)

        it("sums up an empty line as empty", function()
            sayings:ClassSet().triggers[1].lines[1].text = ""
            assert.is_truthy(line(1).summary.name():find("[RP Say]|r (empty)", 1, true))
        end)

        it("opens a new line, folding the others", function()
            line(1).summary.func()
            judgement().addLine.func()
            assert.is_true(line(1).where_solo.hidden())
            assert.is_false(line(3).where_solo.hidden(), "the new one")
        end)

        it("adds, tests and removes lines", function()
            judgement().addLine.func()
            local added = sayings:ClassSet().triggers[1].lines[3]
            assert.are.same({ text = "", channel = "say", where = { solo = true, group = true } }, added)
            line(1).test.func()
            assert.is_true(client:printedContains("[Say] Judged, Target Dummy!"))
            local remove = line(1).remove.func
            remove()
            assert.are.equal("Shocked.", sayings:ClassSet().triggers[1].lines[1].text)
            assert.are.equal(2, #sayings:ClassSet().triggers[1].lines)
            remove() -- a button of a page not rebuilt yet
            assert.are.equal(2, #sayings:ClassSet().triggers[1].lines, "the line is gone already")
        end)
    end)
end)
