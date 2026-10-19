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
        client.addon:AddCommand("test", "test things", function(rest)
            heard = rest
        end)
        client:slash("TEST  one two ")
        assert.are.equal("one two", heard)
    end)

    it("lists its commands for anything else", function()
        local client = withModule()
        client.addon:AddCommand("test", "test things", function() end)
        client:slash("")
        assert.is_true(client:printedContains("/battlecry test - test things"))
        client.printed = {}
        client:slash("nonsense")
        assert.is_true(client:printedContains("/battlecry test - test things"))
    end)

    it("says so when it has no commands", function()
        local client = NewClient():login()
        client:slash("")
        assert.is_true(client:printedContains("No commands yet."))
    end)
end)
