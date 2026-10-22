-- The sayings engine (Modules\Sayings): a spell the player casts picks a line that fits where the
-- player is and who they are, and sends it on the next key press or click. A callout (the group
-- channel, only on spells where the raid needs to know) always goes out; a roleplay line (say,
-- yell, emote) rolls the trigger's chance and waits for the cooldowns.

local JUDGEMENT, LAY_ON_HANDS, EXORCISM, HOLY_SHIELD, HOLY_SHOCK = 20271, 633, 879, 20925, 20473
local HOLY_LIGHT, HOLY_LIGHT_2 = 635, 639
local HEARTHSTONE, DIVINE_SHIELD, DIVINE_PROTECTION = 8690, 642, 498
local RIGHTEOUS_FURY, BEAR_FORM = 25780, 5487
local HOLY, PROTECTION, RETRIBUTION = 1, 2, 3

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

---As `with`, without a global cooldown: for tests that cast a roleplay line several times.
---@param triggers table[]
---@return table client
---@return BattleCrySayings sayings
local function withoutGlobal(triggers)
    local client, sayings = with(triggers)
    sayings.db.profile.globalCooldown = 0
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

---Every set of the data, by class file, and the common one as COMMON; each race a BC.races one.
---@param client table
---@return table<string, BattleCryClassSet>
local function allSets(client)
    local sets = { COMMON = client.addon.commonDefaults }
    for class, set in pairs(client.addon.classDefaults) do
        sets[class] = set
    end
    for name, set in pairs(sets) do
        for _, t in ipairs(set.triggers) do
            for _, item in ipairs({ t, unpack(t.lines) }) do
                for _, race in ipairs(item.races or {}) do
                    assert.are.equal(race, client.addon.races[race], name .. ": " .. t.name .. ": " .. race)
                end
            end
        end
    end
    return sets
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

    it("hears only the player's casts, and the pet's that went through: never another unit's", function()
        local client = with({})
        ---How each frame registered `event`: "player", a set of units, true for every unit.
        local function registrations(event)
            local found = {}
            for _, frame in ipairs(client.frames) do
                if frame.events[event] then found[#found + 1] = frame.events[event] end
            end
            return found
        end
        for _, event in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START" }) do
            assert.are.same({ "player" }, registrations(event), event)
        end
        assert.are.same({ { player = true, pet = true } }, registrations("UNIT_SPELLCAST_SUCCEEDED"))
        client.addon:SetModuleOn("Sayings", false)
        assert.are.same({}, registrations("UNIT_SPELLCAST_SUCCEEDED"), "switched off")
    end)

    it("does a game emote, /charge, on the next key press instead of chatting", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", { { text = "/charge", channel = "game", where = ALL } }),
        })
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({}, client.emotesDone, "not before the key press")
        assert.are.same({}, said(client), "no chat")
        assert.are.same({ "CHARGE Bob" }, client.emotesDone, "at the cast's target")
        client:castAt(JUDGEMENT, ""):pressKey()
        assert.are.same({ "CHARGE Bob", "CHARGE" }, client.emotesDone, "a cast without a target: none")
        client:slash("test judgement")
        assert.is_true(client:printedContains("[Game emote] /charge"))
    end)

    it("does a game emote through the older DoEmote on a client without PerformEmote", function()
        local client = NewClient({ oldChatAPI = true }):login()
        local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
        sayings:SetClassSet({
            triggers = { trigger(JUDGEMENT, "Judgement", { { text = "/charge", channel = "game", where = ALL } }) },
        })
        client:castAt(JUDGEMENT, "Bob"):pressKey()
        assert.are.same({ "CHARGE Bob" }, client.emotesDone)
    end)

    it("does the faction's own game emote: /forthe{faction}", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", { { text = "/forthe{faction}", channel = "game", where = ALL } }),
        })
        client:castAt(JUDGEMENT, ""):pressKey()
        client.faction = "Horde"
        client:castAt(JUDGEMENT, ""):pressKey()
        assert.are.same({ "FORTHEALLIANCE", "FORTHEHORDE" }, client.emotesDone)
    end)

    it("fills {faction} with the player's faction", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", { { text = "For the {faction}!", channel = "yell", where = ALL } }),
        })
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "For the Alliance!", "YELL" } }, said(client))
        client.faction = "Horde"
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "For the Horde!", "YELL" } }, said(client))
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

        it("wait for the global cooldown, every trigger alike", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged.", channel = "say", where = ALL } }),
                trigger(LAY_ON_HANDS, "Lay on Hands", { { text = "Rise.", channel = "say", where = ALL } }),
            })
            client:castAt(JUDGEMENT, "Bob")
            assert.are.equal(1, #said(client))
            client:advance(19):castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({}, said(client), "global cooldown of 20 s")
            client:advance(1):castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Rise.", "SAY" } }, said(client))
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

        it("go in rounds: every line once, then a new round in a new random order", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "One.", channel = "say", where = ALL },
                    { text = "Two.", channel = "say", where = ALL },
                    { text = "Three.", channel = "say", where = ALL },
                }),
            })
            local function round(rolls)
                local lines = {}
                for i = 1, 3 do
                    -- The chance's roll (always a hit), then the pick's.
                    client.rolls = { 1, rolls[i] }
                    client:castAt(JUDGEMENT, "Bob")
                    lines[#lines + 1] = said(client)[1][1]
                end
                return lines
            end
            assert.are.same({ "One.", "Two.", "Three." }, round({ 1, 1, 1 }))
            -- Not Three. first, the last one: of One. and Two., the second; then of One. and Three.
            assert.are.same({ "Two.", "One.", "Three." }, round({ 2, 1, 1 }))
            assert.are.same({ "Two.", "Three.", "One." }, round({ 2, 2, 1 }), "again not Three. first")
        end)
    end)

    describe("where roleplay would give the player away", function()
        local SAP = 6770
        local function sap(client)
            client:castAt(SAP, "Defias Pillager")
            return said(client)
        end
        local function rogue()
            local client = NewClient({ class = "ROGUE" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            sayings.db.profile.globalCooldown = 0
            sayings:SetClassSet({
                triggers = {
                    trigger(SAP, "Sap", {
                        { text = "Nap time.", channel = "say", where = ALL },
                        { text = "/bonk", channel = "game", where = ALL },
                        { text = "Sapped {target}", channel = "smart", where = GROUPS },
                    }),
                },
            })
            client.group = "party"
            return client
        end

        it("in stealth: only the callout to the group goes out", function()
            local client = rogue()
            client.stealthed = true
            assert.are.same({ { "Sapped Defias Pillager", "PARTY" } }, sap(client))
            assert.are.same({}, client.emotesDone, "no game emote either")
        end)

        it("but a line marked so goes out even then: /bonk on the opponent of a duel, in stealth", function()
            local client = rogue()
            local lines = client.addon:GetModule("Sayings"):ClassSet().triggers[1].lines
            lines[2].evenHidden = true
            client.stealthed = true
            client.target = { name = "Defias Pillager", enemy = true, player = true }
            assert.are.same({ { "Sapped Defias Pillager", "PARTY" } }, sap(client))
            assert.are.same({ "BONK Defias Pillager" }, client.emotesDone, "not the say")
        end)

        it("a line for a duel opponent goes only at one: an attackable player of the own faction", function()
            local client = rogue()
            local lines = client.addon:GetModule("Sayings"):ClassSet().triggers[1].lines
            lines[1].conditions = { on = { "duel" } }
            lines[2].conditions = { on = { "duel" } }
            lines[2].evenHidden = true
            client.target = { name = "Defias Pillager", enemy = true }
            assert.are.same({ { "Sapped Defias Pillager", "PARTY" } }, sap(client), "a creature: neither")
            client.target = { name = "Bob", enemy = true, player = true, faction = "Horde" }
            client:castAt(SAP, "Bob")
            said(client)
            assert.are.same({}, client.emotesDone, "a Horde player: world PvP, no duel")
            client.target = { name = "Bob", enemy = true, player = true, faction = "Alliance" }
            client:castAt(SAP, "Bob")
            said(client)
            assert.are.same({ "BONK Bob" }, client.emotesDone, "the duel opponent: the one marked even hidden")
            client.emotesDone = {}
            client.group, client.groupFinder, client.instance = nil, "raid", "pvp"
            client:castAt(SAP, "Bob")
            said(client)
            assert.are.same({}, client.emotesDone, "a battleground has no duels")
        end)

        it("a line marked also in stealth goes in stealth, but not in PvP: no enemy player targeted", function()
            local VANISH = 1856
            local client = NewClient({ class = "ROGUE" }):login()
            local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
            sayings.db.profile.globalCooldown = 0
            sayings:SetClassSet({
                triggers = {
                    trigger(VANISH, "Vanish", {
                        { text = "Poof.", channel = "say", where = ALL, evenInStealth = true },
                        { text = "Gone.", channel = "say", where = ALL },
                    }),
                },
            })
            client.stealthed = true -- Vanish is done: in stealth before the key press
            client:castAt(VANISH, "")
            assert.are.same({ { "Poof.", "SAY" } }, said(client), "PvE: the marked one, even in stealth")
            client.target = { name = "Bob", enemy = true, player = true }
            client:castAt(VANISH, "")
            assert.are.same({}, said(client), "fighting a player: nothing")
            client.target = nil
            client.instance = "pvp"
            client:castAt(VANISH, "")
            assert.are.same({}, said(client), "a battleground: nothing")
        end)

        it("in a battleground or an arena: only the callout", function()
            for _, kind in ipairs({ "pvp", "arena" }) do
                local client = rogue()
                client.group, client.groupFinder, client.instance = nil, "raid", kind
                assert.are.same({ { "Sapped Defias Pillager", "INSTANCE_CHAT" } }, sap(client), kind)
            end
        end)

        it("against another player (a duel, world PvP): only the callout; against a creature, roleplay too", function()
            local client = rogue()
            client.target = { name = "Defias Pillager", enemy = true, player = true }
            assert.are.same({ { "Sapped Defias Pillager", "PARTY" } }, sap(client))
            client.target = { name = "Defias Pillager", enemy = true }
            assert.are.same({ { "Sapped Defias Pillager", "PARTY" }, { "Nap time.", "SAY" } }, sap(client))
        end)
    end)

    describe("callouts", function()
        local function lay()
            return with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Lay on Hands on {target}", channel = "smart", where = GROUPS },
                    { text = "Rise, {target}.", channel = "say", where = SOLO_GROUP },
                }),
            })
        end

        it("go to the group's chat, with a fitting roleplay line beside them", function()
            local client = lay()
            client.group = "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "PARTY" }, { "Rise, Bob.", "SAY" } }, said(client))
        end)

        it("go out whatever the chance and the trigger's cooldown", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged {target}", channel = "smart", where = GROUPS } }, {
                    chance = 0,
                    cooldown = 600,
                }),
            })
            client.group = "party"
            client:castAt(JUDGEMENT, "Bob"):castAt(JUDGEMENT, "Alice")
            assert.are.same({ { "Judged Bob", "PARTY" }, { "Judged Alice", "PARTY" } }, said(client))
        end)

        it("neither wait for the global cooldown nor start it", function()
            local client = with({
                trigger(JUDGEMENT, "Judgement", { { text = "Judged", channel = "say", where = ALL } }),
                trigger(EXORCISM, "Exorcism", { { text = "Exorcised", channel = "smart", where = GROUPS } }),
                trigger(HOLY_LIGHT, "Holy Light", { { text = "Be healed.", channel = "say", where = ALL } }),
            })
            client.group = "party"
            client:castAt(JUDGEMENT, "Bob"):castAt(EXORCISM, "Bob")
            assert.are.same({ { "Judged", "SAY" }, { "Exorcised", "PARTY" } }, said(client), "not held by it")
            client:advance(20):castAt(EXORCISM, "Bob"):castAt(HOLY_LIGHT, "Bob")
            assert.are.same({ { "Exorcised", "PARTY" }, { "Be healed.", "SAY" } }, said(client), "not started by it")
        end)

        it("go out alone when the player switches roleplay off", function()
            local client = lay()
            client.group = "party"
            client:slash("roleplay off")
            assert.is_true(client:printedContains("Roleplay lines off; callouts still go out."))
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "PARTY" } }, said(client))
            client:slash("roleplay on")
            assert.is_true(client:printedContains("Roleplay lines on."))
            client:castAt(LAY_ON_HANDS, "Alice")
            assert.are.same({ { "Lay on Hands on Alice", "PARTY" }, { "Rise, Alice.", "SAY" } }, said(client))
            client:slash("roleplay")
            assert.is_true(client:printedContains("/battlecry roleplay on | off"))
        end)

        it("still go out while resting; only roleplay lines stay quiet", function()
            local client = lay()
            client.group, client.resting = "party", true
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "PARTY" } }, said(client))
        end)

        it("smart: the group finder's group first, else the player's own raid or party", function()
            local client = lay()
            client.group, client.instance = "raid", "raid"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "RAID" } }, said(client))
            client.group, client.instance = "party", "none"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "PARTY" }, { "Rise, Bob.", "SAY" } }, said(client))
            client.group, client.groupFinder, client.instance = nil, "party", "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Lay on Hands on Bob", "INSTANCE_CHAT" } }, said(client))
            client.group = "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same(
                { { "Lay on Hands on Bob", "INSTANCE_CHAT" } },
                said(client),
                "in a group with a friend outside, the dungeon's group hears it"
            )
        end)

        it("party, raid and instance: only where that chat is there", function()
            local client = with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "To party", channel = "party", where = GROUPS },
                    { text = "To raid", channel = "raid", where = GROUPS },
                    { text = "To instance", channel = "instance", where = GROUPS },
                }),
            })
            client.group = "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "To party", "PARTY" } }, said(client))
            client.group = "raid"
            client:castAt(LAY_ON_HANDS, "Bob"):castAt(LAY_ON_HANDS, "Bob")
            local sent = said(client)
            table.sort(sent, function(a, b)
                return a[1] < b[1]
            end)
            assert.are.same({ { "To party", "PARTY" }, { "To raid", "RAID" } }, sent)
            client.group, client.groupFinder, client.instance = nil, "party", "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "To instance", "INSTANCE_CHAT" } }, said(client))
        end)

        it("instance never fits on a client without group finder groups; smart uses the own group", function()
            local client = with({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "To instance", channel = "instance", where = GROUPS },
                    { text = "Smart", channel = "smart", where = GROUPS },
                }),
            }, { noGroupFinder = true })
            client.group, client.instance = "party", "party"
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Smart", "PARTY" } }, said(client))
        end)

        it("never go out solo", function()
            local client = lay()
            client:castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "Rise, Bob.", "SAY" } }, said(client))
        end)
    end)

    describe("where a line may go", function()
        it("follows the player: solo, in a group, in an instance", function()
            local client = withoutGlobal({
                trigger(JUDGEMENT, "Judgement", {
                    { text = "Solo.", channel = "say", where = { solo = true } },
                    { text = "Group.", channel = "say", where = { group = true } },
                    { text = "Instance.", channel = "say", where = { instance = true } },
                }),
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
            return withoutGlobal({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Rise, {target}.", channel = "say", where = ALL },
                    { text = "The Light provides.", channel = "say", where = ALL },
                }),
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
            local client = withoutGlobal({
                trigger(LAY_ON_HANDS, "Lay on Hands", {
                    { text = "Rise, {target}.", channel = "say", where = ALL, conditions = { on = { "other" } } },
                    {
                        text = "lays hands on themself.",
                        channel = "emote",
                        where = ALL,
                        conditions = { on = { "self" } },
                    },
                }),
            })
            client:castAt(LAY_ON_HANDS, "Langmans"):castAt(LAY_ON_HANDS, "Bob")
            assert.are.same({ { "lays hands on themself.", "EMOTE" }, { "Rise, Bob.", "SAY" } }, said(client))
        end)

        it("on a friend or an enemy, found by name: yourself, a group member, target, mouseover, focus", function()
            local client = withoutGlobal({
                trigger(HOLY_SHOCK, "Holy Shock", {
                    { text = "Heal.", channel = "say", where = ALL, conditions = { on = { "friend" } } },
                    { text = "Smite.", channel = "say", where = ALL, conditions = { on = { "enemy" } } },
                }),
            })
            local function shock(target)
                client:castAt(HOLY_SHOCK, target)
                return said(client)[1]
            end
            assert.are.same({ "Heal.", "SAY" }, shock("Langmans"), "yourself")
            client.members.Bob = true
            assert.are.same({ "Heal.", "SAY" }, shock("Bob"), "a group member")
            client.target = { name = "Defias Pillager", enemy = true }
            assert.are.same({ "Smite.", "SAY" }, shock("Defias Pillager"), "an enemy target")
            client.mouseover = { name = "Stormwind Guard", enemy = false }
            assert.are.same({ "Heal.", "SAY" }, shock("Stormwind Guard"), "a friendly mouseover")
            client.focus = { name = "Kobold Miner", enemy = true }
            assert.is_nil(shock("Somebody Else"), "not found: neither")
            assert.are.same({ "Smite.", "SAY" }, shock("Kobold Miner"), "an enemy focus")
        end)

        it("friend or enemy: as the cast started, though the target changes during it", function()
            local client = withoutGlobal({
                trigger(HOLY_SHOCK, "Holy Shock", {
                    { text = "Smite.", channel = "say", where = ALL, conditions = { on = { "enemy" } } },
                }),
            })
            client.target = { name = "Defias Pillager", enemy = true }
            local guid = client:startCast(HOLY_SHOCK, "Defias Pillager", 10)
            client.target = nil
            client:advance(8)
            assert.are.same({ { "Smite.", "SAY" } }, said(client))
            client:finishCast(guid, HOLY_SHOCK)
        end)
    end)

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

        it("holds only the common triggers for a class without defaults", function()
            local client = NewClient({ class = "DEATHKNIGHT" }):login()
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
            assert.are.same(sayings.Defaults(), sayings:ClassSet())
            assert.are_not.equal(sayings.Defaults(), sayings:ClassSet(), "a copy")
            assert.is_true(client:printedContains("Back to the defaults."))
        end)
    end)
end)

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

    it("laugh at a dad joke with the game's own /lol, on the same key press", function()
        local client = withoutGlobal({
            trigger(JUDGEMENT, "Judgement", {
                { text = "Joke.", channel = "say", where = ALL, tag = "dadJoke" },
            }),
        })
        client:castAt(JUDGEMENT, "Bob")
        assert.are.same({ { "Joke.", "SAY" } }, said(client))
        assert.are.same({ "LAUGH" }, client.emotesDone)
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

describe("every class's defaults", function()
    it("are there for every class of the old clients", function()
        local client = NewClient():login()
        for _, class in ipairs({
            "PALADIN",
            "HUNTER",
            "WARRIOR",
            "PRIEST",
            "ROGUE",
            "MAGE",
            "WARLOCK",
            "DRUID",
            "SHAMAN",
        }) do
            assert.is_table(client.addon.classDefaults[class], class)
        end
    end)

    it("give the warrior's and priest's tree by group role", function()
        local addon = NewClient():login().addon
        assert.are.same({ TANK = 3 }, addon.classTreeRoles.WARRIOR)
        assert.are.same({ HEALER = 2, DAMAGER = 3 }, addon.classTreeRoles.PRIEST)
        assert.are.same({ TANK = 2, HEALER = 3 }, addon.classTreeRoles.DRUID)
        assert.are.same({ HEALER = 3 }, addon.classTreeRoles.SHAMAN)
    end)

    it("name each spell as the client does, once, and give every trigger room to vary", function()
        local client = NewClient():login()
        for class, set in pairs(allSets(client)) do
            local seen = {}
            for _, t in ipairs(set.triggers) do
                if t.event then
                    assert.are.equal(t.event, client.addon.events[t.event], class .. ": " .. t.name)
                else
                    assert.are.equal(t.name, C_Spell.GetSpellName(t.spell), class .. ": " .. t.name)
                end
                assert.is_nil(seen[t.name], class .. ": " .. t.name .. " twice")
                seen[t.name] = true
                local roleplay = 0
                for _, line in ipairs(t.lines) do
                    assert.is_truthy(client.addon.channels[line.channel], line.text)
                    -- The client puts the player's name and a space in front of an emote.
                    if line.channel == "emote" then assert.is_nil(line.text:match("^'"), line.text) end
                    if not client.addon.callouts[line.channel] then roleplay = roleplay + 1 end
                end
                assert.is_true(roleplay >= 3, class .. ": " .. t.name .. " has fewer than three roleplay lines")
            end
        end
    end)

    it("do only game emotes the client has", function()
        -- Tokens from Blizzard's ChatEmoteConstants.lua (EMOTE1_TOKEN to EMOTE171_TOKEN, those of the
        -- old clients, and the faction speech emotes), as far as the defaults use them.
        local known = {}
        for token in
            ([[CHARGE ROAR OPENFIRE PRAY POINT DANCE FLEX KNEEL SALUTE BOW THREATEN SHOO WAVE
            LAYDOWN FLEE WAIT WHISTLE SOOTHE GROWL CHICKEN TAUNT MOCK VICTORY READY LAUGH GLOAT PLEAD CHEER
            COMFORT CACKLE SHY PONDER BYE GRIN DUCK COWER BONK YAWN POKE TICKLE VIOLIN PITY RASP SNICKER
            GOLFCLAP PAT GIGGLE CHUCKLE NO EAT DRINK COLD BECKON BLEED SIGH FLIRT HUG SLEEP PURR SNARL
            FORTHEALLIANCE FORTHEHORDE TRAIN WINK HOWL THANK]]):gmatch("%u+")
        do
            known[token] = true
        end
        local client = NewClient():login()
        for class, set in pairs(allSets(client)) do
            for _, t in ipairs(set.triggers) do
                for _, line in ipairs(t.lines) do
                    if line.channel == "game" then
                        for _, faction in ipairs({ "Alliance", "Horde" }) do
                            local token = line.text:gsub("{faction}", faction):gsub("^/", ""):upper()
                            assert.is_true(known[token] == true, class .. ": " .. t.name .. ": " .. line.text)
                        end
                    end
                end
            end
        end
    end)

    it("ask only for talent trees the class has, each with an icon and its own spells", function()
        local client = NewClient():login()
        for class, set in pairs(client.addon.classDefaults) do
            local trees = {}
            for _, index in pairs(client.addon.classTrees[class]) do
                trees[index] = true
                assert.is_string(client.addon.classTreeIcons[class][index], class .. " tree " .. index)
                assert.is_table(client.addon.classTreeSpells[class][index], class .. " tree " .. index)
            end
            for _, t in ipairs(set.triggers) do
                for _, line in ipairs(t.lines) do
                    for _, tree in ipairs(line.conditions and line.conditions.tree or {}) do
                        assert.is_true(trees[tree], line.text)
                    end
                end
            end
        end
    end)
end)

describe("the hunter", function()
    it("says its own lines, and its trees by name", function()
        local client = NewClient({ class = "HUNTER" }):login()
        local sayings = client.addon:GetModule("Sayings")
        sayings.db.profile.globalCooldown = 0
        client:castAt(19801, "Core Hound") -- Tranquilizing Shot, solo: roleplay only
        client:pressKey()
        assert.are.equal(1, #client.chatSent)
        client:slash("tree beast mastery")
        assert.is_true(client:printedContains("fixed to Beast Mastery"))
        local tree = client.addon:GetOptionsTable().args.general.args.trees.args.spec1
        assert.are.equal("Beast Mastery", tree.values()["beast mastery"])
    end)

    it("speaks on Feed Pet only while neither Kennel nor FeedPetEmotes is loaded", function()
        local FEED_PET = 6991
        local function fed(opts)
            local client = NewClient(opts):login()
            client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
            client:castAt(FEED_PET, "Fluffy"):pressKey()
            return #client.chatSent
        end
        assert.are.equal(1, fed({ class = "HUNTER" }))
        assert.are.equal(0, fed({ class = "HUNTER", loaded = { "Kennel" } }), "Kennel speaks for it")
        assert.are.equal(0, fed({ class = "HUNTER", loaded = { "FeedPetEmotes" } }), "so does FeedPetEmotes")
    end)
end)
