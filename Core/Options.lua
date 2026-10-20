local addonName, ns = ...

-- The options, in the game's own AddOns settings tab: a "BattleCry" page with the general settings,
-- the modules' own pages under it, and Profiles last. A module adds to them with AddOptions(root):
-- its entries on the general page (root.args.general.args), its own pages next to Profiles
-- (root.args).
--
-- The whole table is built by GetOptionsTable every time AceConfig asks for it, so what changed
-- elsewhere (a profile change, a slash command) is what the next page shows.

---@type BattleCry
local BC = ns.BC
local L = BC.L

-- The entries of AceDBOptions' own Profiles page. AceDBOptions hands every addon the same args
-- table, and other addons write into it (RestedXP Guides adds its own buttons), so taking it as
-- it is would put their buttons on BattleCry's page. tests/options_spec.lua checks the list still
-- matches the AceDBOptions version in Libs/.
local PROFILE_OPTIONS = {
    "desc",
    "descreset",
    "reset",
    "current",
    "choosedesc",
    "new",
    "choose",
    "copydesc",
    "copyfrom",
    "deldesc",
    "delete",
}

---The Profiles page: AceDBOptions' group for BattleCryDB with a copy of only its own entries.
---@return AceConfig.OptionsTable
local function ProfileOptions()
    local shared = LibStub("AceDBOptions-3.0"):GetOptionsTable(BC.db)
    -- GetOptionsTable always sets args.
    local sharedArgs = shared.args --[[@as table<string, AceConfig.OptionsTable>]]
    ---@type table<string, AceConfig.OptionsTable>
    local args = {}
    for _, key in ipairs(PROFILE_OPTIONS) do
        args[key] = sharedArgs[key]
    end
    return {
        type = "group",
        name = shared.name,
        desc = shared.desc,
        handler = shared.handler,
        order = 100,
        args = args,
    }
end

---How much goes to OAP Debug, as a box at the bottom of the general page.
---@return AceConfig.OptionsTable
local function DebugOptions()
    return {
        type = "group",
        inline = true,
        name = L.DEBUG,
        order = 100,
        args = {
            level = {
                type = "select",
                name = L.DEBUG_LEVEL,
                desc = function()
                    return BC.HasOAPDebug() and L.DEBUG_DESC or L.DEBUG_DESC .. " " .. L.DEBUG_MISSING
                end,
                order = 1,
                values = {
                    errors = L.DEBUG_ERRORS,
                    normal = L.DEBUG_NORMAL,
                    metrics = L.DEBUG_METRICS,
                    detailed = L.DEBUG_DETAILED,
                },
                get = function()
                    return BC.db.profile.oapDebug --[[@as string]]
                end,
                ---@param _ table AceConfig's info about the option
                ---@param value string
                set = function(_, value)
                    BC:SetDebugLevel(value)
                end,
            },
        },
    }
end

---@return AceConfig.OptionsTable
function BC:GetOptionsTable()
    local options = {
        type = "group",
        name = addonName,
        args = {
            general = {
                type = "group",
                name = addonName,
                order = 1,
                args = { debug = DebugOptions() },
            },
            profiles = ProfileOptions(),
        },
    }
    for _, module in pairs(self.modules) do
        if module.AddOptions then module:AddOptions(options) end
    end
    return options
end

-- The settings window's ID of BattleCry's page, for Settings.OpenToCategory.
---@type string|number
BC.optionsCategoryID = nil

---Registers the options with AceConfig and adds the pages to the settings window: the general page
---as BattleCry's own, every other page under it in its order.
function BC:SetupOptions()
    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName, function()
        return self:GetOptionsTable()
    end)
    local dialog = LibStub("AceConfigDialog-3.0")
    -- AddToBlizOptions returns the page's frame and the ID Settings.OpenToCategory takes.
    ---@type table, string|number
    local _, categoryID = dialog:AddToBlizOptions(addonName, addonName, nil, "general")
    self.optionsCategoryID = categoryID
    -- Every page here has a string name and an order.
    local args = self:GetOptionsTable().args --[[@as table<string, {name: string, order: number}>]]
    ---@type string[]
    local pages = {}
    for key in pairs(args) do
        if key ~= "general" then pages[#pages + 1] = key end
    end
    ---By the page's order.
    ---@param a string
    ---@param b string
    ---@return boolean
    local function ByOrder(a, b)
        return args[a].order < args[b].order
    end
    table.sort(pages, ByOrder)
    for _, key in ipairs(pages) do
        dialog:AddToBlizOptions(addonName, args[key].name, addonName, key)
    end
end

---Opens the settings window on BattleCry's page.
function BC:OpenOptions()
    Settings.OpenToCategory(self.optionsCategoryID)
end

BC:AddCommand("options", L.HELP_OPTIONS, function()
    BC:OpenOptions()
end)
