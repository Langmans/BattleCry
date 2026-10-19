--@debug@
local addonName, ns = ...

-- A probe for development: keeps in BattleCryDB (DevProbe's global namespace), and sends to OAP
-- Debug, what the addon may read about the player's casts on WoW: Forever, where the client hides
-- some values in combat:
--   casts    each UNIT_SPELLCAST_SUCCEEDED / _FAILED of the player: the spell ID and name, whether
--            the ID is readable (idAccess) and can be compared (idMatch), the target's name and
--            creature type, and sinceAction: ms since the last action button press
--   actions  each action button press, through a hook on UseAction (Blizzard's secure action
--            buttons call that global): the slot and what GetActionInfo says is on it; test is
--            set when it sent the test emote (/battlecry probe send) from inside the press
--   blocked  each ADDON_ACTION_BLOCKED the client raised against BattleCry
-- A hidden value is kept as "<secret>". The whole file is a --@debug@ block, so only a copy
-- straight from the repository has it. Off until switched on: /battlecry probe on.

---@type BattleCry
local BC = ns.BC

---@type BattleCryDevProbe
local M = BC:NewModule("DevProbe")
M.enabledByDefault = false
M.defaults = { global = { casts = {}, actions = {}, blocked = {} } }

local KEEP = 200 -- entries per list
local TEST_LINE = "probe: from an action button"

-- GetTime() of the last action button press; whether the next press sends the test emote.
---@type number?
local lastPress
local armed = false

---The saved findings.
---@return BattleCryProbeData
local function Data()
    return M.db.global --[[@as BattleCryProbeData]]
end

---Adds to a list, keeping its last KEEP.
---@param list table[]
---@param entry table
local function Push(list, entry)
    list[#list + 1] = entry
    while #list > KEEP do
        table.remove(list, 1)
    end
end

---A value as it can be kept: "<secret>" when the client hides it.
---@param value GameValue
---@return GameValue
local function Readable(value)
    if issecretvalue(value) then return "<secret>" end
    return value
end

---The spell's name, "<secret>" for a hidden ID.
---@param spellID GameValue
---@return GameValue
local function SpellName(spellID)
    if issecretvalue(spellID) then return "<secret>" end
    return Readable(C_Spell.GetSpellName(spellID --[[@as number]]))
end

---Whether comparing a value works: "ok", or the error comparing gives.
---@param value GameValue
---@return string
local function TryCompare(value)
    local ok, err = pcall(function()
        return value == 0
    end)
    return ok and "ok" or ("err:" .. tostring(err))
end

---Keeps a finding and sends it to OAP Debug.
---@param list table[]
---@param what string
---@param entry table
local function Note(list, what, entry)
    entry.inCombat = InCombatLockdown()
    entry.t = GetServerTime()
    Push(list, entry)
    BC:Log("info", "probe: {1} {2}", what, entry)
end

---@param event string
---@param unit string
---@param _castGUID GameValue
---@param spellID GameValue
function M:OnCast(event, unit, _castGUID, spellID)
    if unit ~= "player" then return end
    local target = UnitName("target")
    Note(Data().casts, event, {
        event = event,
        spellID = Readable(spellID),
        spell = SpellName(spellID),
        idAccess = canaccessvalue(spellID),
        idMatch = TryCompare(spellID),
        target = Readable(target),
        targetAccess = canaccessvalue(target),
        creature = Readable(UnitCreatureType("target")),
        sinceAction = lastPress and math.floor((GetTime() - lastPress) * 1000 + 0.5) or "none",
    })
end

---Sends the test emote from inside the press, once; gives what happened.
---@return string
local function SendTest()
    armed = false
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    local ok, err = pcall(send, TEST_LINE, "EMOTE")
    return ok and "sent" or ("err:" .. tostring(err))
end

---An action button press (the UseAction hook, which stays for the session).
---@param slot number
local function OnPress(slot)
    if not M:IsEnabled() then return end
    lastPress = GetTime()
    local kind, id = GetActionInfo(slot)
    Note(Data().actions, "UseAction", {
        slot = slot,
        kind = Readable(kind),
        id = Readable(id),
        -- A hidden value cannot be compared: only a readable kind is checked.
        spell = not issecretvalue(kind) and kind == "spell" and SpellName(id) or nil,
        test = armed and SendTest() or nil,
    })
end
hooksecurefunc("UseAction", OnPress)

---@param _ string the event
---@param blockedAddon string
---@param action string
function M:ADDON_ACTION_BLOCKED(_, blockedAddon, action)
    if blockedAddon == addonName then Note(Data().blocked, "blocked", { action = action }) end
end

function M:OnEnable()
    self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", "OnCast")
    self:RegisterEvent("UNIT_SPELLCAST_FAILED", "OnCast")
    self:RegisterEvent("ADDON_ACTION_BLOCKED")
end

local USAGE = "/battlecry probe on | off | send | forget"

---@param rest string
local function OnCommand(rest)
    if rest == "on" or rest == "off" then
        BC:SetModuleOn("DevProbe", rest == "on")
    elseif rest == "send" then
        armed = true
        BC:Print("The next action button press sends a test emote.")
    elseif rest == "forget" then
        for _, list in pairs(Data()) do
            wipe(list)
        end
    else
        BC:Print(USAGE)
    end
end
BC:AddCommand("probe", "the development probe", OnCommand)
--@end-debug@
