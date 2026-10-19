local _, ns = ...

-- What decides which lines fit right now: where the player is, the group's chat, resting, the
-- talent tree with the most points and the group role. One table, refilled on each call.

---@type BattleCry
local BC = ns.BC

-- More trees than any class has; the client answers 0 points for one that does not exist.
local MAX_TREES = 4

---@type BattleCryContext
local context = { place = BC.places.solo, resting = false }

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

---Where the player is and who they are, right now.
---@return BattleCryContext
function BC.Context()
    if IsInGroup() then
        local _, kind = IsInInstance()
        context.place = (kind == "party" or kind == "raid") and BC.places.instance or BC.places.group
        if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
            context.groupChat = "INSTANCE_CHAT"
        else
            context.groupChat = IsInRaid() and "RAID" or "PARTY"
        end
        local role = UnitGroupRolesAssigned("player")
        context.role = role ~= "NONE" and role or nil
    else
        context.place, context.groupChat, context.role = BC.places.solo, nil, nil
    end
    context.resting = IsResting() == true
    context.tree = MostPoints()
    return context
end
