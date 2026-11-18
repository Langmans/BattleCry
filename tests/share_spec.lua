-- Export and import (Modules\Sayings\Share.lua): a spell's trigger, or the class's whole set, as one
-- string to paste elsewhere, and that string read back into the profile: its new spells added, a
-- spell already there given the new lines or replaced, as the player chooses per import.

local JUDGEMENT, HOLY_LIGHT, HAMMER = 20271, 635, 853

---A trigger with these lines, each said and roleplay.
---@param spell number
---@param name string
---@param texts string[]
---@return table
local function trigger(spell, name, texts)
    local lines = {}
    for i, text in ipairs(texts) do
        lines[i] = { text = text, channel = "say", where = { solo = true, group = true } }
    end
    return { spell = spell, name = name, chance = 50, cooldown = 30, lines = lines }
end

---A string as Share.lua makes it, around any payload: for strings no BattleCry would make.
---@param payload table
---@return string
local function encode(payload)
    local E = C_EncodingUtil
    return "!BC1!" .. E.EncodeBase64(E.CompressString(E.SerializeCBOR(payload)))
end

describe("export and import", function()
    local client, sayings, L

    before_each(function()
        client = NewClient():login()
        sayings = client.addon:GetModule("Sayings")
        L = client.addon.L
        sayings:SetClassSet({
            triggers = {
                trigger(JUDGEMENT, "Judgement", { "Judged.", "Guilty." }),
                trigger(HOLY_LIGHT, "Holy Light", { "Be healed." }),
            },
        })
    end)

    local function share()
        return client.addon:GetOptionsTable().args.share.args
    end
    local function exported()
        return share().export.args.text.get()
    end
    local function import(text, mode)
        local args = share().import.args
        args.mode.set({}, mode or "add")
        assert.are.equal(mode or "add", args.mode.get())
        assert.are.equal("", args.text.get(), "the box starts empty for each paste")
        local valid = args.text.validate({}, text)
        if valid ~= true then return valid end
        args.text.set({}, text)
        return true
    end
    local function names()
        local list = {}
        for i, t in ipairs(sayings:ClassSet().triggers) do
            list[i] = t.name
        end
        return list
    end

    it("has a tab of its own between Triggers and Profiles", function()
        local pages = client.addon:GetOptionsTable().args
        assert.are.equal(L.SHARE, pages.share.name)
        assert.is_true(pages.triggers.order < pages.share.order and pages.share.order < pages.profiles.order)
    end)

    it("exports the class's set as one string, which brings it back into an empty set", function()
        local before = sayings:ClassSet().triggers
        local text = exported()
        assert.matches("^!BC1![%w+/=]+$", text)
        sayings:SetClassSet({ triggers = {} })
        assert.is_true(import(text))
        assert.are.same(before, sayings:ClassSet().triggers)
        assert.are.equal(L.IMPORTED_ADD:format(2, 0), client.printed[#client.printed]:match(":%s(.+)$"))
    end)

    it("exports one spell, picked in the list after All spells", function()
        local which = share().export.args.which
        assert.are.same({ "all", "judgement", "holy light" }, which.sorting())
        assert.are.equal(L.EXPORT_ALL_SPELLS, which.values().all)
        assert.are.equal("Holy Light", which.values()["holy light"])
        which.set({}, "holy light")
        assert.are.equal("holy light", which.get())
        local text = exported()
        sayings:SetClassSet({ triggers = {} })
        import(text)
        assert.are.same({ "Holy Light" }, names())
    end)

    it("exports everything again when the picked spell is gone", function()
        share().export.args.which.set({}, "holy light")
        sayings:SetClassSet({ triggers = { trigger(JUDGEMENT, "Judgement", { "Judged." }) } })
        assert.are.equal("all", share().export.args.which.get())
    end)

    it("opens the tab at a spell from its page's Export button, or at all of them from Export all", function()
        local dialog = LibStub("AceConfigDialog-3.0")
        local triggers = client.addon:GetOptionsTable().args.triggers.args
        triggers.t2.args.export.func()
        assert.are.equal("share", dialog:GetStatusTable("BattleCry").groups.selected)
        assert.are.equal("holy light", share().export.args.which.get())
        triggers.exportAll.func()
        assert.are.equal("all", share().export.args.which.get())
    end)

    it("adds a spell you have its new lines, skipping the ones there already", function()
        local text = encode({
            class = "PALADIN",
            triggers = {
                trigger(JUDGEMENT, "Judgement", { "Judged.", "By the Light!" }),
                trigger(HAMMER, "Hammer of Justice", { "Stop.", "Halt.", "Down." }),
            },
        })
        assert.is_true(import(text, "add"))
        assert.are.same({ "Judgement", "Holy Light", "Hammer of Justice" }, names())
        local judgement = sayings:ClassSet().triggers[1]
        assert.are.same({ "Judged.", "Guilty.", "By the Light!" }, {
            judgement.lines[1].text,
            judgement.lines[2].text,
            judgement.lines[3].text,
        })
        assert.are.equal(3, #judgement.lines)
        assert.are.equal(50, judgement.chance, "the player's own chance stays")
        assert.are.equal(L.IMPORTED_ADD:format(1, 1), client.printed[#client.printed]:match(":%s(.+)$"))
    end)

    it("replaces a spell you have when the player chose so", function()
        local judgement = trigger(JUDGEMENT, "Judgement", { "New." })
        judgement.chance = 5
        assert.is_true(import(encode({ class = "PALADIN", triggers = { judgement } }), "replace"))
        assert.are.same({ "Judgement", "Holy Light" }, names())
        assert.are.same(judgement, sayings:ClassSet().triggers[1])
        assert.are.equal(L.IMPORTED_REPLACE:format(0, 1), client.printed[#client.printed]:match(":%s(.+)$"))
    end)

    it("takes the new spells into the spells that speak", function()
        import(encode({ class = "PALADIN", triggers = { trigger(HAMMER, "Hammer of Justice", { "Stop." }) } }))
        client:castAt(HAMMER, "Defias Pillager")
        client:pressKey()
        assert.are.same({ { "Stop.", "SAY" } }, client.chatSent)
    end)

    it("refuses a string for another class, naming it", function()
        local text = encode({ class = "HUNTER", triggers = { trigger(1978, "Serpent Sting", { "Hiss." }) } })
        assert.are.equal(L.IMPORT_CLASS:format("Hunter"), import(text))
        assert.are.same({ "Judgement", "Holy Light" }, names())
    end)

    it("refuses what is no BattleCry string", function()
        for _, text in ipairs({
            "",
            "hello",
            "!BC1!",
            "!BC1!not base64 at all",
            "!BC1!" .. C_EncodingUtil.EncodeBase64("not deflated"),
            encode({ class = "PALADIN" }),
            encode({ class = "PALADIN", triggers = { { spell = "x" } } }),
        }) do
            assert.are.equal(L.IMPORT_BAD, import(text), text)
        end
    end)

    it("takes only what a trigger may hold, each value checked", function()
        local text = encode({
            class = "PALADIN",
            triggers = {
                {
                    spell = HAMMER,
                    name = "Hammer of Justice",
                    chance = 500,
                    cooldown = -5,
                    stacks = 30.5,
                    off = "yes",
                    unlessLoaded = { "Kennel", 7 },
                    sneaky = { run = "code" },
                    lines = {
                        {
                            text = "Stop.",
                            channel = "say",
                            where = { solo = true, group = "yes", mars = true },
                            conditions = {
                                tree = { 2, "x" },
                                role = { "TANK", "BOSS" },
                                on = { "enemy", "everyone" },
                                spell = "853",
                            },
                            evenHidden = true,
                            evenInStealth = 1,
                            dialects = { Troll = "Stop, mon.", Murloc = "Mrgl.", Dwarf = 4 },
                        },
                        { text = "To the guild.", channel = "guild", where = { solo = true } },
                        { text = 5, channel = "say", where = {} },
                        "a line",
                    },
                },
                { name = "No spell", lines = {} },
            },
        })
        assert.is_true(import(text))
        local hammer = sayings:ClassSet().triggers[3]
        assert.are.same({
            spell = HAMMER,
            name = "Hammer of Justice",
            chance = 100,
            cooldown = 0,
            stacks = 30,
            unlessLoaded = { "Kennel" },
            lines = {
                {
                    text = "Stop.",
                    channel = "say",
                    where = { solo = true },
                    conditions = { tree = { 2 }, role = { "TANK" }, on = { "enemy" } },
                    evenHidden = true,
                    dialects = { Troll = "Stop, mon." },
                },
            },
        }, hammer)
        assert.are.equal(3, #sayings:ClassSet().triggers)
    end)
end)
