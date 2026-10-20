-- The options: BattleCry's page in the game's settings window (the general settings, a talent tree
-- choice per spec, OAP Debug), its Profiles page, and /battlecry options.

---The options table as AceConfig would get it now.
---@param client table
---@return table
local function optionsOf(client)
    return client.addon:GetOptionsTable()
end

---The sorted keys of a table.
---@param tbl table
---@return string[]
local function keys(tbl)
    local list = {}
    for key in pairs(tbl) do
        list[#list + 1] = key
    end
    table.sort(list)
    return list
end

describe("the options", function()
    local client, sayings

    before_each(function()
        client = NewClient():login()
        sayings = client.addon:GetModule("Sayings")
    end)

    it("pass AceConfig's validation, as AceConfig gets them", function()
        local registered = LibStub("AceConfigRegistry-3.0"):GetOptionsTable("BattleCry", "dialog", "BattleCry-1.0")
        LibStub("AceConfigRegistry-3.0"):ValidateOptionsTable(registered, "BattleCry")
        assert.are.same({}, client.errors)
    end)

    describe("general page", function()
        local function general()
            return optionsOf(client).args.general.args
        end

        it("switches the roleplay lines and quiet while resting", function()
            assert.is_true(general().roleplay.get())
            general().roleplay.set({}, false)
            assert.is_false(sayings.db.profile.roleplay)
            assert.is_true(general().quietResting.get())
            general().quietResting.set({}, false)
            assert.is_false(sayings.db.profile.quietResting)
        end)

        it("sets the global cooldown", function()
            local option = general().globalCooldown
            assert.are.equal("range", option.type)
            assert.are.equal(20, option.get())
            option.set({}, 45)
            assert.are.equal(45, sayings.db.profile.globalCooldown)
        end)

        it("chooses each spec's talent tree: auto, the points, or one of the class's trees", function()
            local spec1, spec2 = general().trees.args.spec1, general().trees.args.spec2
            assert.are.same(
                { "auto", "holy", "points", "protection", "retribution" },
                keys(spec1.values()),
                "the paladin's trees"
            )
            assert.are.equal("auto", spec1.get())
            spec1.set({}, "retribution")
            assert.are.equal(3, sayings.db.char.trees[1])
            assert.are.equal("retribution", spec1.get())
            spec2.set({}, "points")
            assert.are.equal("points", sayings.db.char.trees[2])
            assert.are.equal("points", spec2.get())
            spec1.set({}, "auto")
            assert.is_nil(sayings.db.char.trees[1])
            assert.are.same(
                { "auto", "points", "holy", "protection", "retribution" },
                spec1.sorting(),
                "auto and points first, then the client's tree order"
            )
        end)

        it("hide the tree choice for a class without known trees", function()
            client = NewClient({ class = "WARRIOR" }):login()
            assert.is_true(optionsOf(client).args.general.args.trees.hidden())
        end)

        it("sets how much goes to OAP Debug", function()
            local level = general().debug.args.level
            assert.are.same({ "detailed", "errors", "metrics", "normal" }, keys(level.values))
            assert.are.equal("metrics", level.get())
            level.set({}, "errors")
            assert.are.equal("errors", client.addon.db.profile.oapDebug)
            assert.is_truthy(level.desc():find("Not installed"), "says when OAP Debug is missing")
        end)
    end)

    describe("Profiles page", function()
        it("lists every entry of AceDBOptions' own page, and nothing other addons add", function()
            local shared = LibStub("AceDBOptions-3.0"):GetOptionsTable(client.addon.db)
            local own = keys(shared.args)
            shared.args.someoneElses = { type = "execute", name = "Not ours", func = function() end }
            assert.are.same(own, keys(optionsOf(client).args.profiles.args))
        end)
    end)

    describe("in the settings window", function()
        it("has BattleCry's page with its pages under it", function()
            assert.are.same({ "BattleCry", "Profiles" }, client.pageNames)
        end)

        it("puts a module's own pages under it in their order", function()
            client = NewClient({
                modules = function(addon)
                    local module = addon:NewModule("Pages")
                    function module:AddOptions(root)
                        root.args.second = { type = "group", name = "Second", order = 20, args = {} }
                        root.args.first = { type = "group", name = "First", order = 10, args = {} }
                    end
                end,
            }):login()
            assert.are.same({ "BattleCry", "First", "Second", "Profiles" }, client.pageNames)
        end)

        it("opens with /battlecry options", function()
            client:slash("options")
            assert.are.same({ client.addon.optionsCategoryID }, client.opened)
        end)
    end)
end)
