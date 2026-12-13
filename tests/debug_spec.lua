-- The bridge to OAP Debug (Core\Debug.lua): when that addon is installed, BattleCry registers
-- with it and sends log lines and counts as the chosen level asks. Without it nothing is sent.

local ICON = "Interface\\Icons\\Spell_Holy_RighteousFury"

---A stand-in for OAP Debug's global table: every call in `calls`, as { name, ... }.
---@return table api
---@return table[] calls
local function fakeOAPDebug()
    local calls = {}
    local api = {}
    for _, name in ipairs({ "Register", "Log", "Count" }) do
        api[name] = function(...)
            calls[#calls + 1] = { name, ... }
        end
    end
    return api, calls
end

---The calls of one kind.
---@param calls table[]
---@param name string
---@return table[]
local function only(calls, name)
    local out = {}
    for _, call in ipairs(calls) do
        if call[1] == name then out[#out + 1] = call end
    end
    return out
end

---A client with OAP Debug installed, logged in.
---@param level string? the OAP Debug setting
---@return table client
---@return table[] calls
local function withOAP(level)
    local saved = {
        profileKeys = { ["Langmans - Doomhowl"] = "Default" },
        profiles = { Default = { oapDebug = level } },
    }
    local client = NewClient(level and { saved = saved } or nil)
    local api, calls = fakeOAPDebug()
    -- busted gives a spec file globals of its own; the addon reads the real ones.
    _G.OAPDebug = api
    client:login()
    return client, calls
end

describe("OAP Debug", function()
    after_each(function()
        _G.OAPDebug = nil
    end)

    it("gets BattleCry registered once, with its folder for Lua errors and its icon", function()
        local client, calls = withOAP()
        client.addon:SetDebugLevel("normal")
        assert.are.same(
            { { "Register", "BattleCry", { title = "BattleCry", folder = "BattleCry", icon = ICON } } },
            only(calls, "Register")
        )
    end)

    it("takes log lines and counts", function()
        local client, calls = withOAP()
        client.addon:Log("info", "hello {1}", "world")
        client.addon:Count("said")
        assert.are.same({ "Log", "BattleCry", "hello {1}", "info", "world" }, only(calls, "Log")[1])
        assert.are.same({ { "Count", "BattleCry", "said" } }, only(calls, "Count"))
    end)

    it("sends only what the level asks for", function()
        local client, calls = withOAP("errors")
        client.addon:Log("info", "quiet")
        client.addon:Log("error", "loud")
        client.addon:Count("said")
        assert.are.same({ { "Log", "BattleCry", "loud", "error" } }, only(calls, "Log"))
        assert.are.same({}, only(calls, "Count"))
        client, calls = withOAP("normal")
        client.addon:Log("info", "shown")
        client.addon:Log("debug", "detail")
        client.addon:Count("said")
        assert.are.same({ { "Log", "BattleCry", "shown", "info" } }, only(calls, "Log"))
        assert.are.same({}, only(calls, "Count"))
        client, calls = withOAP("detailed")
        client.addon:Log("debug", "detail")
        assert.are.equal(1, #only(calls, "Log"))
    end)

    it("changes level at once and keeps it in the profile", function()
        local client, calls = withOAP()
        client.addon:SetDebugLevel("errors")
        assert.are.equal("errors", client.addon.db.profile.oapDebug)
        client.addon:Log("info", "quiet")
        assert.are.same({}, only(calls, "Log"))
    end)

    it("sends nothing without OAP Debug, and says it is missing", function()
        local client = NewClient():login()
        assert.is_false(client.addon.HasDebugAddon())
        client.addon:Log("error", "nobody listens")
        client.addon:Count("said")
        assert.are.same({}, client.errors)
    end)
end)

describe("_DebugLog", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("gets the log lines as text, without OAP Debug too", function()
        local client = NewClient():login()
        lines = {}
        client.addon:Log("warn", "guild: {1} dropped 100% of a | b ~8", "Bo")
        client.addon:Log("info", "{1} of {2}", 3, { b = 2, a = 1 })
        client.addon:Count("said")
        assert.are.same({
            "BattleCry: WARN~guild~Bo dropped 100% of a || b ≈8",
            "BattleCry: 3 of {a=1, b=2}",
        }, lines)
        assert.is_true(client.addon.HasDebugAddon())
    end)

    it("gets only what the level asks for", function()
        local client = NewClient():login()
        client.addon:SetDebugLevel("errors")
        lines = {}
        client.addon:Log("info", "quiet")
        client.addon:Log("error", "loud")
        assert.are.same({ "BattleCry: ERR~loud" }, lines)
        client.addon:SetDebugLevel("detailed")
        lines = {}
        client.addon:Log("debug", "detail")
        assert.are.same({ "BattleCry: 2~detail" }, lines)
    end)
end)
