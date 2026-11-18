local _, ns = ...

-- The Triggers page: the class's set as the profile keeps it, a page per trigger in the set's
-- order. On it the trigger's switch, chance and cooldown, and a box per line with its text,
-- channel, places and conditions. Above them a box to add any spell by name or ID, a button that
-- puts the class's defaults back, and one to export them all; each trigger's page exports that one
-- (Share.lua). Every change goes straight into the profile's set.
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
    [C.game] = L.CHANNEL_GAME,
    [C.smart] = L.CHANNEL_SMART,
    [C.party] = L.CHANNEL_PARTY,
    [C.raid] = L.CHANNEL_RAID,
    [C.instance] = L.CHANNEL_INSTANCE,
}
local CHANNEL_ORDER = { C.say, C.yell, C.emote, C.game, C.smart, C.party, C.raid, C.instance }
-- The lines shown open, with all their settings; any other is folded to its summary. Kept while
-- the game runs. Weak keys: a removed line or replaced set goes.
---@type table<BattleCryLine, true>
local open = setmetatable({}, { __mode = "k" })
local SHOWN_FOLDED = { summary = true }
-- Before a summary: plus while folded, minus while open. Blizzard's own button art, since the
-- game's font has no arrows.
local ICON_FOLDED = "|TInterface\\Buttons\\UI-PlusButton-Up:14|t"
local ICON_OPEN = "|TInterface\\Buttons\\UI-MinusButton-Up:14|t"
-- A summary's channel in the colour the player's chat gives it (ChatTypeInfo, which follows their
-- chat colour settings): say, yell and emote for roleplay, the group's chats for callouts (smart
-- as party).
local CHAT_TYPES = {
    [C.say] = "SAY",
    [C.yell] = "YELL",
    [C.emote] = "EMOTE",
    [C.game] = "TEXT_EMOTE",
    [C.smart] = "PARTY",
    [C.party] = "PARTY",
    [C.raid] = "RAID",
    [C.instance] = "INSTANCE_CHAT",
}

---The chat's colour of a channel, as a hex string; white for a chat type the client lacks.
---@param channel BattleCryChannel
---@return string
local function ChannelColor(channel)
    local info = ChatTypeInfo[CHAT_TYPES[channel]]
    if not info then return "ffffff" end
    return ("%02x%02x%02x"):format(info.r * 255 + 0.5, info.g * 255 + 0.5, info.b * 255 + 0.5)
end
-- A role condition's icon, as Blizzard's unit frames show a group role.
local ROLE_ATLAS =
    { [R.tank] = "roleicon-tiny-tank", [R.healer] = "roleicon-tiny-healer", [R.damager] = "roleicon-tiny-dps" }
local ICON_SIZE = 14

-- The ticks of a row, in their order: { key, text }.
local PLACES = { { P.solo, L.PLACE_SOLO }, { P.group, L.PLACE_GROUP }, { P.instance, L.PLACE_INSTANCE } }
local ROLES = { { R.tank, L.ROLE_TANK }, { R.healer, L.ROLE_HEALER }, { R.damager, L.ROLE_DAMAGER } }
-- AceConfig's widths are multiples of a normal control's 170 pixels. A tick or label is made as wide
-- as its text needs, about this many pixels a character plus the box, but never narrower than MIN.
local WIDTH_UNIT, PX_PER_CHAR, TICK_BOX, MIN_WIDTH = 170, 8, 36, 0.3
-- "Cast on": anyone is no condition.
local ANY = "any"
local CAST_ON = {
    [ANY] = L.ON_ANY,
    [ON.self] = L.ON_SELF,
    [ON.other] = L.ON_OTHER,
    [ON.friend] = L.ON_FRIEND,
    [ON.enemy] = L.ON_ENEMY,
    [ON.duel] = L.ON_DUEL,
}
local CAST_ON_ORDER = { ANY, ON.self, ON.other, ON.friend, ON.enemy, ON.duel }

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

---What the player typed, trimmed; of a link, the name between its brackets.
---@param text string
---@return string
local function Plain(text)
    return strtrim(text:match("|h%[(.-)%]|h") or text)
end

---The spell the player typed, by ID or name: its ID and the client's name for it. The client finds
---a name only for a spell the player knows; one not learned yet (or an item's, as the Hearthstone)
---is looked up by name in the class's own set.
---@param text string
---@return number? spellID
---@return string? name
local function SpellOf(text)
    -- A link: shift-clicked from the spellbook, or an item dragged in (AceGUI's edit box puts its
    -- link in). An item stands for the spell it casts, as the Hearthstone.
    local linkedSpell = text:match("|Hspell:(%d+)")
    if linkedSpell then return SpellOf(linkedSpell) end
    local linkedItem = text:match("|Hitem:(%d+)")
    if linkedItem then
        local _, itemSpell = C_Item.GetItemSpell(tonumber(linkedItem) --[[@as number]])
        if itemSpell then return SpellOf(tostring(itemSpell)) end
    end
    text = Plain(text)
    local spellID = C_Spell.GetSpellIDForSpellIdentifier(tonumber(text) or text)
    if not spellID then
        for _, trigger in ipairs(M.Defaults().triggers) do
            if not trigger.event and trigger.name:lower() == text:lower() then spellID = trigger.spell end
        end
    end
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

---The width of a tick or label with this text, in AceConfig's units.
---@param text string
---@return number
local function Fit(text)
    return math.max(MIN_WIDTH, (#text * PX_PER_CHAR + TICK_BOX) / WIDTH_UNIT)
end

---A row of ticks: a short label, then one tick per entry, each as wide as its text, then the end of
---the row. Added to `args` as <name>, <name>_<key> for each tick and <name>_end, from `order` on.
---@param args table<string, AceConfig.OptionsTable>
---@param name string
---@param label string
---@param desc string? the ticks' tooltip
---@param order number
---@param entries { [1]: string, [2]: string }[] key and text of each tick, in order
---@param get fun(key: string): boolean
---@param set fun(key: string, on: boolean)
local function Row(args, name, label, desc, order, entries, get, set)
    args[name] = { type = "description", name = label, fontSize = "medium", width = Fit(label), order = order }
    for i, entry in ipairs(entries) do
        local key, text = entry[1], entry[2]
        args[name .. "_" .. key] = {
            type = "toggle",
            name = text,
            desc = desc,
            width = Fit(text),
            order = order + i / 10,
            get = function()
                return get(key)
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                set(key, on)
            end,
        }
    end
    args[name .. "_end"] = { type = "description", name = "", width = "full", order = order + 0.99 }
end

---The class's talent trees as row entries, in the client's order, and the index of each by name.
---@return { [1]: string, [2]: string }[] entries
---@return table<string, number> trees
local function TreeEntries()
    local trees = BC.classTrees[M.PlayerClass()] or {}
    ---@type { [1]: string, [2]: string }[]
    local entries = {}
    for name, treeIndex in pairs(trees) do
        entries[treeIndex] = { name, M.TreeTitle(name) }
    end
    return entries, trees
end

-- A line's kind on its box: ordinary, then BC.lineTagOrder.
local TagValues = { none = L.TAG_NONE }
local TagSorting = { "none" }
for _, tag in ipairs(BC.lineTagOrder) do
    TagValues[tag] = L["TAG_" .. tag:upper()]
    TagSorting[#TagSorting + 1] = tag
end

---The kinds of pet the player's class has, as row entries: its BC.petFamilies name and its title.
---Empty for a class without pets.
---@return { [1]: string, [2]: string }[]
local function PetEntries()
    ---@type { [1]: string, [2]: string }[]
    local entries = {}
    for i, family in ipairs(BC.classPetFamilies[M.PlayerClass()] or {}) do
        entries[i] = { family, L["PET_" .. family:upper()] }
    end
    return entries
end

---A talent tree's icon as text markup: its tab's icon from the class data.
---@param tree number
---@return string
local function TreeIcon(tree)
    local icons = BC.classTreeIcons[M.PlayerClass()] or {}
    return ("|T%s:%d|t"):format(icons[tree] or "", ICON_SIZE)
end

---A group role's icon as text markup, as Blizzard's unit frames show it.
---@param role string
---@return string
local function RoleIcon(role)
    return ("|A:%s:%d:%d|a"):format(ROLE_ATLAS[role], ICON_SIZE, ICON_SIZE)
end

---A line in one row, like HTML's <summary>: its number in grey, plus or minus, its channel in the
---chat's colour (roleplay ones marked RP), its text, then an icon per tree, role, known spell and
---buff it asks for.
---@param line BattleCryLine
---@param index number
---@return string
local function Summary(line, index)
    local tag = CHANNELS[line.channel]
    if not BC.callouts[line.channel] then tag = L.RP .. " " .. tag end
    local parts = {
        ("|cff808080%2d|r"):format(index),
        open[line] and ICON_OPEN or ICON_FOLDED,
        ("|cff%s[%s]|r"):format(ChannelColor(line.channel), tag),
        line.text ~= "" and line.text or L.EMPTY_LINE,
    }
    local conditions = line.conditions or {}
    for _, tree in ipairs(conditions.tree or {}) do
        parts[#parts + 1] = TreeIcon(tree)
    end
    for _, role in ipairs(conditions.role or {}) do
        parts[#parts + 1] = RoleIcon(role)
    end
    -- An icon once: the ranks of a spell share theirs.
    ---@type table<string|number, true>
    local shown = {}
    for _, kind in ipairs({ "spell", "aura" }) do
        local ids = conditions[kind] or {} --[[@as number[] ]]
        for _, id in ipairs(ids) do
            local icon = C_Spell.GetSpellTexture(id)
            if icon and not shown[icon] then
                shown[icon] = true
                parts[#parts + 1] = ("|T%s:%d|t"):format(icon, ICON_SIZE)
            end
        end
    end
    return table.concat(parts, " ")
end

-- An entry of a tooltip list: its icon's markup and its name.
---@alias BattleCryTooltipItem { [1]: string, [2]: string }

---These spells as tooltip entries, each once (the ranks of a spell share their name and icon).
---@param ids number[]
---@return BattleCryTooltipItem[]
local function SpellItems(ids)
    ---@type BattleCryTooltipItem[], table<string, true>
    local items, seen = {}, {}
    for _, id in ipairs(ids) do
        local name = C_Spell.GetSpellName(id) or tostring(id)
        if not seen[name] then
            seen[name] = true
            items[#items + 1] = { ("|T%s:%d|t"):format(C_Spell.GetSpellTexture(id) or "", ICON_SIZE), name }
        end
    end
    return items
end

---A summary's tooltip: its title ("Line 2", the first row, which Summary.lua shows as the title),
---then a row per setting the line has, label in gold. Trees, roles, spells and buffs get a row each
---under their label, icon first, so the icons line up. Then how to open it.
---@param line BattleCryLine
---@param index number
---@return string
local function Details(line, index)
    ---@type string[]
    local rows = { L.LINE_TITLE:format(index) }
    ---@param label string
    ---@param value string
    local function Row(label, value)
        if value ~= "" then rows[#rows + 1] = ("|cffffd200%s:|r %s"):format(label, value) end
    end
    ---@param label string
    ---@param items BattleCryTooltipItem[]
    local function List(label, items)
        if #items == 0 then return end
        rows[#rows + 1] = ("|cffffd200%s:|r"):format(label)
        for _, item in ipairs(items) do
            rows[#rows + 1] = ("   %s %s"):format(item[1], item[2])
        end
    end
    local kind = BC.callouts[line.channel] and L.KIND_CALLOUT or L.KIND_ROLEPLAY
    Row(L.CHANNEL, ("%s (%s)"):format(CHANNELS[line.channel], kind))
    ---@type string[]
    local places = {}
    for _, entry in ipairs(PLACES) do
        if line.where[entry[1]] then places[#places + 1] = entry[2] end
    end
    Row(L.WHERE, table.concat(places, ", "))
    local conditions = line.conditions or {}
    Row(L.CONDITION_ON, conditions.on and CAST_ON[conditions.on[1]] or "")
    Row(L.EVEN_HIDDEN, line.evenHidden and L.YES or "")
    Row(L.EVEN_IN_STEALTH, line.evenInStealth and L.YES or "")
    local treeEntries, trees = TreeEntries()
    ---@type BattleCryTooltipItem[]
    local treeItems = {}
    for _, entry in ipairs(treeEntries) do
        local tree = trees[entry[1]]
        if HasCondition(line, "tree", tree) then treeItems[#treeItems + 1] = { TreeIcon(tree), entry[2] } end
    end
    List(L.CONDITION_TREE, treeItems)
    ---@type BattleCryTooltipItem[]
    local roleItems = {}
    for _, entry in ipairs(ROLES) do
        if HasCondition(line, "role", entry[1]) then roleItems[#roleItems + 1] = { RoleIcon(entry[1]), entry[2] } end
    end
    List(L.CONDITION_ROLE, roleItems)
    List(L.CONDITION_SPELL, SpellItems(conditions.spell or {}))
    List(L.CONDITION_AURA, SpellItems(conditions.aura or {}))
    rows[#rows + 1] = L.SUMMARY_CLICK
    return table.concat(rows, "\n")
end

---A line's dialect versions in its box: a dropdown adding a version for a race that has none yet
---(starting from the line's text), and an edit box per race that has one; emptied, the version goes,
---and the table with the last one.
---@param args table<string, AceConfig.OptionsTable>
---@param line BattleCryLine
local function DialectOptions(args, line)
    args.dialectAdd = {
        type = "select",
        name = L.DIALECT_ADD,
        desc = L.DIALECT_ADD_DESC,
        order = 41.1,
        values = function()
            ---@type table<string, string>
            local values = {}
            for _, race in ipairs(BC.raceOrder) do
                if not (line.dialects and line.dialects[race]) then values[race] = L["RACE_" .. race] end
            end
            return values
        end,
        get = function()
            return nil
        end,
        ---@param _ table AceConfig's info about the option
        ---@param race string
        set = function(_, race)
            line.dialects = line.dialects or {}
            line.dialects[race] = line.text
        end,
    }
    for index, race in ipairs(BC.raceOrder) do
        if line.dialects and line.dialects[race] then
            args["dialect_" .. race] = {
                type = "input",
                name = L.DIALECT:format(L["RACE_" .. race]),
                desc = L.DIALECT_DESC,
                width = "full",
                order = 41.1 + index / 100,
                get = function()
                    return line.dialects and line.dialects[race] or ""
                end,
                ---@param _ table AceConfig's info about the option
                ---@param text string
                set = function(_, text)
                    local dialects = line.dialects or {}
                    dialects[race] = text:find("%S") and text or nil
                    line.dialects = next(dialects) and dialects or nil
                end,
            }
        end
    end
end

---The box of one line.
---@param trigger BattleCryTrigger
---@param line BattleCryLine
---@param index number
---@return AceConfig.OptionsTable
local function LineBox(trigger, line, index)
    ---@type table<string, AceConfig.OptionsTable>
    local args = {}
    local treeEntries, trees = TreeEntries()

    ---@param place string
    ---@return boolean
    local function GetPlace(place)
        return line.where[place] == true
    end
    ---@param place string
    ---@param on boolean
    local function SetPlace(place, on)
        line.where[place] = on or nil
    end
    ---@param name string a tree's lower-case name
    ---@return boolean
    local function GetTree(name)
        return HasCondition(line, "tree", trees[name])
    end
    ---@param name string
    ---@param on boolean
    local function SetTree(name, on)
        SetCondition(line, "tree", trees[name], on)
    end
    ---@param role string
    ---@return boolean
    local function GetRole(role)
        return HasCondition(line, "role", role)
    end
    ---@param role string
    ---@param on boolean
    local function SetRole(role, on)
        SetCondition(line, "role", role, on)
    end

    Row(args, "where", L.WHERE, nil, 10, PLACES, GetPlace, SetPlace)
    if #treeEntries > 0 then
        Row(args, "tree", L.CONDITION_TREE, L.CONDITION_TREE_DESC, 20, treeEntries, GetTree, SetTree)
    end
    Row(args, "role", L.CONDITION_ROLE, L.CONDITION_ROLE_DESC, 30, ROLES, GetRole, SetRole)
    local petEntries = PetEntries()
    if #petEntries > 0 then
        ---@param family string a BC.petFamilies name
        ---@return boolean
        local function GetPet(family)
            return HasCondition(line, "pet", BC.petFamilies[family])
        end
        ---@param family string
        ---@param on boolean
        local function SetPet(family, on)
            SetCondition(line, "pet", BC.petFamilies[family], on)
        end
        Row(args, "pet", L.CONDITION_PET, L.CONDITION_PET_DESC, 35, petEntries, GetPet, SetPet)
    end
    DialectOptions(args, line)
    for key, option in pairs({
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
        on = {
            type = "select",
            name = L.CONDITION_ON,
            order = 3,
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
        evenHidden = {
            type = "toggle",
            name = L.EVEN_HIDDEN,
            desc = L.EVEN_HIDDEN_DESC,
            order = 3.5,
            get = function()
                return line.evenHidden == true
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                line.evenHidden = on or nil
            end,
        },
        evenInStealth = {
            type = "toggle",
            name = L.EVEN_IN_STEALTH,
            desc = L.EVEN_IN_STEALTH_DESC,
            order = 3.6,
            get = function()
                return line.evenInStealth == true
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                line.evenInStealth = on or nil
            end,
        },
        tag = {
            type = "select",
            name = L.TAG,
            desc = L.TAG_DESC,
            order = 3.7,
            values = TagValues,
            sorting = TagSorting,
            get = function()
                return line.tag or "none"
            end,
            ---@param _ table AceConfig's info about the option
            ---@param value string
            set = function(_, value)
                line.tag = BC.lineTags[value]
            end,
        },
        channelEnd = { type = "description", name = "", width = "full", order = 4 },
        spell = IDList(line, "spell", L.CONDITION_SPELL, L.CONDITION_SPELL_DESC, 40),
        aura = IDList(line, "aura", L.CONDITION_AURA, L.CONDITION_AURA_DESC, 41),
        test = {
            type = "execute",
            name = L.TEST,
            desc = L.TEST_DESC,
            width = "half",
            order = 42,
            func = function()
                M:TestLine(line)
            end,
        },
        remove = {
            type = "execute",
            name = L.REMOVE_LINE,
            order = 43,
            func = function()
                Remove(trigger.lines, line)
            end,
        },
        -- Like HTML's <summary>: a clickable text, the line as it would go out, that opens or folds it.
        summary = {
            type = "execute",
            -- Summary.lua: a clickable label that titles its own tooltip (the desc's first line).
            dialogControl = "BattleCry-Summary",
            descStyle = "custom",
            name = function()
                return Summary(line, index)
            end,
            desc = function()
                return Details(line, index)
            end,
            width = "full",
            order = 0,
            func = function()
                open[line] = not open[line] or nil
            end,
        },
    }) do
        args[key] = option
    end
    ---@return boolean
    local function Folded()
        return not open[line]
    end
    ---@return boolean
    local function Shown()
        return false
    end
    for key, option in pairs(args) do
        option.hidden = SHOWN_FOLDED[key] and Shown or Folded
    end
    -- No title above the box: the summary numbers the line.
    return { type = "group", inline = true, name = "", order = 10 + index, args = args }
end

-- What the spell list is filtered by, kept while the game runs; "" shows every spell.
local filter = ""

---Whether a trigger passes the filter: its spell's name or one of its lines' text holds it,
---whatever the case.
---@param trigger BattleCryTrigger
---@return boolean
local function Matches(trigger)
    if filter == "" then return true end
    local wanted = filter:lower()
    if M.TriggerName(trigger):lower():find(wanted, 1, true) then return true end
    for _, line in ipairs(trigger.lines) do
        if line.text:lower():find(wanted, 1, true) then return true end
    end
    return false
end

---The page of one trigger.
---@param trigger BattleCryTrigger
---@param index number its place in the set
---@return AceConfig.OptionsTable
local function TriggerPage(trigger, index)
    ---An event's trigger (Level up) has none of a spell's settings: stacks, pet, heals.
    ---@return boolean
    local function IsEvent()
        return trigger.event ~= nil
    end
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
        byPet = {
            type = "toggle",
            name = L.BY_PET,
            desc = L.BY_PET_DESC,
            order = 3.45,
            hidden = IsEvent,
            get = function()
                return trigger.byPet == true
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                trigger.byPet = on or nil
                M:Rebuild()
            end,
        },
        heals = {
            type = "toggle",
            name = L.HEALS,
            desc = L.HEALS_DESC,
            order = 3.4,
            hidden = IsEvent,
            get = function()
                return trigger.heals == true
            end,
            ---@param _ table AceConfig's info about the option
            ---@param on boolean
            set = function(_, on)
                trigger.heals = on or nil
            end,
        },
        stacks = {
            type = "range",
            name = L.STACKS,
            desc = L.STACKS_DESC,
            order = 3.5,
            hidden = IsEvent,
            min = 0,
            max = 100,
            step = 1,
            get = function()
                return trigger.stacks or 0
            end,
            ---@param _ table AceConfig's info about the option
            ---@param value number
            set = function(_, value)
                trigger.stacks = value > 0 and value or nil
                M:Rebuild()
            end,
        },
        addLine = {
            type = "execute",
            name = L.ADD_LINE,
            order = 4,
            -- The new line opens, the trigger's others fold, so it is the one to fill in.
            func = function()
                for _, other in ipairs(trigger.lines) do
                    open[other] = nil
                end
                local new = { text = "", channel = C.say, where = { solo = true, group = true } }
                trigger.lines[#trigger.lines + 1] = new
                open[new] = true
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
        export = {
            type = "execute",
            name = L.EXPORT,
            desc = L.EXPORT_DESC,
            width = "half",
            order = 6,
            func = function()
                M.ShowExport(trigger)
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
        icon = trigger.event and BC.eventIcons[trigger.event] or C_Spell.GetSpellTexture(trigger.spell) --[[@as string]],
        order = index,
        hidden = function()
            return not Matches(trigger)
        end,
        args = args,
    }
end

---The Triggers page, with a page per trigger under it.
---@return AceConfig.OptionsTable
function M.TriggerOptions()
    ---@type table<string, AceConfig.OptionsTable>
    local args = {
        desc = { type = "description", name = L.TRIGGERS_DESC, order = 0 },
        filter = {
            type = "input",
            name = L.FILTER,
            desc = L.FILTER_DESC,
            order = 0.05,
            get = function()
                return filter
            end,
            ---@param _ table AceConfig's info about the option
            ---@param text string
            set = function(_, text)
                filter = strtrim(text)
            end,
        },
        add = {
            type = "input",
            name = L.ADD_SPELL,
            desc = L.ADD_SPELL_DESC,
            order = 0.1,
            -- SpellBox.lua: suggests spells as the player types.
            dialogControl = "BattleCry-SpellBox",
            get = function()
                return ""
            end,
            ---@param _ table AceConfig's info about the option
            ---@param text string
            ---@return string|true
            validate = function(_, text)
                local spellID, name = SpellOf(text)
                if not spellID then return L.ADD_UNKNOWN:format(Plain(text)) end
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
        exportAll = {
            type = "execute",
            name = L.EXPORT_ALL,
            desc = L.EXPORT_ALL_DESC,
            order = 0.3,
            func = function()
                M.ShowExport()
            end,
        },
    }
    for index, trigger in ipairs(Triggers()) do
        args["t" .. index] = TriggerPage(trigger, index)
    end
    return { type = "group", name = L.TRIGGERS, order = 10, childGroups = "tree", args = args }
end
