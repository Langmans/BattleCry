local addonName, ns = ...

-- The bridge to OAP Debug (an addon of its own, a debug window: log, inspector, metrics, Lua
-- errors; /oapd), the only file that talks to it. When it is installed, BattleCry registers
-- with it under its folder (so its Lua errors are filed under BattleCry) and sends log lines
-- and counts. How much goes is the "OAP Debug" level every OAP addon has: errors only, normal,
-- normal + metrics (the default), detailed. The same log lines go to _DebugLog (/dl: a window of
-- log tabs) as text. Without either addon nothing is sent.

---@type BattleCry
local BC = ns.BC

local SOURCE = "BattleCry"
local ICON = C_AddOns.GetAddOnMetadata(SOURCE, "IconTexture") --[[@as string]]
local ERRORS, NORMAL, METRICS, DETAILED = 1, 2, 3, 4
local LEVELS = { errors = ERRORS, normal = NORMAL, metrics = METRICS, detailed = DETAILED }
-- What a log line of each kind needs.
local NEEDS = { error = ERRORS, warn = NORMAL, info = NORMAL, debug = DETAILED }
-- _DebugLog's flags for a line of each kind: a colour, or 2~ for detail.
local FLAGS = { error = "ERR~", warn = "WARN~", info = "", debug = "2~" }

local level = METRICS
-- OAP Debug's table, found once when the settings load (OptionalDeps loads it first); nil without it.
---@type OAPDebugApi?
local api

---Finds OAP Debug and registers BattleCry with it, once.
local function Connect()
    if api then return end
    api = rawget(_G, "OAPDebug") --[[@as OAPDebugApi?]]
    if api then api.Register(SOURCE, { title = addonName, folder = addonName, icon = ICON }) end
end

---Whether OAP Debug or _DebugLog is installed.
---@return boolean
function BC.HasDebugAddon()
    return api ~= nil or DLAPI ~= nil
end

---A value as text: a table as {key=value, ...}, its keys in order.
---@param value GameValue
---@return string
local function Written(value)
    if type(value) ~= "table" then return tostring(value) end
    ---@type string[]
    local parts = {}
    for key, inner in
        pairs(value --[[@as table<GameValue, GameValue>]])
    do
        parts[#parts + 1] = tostring(key) .. "=" .. tostring(inner)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ", ") .. "}"
end

---A log line: "error", "warn", "info" or "debug"; values fill {1}, {2}, ... (OAP Debug makes tables
---links, _DebugLog gets them written out). A word and a colon first ("guild: ...") is the line's
---category in _DebugLog.
---@param kind "error"|"warn"|"info"|"debug"
---@param msg string
---@param ... any
function BC:Log(kind, msg, ...)
    if level < NEEDS[kind] then return end
    if api then api.Log(SOURCE, msg, kind, ...) end
    if not DLAPI then return end
    local values = { ... } ---@type GameValue[]
    local text = msg:gsub(
        "{(%d+)}",
        ---@param n string
        ---@return string
        function(n)
            return Written(values[tonumber(n)])
        end
    )
    -- A single | would start a colour code, and a ~ end a flag.
    text = text:gsub("|", "||"):gsub("~", "≈")
    local category, rest = text:match("^([%w_]+): (.*)$")
    DLAPI.DebugLog(SOURCE, "%s", FLAGS[kind] .. (category and category .. "~" .. rest or text))
end

---Counts something that happens, from Normal + metrics.
---@param name string
function BC:Count(name)
    if api and level >= METRICS then api.Count(SOURCE, name) end
end

---Takes the profile's level.
function BC:ApplyDebugLevel()
    Connect()
    level = LEVELS[self.db.profile.oapDebug] or METRICS
end

---Sets the level ("errors", "normal", "metrics" or "detailed") in the profile, in effect at once.
---@param value string
function BC:SetDebugLevel(value)
    self.db.profile.oapDebug = value
    self:ApplyDebugLevel()
end
