-- The sayings engine (Modules\Sayings): a spell the player casts picks a line that fits where the
-- player is and who they are, and sends it on the next key press or click. Roleplay lines (say,
-- yell, emote) roll a chance and wait for cooldowns; callouts (the group channel) always go out.

local JUDGEMENT, LAY_ON_HANDS, EXORCISM, HOLY_SHIELD, HOLY_SHOCK = 20271, 633, 879, 20925, 20473
local HOLY_LIGHT, HOLY_LIGHT_2 = 635, 639
local HOLY, PROTECTION = 1, 2

local SOLO_GROUP = { solo = true, group = true }
local ALL = { solo = true, group = true, instance = true }
local GROUPS = { group = true, instance = true }

---A trigger with only the fields a test cares about given.
---@param spell number
---@param name string
---@param lines table[]
---@param fields table?
---@return table
local function trigger(spell, name, lines, fields)
    local t = { spell = spell, name = name, chance = 100, cooldown = 0, lines = lines }
    for key, value in pairs(fields or {}) do
        t[key] = value
    end
    return t
end

---A logged-in client whose paladin set is `triggers`.
---@param triggers table[]
---@param opts TestClientOptions?
---@return table client
---@return BattleCrySayings sayings
local function with(triggers, opts)
    local client = NewClient(opts):login()
    local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
    sayings:SetClassSet({ triggers = triggers })
    return client, sayings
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

describe("the sayings", function()
    it("says a line of the spell cast, with the target's name, on the next key press", function()
        local client = with({
            trigger(JUDGEMENT, "Judgement", { { text = "Judged, {target}!", channel = "yell", where = ALL } }),
        })
        client:castAt(JUDGEMENT, "Defias Pillager")
        assert.are.same({}, client.chatSent, "not before the key press")
        assert.are.same({ { "Judged, Defias Pillager!", "YELL" } }, said(client))
    end)

    it("says nothing for a spell without a trigger, a switched-off one, or another unit's cast", function()
        local client = with({
            trigger(JUDGEMENT, "Judgement", { { text = "Judged.", channel = "say", where = ALL } }, { off = true }),
        })
        client:castAt(EXORCISM, "Skeleton"):castAt(JUDGEMENT, "Skeleton")
        client:fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "Cast-x", JUDGEMENT)
        assert.are.same({}, said(client))
        assert.are.same({}, client.errors)
    end)

    it("takes every rank of a spell, matched by name", function()
        local client = with({
            trigger(HOLY_LIGHT, "Holy Light", { { text = "Be healed.", channel = "say", where = ALL } }),
        })
        client:castAt(HOLY_LIGHT_2, "Bob")
        assert.are.same({ { "Be healed.", "SAY" } }, said(client))
    end)

    it("says nothing for a cast whose spell ID the client hides", function()
        local client = with({
            trigger(JUDGEMENT, "Judgement", { { text = "Judged.", channel = "say", where = ALL } }),
        })
        client:castAt(SECRET, "Bob")
        assert.are.same({}, said(client))
        assert.are.same({}, client.errors)
    end)

    describe("roleplay lines", function()
        it("roll the trigger's chance", function()
            local client = with({
                trigger(
                    JUDGEMENT,
                    "Judgement",
                    { { text = "Judged.", channel = "say", where = ALL } },
                    { chance = 10 }
                ),
            })
            client.rolls = { 11 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client))
            client.rolls = { 10 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
        end)

        it("wait for the trigger's cooldown", function()
            local client = with({
                trigger(
                    JUDGEMENT,
                    "Judgement",
                    { { text = "Judged.", channel = "say", where = ALL } },
                    { cooldown = 60 }
                ),
            })
            client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
            client:advance(59):castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client))
            client:advance(1):castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
        end)

        it("wait for the global cooldown, unless their trigger ignores it", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged.", channel = "say", where = ALL } }),
                trigger(EXORCISM, "Exorcism", { { text = "Begone!", channel = "say", where = ALL } }),
                trigger(LAY_ON_HANDS, "Lay on Hands", { { text = "Rise.", channel = "say", where = ALL } }, {
                    ignoreGlobal = true,
                }),
            })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
            client:advance(10):castAt(EXORCISM, "Bob")
            assert.are.same({}, said(client), "global cooldown of 20 s")
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Rise.", "SAY" } }, said(client), "ignores it")
            client:advance(10):castAt(EXORCISM, "Bob")
            assert.are.same({ { "Begone!", "SAY" } }, said(client), "Lay on Hands did not start it again")
        end)

        it("stay quiet while resting when the player asks so", function()
            local client, sayings = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged.", channel = "say", where = ALL } }),
            })
            client.resting = true
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "quiet while resting by default")
            sayings.db.profile.quietResting = false
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
        end)

        it("let a line come back only after the others had their turn", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "One.", channel = "say", where = ALL },
                    { text = "Two.", channel = "say", where = ALL },
                    { text = "Three.", channel = "say", where = ALL },
                }),
            })
            client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
            local seen = {}
            for _ = 1, 3 do
                client:castAt(JUDGEMENT, "Bob")
                seen[#seen + 1] = said(client)[1][1]
            end
            table.sort(seen)
            assert.are.same({ "One.", "Three.", "Two." }, seen)
            client:castAt(JUDGEMENT, "Bob")
            local fourth = said(client)[1][1]
            client:castAt(JUDGEMENT, "Bob")
            assert.are_not.equal(fourth, said(client)[1][1], "never the same line twice in a row")
        end)
    end)

    describe("callouts", function()
        local function lay()
            return with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Lay on Hands on {target}", channel = "group", where = GROUPS },
                    { text = "Rise, {target}.", channel = "say", where = SOLO_GROUP },
                }, { chance = 0, cooldown = 600 }),
            })
        end

        it("go to the group's chat whatever the chance and cooldowns", function()
            local client = lay()
            client.group = "party"
            client:castAt(LAY_ON_HANDS, "Bob"):castAt(LAY_ON_HANDS, "Alice")
            assert.are.same({ { "Lay on Hands on Bob", "PARTY" }, { "Lay on Hands on Alice", "PARTY" } }, said(client))
        end)

        it("pick raid chat in a raid and instance chat in a group finder group", function()
            local client = lay()
            client.group, client.instance = "raid", "raid"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "RAID" } }, said(client))
            client.group, client.groupFinder, client.instance = "party", true, "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "INSTANCE_CHAT" } }, said(client))
        end)

        it("never go out solo", function()
            local client = lay()
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({}, said(client))
        end)
    end)

    describe("where a line may go", function()
        it("follows the player: solo, in a group, in an instance", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Solo.", channel = "say", where = { solo = true } },
                    { text = "Group.", channel = "say", where = { group = true } },
                    { text = "Instance.", channel = "say", where = { instance = true } },
                }, { ignoreGlobal = true }),
            })
            client:castAt(JUDGEMENT, "Bob")
            client.group = "party"
            client:castAt(JUDGEMENT, "Bob")
            client.instance = "party"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Solo.", "SAY" }, { "Group.", "SAY" }, { "Instance.", "SAY" } }, said(client))
        end)
    end)

    describe("the target", function()
        local function rise()
            return with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Rise, {target}.", channel = "say", where = ALL },
                    { text = "The Light provides.", channel = "say", where = ALL },
                }, { ignoreGlobal = true }),
            })
        end

        it("without one, or hidden, only lines without {target} fit", function()
            local client = rise()
            client:castAt(LAY_ON_HANDS, "")
            client:castAt(LAY_ON_HANDS, SECRET)
            assert.are.same({ { "The Light provides.", "SAY" }, { "The Light provides.", "SAY" } }, said(client))
        end)

        it("without one and no line to spare, nothing goes out", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged, {target}!", channel = "say", where = ALL } }),
            })
            client:castAt(JUDGEMENT, "")
            assert.are.same({}, said(client))
        end)

        it("on myself or on someone else, as a line asks", function()
            local client = with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Rise, {target}.", channel = "say", where = ALL, conditions = { on = { "other" } } },
                    {
                        text = "lays hands on themself.",
                        channel = "emote",
                        where = ALL,
                        conditions = { on = { "self" } },
                    },
                }, { ignoreGlobal = true }),
            })
            client:castAt(LAY_ON_HANDS, "Langmans"):castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "lays hands on themself.", "EMOTE" }, { "Rise, Bob.", "SAY" } }, said(client))
        end)
    end)

    describe("conditions", function()
        it("talent tree: the tree with the most points", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Holy.", channel = "say", where = ALL, conditions = { tree = { HOLY } } },
                    { text = "Protection.", channel = "say", where = ALL, conditions = { tree = { PROTECTION } } },
                }, { ignoreGlobal = true }),
            })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "no points, no tree")
            client.talents = { 5, 11, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Protection.", "SAY" } }, said(client))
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

        it("group role: only in a group, and every kind named must hold", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", {
                    {
                        text = "Tanking.",
                        channel = "say",
                        where = ALL,
                        conditions = { tree = { PROTECTION }, role = { "TANK" } },
                    },
                }, { ignoreGlobal = true }),
            })
            client.talents, client.role = { 0, 11, 0 }, "TANK"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "solo there is no role")
            client.group = "party"
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({ { "Tanking.", "SAY" } }, said(client))
            client.talents = { 11, 0, 0 }
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client), "role without the tree")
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

        it("is empty for a class without defaults", function()
            local client = NewClient({ class = "WARRIOR" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            assert.are.same({}, sayings:ClassSet().triggers)
            client:castAt(JUDGEMENT, "Bob")
            assert.are.same({}, said(client))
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
                    { { text = "LoH on {target}", channel = "group", where = GROUPS } }
                ),
            })
            client.group = "party"
            client:slash("test lay on hands")
            assert.is_true(client:printedContains("[Group] LoH on Target Dummy"))
        end)

        it("test says so when no line fits here", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Raid only.", channel = "group", where = GROUPS } }),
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
            assert.are.same(#client.addon.classDefaults.PALADIN.triggers, #sayings:ClassSet().triggers)
            assert.is_true(client:printedContains("Back to the defaults."))
        end)
    end)
end)

describe("the paladin's defaults", function()
    it("name each spell as the client does, and give every trigger room to vary", function()
        local client = NewClient():login()
        for _, t in ipairs(client.addon.classDefaults.PALADIN.triggers) do
            assert.are.equal(t.name, C_Spell.GetSpellName(t.spell), t.name)
            local roleplay = 0
            for _, line in ipairs(t.lines) do
                assert.is_truthy(client.addon.channels[line.channel], line.text)
                if line.channel ~= "group" then roleplay = roleplay + 1 end
            end
            assert.is_true(roleplay >= 3, t.name .. " has fewer than three roleplay lines")
        end
    end)
end)
