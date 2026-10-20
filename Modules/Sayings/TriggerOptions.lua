local _, ns = ...

-- The Triggers page: the class's set as the profile keeps it, a page per trigger in the set's
-- order. On it the trigger's switch, chance and cooldown, and a box per line with its text,
-- channel, places and conditions. Above them a box to add any spell by name or ID, and a button
-- that puts the class's defaults back. Every change goes straight into the profile's set.
--
-- AceConfig asks for the whole options table again after each change, so the pages are built
-- from the set as it is then: a removed line or trigger is simply gone from the next table.

---@type BattleCry
local BC = ns.BC
local L = BC.L
local D = ns.data
local C, P, R, ON = BC.channels, BC.places, BC.roles, BC.castOn

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local CHANNELS = {
    [C.say] = L.CHANNEL_SAY,
    [C.yell] = L.CHANNEL_YELL,
    [C.emote] = L.CHANNEL_EMOTE,
    [C.smart] = L.CHANNEL_SMART,
    [C.party] = L.CHANNEL_PARTY,
    [C.raid] = L.CHANNEL_RAID,
    [C.instance] = L.CHANNEL_INSTANCE,
}
local CHANNEL_ORDER = { C.say, C.yell, C.emote, C.smart, C.party, C.raid, C.instance }
-- Ticks (multiselect) come in the order of their text; AceConfig sorts them itself.
local PLACES = { [P.solo] = L.PLACE_SOLO, [P.group] = L.PLACE_GROUP, [P.instance] = L.PLACE_INSTANCE }
local ROLES = { [R.tank] = L.ROLE_TANK, [R.healer] = L.ROLE_HEALER, [R.damager] = L.ROLE_DAMAGER }
-- "Cast on": anyone is no condition.
local ANY = "any"
local CAST_ON = { [ANY] = L.ON_ANY, [ON.self] = L.ON_SELF, [ON.other] = L.ON_OTHER }
local CAST_ON_ORDER = { ANY, ON.self, ON.other }

---@return BattleCryTrigger[]
local function Triggers()
    return M:ClassSet().triggers
end

---The position of `value` in `list`, nil when it is not there.
---@param list GameValue[]
---@param value GameValue
---@return number?
local function IndexOf(list, value)
    for index, item in ipairs(list) do
        if item == value then return index end
    end
end

---Takes `item` out of `list`; nothing when it is gone already (a button of a page not yet rebuilt).
---@param list GameValue[]
---@param item GameValue
local function Remove(list, item)
    local index = IndexOf(list, item)
    if index then table.remove(list, index) end
end

---The spell the player typed, by ID or name: its ID and the client's name for it.
---@param text string
---@return number? spellID
---@return string? name
local function SpellOf(text)
    text = strtrim(text)
    local spellID = C_Spell.GetSpellIDForSpellIdentifier(tonumber(text) or text)
    if spellID then return spellID, C_Spell.GetSpellName(spellID) end
end

---The set's trigger of a spell with this name, whatever its case.
---@param name string
---@return BattleCryTrigger?
local function TriggerNamed(name)
    for _, trigger in ipairs(Triggers()) do
        if M.TriggerName(trigger):lower() == name:lower() then return trigger end
    end
end

---The spell IDs in a comma-separated list.
---@param text string
---@return number[]
local function ParseIDs(text)
    ---@type number[]
    local ids = {}
    for part in text:gmatch("[^,]+") do
        local id = tonumber(strtrim(part))
        if id then ids[#ids + 1] = id end
    end
    return ids
end

---A line's conditions, made when it has none.
---@param line BattleCryLine
---@return BattleCryConditions
local function Conditions(line)
    if not line.conditions then
        line.conditions = {} --[[@as BattleCryConditions]]
    end
    return line.conditions --[[@as BattleCryConditions]]
end

---Drops the kinds of conditions left empty, and the conditions when none is left.
---@param line BattleCryLine
local function Tidy(line)
    local conditions = line.conditions --[[@as table<string, table>?]]
    if not conditions then return end
    for kind, list in pairs(conditions) do
        if #list == 0 then conditions[kind] = nil end
    end
    if next(conditions) == nil then line.conditions = nil end
end

---Whether a line's conditions of this kind hold `value`.
---@param line BattleCryLine
---@param kind string
---@param value GameValue
---@return boolean
local function HasCondition(line, kind, value)
    local list = line.conditions and (line.conditions --[[@as table<string, table>]])[kind]
    return list ~= nil and IndexOf(list, value) ~= nil
end

---Adds `value` to or removes it from a line's conditions of this kind.
---@param line BattleCryLine
---@param kind string
---@param value GameValue
---@param on boolean
local function SetCondition(line, kind, value, on)
    local conditions = Conditions(line) --[[@as table<string, table>]]
    local list = conditions[kind] or {}
    conditions[kind] = list
    local index = IndexOf(list, value)
    if index then table.remove(list, index) end
    if on then list[#list + 1] = value end
    Tidy(line)
end

---A box for a list of spell IDs (the spell or aura condition): typed separated by commas, with the
---spells' names as its tooltip.
---@param line BattleCryLine
---@param kind "spell"|"aura"
---@param name string
---@param desc string
---@param order number
---@return AceConfig.OptionsTable
local function IDList(line, kind, name, desc, order)
    ---@return number[]
    local function list()
        return line.conditions and line.conditions[kind] or {}
    end
    return {
        type = "input",
        name = name,
        order = order,
        desc = function()
            ---@type string[]
            local names = {}
            for _, id in ipairs(list()) do
                names[#names + 1] = C_Spell.GetSpellName(id) or tostring(id)
            end
            return #names > 0 and table.concat(names, ", ") or desc
        end,
        get = function()
            return table.concat(list(), ", ")
        end,
        ---@param _ table AceConfig's info about the option
        ---@param text string
        ---@return string|true
        validate = function(_, text)
            for part in text:gmatch("[^,]+") do
                local word = strtrim(part)
                if word ~= "" and not tonumber(word) then return L.NOT_SPELL_ID:format(word) end
            end
            return true
        end,
        ---@param _ table AceConfig's info about the option
        ---@param text string
        set = function(_, text)
            local ids = ParseIDs(text)
            Conditions(line)[kind] = ids
            Tidy(line)
        end,
    }
end

---A box of ticks for one kind of condition: tree, role.
---@param line BattleCryLine
---@param kind "tree"|"role"
---@param valueOf fun(key: string): GameValue what a tick's key stands for in the conditions
---@return fun(info: table, key: string): boolean get
---@return fun(info: table, key: string, on: boolean) set
local function Ticks(line, kind, valueOf)
    ---@param _ table AceConfig's info about the option
    ---@param key string
    ---@return boolean
    local function get(_, key)
        return HasCondition(line, kind, valueOf(key))
    end
    ---@param _ table AceConfig's info about the option
    ---@param key string
    ---@param on boolean
    local function set(_, key, on)
        SetCondition(line, kind, valueOf(key), on)
    end
    return get, set
end

---The class's talent trees by lower-case name, and those names as the dropdown shows them.
---@return table<string, number> trees
---@return table<string, string> names
local function TreeNames()
    local trees = BC.classTrees[M.PlayerClass()] or {}
    ---@type table<string, string>
    local names = {}
    for name in pairs(trees) do
        names[name] = name:sub(1, 1):upper() .. name:sub(2)
    end
    return trees, names
end

---The box of one line.
---@param trigger BattleCryTrigger
---@param line BattleCryLine
---@param index number
---@return AceConfig.OptionsTable
local function LineBox(trigger, line, index)
    local trees, treeNames = TreeNames()
    ---A tree tick's key is the tree's name; the condition holds its index.
    ---@param key string
    ---@return number
    local function TreeIndex(key)
        return trees[key]
    end
    ---A role tick's key is the role itself.
    ---@param key string
    ---@return string
    local function Role(key)
        return key
    end
    local treeGet, treeSet = Ticks(line, "tree", TreeIndex)
    local roleGet, roleSet = Ticks(line, "role", Role)
    return {
        type = "group",
        inline = true,
        name = L.LINE:format(index),
        order = 10 + index,
        args = {
            text = {
                type = "input",
                name = L.TEXT,
                desc = L.TEXT_DESC,
                width = "full",
                order = 1,
                get = function()
                    return line.text
                end,
                ---@param _ table AceConfig's info about the option
                ---@param text string
                set = function(_, text)
                    line.text = text
                end,
            },
            channel = {
                type = "select",
                name = L.CHANNEL,
                desc = L.CHANNEL_DESC,
                order = 2,
                values = CHANNELS,
                sorting = CHANNEL_ORDER,
                get = function()
                    return line.channel
                end,
                ---@param _ table AceConfig's info about the option
                ---@param channel BattleCryChannel
                set = function(_, channel)
                    line.channel = channel
                end,
            },
            where = {
                type = "multiselect",
                name = L.WHERE,
                order = 3,
                values = PLACES,
                ---@param _ table AceConfig's info about the option
                ---@param place BattleCryPlace
                ---@return boolean
                get = function(_, place)
                    return line.where[place] == true
                end,
                ---@param _ table AceConfig's info about the option
                ---@param place BattleCryPlace
                ---@param on boolean
                set = function(_, place, on)
                    line.where[place] = on or nil
                end,
            },
            tree = {
                type = "multiselect",
                name = L.CONDITION_TREE,
                desc = L.CONDITION_TREE_DESC,
                order = 4,
                values = treeNames,
                hidden = next(trees) == nil,
                get = treeGet,
                set = treeSet,
            },
            role = {
                type = "multiselect",
                name = L.CONDITION_ROLE,
                desc = L.CONDITION_ROLE_DESC,
                order = 5,
                values = ROLES,
                get = roleGet,
                set = roleSet,
            },
            on = {
                type = "select",
                name = L.CONDITION_ON,
                order = 6,
                values = CAST_ON,
                sorting = CAST_ON_ORDER,
                get = function()
                    return line.conditions and line.conditions.on and line.conditions.on[1] or ANY
                end,
                ---@param _ table AceConfig's info about the option
                ---@param value string
                set = function(_, value)
                    Conditions(line).on = value ~= ANY and { value } or nil
                    Tidy(line)
                end,
            },
            spell = IDList(line, "spell", L.CONDITION_SPELL, L.CONDITION_SPELL_DESC, 7),
            aura = IDList(line, "aura", L.CONDITION_AURA, L.CONDITION_AURA_DESC, 8),
            test = {
                type = "execute",
                name = L.TEST,
                desc = L.TEST_DESC,
                order = 9,
                func = function()
                    M:TestLine(line)
                end,
            },
            remove = {
                type = "execute",
                name = L.REMOVE_LINE,
                order = 10,
                func = function()
                    Remove(trigger.lines, line)
                end,
            },
        },
    }
end

---The page of one trigger.
---@param trigger BattleCryTrigger
---@param index number its place in the set
---@return AceConfig.OptionsTable
local function TriggerPage(trigger, index)
    ---@type table<string, AceConfig.OptionsTable>
    local args = {
        on = {
            type = "toggle",
            name = L.TRIGGER_ON,
            order = 1,
            get = function()
                return not trigger.off
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                trigger.off = not on or nil
            end,
        },
        chance = {
            type = "range",
            name = L.CHANCE,
            desc = L.CHANCE_DESC,
            order = 2,
            min = 0,
            max = 100,
            step = 1,
            get = function()
                return trigger.chance
            end,
            ---@param _ table AceConfig's info about the option
            ---@param value number
            set = function(_, value)
                trigger.chance = value
            end,
        },
        cooldown = {
            type = "range",
            name = L.COOLDOWN,
            desc = L.COOLDOWN_DESC,
            order = 3,
            min = 0,
            max = 3600,
            softMax = 600,
            step = 1,
            get = function()
                return trigger.cooldown
            end,
            ---@param _ table AceConfig's info about the option
            ---@param value number
            set = function(_, value)
                trigger.cooldown = value
            end,
        },
        addLine = {
            type = "execute",
            name = L.ADD_LINE,
            order = 4,
            func = function()
                trigger.lines[#trigger.lines + 1] =
                    { text = "", channel = C.say, where = { solo = true, group = true } }
            end,
        },
        remove = {
            type = "execute",
            name = L.REMOVE_TRIGGER,
            order = 5,
            confirm = true,
            confirmText = L.REMOVE_TRIGGER_CONFIRM,
            func = function()
                Remove(Triggers(), trigger)
                M:Rebuild()
            end,
        },
    }
    for lineIndex, line in ipairs(trigger.lines) do
        args["l" .. lineIndex] = LineBox(trigger, line, lineIndex)
    end
    return {
        type = "group",
        name = M.TriggerName(trigger),
        -- A file ID: AceConfigDialog hands it to the tree's SetTexture, which takes one.
        icon = C_Spell.GetSpellTexture(trigger.spell) --[[@as string]],
        order = index,
        args = args,
    }
end

---The Triggers page, with a page per trigger under it.
---@return AceConfig.OptionsTable
function M.TriggerOptions()
    ---@type table<string, AceConfig.OptionsTable>
    local args = {
        desc = { type = "description", name = L.TRIGGERS_DESC, order = 0 },
        add = {
            type = "input",
            name = L.ADD_SPELL,
            desc = L.ADD_SPELL_DESC,
            order = 0.1,
            get = function()
                return ""
            end,
            ---@param _ table AceConfig's info about the option
            ---@param text string
            ---@return string|true
            validate = function(_, text)
                local spellID, name = SpellOf(text)
                if not spellID then return L.ADD_UNKNOWN:format(strtrim(text)) end
                if
                    TriggerNamed(name --[[@as string]])
                then
                    return L.ADD_THERE:format(name)
                end
                return true
            end,
            ---@param _ table AceConfig's info about the option
            ---@param text string
            set = function(_, text)
                local spellID, name = SpellOf(text)
                local triggers = Triggers()
                triggers[#triggers + 1] = {
                    spell = spellID --[[@as number]],
                    name = name --[[@as string]],
                    chance = D.SOMETIMES,
                    cooldown = D.SOMETIMES_CD,
                    lines = {},
                }
                M:Rebuild()
            end,
        },
        restore = {
            type = "execute",
            name = L.RESTORE,
            order = 0.2,
            confirm = true,
            confirmText = L.RESTORE_CONFIRM,
            func = function()
                M:Reset()
            end,
        },
    }
    for index, trigger in ipairs(Triggers()) do
        args["t" .. index] = TriggerPage(trigger, index)
    end
    return { type = "group", name = L.TRIGGERS, order = 10, childGroups = "tree", args = args }
end
