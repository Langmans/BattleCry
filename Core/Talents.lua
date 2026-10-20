local _, ns = ...

-- The points the player has spent in each talent tree, by the tree's index in the client's order
-- (paladin: Holy, Protection, Retribution).
--
-- WoW: Forever keeps talents as retail does (C_Traits): one trait tree per class, in which the
-- classic trees lie side by side as blocks of four columns. On the paladin's tree 1100 the columns
-- are 600 apart and the blocks over 2000 (posX 1020-2820 Holy, 5020-6820 Protection, 9080-10880
-- Retribution). So a tree's points are the ranks bought in its block, and a new block starts where
-- posX jumps by more than TREE_GAP: no list per class needed. They are counted when the talents
-- change (TRAIT_CONFIG_UPDATED) or another loadout is active, not on every cast.
--
-- A client without trait talents (Classic Era) gives the points per talent tab:
-- C_SpecializationInfo.GetSpecializationInfo's seventh return, cheap enough to ask each time.

---@type BattleCry
local BC = ns.BC

local TREE_GAP = 1500

-- Points per tree from the trait tree, and the loadout they were counted for (nil: count again).
---@type table<number, number>
local points = {}
---@type number?
local countedConfig

---The client's trait talent functions, nil on a client without them.
---@return { GetActiveConfigID: fun(): number? }?
local function ClassTalents()
    return rawget(_G, "C_ClassTalents") --[[@as { GetActiveConfigID: fun(): number? }?]]
end

---Counts the ranks bought per block of columns of the loadout's trait tree.
---@param configID number
local function Count(configID)
    wipe(points)
    local config = C_Traits.GetConfigInfo(configID)
    local treeID = config and config.treeIDs[1]
    if not treeID then return end
    ---@type { [1]: number, [2]: number }[]
    local nodes = {}
    for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID)) do
        local info = C_Traits.GetNodeInfo(configID, nodeID)
        nodes[#nodes + 1] = { info.posX, info.ranksPurchased }
    end
    ---Left to right.
    ---@param a { [1]: number }
    ---@param b { [1]: number }
    ---@return boolean
    local function ByX(a, b)
        return a[1] < b[1]
    end
    table.sort(nodes, ByX)
    local tree, lastX = 1, nil
    for _, node in ipairs(nodes) do
        if lastX and node[1] - lastX > TREE_GAP then tree = tree + 1 end
        points[tree] = (points[tree] or 0) + node[2]
        lastX = node[1]
    end
end

---The points spent in the talent tree with this index; 0 for a tree the class does not have.
---@param index number
---@return number
function BC.TreePoints(index)
    local classTalents = ClassTalents()
    local configID = classTalents and classTalents.GetActiveConfigID()
    if configID then
        if configID ~= countedConfig then
            Count(configID)
            countedConfig = configID
        end
        return points[index] or 0
    end
    return select(7, C_SpecializationInfo.GetSpecializationInfo(index)) or 0
end

---The talents changed: count again on the next ask.
local function OnTraitsChanged()
    countedConfig = nil
end
if ClassTalents() then BC:RegisterEvent("TRAIT_CONFIG_UPDATED", OnTraitsChanged) end
