local addonName, ns = ...

-- The bridge to OAP Debug (an addon of its own, a debug window: log, inspector, metrics, Lua
-- errors; /oapd), the only file that talks to it. When it is installed, BattleCry registers
-- with it under its folder (so its Lua errors are filed under BattleCry) and sends log lines
-- and counts. How much goes is the "OAP Debug" level every OAP addon has: errors only, normal,
-- normal + metrics (the default), detailed. Without OAP Debug nothing is sent.

---@type BattleCry
local BC = ns.BC

local SOURCE = "BattleCry"
local ICON = "Interface\\Icons\\Spell_Holy_RighteousFury"
local ERRORS, NORMAL, METRIBC, DETAILED = 1, 2, 3, 4
local LEVELS = { errors = ERRORS, normal = NORMAL, metrics = METRIBC, detailed = DETAILED }
-- What a log line of each kind needs.
local NEEDS = { error = ERRORS, warn = NORMAL, info = NORMAL, debug = DETAILED }

local level = METRIBC
-- OAP Debug's table, found once when the settings load (OptionalDeps loads it first); nil without it.
---@type OAPDebugApi?
local api

---Finds OAP Debug and registers BattleCry with it, once.
local function Connect()
    if api then return end
    api = rawget(_G, "OAPDebug") --[[@as OAPDebugApi?]]
    if api then api.Register(SOURCE, { title = addonName, folder = addonName, icon = ICON }) end
end

---Whether OAP Debug is installed.
---@return boolean
function BC.HasOAPDebug()
    return api ~= nil
end

---A log line: "error", "warn", "info" or "debug"; values fill {1}, {2}, ... (tables become links).
---@param kind "error"|"warn"|"info"|"debug"
---@param msg string
---@param ... any
function BC:Log(kind, msg, ...)
    if api and level >= NEEDS[kind] then api.Log(SOURCE, msg, kind, ...) end
end

---Counts something that happens, from Normal + metrics.
---@param name string
function BC:Count(name)
    if api and level >= METRIBC then api.Count(SOURCE, name) end
end

---Takes the profile's level.
function BC:ApplyDebugLevel()
    Connect()
    level = LEVELS[self.db.profile.oapDebug] or METRIBC
end

---Sets the level ("errors", "normal", "metrics" or "detailed") in the profile, in effect at once.
---@param value string
function BC:SetDebugLevel(value)
    self.db.profile.oapDebug = value
    self:ApplyDebugLevel()
end
