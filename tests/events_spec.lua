-- Triggers on events instead of casts (Modules\Sayings\Events.lua): a level up, the player's death,
-- coming back to life (rezzed by someone, or at the spirit healer), a duel won or lost, and a
-- killing blow. Each is a trigger with an event and no spell, in the Triggers list beside the spells.

local ALL = { solo = true, group = true, instance = true }

---A logged-in client whose set is one event trigger with these lines, without a global cooldown.
---@param event string
---@param lines table[]
---@return table client
local function with(event, lines)
    local client = NewClient():login()
    local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
    sayings:SetClassSet({
        triggers = { { spell = 0, name = event, event = event, chance = 100, cooldown = 0, lines = lines } },
    })
    sayings.db.profile.globalCooldown = 0
    return client
end

---What went out on the next key press.
---@param client table
---@return table[]
local function said(client)
    client:pressKey()
    local sent = client.chatSent
    client.chatSent = {}
    return sent
end

---@param text string
---@return table[]
local function line(text)
    return { { text = text, channel = "say", where = ALL } }
end

describe("triggers on events", function()
    it("speak on a level up, with the new level", function()
        local client = with("levelUp", line("Level {level}!"))
        client.level = 11 -- the client may still give the old level as the event comes
        client:fire("PLAYER_LEVEL_UP", 12)
        assert.are.same({ { "Level 12!", "SAY" } }, said(client))
    end)

    it("speak on the player's death", function()
        local client = with("death", line("Tell my mother..."))
        client:fire("PLAYER_DEAD")
        assert.are.same({ { "Tell my mother...", "SAY" } }, said(client))
    end)

    it("thank whoever rezzed the player, and speak at the spirit healer too", function()
        local client = with("resurrected", {
            { text = "Thanks, {target}!", channel = "say", where = ALL },
            { text = "Back again.", channel = "say", where = ALL },
        })
        client:fire("RESURRECT_REQUEST", "Bob")
        client.dead = false
        client:fire("PLAYER_ALIVE")
        assert.are.same({ { "Thanks, Bob!", "SAY" } }, said(client), "the first fitting line")
        client.dead = true
        client:fire("PLAYER_ALIVE") -- releasing to a ghost: still dead
        assert.are.same({}, said(client))
        client.dead = false
        client:fire("PLAYER_UNGHOST")
        assert.are.same({ { "Back again.", "SAY" } }, said(client), "nobody rezzed: no {target}")
    end)

    it("forget an old rez offer", function()
        local client = with("resurrected", line("Thanks, {target}!"))
        client:fire("RESURRECT_REQUEST", "Bob")
        client:advance(300)
        client.dead = false
        client:fire("PLAYER_UNGHOST")
        assert.are.same({}, said(client), "five minutes later it was the spirit healer")
    end)

    it("speak on a duel won or lost, at the opponent, from the client's own message", function()
        local won = with("duelWon", line("Good fight, {target}."))
        won:fire("CHAT_MSG_SYSTEM", "Langmans has defeated Bob in a duel")
        assert.are.same({ { "Good fight, Bob.", "SAY" } }, said(won))
        won:fire("CHAT_MSG_SYSTEM", "Bob has fled from Langmans in a duel")
        assert.are.same({ { "Good fight, Bob.", "SAY" } }, said(won), "the opponent fled")
        won:fire("CHAT_MSG_SYSTEM", "Alice has defeated Bob in a duel")
        assert.are.same({}, said(won), "someone else's duel")
        won:fire("CHAT_MSG_SYSTEM", SECRET)
        won:fire("CHAT_MSG_SYSTEM", "You feel rested.")
        assert.are.same({}, said(won))

        local lost = with("duelLost", line("Next time, {target}."))
        lost:fire("CHAT_MSG_SYSTEM", "Bob has defeated Langmans in a duel")
        assert.are.same({ { "Next time, Bob.", "SAY" } }, said(lost))
        lost:fire("CHAT_MSG_SYSTEM", "Langmans has fled from Bob in a duel")
        assert.are.same({ { "Next time, Bob.", "SAY" } }, said(lost), "the player fled")
    end)

    it("speak on the player's killing blow, at the target when it was the one", function()
        local client = with("killingBlow", {
            { text = "Down you go, {target}.", channel = "say", where = ALL },
            { text = "Next.", channel = "say", where = ALL },
        })
        client.target = { name = "Hogger", enemy = true, guid = "Creature-1" }
        client:fire("PARTY_KILL", "Player-1", "Creature-1")
        assert.are.same({ { "Down you go, Hogger.", "SAY" } }, said(client))
        client:fire("PARTY_KILL", "Player-1", "Creature-2")
        assert.are.same({ { "Next.", "SAY" } }, said(client), "another than the target")
        client:fire("PARTY_KILL", "Player-2", "Creature-1")
        client:fire("PARTY_KILL", SECRET, "Creature-1")
        assert.are.same({}, said(client), "someone else's kill, or a hidden one")
    end)

    it("say nothing for an event without a trigger, or one switched off", function()
        local client = with("death", line("Tell my mother..."))
        client:fire("PLAYER_LEVEL_UP", 12)
        assert.are.same({}, said(client))
        client.addon:GetModule("Sayings"):ClassSet().triggers[1].off = true
        client:fire("PLAYER_DEAD")
        assert.are.same({}, said(client))
    end)

    it("are in the Triggers list by their own name and icon, without a spell's settings", function()
        local client = with("levelUp", line("Ding!"))
        local page = client.addon:GetOptionsTable().args.triggers.args.t1
        assert.are.equal("Level up", page.name)
        assert.is_string(page.icon)
        assert.is_true(page.args.stacks.hidden())
        assert.is_true(page.args.byPet.hidden())
        assert.is_true(page.args.heals.hidden())
        local sayings = client.addon:GetModule("Sayings")
        assert.is_nil(sayings.SpellSuggestions("Level")[1], "not suggested as a spell")
    end)

    it("come with the defaults for every class", function()
        local client = NewClient():login()
        local events = {}
        for _, t in ipairs(client.addon:GetModule("Sayings"):ClassSet().triggers) do
            if t.event then events[t.event] = true end
        end
        for _, event in ipairs({ "levelUp", "death", "resurrected", "duelWon", "duelLost", "killingBlow" }) do
            assert.is_true(events[event], event)
        end
    end)

    it("keep their event through export and import, and only a known one", function()
        local client = with("death", line("Tell my mother..."))
        local share = client.addon:GetOptionsTable().args.share.args
        local text = share.export.args.text.get()
        local sayings = client.addon:GetModule("Sayings")
        sayings:SetClassSet({ triggers = {} })
        share.import.args.text.set({}, text)
        assert.are.equal("death", sayings:ClassSet().triggers[1].event)
    end)
end)
