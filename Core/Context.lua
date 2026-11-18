local _, ns = ...

-- What decides which lines fit right now: where the player is, which group chats there are,
-- resting, the talent tree with the most points, the game's chosen specialization and the role
-- (the group's, else tank while a tank aura is on). One table, refilled on each call.
--
-- A player can be in two groups at once: their own (home) group, say with a friend elsewhere, and
-- one the group finder made for a dungeon. The smart chat goes to the group finder's group first:
-- that is everyone the player fights beside, a premade that queued together included. Otherwise
-- the own group: raid, else party. (The game's chat box puts the own group first; for a callout
-- that would reach the friend outside instead of the dungeon.) A client without group finder
-- groups has no LE_PARTY_CATEGORY_INSTANCE and never instance chat.

---@type BattleCry
local BC = ns.BC
local C = BC.channels

-- More trees than any class has; the client answers 0 points for one that does not exist.
local MAX_TREES = 4

-- Auras that make the player a tank without a group role, besides what the client itself calls a
-- tank aura (UnitHasEffectivelyTankAura, as Blizzard's PlayerUtil.IsPlayerEffectivelyTank asks
-- first). Spell IDs as Classic has them.
local TANK_AURAS = {
    5487, -- Bear Form
    9634, -- Dire Bear Form
    25780, -- Righteous Fury
    71, -- Defensive Stance
}

---@type BattleCryContext
local context = { place = BC.places.solo, resting = false, stealthed = false, pvp = false, chats = {} }
local chats = context.chats

---The talent tree with the most points, nil without points (a tie goes to the first).
---@return number?
local function MostPoints()
    local best, bestPoints = nil, 0
    for index = 1, MAX_TREES do
        local points = BC.TreePoints(index)
        if points > bestPoints then
            best, bestPoints = index, points
        end
    end
    return best
end

---The ID of the specialization the game says the player has (a starter spec's too), nil for none
---or on a client whose system is talent tabs, as Classic's.
---@return number?
local function ChosenSpec()
    if not GetSpecializationSystem or GetSpecializationSystem() ~= Enum.SpecializationSystem.ChrSpecialization then
        return nil
    end
    local get = C_SpecializationInfo.GetSpecialization
    local index = get and get()
    if not index or index == 0 then return nil end
    local specID = C_SpecializationInfo.GetSpecializationInfo(index)
    return specID ~= 0 and specID or nil
end

---Whether a tank aura is on the player: one the client calls so, or Bear Form, Righteous Fury,
---Defensive Stance.
---@return boolean
local function TankAura()
    if UnitHasEffectivelyTankAura and UnitHasEffectivelyTankAura("player") then return true end
    for _, spellID in ipairs(TANK_AURAS) do
        if C_UnitAuras.GetPlayerAuraBySpellID(spellID) then return true end
    end
    return false
end

-- The player's class file, as the data's per-class tables name it.
local playerClass = select(2, UnitClass("player"))

---Whether the player knows every spell of the class's tank spells (a druid's Primal Bite and
---Natural Reaction): a tank in any form. False for a class without them.
---@return boolean
local function KnowsTankSpells()
    local spells = BC.classTankSpells[playerClass]
    if not spells then return false end
    for _, spellID in ipairs(spells) do
        if not C_SpellBook.IsSpellKnown(spellID) then return false end
    end
    return true
end

---Where the player is and who they are, right now.
---@return BattleCryContext
function BC.Context()
    local home = IsInGroup(LE_PARTY_CATEGORY_HOME)
    local finder = LE_PARTY_CATEGORY_INSTANCE ~= nil and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
    chats[C.party] = home and "PARTY" or nil
    chats[C.raid] = home and IsInRaid(LE_PARTY_CATEGORY_HOME) and "RAID" or nil
    chats[C.instance] = finder and "INSTANCE_CHAT" or nil
    chats[C.smart] = chats[C.instance] or chats[C.raid] or chats[C.party]
    local _, kind = IsInInstance()
    -- Where a line around the player would give them away: in stealth (Shadowmeld and Prowl too),
    -- and in PvP: a battleground, an arena, or fighting a player (the current target is one the
    -- player can attack, for a spell without a target of its own, as Vanish).
    context.stealthed = IsStealthed() == true
    context.pvp = kind == "pvp" or kind == "arena" or (UnitIsPlayer("target") and UnitCanAttack("player", "target"))
    -- Flagged for PvP: an enemy player may be near without being the target.
    context.flagged = UnitIsPVP("player") == true
    if home or finder then
        context.place = (kind == "party" or kind == "raid") and BC.places.instance or BC.places.group
        local role = UnitGroupRolesAssigned("player")
        context.role = role ~= "NONE" and role or nil
    else
        context.place, context.role = BC.places.solo, nil
    end
    -- Without a role from the group, a tank aura or the class's tank spells make a tank, solo too.
    if not context.role and (TankAura() or KnowsTankSpells()) then context.role = BC.roles.tank end
    context.resting = IsResting() == true
    context.tree = MostPoints()
    context.specID = ChosenSpec()
    -- The pet's creature family ID (Succubus 17), nil without a pet or when the client hides it.
    local _, family = UnitCreatureFamily("pet")
    context.petFamily = not issecretvalue(family) and family or nil
    return context
end
