-- What the sayings' spec files share: the paladin spell IDs and talent trees they cast with, the
-- places a line may go, and the helpers that build a client with a given set and read what went
-- out. Each spec file takes what it uses: `local H = require("tests.sayings_helpers")`.

-- busted hands its assert to the spec files only; a module takes luassert itself.
local assert = require("luassert")

local H = {}

H.JUDGEMENT, H.LAY_ON_HANDS, H.EXORCISM, H.HOLY_SHIELD, H.HOLY_SHOCK = 20271, 633, 879, 20925, 20473
H.HOLY_LIGHT, H.HOLY_LIGHT_2 = 635, 639
H.HEARTHSTONE, H.DIVINE_SHIELD, H.DIVINE_PROTECTION = 8690, 642, 498
H.RIGHTEOUS_FURY, H.BEAR_FORM = 25780, 5487
H.HOLY, H.PROTECTION, H.RETRIBUTION = 1, 2, 3

H.SOLO_GROUP = { solo = true, group = true }
H.ALL = { solo = true, group = true, instance = true }
H.GROUPS = { group = true, instance = true }

---A trigger with only the fields a test cares about given.
---@param spell number
---@param name string
---@param lines table[]
---@param fields table?
---@return table
function H.trigger(spell, name, lines, fields)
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
function H.with(triggers, opts)
    local client = NewClient(opts):login()
    local sayings = client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
    sayings:SetClassSet({ triggers = triggers })
    return client, sayings
end

---As `with`, without a global cooldown: for tests that cast a roleplay line several times.
---@param triggers table[]
---@return table client
---@return BattleCrySayings sayings
function H.withoutGlobal(triggers)
    local client, sayings = H.with(triggers)
    sayings.db.profile.globalCooldown = 0
    return client, sayings
end

---What went out on the next key press.
---@param client table
---@return table[]
function H.said(client)
    client:pressKey()
    local sent = client.chatSent
    client.chatSent = {}
    return sent
end

---Every set of the data, by class file, and the common one as COMMON; each race a BC.races one.
---@param client table
---@return table<string, BattleCryClassSet>
function H.allSets(client)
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

return H
