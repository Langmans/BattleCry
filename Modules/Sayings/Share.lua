local addonName, ns = ...

-- Export and import: one spell's trigger, or the class's whole set, as one string to paste
-- elsewhere. The string is "!BC1!" and then { class, triggers } as CBOR, deflated, in Base64, all
-- through the client's own C_EncodingUtil.
--
-- An import takes only what a trigger and its lines may hold, each value checked against its type
-- or its enum, so a string made by hand puts nothing else in the profile. A spell the player has
-- already gets the new lines (same text and channel counts as there) or is replaced, as they choose
-- on the Export / Import tab.

---@type BattleCry
local BC = ns.BC
local L = BC.L
local D = ns.data

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local PREFIX = "!BC1!"
-- The export list's first entry; the others are the triggers by their spell's name in lower case.
local ALL = "all"
-- What an import does with a spell the player has.
local MODES = { add = "add", replace = "replace" }
-- The group roles a role condition may hold.
---@type table<GameValue, true>
local ROLE_VALUES = {}
for _, role in pairs(BC.roles) do
    ROLE_VALUES[role] = true
end

-- The tab's choices, kept while the game runs.
local exportWhich, importMode = ALL, MODES.add

---The key of a trigger in the export list: its spell's name in lower case.
---@param trigger BattleCryTrigger
---@return string
local function KeyOf(trigger)
    return M.TriggerName(trigger):lower()
end

---The class set's trigger with this key, and its place in the set.
---@param key string
---@return BattleCryTrigger?
---@return number?
local function TriggerAt(key)
    for index, trigger in ipairs(M:ClassSet().triggers) do
        if KeyOf(trigger) == key then return trigger, index end
    end
end

---The values of a list that are of this Lua type; nil for no list or none left.
---@param list GameValue
---@param kind type
---@return GameValue[]?
local function OfType(list, kind)
    if type(list) ~= "table" then return nil end
    local values = list --[[@as GameValue[] ]]
    ---@type GameValue[]
    local kept = {}
    for _, value in ipairs(values) do
        if type(value) == kind then kept[#kept + 1] = value end
    end
    return #kept > 0 and kept or nil
end

---The values of a list that `allowed` holds as a key; nil for no list or none left.
---@param list GameValue
---@param allowed table<GameValue, GameValue>
---@return GameValue[]?
local function OneOf(list, allowed)
    if type(list) ~= "table" then return nil end
    local values = list --[[@as GameValue[] ]]
    ---@type GameValue[]
    local kept = {}
    for _, value in ipairs(values) do
        if allowed[value] then kept[#kept + 1] = value end
    end
    return #kept > 0 and kept or nil
end

---A number within min and max, else `default` for anything that is no number.
---@param value GameValue
---@param min number
---@param max number
---@param default number
---@return number
local function Within(value, min, max, default)
    if type(value) ~= "number" then return default end
    return math.min(math.max(value --[[@as number]], min), max)
end

---A line's conditions as an import may hold them; nil for none.
---@param raw GameValue
---@return BattleCryConditions?
local function CleanConditions(raw)
    if type(raw) ~= "table" then return nil end
    local given = raw --[[@as table<string, GameValue>]]
    local conditions = {
        tree = OfType(given.tree, "number") --[[@as number[]? ]],
        spell = OfType(given.spell, "number") --[[@as number[]? ]],
        aura = OfType(given.aura, "number") --[[@as number[]? ]],
        pet = OfType(given.pet, "number") --[[@as number[]? ]],
        role = OneOf(given.role, ROLE_VALUES) --[[@as string[]? ]],
        on = OneOf(given.on, BC.castOn) --[[@as BattleCryCastOn[]? ]],
    }
    if next(conditions) then
        return conditions --[[@as BattleCryConditions]]
    end
end

---A line's dialect versions as an import may hold them: text for races BattleCry knows; nil for none.
---@param raw GameValue
---@return table<string, string>?
local function CleanDialects(raw)
    if type(raw) ~= "table" then return nil end
    ---@type table<string, string>
    local dialects = {}
    for race, text in
        pairs(raw --[[@as table<GameValue, GameValue>]])
    do
        if BC.races[race] and type(text) == "string" and text:find("%S") then
            dialects[
                race --[[@as string]]
            ] = text --[[@as string]]
        end
    end
    return next(dialects) and dialects or nil
end

---A line as an import may hold it; nil for one without text or a channel BattleCry has.
---@param raw GameValue
---@return BattleCryLine?
local function CleanLine(raw)
    if type(raw) ~= "table" then return nil end
    local given = raw --[[@as table<string, GameValue>]]
    if type(given.text) ~= "string" or not BC.channels[given.channel] then return nil end
    ---@type table<BattleCryPlace, boolean>
    local where = {}
    local places = type(given.where) == "table" and given.where --[[@as table<string, GameValue>]] or {}
    for place in pairs(BC.places) do
        where[place] = places[place] == true or nil
    end
    return {
        text = given.text --[[@as string]],
        channel = given.channel --[[@as BattleCryChannel]],
        where = where,
        conditions = CleanConditions(given.conditions),
        evenHidden = given.evenHidden == true or nil,
        evenInStealth = given.evenInStealth == true or nil,
        dialects = CleanDialects(given.dialects),
        tag = BC.lineTags[given.tag] and given.tag --[[@as string]] or nil,
    }
end

---A trigger as an import may hold it; nil for one without a spell ID, name or lines.
---@param raw GameValue
---@return BattleCryTrigger?
local function CleanTrigger(raw)
    if type(raw) ~= "table" then return nil end
    local given = raw --[[@as table<string, GameValue>]]
    if type(given.spell) ~= "number" or type(given.name) ~= "string" or type(given.lines) ~= "table" then return nil end
    local rawLines = given.lines --[[@as GameValue[] ]]
    ---@type BattleCryLine[]
    local lines = {}
    for _, line in ipairs(rawLines) do
        lines[#lines + 1] = CleanLine(line)
    end
    return {
        spell = given.spell --[[@as number]],
        name = given.name --[[@as string]],
        chance = Within(given.chance, 0, 100, D.SOMETIMES),
        cooldown = Within(given.cooldown, 0, 3600, D.SOMETIMES_CD),
        off = given.off == true or nil,
        heals = given.heals == true or nil,
        byPet = given.byPet == true or nil,
        hides = given.hides == true or nil,
        event = BC.events[given.event] and given.event --[[@as string]] or nil,
        stacks = type(given.stacks) == "number" and given.stacks >= 1 and math.floor(given.stacks --[[@as number]]) or nil,
        unlessLoaded = OfType(given.unlessLoaded, "string") --[[@as string[]? ]],
        lines = lines,
    }
end

---These triggers as a string to share.
---@param triggers BattleCryTrigger[]
---@return string
local function Encode(triggers)
    local E = C_EncodingUtil
    local data = E.SerializeCBOR({ class = M.PlayerClass(), triggers = triggers })
    return PREFIX .. E.EncodeBase64(E.CompressString(data))
end

---The triggers of a shared string, cleaned; nil and why when it is no BattleCry string, or one for
---another class.
---@param text string
---@return BattleCryTrigger[]? triggers
---@return string? why
local function Decode(text)
    text = strtrim(text)
    if text:sub(1, #PREFIX) ~= PREFIX then return nil, L.IMPORT_BAD end
    local E = C_EncodingUtil
    -- Each step raises on what is not its own format.
    local ok, value = pcall(E.DecodeBase64, text:sub(#PREFIX + 1))
    if ok then
        ok, value = pcall(E.DecompressString, value)
    end
    if ok then
        ok, value = pcall(E.DeserializeCBOR, value)
    end
    if not ok or type(value) ~= "table" or type(value.triggers) ~= "table" then return nil, L.IMPORT_BAD end
    if value.class ~= M.PlayerClass() then
        return nil, L.IMPORT_CLASS:format(LOCALIZED_CLASS_NAMES_MALE[value.class] or tostring(value.class))
    end
    local rawTriggers = value.triggers --[[@as GameValue[] ]]
    ---@type BattleCryTrigger[]
    local triggers = {}
    for _, raw in ipairs(rawTriggers) do
        triggers[#triggers + 1] = CleanTrigger(raw)
    end
    if #triggers == 0 then return nil, L.IMPORT_BAD end
    return triggers
end

---Adds to `trigger` the lines it lacks: one with the same text and channel is there already.
---@param trigger BattleCryTrigger
---@param lines BattleCryLine[]
---@return number added
local function AddLines(trigger, lines)
    local added = 0
    for _, line in ipairs(lines) do
        local there = false
        for _, own in ipairs(trigger.lines) do
            there = there or (own.text == line.text and own.channel == line.channel)
        end
        if not there then
            trigger.lines[#trigger.lines + 1] = line
            added = added + 1
        end
    end
    return added
end

---Reads a shared string into the class's set: new spells go at the end, a spell there already gets
---the new lines (mode add) or is replaced (mode replace). Says in chat what changed.
---@param text string checked with Decode first
---@param mode string a MODES value
local function Import(text, mode)
    local triggers = Decode(text) --[[@as BattleCryTrigger[] ]]
    local set = M:ClassSet().triggers
    local new, changed = 0, 0
    for _, trigger in ipairs(triggers) do
        local own, index = TriggerAt(KeyOf(trigger))
        if not own then
            set[#set + 1] = trigger
            new = new + 1
        elseif mode == MODES.replace then
            set[
                index --[[@as number]]
            ] = trigger
            changed = changed + 1
        else
            changed = changed + AddLines(own, trigger.lines)
        end
    end
    M:Rebuild()
    BC:Print((mode == MODES.replace and L.IMPORTED_REPLACE or L.IMPORTED_ADD):format(new, changed))
end

---Opens the Export / Import tab with this trigger picked for export, or all of them.
---@param trigger BattleCryTrigger?
function M.ShowExport(trigger)
    exportWhich = trigger and KeyOf(trigger) or ALL
    LibStub("AceConfigDialog-3.0"):SelectGroup(addonName, "share")
end

---The export list's entries: all spells, then each trigger by name.
---@return table<string, string>
local function ExportValues()
    local values = { [ALL] = L.EXPORT_ALL_SPELLS }
    for _, trigger in ipairs(M:ClassSet().triggers) do
        values[KeyOf(trigger)] = M.TriggerName(trigger)
    end
    return values
end

---The export list's order: all spells, then the set's.
---@return string[]
local function ExportSorting()
    local keys = { ALL }
    for _, trigger in ipairs(M:ClassSet().triggers) do
        keys[#keys + 1] = KeyOf(trigger)
    end
    return keys
end

---The picked export entry; all of them again when its spell is gone.
---@return string
local function Picked()
    if exportWhich ~= ALL and not TriggerAt(exportWhich) then exportWhich = ALL end
    return exportWhich
end

---The Export / Import tab.
---@return AceConfig.OptionsTable
function M.ShareOptions()
    return {
        type = "group",
        name = L.SHARE,
        order = 20,
        args = {
            desc = { type = "description", name = L.SHARE_DESC, order = 0 },
            export = {
                type = "group",
                inline = true,
                name = L.EXPORT,
                order = 1,
                args = {
                    which = {
                        type = "select",
                        name = L.EXPORT_WHICH,
                        order = 1,
                        values = ExportValues,
                        sorting = ExportSorting,
                        get = Picked,
                        ---@param _ table AceConfig's info about the option
                        ---@param key string
                        set = function(_, key)
                            exportWhich = key
                        end,
                    },
                    text = {
                        type = "input",
                        name = L.EXPORT_TEXT,
                        desc = L.EXPORT_TEXT_DESC,
                        multiline = 4,
                        width = "full",
                        order = 2,
                        get = function()
                            local key = Picked()
                            local triggers = M:ClassSet().triggers
                            -- Picked has checked the spell is there.
                            if key ~= ALL then
                                triggers = {
                                    TriggerAt(key) --[[@as BattleCryTrigger]],
                                }
                            end
                            return Encode(triggers)
                        end,
                        -- The box is to copy from; what is typed into it goes nowhere.
                        set = function() end,
                    },
                },
            },
            import = {
                type = "group",
                inline = true,
                name = L.IMPORT,
                order = 2,
                args = {
                    mode = {
                        type = "select",
                        name = L.IMPORT_MODE,
                        desc = L.IMPORT_MODE_DESC,
                        order = 1,
                        values = { [MODES.add] = L.IMPORT_ADD, [MODES.replace] = L.IMPORT_REPLACE },
                        sorting = { MODES.add, MODES.replace },
                        get = function()
                            return importMode
                        end,
                        ---@param _ table AceConfig's info about the option
                        ---@param mode string
                        set = function(_, mode)
                            importMode = mode
                        end,
                    },
                    text = {
                        type = "input",
                        name = L.IMPORT_TEXT,
                        desc = L.IMPORT_TEXT_DESC,
                        multiline = 4,
                        width = "full",
                        order = 2,
                        get = function()
                            return ""
                        end,
                        ---@param _ table AceConfig's info about the option
                        ---@param text string
                        ---@return string|true
                        validate = function(_, text)
                            local _, why = Decode(text)
                            return why or true
                        end,
                        ---@param _ table AceConfig's info about the option
                        ---@param text string
                        set = function(_, text)
                            Import(text, importMode)
                        end,
                    },
                },
            },
        },
    }
end
