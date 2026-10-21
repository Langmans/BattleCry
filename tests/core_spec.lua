-- The core (Core\Addon.lua, Core\Commands.lua): the saved settings, the module switches and the
-- /battlecry command, which modules add their own words to.

---A client with a test module "Test", off by default when `off`.
---@param off boolean?
---@param opts TestClientOptions?
---@return table client
local function withModule(off, opts)
    opts = opts or {}
    opts.modules = function(addon)
        local module = addon:NewModule("Test")
        module.enabledByDefault = not off
    end
    return NewClient(opts):login()
end

describe("the core", function()
    it("loads without errors and keeps its settings in BattleCryDB", function()
        local client = NewClient():login()
        assert.are.same({}, client.errors)
        assert.are.equal("metrics", client.addon.db.profile.oapDebug)
        assert.is_table(Saved())
    end)

    it("speaks English in another client language until CurseForge's translations fill in", function()
        local client = NewClient({ locale = "deDE" }):login()
        assert.are.same({}, client.errors)
        assert.are.equal("Export / Import", client.addon.L.SHARE)
    end)

    it("signs up with VersionCheck-1.0 when it is installed, with its .toc version", function()
        local enabled = {}
        local client = NewClient({
            modules = function()
                local versionCheck = LibStub:NewLibrary("VersionCheck-1.0", 1)
                function versionCheck:Enable(addon)
                    enabled[#enabled + 1] = { addon:GetName(), addon.Version }
                end
            end,
        }):login()
        assert.are.same({ { "BattleCry", "@project-version@" } }, enabled)
        assert.are.same({}, client.errors)
        local plain = NewClient():login()
        assert.is_nil(LibStub("VersionCheck-1.0", true), "not installed")
        assert.are.same({}, plain.errors, "and fine without it")
    end)

    it("keeps its files' namespace private: the public addon object leads no way back to it", function()
        local client = NewClient():login()
        assert.are.equal(client.addon, LibStub("AceAddon-3.0"):GetAddon("BattleCry"))
        assert.are_not.equal(client.ns, client.addon)
        assert.are.equal(client.addon, client.ns.BC)
        assert.is_function(client.ns.data.Trigger)
        for _, value in pairs(client.addon) do
            assert.are_not.equal(client.ns, value)
            assert.are_not.equal(client.ns.data, value)
        end
    end)

    it("makes string enums whose keys are their values, in the private namespace", function()
        local client = NewClient():login()
        assert.are.same({ a = "a", bCd = "bCd" }, client.ns.SelfKeyedEnum({ "a", "bCd" }))
        assert.is_nil(client.addon.SelfKeyedEnum)
        assert.are.same({
            say = "say",
            yell = "yell",
            emote = "emote",
            smart = "smart",
            party = "party",
            raid = "raid",
            instance = "instance",
            game = "game",
        }, client.addon.channels)
        assert.are.same({ smart = true, party = true, raid = true, instance = true }, client.addon.callouts)
        assert.are.same({ solo = "solo", group = "group", instance = "instance" }, client.addon.places)
        assert.are.same(
            { self = "self", other = "other", friend = "friend", enemy = "enemy", duel = "duel" },
            client.addon.castOn
        )
    end)

    it("runs a module unless it says otherwise", function()
        local client = withModule()
        assert.is_true(client.addon:GetModule("Test"):IsEnabled())
        client = withModule(true)
        assert.is_false(client.addon:GetModule("Test"):IsEnabled())
    end)

    it("switches a module on and off and keeps the switch", function()
        local client = withModule(true)
        client.addon:SetModuleOn("Test", true)
        assert.is_true(client.addon:GetModule("Test"):IsEnabled())
        client:logout()
        local saved = Saved()
        client = withModule(true, { saved = saved })
        assert.is_true(client.addon:GetModule("Test"):IsEnabled())
        client.addon:SetModuleOn("Test", false)
        assert.is_false(client.addon:GetModule("Test"):IsEnabled())
    end)

    it("hands a command word to whoever added it, the rest of the line with it", function()
        local client = withModule()
        local heard
        client.addon:AddCommand("demo", "show things", function(rest)
            heard = rest
        end)
        client:slash("DEMO  one two ")
        assert.are.equal("one two", heard)
    end)

    it("lists its commands for anything else", function()
        local client = withModule()
        client.addon:AddCommand("demo", "show things", function() end)
        client:slash("")
        assert.is_true(client:printedContains("/battlecry demo - show things"))
        assert.is_true(client:printedContains("/battlecry list - "))
        client.printed = {}
        client:slash("nonsense")
        assert.is_true(client:printedContains("/battlecry demo - show things"))
    end)

    it("takes an alias of a command, left out of the list", function()
        local client = withModule()
        local heard
        client.addon:AddCommand("demo", "show things", function(rest)
            heard = rest
        end)
        client.addon:AddCommandAlias("dm", "demo")
        client:slash("dm one")
        assert.are.equal("one", heard)
        client:slash("")
        assert.is_false(client:printedContains("/battlecry dm"))
    end)
end)
