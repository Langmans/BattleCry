local _, ns = ...

-- What decides which lines fit right now: where the player is, which group chats there are,
-- resting, the talent tree with the most points, the game's chosen specialization and the group
-- role. One table, refilled on each call.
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

---@type BattleCryContext
local context = { place = BC.places.solo, resting = false, chats = {} }
local chats = context.chats

---The talent tree with the most points, nil without points (a tie goes to the first).
---@return number?
local function MostPoints()
    local best, bestPoints = nil, 0
    for index = 1, MAX_TREES do
        local points = select(7, C_SpecializationInfo.GetSpecializationInfo(index))
        if points > bestPoints then
            best, bestPoints = index, points
        end
    end
    return best
end

---The ID of the specialization the game says the player has (a starter spec's too), nil for none
---or on a client without them.
---@return number?
local function ChosenSpec()
    local get = C_SpecializationInfo.GetSpecialization
    local index = get and get()
    if not index or index == 0 then return nil end
    local specID = C_SpecializationInfo.GetSpecializationInfo(index)
    return specID ~= 0 and specID or nil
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
    if home or finder then
        local _, kind = IsInInstance()
        context.place = (kind == "party" or kind == "raid") and BC.places.instance or BC.places.group
        local role = UnitGroupRolesAssigned("player")
        context.role = role ~= "NONE" and role or nil
    else
        context.place, context.role = BC.places.solo, nil
    end
    context.resting = IsResting() == true
    context.tree = MostPoints()
    context.specID = ChosenSpec()
    return context
end
