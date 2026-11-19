-- A race's accent (Modules\Sayings\Accent.lua, Data\Accents.lua): the lines stay English in the
-- data, and a said or yelled line takes the player's race's dialect as it goes out: words swapped
-- (a troll's "the" becomes "da"), and now and then a tag, an opening or a closing (", mon",
-- "Zug zug."). Emotes, game emotes and callouts stay as written.

local JUDGEMENT = 20271
local ALL = { solo = true, group = true, instance = true }

---A logged-in client of this race whose paladin set is one Judgement with these lines, without a
---global cooldown.
---@param race string
---@param lines table[]
---@return table client
---@return BattleCrySayings sayings
local function with(race, lines)
    local client = NewClient({ race = race }):login()
    local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
    sayings:SetClassSet({
        triggers = { { spell = JUDGEMENT, name = "Judgement", chance = 100, cooldown = 0, lines = lines } },
    })
    sayings.db.profile.globalCooldown = 0
    return client, sayings
end

---Casts Judgement at `target` and gives what went out on the key press.
---@param client table
---@param target string?
---@return table[]
local function cast(client, target)
    client:castAt(JUDGEMENT, target or "")
    client:pressKey()
    local sent = client.chatSent
    client.chatSent = {}
    return sent
end

describe("a race's accent", function()
    it("swaps a troll's words, keeping their case, and tags the line", function()
        local client = with("Troll", { { text = "This is the end of them.", channel = "say", where = ALL } })
        assert.are.same({ { "Dis be da end of dem, mon.", "SAY" } }, cast(client))
    end)

    it("swaps words with an apostrophe, and keeps a word in capitals in capitals", function()
        local client = with("Dwarf", { { text = "You don't know THE half of it!", channel = "yell", where = ALL } })
        client.rolls = { 1, 1, 100 } -- chance, pick, no extra
        assert.are.same({ { "Ye dinnae know THA half of it!", "YELL" } }, cast(client))
    end)

    it("opens or closes an orc's line with a cry", function()
        local client = with("Orc", { { text = "For the Horde!", channel = "say", where = ALL } })
        client.rolls = { 1, 1, 1, 1 } -- chance, pick, an extra, the first of them
        assert.are.same({ { "Zug zug. For the Horde!", "SAY" } }, cast(client))
        -- Its only line again: the pick needs no roll.
        client.rolls = { 1, 1, 2 } -- chance, an extra, the second of them
        assert.are.same({ { "For the Horde! Lok'tar ogar!", "SAY" } }, cast(client))
    end)

    it("adds an extra only on its chance, and never one the line has already", function()
        local client = with("Troll", { { text = "Time to go home, mon.", channel = "say", where = ALL } })
        assert.are.same({ { "Time to go home, mon.", "SAY" } }, cast(client))
        client = with("Troll", { { text = "Go", channel = "say", where = ALL } })
        assert.are.same({ { "Go, mon", "SAY" } }, cast(client), "a tag at the end without punctuation")
        client.rolls = { 1, 100 } -- chance, no extra (its only line again: no pick roll)
        assert.are.same({ { "Go", "SAY" } }, cast(client), "the roll missed")
    end)

    it("leaves a placeholder alone, though its word would swap ({them}, {they})", function()
        local client = with("Troll", { { text = "Watch {them} and {their} pet.", channel = "say", where = ALL } })
        client.rolls = { 1, 1, 100 } -- no extra
        assert.are.same({ { "Watch them and their pet.", "SAY" } }, cast(client))
    end)

    it("leaves the target's name alone", function()
        local client = with("Troll", { { text = "Judged, {target}.", channel = "say", where = ALL } })
        assert.are.same({ { "Judged, This Guy, mon.", "SAY" } }, cast(client, "This Guy"))
    end)

    it("leaves emotes, game emotes and callouts as written", function()
        local client = with("Troll", {
            { text = "points at the sky.", channel = "emote", where = ALL },
        })
        assert.are.same({ { "points at the sky.", "EMOTE" } }, cast(client))
        client = with("Troll", { { text = "/point", channel = "game", where = ALL } })
        cast(client)
        assert.are.same({ "POINT" }, client.emotesDone)
        client = with("Troll", { { text = "Judgement on the boss", channel = "party", where = ALL } })
        client.group = "party"
        assert.are.same({ { "Judgement on the boss", "PARTY" } }, cast(client))
    end)

    it("speaks plain for a race without an accent, or with the accent switched off", function()
        local client = with("Human", { { text = "This is the end.", channel = "say", where = ALL } })
        assert.are.same({ { "This is the end.", "SAY" } }, cast(client))
        local sayings
        client, sayings = with("Troll", { { text = "This is the end.", channel = "say", where = ALL } })
        local option = client.addon:GetOptionsTable().args.general.args.accent
        assert.is_true(option.get(), "on by default")
        option.set({}, false)
        assert.is_false(sayings.db.profile.accent)
        assert.are.same({ { "This is the end.", "SAY" } }, cast(client))
    end)

    it("says a line's own version for the player's race instead of the word swaps", function()
        local lines = {
            {
                text = "This is the end, {target}.",
                channel = "say",
                where = ALL,
                dialects = { Troll = "Dis da end for ya, {target}." },
            },
        }
        local client, sayings = with("Troll", lines)
        assert.are.same({ { "Dis da end for ya, Bob.", "SAY" } }, cast(client, "Bob"), "as written, no extra")
        sayings.db.profile.accent = false
        assert.are.same({ { "This is the end, Bob.", "SAY" } }, cast(client, "Bob"), "accent off: plain")
        client = with("Human", lines)
        assert.are.same({ { "This is the end, Bob.", "SAY" } }, cast(client, "Bob"), "another race: as before")
    end)

    it("takes its tags and cries from the locale, for translators", function()
        local client = with("Troll", {})
        local L = client.addon.L
        assert.are.equal(L.ACCENT_TROLL_TAG, client.addon.accents.Troll.extras[1].text)
        assert.are.equal(", mon", L.ACCENT_TROLL_TAG)
    end)

    it("gives Burning Crusade Classic's races an accent of their own", function()
        local client = with("Draenei", {})
        for _, race in ipairs({ "Draenei", "BloodElf", "Pandaren" }) do
            local accent = client.addon.accents[race]
            assert.is_table(accent, race)
            assert.is_true(#accent.extras >= 3, race)
        end
    end)

    it("shows the accent in a test line", function()
        local client = with("Troll", { { text = "This is the end.", channel = "say", where = ALL } })
        client:slash("test judgement")
        assert.is_true(client:printedContains("[Say] Dis be da end, mon."))
    end)
end)
