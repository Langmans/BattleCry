-- The pet's own spells (a trigger marked byPet speaks on the pet's cast, at the pet's target), a
-- line's condition on the kind of pet out, and triggers on a buff's stacks (Plainsrunning).

local H = require("tests.sayings_helpers")
local JUDGEMENT, ALL = H.JUDGEMENT, H.ALL
local trigger, with, withoutGlobal, said = H.trigger, H.with, H.withoutGlobal, H.said

describe("the pet", function()
    local SEDUCTION, SUCCUBUS, IMP = 6358, 17, 23

    local function seduction(lines)
        local client = withoutGlobal({ trigger(SEDUCTION, "Seduction", lines, { byPet = true }) })
        client.pet, client.petFamily = "Lashka", SUCCUBUS
        client.pettarget = { name = "Hogger", enemy = true }
        return client
    end

    it("speaks on a spell its pet casts, at the pet's target", function()
        local client = seduction({ { text = "Look into her eyes, {target}.", channel = "say", where = ALL } })
        client:petCast(SEDUCTION)
        assert.are.same({ { "Look into her eyes, Hogger.", "SAY" } }, said(client))
    end)

    it("knows the pet's target as a friend or an enemy", function()
        local client = seduction({
            { text = "Not on a friend.", channel = "say", where = ALL, conditions = { on = { "friend" } } },
            { text = "On an enemy.", channel = "say", where = ALL, conditions = { on = { "enemy" } } },
        })
        client:petCast(SEDUCTION)
        assert.are.same({ { "On an enemy.", "SAY" } }, said(client))
    end)

    it("leaves a pet's spell to the pet: the player casting it says nothing, nor the pet another", function()
        local client = seduction({ { text = "Seduced.", channel = "say", where = ALL } })
        client:castAt(SEDUCTION, "Hogger")
        assert.are.same({}, said(client), "the player's cast")
        client:petCast(JUDGEMENT)
        assert.are.same({}, said(client), "a spell of no pet trigger")
    end)

    it("says nothing for a pet's hidden spell ID, or a pet trigger switched off", function()
        local client = seduction({ { text = "Seduced.", channel = "say", where = ALL } })
        client:petCast(SECRET)
        assert.are.same({}, said(client))
        client.addon:GetModule("Sayings"):ClassSet().triggers[1].off = true
        client:petCast(SEDUCTION)
        assert.are.same({}, said(client))
    end)

    it("fits a line to the kind of pet out: a succubus, an imp", function()
        local client = seduction({
            { text = "Her.", channel = "say", where = ALL, conditions = { pet = { SUCCUBUS } } },
            { text = "The little one.", channel = "say", where = ALL, conditions = { pet = { IMP } } },
        })
        client:petCast(SEDUCTION)
        assert.are.same({ { "Her.", "SAY" } }, said(client))
        client.petFamily = SECRET
        client:petCast(SEDUCTION)
        assert.are.same({}, said(client), "a hidden family fits neither")
    end)

    it("marks a spell as the pet's, and asks for a kind of pet, on the options page", function()
        local client = with({
            trigger(JUDGEMENT, "Judgement", {
                { text = "Hi.", channel = "say", where = ALL },
            }),
        }, { class = "WARLOCK" })
        local sayings = client.addon:GetModule("Sayings")
        local page = client.addon:GetOptionsTable().args.triggers.args.t1.args
        assert.is_false(page.byPet.get())
        page.byPet.set({}, true)
        assert.is_true(sayings:ClassSet().triggers[1].byPet)
        page.byPet.set({}, false)
        assert.is_nil(sayings:ClassSet().triggers[1].byPet)
        -- A row of ticks, one per kind of pet the class has.
        local succubus = page.l1.args.pet_succubus
        assert.are.equal("Succubus", succubus.name)
        assert.is_false(succubus.get())
        succubus.set({}, true)
        assert.are.same({ SUCCUBUS }, sayings:ClassSet().triggers[1].lines[1].conditions.pet)
        assert.is_true(succubus.get())
        succubus.set({}, false)
        assert.is_nil(sayings:ClassSet().triggers[1].lines[1].conditions)
        assert.is_nil(page.l1.args.pet_wolf, "a warlock has no wolf")
        local paladin = with({ trigger(JUDGEMENT, "Judgement", { { text = "Hi.", channel = "say", where = ALL } }) })
        assert.is_nil(paladin.addon:GetOptionsTable().args.triggers.args.t1.args.l1.args.pet, "no pets: no row")
    end)

    it("gives the warlock's demons their own spells", function()
        local client = NewClient({ class = "WARLOCK" }):login()
        local byPet = {}
        for _, t in ipairs(client.addon:GetModule("Sayings"):ClassSet().triggers) do
            if t.byPet then byPet[t.name] = true end
        end
        assert.is_true(byPet.Seduction)
        assert.is_true(byPet["Spell Lock"])
    end)
end)

describe("a trigger on a buff's stacks", function()
    local PLAINSRUNNING = 1259918

    local function plainsrunning()
        return withoutGlobal({
            trigger(PLAINSRUNNING, "Plainsrunning", {
                { text = "/train", channel = "game", where = ALL },
            }, { stacks = 30 }),
        })
    end

    it("speaks once as the buff reaches its stacks, and again after they dropped", function()
        local client = plainsrunning()
        client:setStacks("Plainsrunning", 29)
        assert.are.same({}, client.emotesDone, "not yet")
        client:setStacks("Plainsrunning", 30)
        client:pressKey()
        assert.are.same({ "TRAIN" }, client.emotesDone)
        client:setStacks("Plainsrunning", 30)
        client:pressKey()
        assert.are.equal(1, #client.emotesDone, "still at full stacks: once")
        client:setStacks("Plainsrunning", 24) -- a hit takes six
        client:setStacks("Plainsrunning", 30)
        client:pressKey()
        assert.are.equal(2, #client.emotesDone, "full again")
        client:setStacks("Plainsrunning", nil)
        client:setStacks("Plainsrunning", 31)
        client:pressKey()
        assert.are.equal(3, #client.emotesDone, "gone, then over the stacks")
    end)

    it("says nothing for hidden stacks, or a trigger switched off", function()
        local client, sayings = plainsrunning()
        client:setStacks("Plainsrunning", SECRET)
        client:pressKey()
        assert.are.same({}, client.emotesDone)
        sayings:ClassSet().triggers[1].off = true
        client:setStacks("Plainsrunning", 30)
        client:pressKey()
        assert.are.same({}, client.emotesDone)
    end)

    it("is no cast trigger: casting its spell says nothing", function()
        local client = plainsrunning()
        client:castAt(PLAINSRUNNING, "")
        client:pressKey()
        assert.are.same({}, client.emotesDone)
    end)

    it("listens to the player's buffs only while a trigger asks for stacks", function()
        local client, sayings = with({ trigger(JUDGEMENT, "Judgement", {}) })
        local function listening()
            for _, frame in ipairs(client.frames) do
                if frame.events.UNIT_AURA == "player" then return true end
            end
            return false
        end
        assert.is_false(listening())
        sayings:SetClassSet({ triggers = { trigger(PLAINSRUNNING, "Plainsrunning", {}, { stacks = 30 }) } })
        assert.is_true(listening())
        sayings:Disable()
        assert.is_false(listening())
    end)

    it("sets a trigger's stacks on its page: 0 for a cast", function()
        local client, sayings = plainsrunning()
        local stacks = client.addon:GetOptionsTable().args.triggers.args.t1.args.stacks
        assert.are.equal(30, stacks.get())
        stacks.set({}, 0)
        assert.is_nil(sayings:ClassSet().triggers[1].stacks)
        assert.are.equal(0, stacks.get())
        stacks.set({}, 10)
        assert.are.equal(10, sayings:ClassSet().triggers[1].stacks)
    end)

    it("gives the tauren Plainsrunning at 30 stacks", function()
        local client = NewClient({ race = "Tauren" }):login()
        local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
        sayings.db.profile.globalCooldown = 0
        local found
        for _, t in ipairs(sayings:ClassSet().triggers) do
            if t.name == "Plainsrunning" then found = t end
        end
        assert.are.equal(30, found.stacks)
    end)
end)
