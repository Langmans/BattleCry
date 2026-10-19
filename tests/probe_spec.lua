-- The Dev Probe (Modules\DevProbe): a module only in a copy straight from the repository, off until
-- switched on, that keeps in BattleCryDB and sends to OAP Debug what the addon may read about
-- the player's casts and action button presses: whether the spell ID and the target's name are
-- hidden, how long after a press the cast comes, and whether chat may go out from inside the press.

local JUDGEMENT = 20271

---A development copy with the probe switched on through its command.
---@param opts TestClientOptions?
---@return table client
---@return table probe its saved findings (db.global)
local function probing(opts)
    opts = opts or {}
    opts.dev = true
    local client = NewClient(opts):login()
    local module = client.addon:GetModule("DevProbe")
    assert.is_false(module:IsEnabled(), "off until switched on")
    client:slash("probe on")
    assert.is_true(module:IsEnabled())
    return client, module.db.global
end

describe("the Dev Probe", function()
    after_each(function()
        _G.OAPDebug = nil
    end)

    it("is not there in a release", function()
        local client = NewClient():login()
        assert.is_nil(client.addon:GetModule("DevProbe", true))
        client:slash("probe on")
        assert.is_false(client:printedContains("probe"), "no probe command either")
    end)

    it("keeps what a cast tells, readable out of combat", function()
        local client, probe = probing()
        client.target = { name = "Skeletal Warrior", creature = "Undead" }
        client:cast(JUDGEMENT)
        assert.are.same({
            event = "UNIT_SPELLCAST_SUCCEEDED",
            spellID = JUDGEMENT,
            spell = "Judgement",
            idAccess = true,
            idMatch = "ok",
            target = "Skeletal Warrior",
            targetAccess = true,
            creature = "Undead",
            inCombat = false,
            sinceAction = "none",
            t = client.serverTime,
        }, probe.casts[1])
    end)

    it("shows a hidden spell ID and target as <secret>", function()
        local client, probe = probing()
        client.target = { name = SECRET, creature = SECRET }
        client:enterCombat():cast(SECRET)
        local cast = probe.casts[1]
        assert.are.equal("<secret>", cast.spellID)
        assert.are.equal("<secret>", cast.spell)
        assert.is_false(cast.idAccess)
        assert.are.equal("<secret>", cast.target)
        assert.is_false(cast.targetAccess)
        assert.are.equal("<secret>", cast.creature)
        assert.is_true(cast.inCombat)
    end)

    it("keeps a failed cast too, and only the player's", function()
        local client, probe = probing()
        client:cast(JUDGEMENT, "UNIT_SPELLCAST_FAILED")
        client:fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "Cast", JUDGEMENT)
        assert.are.equal(1, #probe.casts)
        assert.are.equal("UNIT_SPELLCAST_FAILED", probe.casts[1].event)
        assert.is_nil(probe.casts[1].target)
    end)

    it("keeps each action button press, and how long after it the cast came", function()
        local client, probe = probing()
        client.actions[1] = { "spell", JUDGEMENT }
        client.actions[2] = { "macro", 7 }
        client:press(1):advance(0.25):cast(JUDGEMENT)
        client:press(2)
        assert.are.same(
            { slot = 1, kind = "spell", id = JUDGEMENT, spell = "Judgement", inCombat = false, t = client.serverTime },
            probe.actions[1]
        )
        assert.are.equal(250, probe.casts[1].sinceAction)
        assert.are.same({ slot = 2, kind = "macro", id = 7, inCombat = false, t = client.serverTime }, probe.actions[2])
    end)

    it("shows a hidden action as <secret>", function()
        local client, probe = probing()
        client.actions[1] = { SECRET, SECRET }
        client:press(1)
        assert.are.equal("<secret>", probe.actions[1].kind)
        assert.are.equal("<secret>", probe.actions[1].id)
        assert.is_nil(probe.actions[1].spell)
    end)

    it("sends one test emote from inside the next press when asked", function()
        local client, probe = probing()
        client:slash("probe send")
        assert.is_true(client:printedContains("next action button press sends a test emote"))
        client:enterCombat():press(1):press(1)
        assert.are.same({ { "probe: from an action button", "EMOTE" } }, client.chatSent)
        assert.are.equal("sent", probe.actions[1].test)
        assert.is_nil(probe.actions[2].test)
    end)

    it("keeps the error when the test emote fails, and works with the older chat API", function()
        local client, probe = probing({ oldChatAPI = true })
        client.chatError = "blocked"
        client:slash("probe send"):press(1)
        assert.are.equal("err:blocked", probe.actions[1].test)
        client:slash("probe send"):press(1)
        assert.are.equal("sent", probe.actions[2].test)
    end)

    it("keeps an action the client blocked for BattleCry, not for others", function()
        local client, probe = probing()
        client:fire("ADDON_ACTION_BLOCKED", "BattleCry", "SendChatMessage()")
        client:fire("ADDON_ACTION_BLOCKED", "EllesmereUIActionBars", "MultiBar6Button9:SetShown()")
        assert.are.same({ { action = "SendChatMessage()", inCombat = false, t = client.serverTime } }, probe.blocked)
    end)

    it("sends each finding to OAP Debug", function()
        local logged = {}
        _G.OAPDebug = {
            Register = function() end,
            Count = function() end,
            Log = function(_, msg, level, ...)
                logged[#logged + 1] = { msg, level, ... }
            end,
        }
        local client = probing()
        client:press(1):cast(JUDGEMENT)
        assert.are.equal("probe: {1} {2}", logged[#logged][1])
        assert.are.equal("UNIT_SPELLCAST_SUCCEEDED", logged[#logged][3])
        assert.are.equal("Judgement", logged[#logged][4].spell)
        assert.are.equal("UseAction", logged[#logged - 1][3])
    end)

    it("keeps the last 200 of a list, and stops when switched off", function()
        local client, probe = probing()
        for i = 1, 200 do
            probe.casts[i] = { event = "old", n = i }
        end
        client:cast(JUDGEMENT)
        assert.are.equal(200, #probe.casts)
        assert.are.equal(2, probe.casts[1].n)
        client:slash("probe off")
        client:cast(JUDGEMENT):press(1)
        assert.are.equal(200, #probe.casts)
        assert.are.equal("Judgement", probe.casts[200].spell)
        assert.are.same({}, probe.actions)
    end)

    it("forgets everything when asked", function()
        local client, probe = probing()
        client:cast(JUDGEMENT):press(1)
        client:slash("probe forget")
        assert.are.same({}, probe.casts)
        assert.are.same({}, probe.actions)
    end)

    it("says how to use it for anything else", function()
        local client = probing()
        client:slash("probe")
        assert.is_true(client:printedContains("/battlecry probe on | off | send | forget"))
    end)
end)
