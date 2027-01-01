local _, ns = ...

-- The sayings' settings on BattleCry's general page: roleplay on or off, quiet while resting, the
-- global cooldown, and per spec of a dual spec how its talent tree is decided. The Triggers page
-- comes from TriggerOptions.lua, the Quiet spells tab from Quiet.lua, the Export / Import tab from
-- Share.lua.

---@type BattleCry
local BC = ns.BC
local L = BC.L

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local AUTO, POINTS = "auto", "points"

---The class's talent trees by lower-case name, nil for a class without known trees.
---@return table<string, number>?
local function Trees()
    return BC.classTrees[M.PlayerClass()]
end

---The dropdown's entries: automatic, most points, then every tree by name.
---@return table<string, string>
local function TreeValues()
    ---@type table<string, string>
    local values = { [AUTO] = L.TREE_AUTO, [POINTS] = L.TREE_POINTS }
    for name in pairs(Trees() or {}) do
        values[name] = M.TreeTitle(name)
    end
    return values
end

---The dropdown's order: automatic, most points, then the trees in the client's order.
---@return string[]
local function TreeSorting()
    local trees = Trees() or {}
    ---@type string[]
    local names = {}
    for name in pairs(trees) do
        names[#names + 1] = name
    end
    ---In the client's tree order.
    ---@param a string
    ---@param b string
    ---@return boolean
    local function ByIndex(a, b)
        return trees[a] < trees[b]
    end
    table.sort(names, ByIndex)
    table.insert(names, 1, POINTS)
    table.insert(names, 1, AUTO)
    return names
end

---The dropdown for one spec of a dual spec: what db.char.trees[group] holds, by dropdown key.
---@param group number 1 or 2
---@return AceConfig.OptionsTable
local function SpecTree(group)
    return {
        type = "select",
        name = L.TREE_SPEC:format(group),
        desc = L.TREE_AUTO_DESC,
        order = group,
        values = TreeValues,
        sorting = TreeSorting,
        get = function()
            local tree = M.db.char.trees[group] --[[@as number|string|nil]]
            if tree == nil then return AUTO end
            if tree == POINTS then return POINTS end
            for name, index in pairs(Trees() or {}) do
                if index == tree then return name end
            end
        end,
        ---@param _ table AceConfig's info about the option
        ---@param value string
        set = function(_, value)
            if value == AUTO then
                M.db.char.trees[group] = nil
            elseif value == POINTS then
                M.db.char.trees[group] = POINTS
            else
                M.db.char.trees[group] = (Trees() or {})[value]
            end
        end,
    }
end

---A getter and setter for one of the profile's settings.
---@param key string
---@return fun(): GameValue get
---@return fun(info: table, value: GameValue) set
local function Setting(key)
    ---@return GameValue
    local function get()
        return M.db.profile[key] --[[@as GameValue]]
    end
    ---@param _ table AceConfig's info about the option
    ---@param value GameValue
    local function set(_, value)
        M.db.profile[key] = value
    end
    return get, set
end

---Adds the sayings' settings to BattleCry's general page, and the Triggers, Quiet spells and Export /
---Import tabs.
---@param root AceConfig.OptionsTable
function M:AddOptions(root)
    -- GetOptionsTable always makes the general page with its args.
    local pages = root.args --[[@as table<string, AceConfig.OptionsTable>]]
    pages.triggers = M.TriggerOptions()
    pages.quiet = M.QuietOptions()
    pages.share = M.ShareOptions()
    local args = pages.general.args --[[@as table<string, AceConfig.OptionsTable>]]
    args.intro = { type = "description", name = L.GENERAL_DESC, order = 0 }
    args.roleplay = {
        type = "toggle",
        name = L.ROLEPLAY,
        desc = L.ROLEPLAY_DESC,
        order = 1,
        get = function()
            return M.db.profile.roleplay --[[@as boolean]]
        end,
        ---@param _ table AceConfig's info about the option
        ---@param on boolean
        set = function(_, on)
            M:SetRoleplay(on)
        end,
    }
    local get, set = Setting("quietResting")
    args.quietResting = {
        type = "toggle",
        name = L.QUIET_RESTING,
        desc = L.QUIET_RESTING_DESC,
        order = 2,
        get = get,
        set = set,
    }
    get, set = Setting("accent")
    args.accent = {
        type = "toggle",
        name = L.ACCENT,
        desc = L.ACCENT_DESC,
        order = 2.5,
        get = get,
        set = set,
    }
    for i, tag in ipairs(BC.lineTagOrder) do
        local name = "TAG_" .. tag:upper()
        args["tag_" .. tag] = {
            type = "toggle",
            name = L[name],
            desc = L[name .. "_DESC"],
            order = 2.7 + i / 100,
            get = function()
                return M.db.profile.tags[tag] ~= false
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                M.db.profile.tags[tag] = on
            end,
        }
    end
    args.pronouns = {
        type = "select",
        name = L.PRONOUNS,
        desc = L.PRONOUNS_DESC,
        order = 2.6,
        values = { auto = L.PRONOUNS_AUTO, he = L.PRONOUNS_HE, she = L.PRONOUNS_SHE, they = L.PRONOUNS_THEY },
        sorting = { "auto", "he", "she", "they" },
        get = function()
            return M.db.char.pronouns or "auto"
        end,
        ---@param _ table AceConfig's info about the option
        ---@param value string
        set = function(_, value)
            M.db.char.pronouns = value ~= "auto" and value or nil
        end,
    }
    get, set = Setting("globalCooldown")
    args.globalCooldown = {
        type = "range",
        name = L.GLOBAL_COOLDOWN,
        desc = L.GLOBAL_COOLDOWN_DESC,
        order = 3,
        min = 0,
        max = 300,
        softMax = 120,
        step = 1,
        get = get,
        set = set,
    }
    args.trees = {
        type = "group",
        inline = true,
        name = L.TREES,
        order = 10,
        hidden = function()
            return Trees() == nil
        end,
        args = {
            desc = { type = "description", name = L.TREES_DESC, order = 0 },
            spec1 = SpecTree(1),
            spec2 = SpecTree(2),
        },
    }
end
