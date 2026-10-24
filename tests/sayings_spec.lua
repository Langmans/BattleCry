-- The sayings engine (Modules\Sayings): a spell the player casts picks a line that fits where the
-- player is and who they are, and sends it on the next key press or click. A callout (the group
-- channel, only on spells where the raid needs to know) always goes out; a roleplay line (say,
-- yell, emote) rolls the trigger's chance and waits for the cooldowns. The conditions, the class
-- set, the kinds of line, the pets and the data have spec files of their own.

local H = require("tests.sayings_helpers")
local JUDGEMENT, LAY_ON_HANDS, EXORCISM, HOLY_SHOCK = H.JUDGEMENT, H.LAY_ON_HANDS, H.EXORCISM, H.HOLY_SHOCK
local HOLY_LIGHT, HOLY_LIGHT_2 = H.HOLY_LIGHT, H.HOLY_LIGHT_2
local SOLO_GROUP, ALL, GROUPS = H.SOLO_GROUP, H.ALL, H.GROUPS
local trigger, with, withoutGlobal, said = H.trigger, H.with, H.withoutGlobal, H.said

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

    it("on Classic, takes a rank named with a word in brackets by the name without it", function()
        local client = with({
            trigger(5699, "Create Healthstone", { { text = "Cookies!", channel = "say", where = ALL } }),
            trigger(770, "Faerie Fire", { { text = "Glow.", channel = "say", where = ALL } }),
            trigger(16857, "Faerie Fire (Feral)", { { text = "Paw glow.", channel = "say", where = ALL } }),
        }, { client = "classic" })
        client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
        client:castAt(11730) -- Create Healthstone (Major)
        assert.are.same({ { "Cookies!", "SAY" } }, said(client))
        client:castAt(16857, "Kobold")
        assert.are.same({ { "Paw glow.", "SAY" } }, said(client), "a trigger of the full name first")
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
end)
