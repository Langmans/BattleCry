local _, ns = ...

-- The sayings engine: a spell the player casts finds its trigger by name (every rank counts), and
-- Pick.lua chooses and sends a line. The class's set of triggers lives in the profile, copied from
-- Data\<Class>.lua the first time; the player's changes stay there.

---@type BattleCry
local BC = ns.BC

---@type BattleCrySayings
local M = BC:NewModule("Sayings")
-- roleplay false: only callouts go out, for raiders who want nothing else. Per character, trees:
-- per spec of a dual spec, how its talent tree is decided: nil is auto (a tree's own spell, else
-- the group role, else the points), "points" the points only, a number that tree (a retribution
-- paladin at level 20 has most of its points in Holy).
M.defaults = {
    profile = { roleplay = true, globalCooldown = 20, quietResting = true, classes = {} },
    char = { trees = {} },
}

---The active spec of a dual spec, 1 on a client without them.
---@return number
function M.SpecGroup()
    local get = C_SpecializationInfo.GetActiveSpecGroup
    return get and get() or 1
end

-- The player's class file. The client knows it as the addon loads, and the options page asks for
-- the class's set before the module runs.
---@type string
local playerClass = select(2, UnitClass("player"))

---The player's class file.
---@return string
function M.PlayerClass()
    return playerClass
end

---A talent tree's name as the options show it: each word capitalized ("beast mastery" gives
---"Beast Mastery").
---@param name string the lower-case name, as BC.classTrees keys it
---@return string
function M.TreeTitle(name)
    ---A word with its first letter capitalized.
    ---@param first string
    ---@param rest string
    ---@return string
    local function Capitalize(first, rest)
        return first:upper() .. rest
    end
    return (name:gsub("(%a)(%a*)", Capitalize))
end
-- The triggers by their spell's name in lower case, rebuilt when the set changes.
---@type table<string, BattleCryTrigger>
local byName = {}
-- The last UNIT_SPELLCAST_SENT: its cast GUID, the target's name, whether that is a friend or an
-- enemy (nil: not known), and what kind of opponent another player the player can attack is, for
-- the cast that follows.
---@type GameValue, GameValue, BattleCryCastOn?, BattleCryOpponent?
local sentGUID, sentTarget, sentReaction, sentOpponent
-- An opponent that is another player in world PvP, a battleground or an arena; a duel's is
-- BC.castOn.duel.
local OPPONENT_PLAYER = "player"
-- Units whose name may be the cast's target, beyond the player and the group: friend or enemy is
-- read from the one that has it.
local NAMED_UNITS = { "target", "mouseover", "focus" }

---A deep copy of plain data.
---@param value GameValue
---@return GameValue
local function Copy(value)
    if type(value) ~= "table" then return value end
    local source = value --[[@as table<GameValue, GameValue>]]
    ---@type table<GameValue, GameValue>
    local copy = {}
    for key, item in pairs(source) do
        copy[key] = Copy(item)
    end
    return copy
end

---The profile's sets of triggers, by class file.
---@return table<string, BattleCryClassSet>
local function Classes()
    return M.db.profile.classes --[[@as table<string, BattleCryClassSet>]]
end

---This class's set of triggers in the profile, made from the class's defaults (none: empty) the
---first time.
---@return BattleCryClassSet
function M:ClassSet()
    local classes = Classes()
    if not classes[playerClass] then
        classes[playerClass] = Copy(BC.classDefaults[playerClass] or { triggers = {} }) --[[@as BattleCryClassSet]]
    end
    return classes[playerClass]
end

---Replaces this class's set with a copy of `set`.
---@param set BattleCryClassSet
function M:SetClassSet(set)
    Classes()[playerClass] = Copy(set) --[[@as BattleCryClassSet]]
    self:Rebuild()
end

---The trigger's spell name as the client gives it, or its English name.
---@param trigger BattleCryTrigger
---@return string
function M.TriggerName(trigger)
    return C_Spell.GetSpellName(trigger.spell) or trigger.name
end
local TriggerName = M.TriggerName

---Whether another loaded addon already speaks for this trigger's spell (its unlessLoaded), so it
---stays quiet: Feed Pet with Kennel's feed emotes.
---@param trigger BattleCryTrigger
---@return boolean
local function SpokenForElsewhere(trigger)
    for _, addon in ipairs(trigger.unlessLoaded or {}) do
        if C_AddOns.IsAddOnLoaded(addon) then return true end
    end
    return false
end

---Rebuilds the lookup by spell name, leaving out triggers another loaded addon speaks for.
function M:Rebuild()
    wipe(byName)
    for _, trigger in ipairs(self:ClassSet().triggers) do
        if not SpokenForElsewhere(trigger) then byName[TriggerName(trigger):lower()] = trigger end
    end
end

---The switched-on trigger of a spell, nil for none or a hidden ID.
---@param spellID GameValue
---@return BattleCryTrigger?
local function TriggerOf(spellID)
    if issecretvalue(spellID) then return nil end
    local name = C_Spell.GetSpellName(spellID --[[@as number]])
    local trigger = name and byName[name:lower()]
    if trigger and not trigger.off then return trigger end
end

---Whether this GUID is the cast UNIT_SPELLCAST_SENT last told of.
---@param castGUID GameValue
---@return boolean
local function IsSentCast(castGUID)
    return not issecretvalue(castGUID) and not issecretvalue(sentGUID) and castGUID == sentGUID
end

---Whether the unit of this name is a friend or an enemy, as the cast starts. UNIT_SPELLCAST_SENT
---names the target only, so the unit is found by name: the player and the group's members are
---friends; else target, mouseover or focus, whichever has the name, by whether the player can
---attack it. Nil when none has it or the client hides a name. Second, when it is another player the
---player can attack, what kind of opponent: "duel" for one of the player's own faction outside a
---battleground or arena (Classic duels only within a faction), else "player" (world PvP).
---@param name GameValue
---@return BattleCryCastOn? reaction
---@return BattleCryOpponent? opponent
local function ReactionOf(name)
    if issecretvalue(name) or name == "" then return nil, nil end
    local who = name --[[@as string]]
    if who == UnitName("player") or UnitInParty(who) or UnitInRaid(who) then return BC.castOn.friend, nil end
    for _, unit in ipairs(NAMED_UNITS) do
        local unitName = UnitName(unit)
        if not issecretvalue(unitName) and unitName == who then
            if not UnitCanAttack("player", unit) then return BC.castOn.friend, nil end
            if not UnitIsPlayer(unit) then return BC.castOn.enemy, nil end
            local _, kind = IsInInstance()
            local inPvP = kind == "pvp" or kind == "arena"
            local ownFaction = UnitFactionGroup(unit) == UnitFactionGroup("player")
            return BC.castOn.enemy, (ownFaction and not inPvP) and BC.castOn.duel or OPPONENT_PLAYER
        end
    end
    return nil, nil
end

---A cast begins: its target, and the buffs its lines ask about as they are now (a cast time may
---outlast them).
---@param _ string the event
---@param unit string
---@param target GameValue the target's name, "" without one
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_SENT(_, unit, target, castGUID, spellID)
    sentGUID, sentTarget = castGUID, target
    sentReaction, sentOpponent = ReactionOf(target)
    local trigger = TriggerOf(spellID)
    if trigger then self:NoteAuras(trigger) end
end

---The target of the cast with this GUID as UNIT_SPELLCAST_SENT gave it; nil without one or when the
---client hides it.
---@param castGUID GameValue
---@return string?
local function TargetOf(castGUID)
    if not IsSentCast(castGUID) then return nil end
    if issecretvalue(sentTarget) or sentTarget == "" then return nil end
    return sentTarget --[[@as string]]
end

---Whether the target of the cast with this GUID was a friend or an enemy as it started (nil when
---not known), and the kind of opponent when it was another player the player can attack.
---@param castGUID GameValue
---@return BattleCryCastOn? reaction
---@return BattleCryOpponent? opponent
local function ReactionAt(castGUID)
    if not IsSentCast(castGUID) then return nil, nil end
    return sentReaction, sentOpponent
end

-- A cast with a cast time speaks LEAD seconds before its end, while the player still casts: a line
-- waits for the next key press (Core\Chat.lua), and after a Hearthstone that press would come after
-- the teleport. One stopped before then says nothing. A cast of LEAD seconds or less, or of a
-- hidden length, speaks as it starts. An instant speaks as it goes through.
local LEAD = 2
-- The cast that spoke last, so its UNIT_SPELLCAST_SUCCEEDED stays quiet.
---@type GameValue
local spokenGUID
-- The cast waiting for its timer: its trigger, GUID, target, the target's reaction, and its kind of
-- opponent.
---@type BattleCryTrigger?, GameValue, string?, BattleCryCastOn?, BattleCryOpponent?
local pendingTrigger, pendingGUID, pendingTarget, pendingReaction, pendingOpponent

---Says a line of `trigger` for the cast with this GUID, once.
---@param trigger BattleCryTrigger
---@param castGUID GameValue
---@param target string?
---@param reaction BattleCryCastOn?
---@param opponent BattleCryOpponent?
local function Speak(trigger, castGUID, target, reaction, opponent)
    spokenGUID = not issecretvalue(castGUID) and castGUID or nil
    M:Say(trigger, target, reaction, opponent)
end

---The timer of a cast came due: it speaks if it is still being cast and has not spoken yet.
local function SpeakPending()
    local castID = select(7, UnitCastingInfo("player"))
    if issecretvalue(castID) or castID ~= pendingGUID or pendingGUID == spokenGUID then return end
    Speak(pendingTrigger --[[@as BattleCryTrigger]], pendingGUID, pendingTarget, pendingReaction, pendingOpponent)
end

---@param _ string the event
---@param unit string
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_START(_, unit, castGUID, spellID)
    local trigger = TriggerOf(spellID)
    if not trigger then return end
    local _, _, _, startMs, endMs = UnitCastingInfo("player")
    local wait = 0
    if not issecretvalue(startMs) and not issecretvalue(endMs) and startMs and endMs then
        wait = (endMs - startMs) / 1000 - LEAD
    end
    if wait <= 0 or issecretvalue(castGUID) then
        Speak(trigger, castGUID, TargetOf(castGUID), ReactionAt(castGUID))
        return
    end
    pendingTrigger, pendingGUID = trigger, castGUID
    pendingTarget, pendingReaction, pendingOpponent = TargetOf(castGUID), ReactionAt(castGUID)
    C_Timer.After(wait, SpeakPending)
end

---@param _ string the event
---@param unit string
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_SUCCEEDED(_, unit, castGUID, spellID)
    local trigger = TriggerOf(spellID)
    if not trigger then return end
    if not issecretvalue(castGUID) and castGUID == spokenGUID then return end
    -- A cast whose start went unseen: its buffs as they are now.
    if not IsSentCast(castGUID) then self:NoteAuras(trigger) end
    Speak(trigger, castGUID, TargetOf(castGUID), ReactionAt(castGUID))
end

-- The cast events, for the player only: registered through a frame of its own, because AceEvent
-- has no unit events, and the client would otherwise hand over every cast of every unit near by.
local CAST_EVENTS = { "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_SUCCEEDED" }
local casts = CreateFrame("Frame")

---@param _ Frame
---@param event string
---@param ... GameValue the event's own arguments
local function OnCastEvent(_, event, ...)
    M[event](M, event, ...)
end
casts:SetScript("OnEvent", OnCastEvent)

function M:OnEnable()
    self:Rebuild()
    for _, event in ipairs(CAST_EVENTS) do
        casts:RegisterUnitEvent(event, "player")
    end
end

function M:OnDisable()
    for _, event in ipairs(CAST_EVENTS) do
        casts:UnregisterEvent(event)
    end
end

---@param rest string a trigger's name
local function OnTest(rest)
    local trigger = byName[rest:lower()]
    if trigger then
        M:Test(trigger)
    else
        BC:Print(("No trigger named %s."):format(rest))
    end
end

local function OnList()
    for _, trigger in ipairs(M:ClassSet().triggers) do
        local count = #trigger.lines
        BC:Print(
            ("%s: %d %s%s"):format(
                TriggerName(trigger),
                count,
                count == 1 and "line" or "lines",
                trigger.off and " (off)" or ""
            )
        )
    end
end

---Switches every roleplay line on or off (callouts stay), and tells the rest of BattleCry with the
---message BATTLECRY_ROLEPLAY (on). `announce`: say so in chat, as the command and the broker do.
---@param on boolean
---@param announce boolean?
function M:SetRoleplay(on, announce)
    self.db.profile.roleplay = on
    if announce then BC:Print(on and "Roleplay lines on." or "Roleplay lines off; callouts still go out.") end
    BC:SendMessage("BATTLECRY_ROLEPLAY", on)
end

---Puts this class's triggers back to the class's defaults.
function M:Reset()
    self:SetClassSet(BC.classDefaults[playerClass] or { triggers = {} })
end

local function OnReset()
    M:Reset()
    BC:Print("Back to the defaults.")
end

---@param rest string "on" or "off"
local function OnRoleplay(rest)
    if rest == "on" or rest == "off" then
        M:SetRoleplay(rest == "on", true)
    else
        BC:Print("/battlecry roleplay on | off")
    end
end

---@param rest string "auto", "points" or a tree's name
local function OnTree(rest)
    local trees = BC.classTrees[playerClass]
    if not trees then
        BC:Print("No talent trees known for your class.")
        return
    end
    local name, group = rest:lower(), M.SpecGroup()
    if name == "auto" then
        M.db.char.trees[group] = nil
        BC:Print(("Talent tree of spec %d: auto (a tree's own spell, else your role, else the points)."):format(group))
    elseif name == "points" then
        M.db.char.trees[group] = "points"
        BC:Print(("Talent tree of spec %d from its talent points."):format(group))
    elseif trees[name] then
        M.db.char.trees[group] = trees[name]
        BC:Print(("Talent tree of spec %d fixed to %s."):format(group, name))
    else
        ---@type string[]
        local names = {}
        for treeName in pairs(trees) do
            names[#names + 1] = treeName
        end
        ---In the client's tree order.
        ---@param a string
        ---@param b string
        ---@return boolean
        local function ByIndex(a, b)
            return trees[a] < trees[b]
        end
        table.sort(names, ByIndex)
        BC:Print("/battlecry tree auto | points | " .. table.concat(names, " | "))
    end
end

BC:AddCommand("test", "show a line of a trigger in your own chat only: /battlecry test Judgement", OnTest)
BC:AddCommand("tree", "how this spec's talent tree is decided: /battlecry tree auto", OnTree)
BC:AddCommand("list", "list your class's triggers", OnList)
BC:AddCommand("reset", "put your class's triggers back to the defaults", OnReset)
BC:AddCommand("roleplay", "switch every roleplay line on or off; callouts stay", OnRoleplay)
