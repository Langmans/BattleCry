-- What a line says and when it may: a spell that hides the player stays quiet while flagged for
-- PvP, kinds of line (dad jokes, Skyrim...) switched off as a whole, and the placeholders a line's
-- text fills in.

local H = require("tests.sayings_helpers")
local JUDGEMENT, ALL = H.JUDGEMENT, H.ALL
local trigger, with, withoutGlobal, said, allSets = H.trigger, H.with, H.withoutGlobal, H.said, H.allSets

describe("a spell that hides the player (Feign Death, Vanish)", function()
    local FEIGN_DEATH = 5384

    it("keeps its roleplay quiet while the player is flagged for PvP, callouts still go", function()
        local client = withoutGlobal({
            trigger(FEIGN_DEATH, "Feign Death", {
                { text = "Resting my eyes.", channel = "say", where = ALL },
                { text = "Feigning", channel = "party", where = ALL },
            }, { hides = true }),
        })
        client.group = "party"
        client.flagged = true
        client:castAt(FEIGN_DEATH, "")
        assert.are.same({ { "Feigning", "PARTY" } }, said(client), "an enemy player may be near")
        client.flagged = false
        client:castAt(FEIGN_DEATH, "")
        local sent = said(client)
        assert.are.equal(2, #sent, "not flagged: the roleplay line too")
    end)

    it("marks the spells that hide in the data", function()
        local hides = {}
        for _, class in ipairs({ "HUNTER", "ROGUE", "DRUID" }) do
            for _, t in ipairs(NewClient({ class = class }):login().addon:GetModule("Sayings"):ClassSet().triggers) do
                if t.hides then hides[t.name] = true end
            end
        end
        assert.is_true(hides["Feign Death"])
        assert.is_true(hides.Vanish)
        assert.is_true(hides.Stealth)
        assert.is_true(hides.Prowl)
    end)
end)

describe("kinds of line", function()
    it("leave out dad jokes or Skyrim references when the player switched them off", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", {
                { text = "Joke.", channel = "say", where = ALL, tag = "dadJoke" },
                { text = "Fus.", channel = "say", where = ALL, tag = "skyrim" },
                { text = "Plain.", channel = "say", where = ALL },
            }),
        })
        local general = client.addon:GetOptionsTable().args.general.args
        assert.is_true(general.tag_dadJoke.get())
        assert.is_true(general.tag_skyrim.get())
        general.tag_dadJoke.set({}, false)
        general.tag_skyrim.set({}, false)
        assert.is_false(client.addon:GetModule("Sayings").db.profile.tags.dadJoke)
        for _ = 1, 3 do
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Plain.", "SAY" } }, said(client))
        end
        general.tag_skyrim.set({}, true)
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "Fus.", "SAY" } }, said(client), "Skyrim on again")
    end)

    it("laugh at a dad joke with the game's own /lol, once the joke has been read", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", {
                { text = "Joke.", channel = "say", where = ALL, tag = "dadJoke" },
            }),
        })
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "Joke.", "SAY" } }, said(client))
        assert.are.same({}, client.emotesDone, "not on the same key press")
        client:advance(0.9)
        assert.are.same({}, client.emotesDone)
        client:advance(0.2)
        assert.are.same({ "LAUGH" }, client.emotesDone, "one word: a second")
    end)

    it("wait longer before laughing at a dad joke of more words, four seconds at most", function()
        local function laughAfter(text)
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", { { text = text, channel = "say", where = ALL, tag = "dadJoke" } }),
            })
            client:castAt(JUDGEMENT, "Bob"):pressKey()
            local waited = 0
            while #client.emotesDone == 0 and waited < 10 do
                client:advance(0.05)
                waited = waited + 0.05
            end
            return waited
        end
        assert.is_near(2.25, laughAfter("Hammer time, everyone. Stand back, please."), 0.06, "six words")
        assert.is_near(
            4,
            laughAfter(
                "Why did the scarecrow win an award? Because he was outstanding in his field, of course, friend."
            ),
            0.06,
            "seventeen words, capped"
        )
    end)

    it("not laugh at a dad joke after going into stealth meanwhile", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", {
                { text = "Joke.", channel = "say", where = ALL, tag = "dadJoke" },
            }),
        })
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "Joke.", "SAY" } }, said(client))
        client.stealthed = true
        client:advance(5)
        assert.are.same({}, client.emotesDone)
    end)

    it("set a line's kind on its box", function()
        local client = with({
            trigger(JUDGEMENT, "Judgement", { { text = "Joke.", channel = "say", where = ALL } }),
        })
        local line = client.addon:GetModule("Sayings"):ClassSet().triggers[1].lines[1]
        local tag = client.addon:GetOptionsTable().args.triggers.args.t1.args.l1.args.tag
        assert.are.equal("none", tag.get())
        tag.set({}, "dadJoke")
        assert.are.equal("dadJoke", line.tag)
        assert.are.equal("dadJoke", tag.get())
        tag.set({}, "none")
        assert.is_nil(line.tag)
    end)

    it("mark every kind in the data, and only kinds the General page has", function()
        local client = NewClient():login()
        local tags = {}
        for _, set in pairs(allSets(client)) do
            for _, t in ipairs(set.triggers) do
                for _, l in ipairs(t.lines) do
                    if l.tag then
                        assert.are.equal(l.tag, client.addon.lineTags[l.tag], t.name .. ": " .. l.text)
                        tags[l.tag] = true
                    end
                end
            end
        end
        local general = client.addon:GetOptionsTable().args.general.args
        for _, tag in ipairs(client.addon.lineTagOrder) do
            assert.is_true(tags[tag], tag .. " in the data")
            assert.is_table(general["tag_" .. tag], tag .. " on the General page")
        end
    end)
end)

describe("placeholders", function()
    local function say(text, setup)
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", { { text = text, channel = "emote", where = ALL } }),
        })
        if setup then setup(client) end
        client:castAt(JUDGEMENT, "Bob")
        return said(client)
    end

    it("fill in the pet, the zone, the player's class, race and level", function()
        assert.are.same(
            { { "sends Fluffy at Bob, here in Elwynn Forest.", "EMOTE" } },
            say("sends {pet} at {target}, here in {zone}.", function(client)
                client.pet, client.zone = "Fluffy", "Elwynn Forest"
            end)
        )
        assert.are.same(
            { { "is a level 12 Human Paladin.", "EMOTE" } },
            say("is a level {level} {race} {class}.", function(client)
                client.level = 12
            end)
        )
    end)

    it("leave a line with {pet} out without a pet, or with its name hidden", function()
        assert.are.same({}, say("pats {pet}."))
        assert.are.same(
            {},
            say("pats {pet}.", function(client)
                client.pet = SECRET
            end)
        )
    end)

    it("tell the spell's target from the player's own: {mytarget}, as on a mouseover cast", function()
        assert.are.same(
            { { "heals Bob while glaring at Hogger.", "EMOTE" } },
            say("heals {target} while glaring at {mytarget}.", function(client)
                client.target = { name = "Hogger", enemy = true }
            end)
        )
        assert.are.same({}, say("glares at {mytarget}."), "no target of their own")
    end)

    it("speak of the player as he, she or they, as UnitSex has them", function()
        local text =
            "{They} clear {their} throat; nobody looks at {them}. {Their} own fault, says {themself}, not {theirs}."
        local function as(sex)
            return say(text, function(client)
                client.sex = sex
            end)[1][1]
        end
        assert.are.equal("He clear his throat; nobody looks at him. His own fault, says himself, not his.", as(2))
        assert.are.equal("She clear her throat; nobody looks at her. Her own fault, says herself, not hers.", as(3))
        assert.are.equal(
            "They clear their throat; nobody looks at them. Their own fault, says themself, not theirs.",
            as(1),
            "not known"
        )
    end)

    it("speak of the player as the pronouns chosen for this character, whatever UnitSex says", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", {
                { text = "fixes {their} hair.", channel = "emote", where = ALL },
            }),
        })
        client.sex = 2
        local option = client.addon:GetOptionsTable().args.general.args.pronouns
        assert.are.equal("auto", option.get())
        assert.are.same({ "auto", "he", "she", "they" }, option.sorting)
        option.set({}, "she")
        assert.are.equal("she", client.addon:GetModule("Sayings").db.char.pronouns)
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "fixes her hair.", "EMOTE" } }, said(client))
        option.set({}, "they")
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "fixes their hair.", "EMOTE" } }, said(client))
        option.set({}, "auto")
        assert.is_nil(client.addon:GetModule("Sayings").db.char.pronouns)
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "fixes his hair.", "EMOTE" } }, said(client), "the character's sex again")
    end)

    it("speak of the spell's target as he, she or they, by the unit of that name", function()
        local text = "whispers to {target} until {targetthey} blush; {targettheir} cheeks, {targetthem}."
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", { { text = text, channel = "emote", where = ALL } }),
        })
        client.target = { name = "Bob", sex = 3 }
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "whispers to Bob until she blush; her cheeks, her.", "EMOTE" } }, said(client))
        client:castAt(JUDGEMENT, "Stranger")
        assert.are.same(
            { { "whispers to Stranger until they blush; their cheeks, them.", "EMOTE" } },
            said(client),
            "no unit of that name: they"
        )
    end)

    it("leave a word in braces they do not know as it is", function()
        assert.are.same({ { "shrugs {whatever}.", "EMOTE" } }, say("shrugs {whatever}."))
    end)
end)
