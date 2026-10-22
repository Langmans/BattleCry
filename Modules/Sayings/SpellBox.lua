local _, ns = ...

-- The spell box: the Triggers page's Add a spell box (dialogControl "BattleCry-SpellBox"). It is
-- AceGUI's own edit box, which already takes a spell or item dragged onto it and a shift-clicked
-- link, with a list under it that suggests spells as the player types: AceGUI's own dropdown list,
-- so it looks like the rest. A click on a suggestion enters it as if typed and Enter pressed.
--
-- AceGUI keeps released widgets per type and hands them out again, so the box is an edit box made
-- once with this type of its own: its hook and list stay with it.

---@type BattleCry
local BC = ns.BC

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local AceGUI = LibStub("AceGUI-3.0")
local TYPE, VERSION = "BattleCry-SpellBox", 1
-- Letters typed before the list opens, and the most it shows.
local MIN_LETTERS, MAX_SUGGESTIONS = 2, 10

---Adds the player's spellbook (not its passives) to `names`, on a client with C_SpellBook's skill
---lines, as Forever and retail have; an older one's spellbook is left out.
---@param names table<string, true>
local function AddSpellbook(names)
    local spellBook = C_SpellBook --[[@as table<string, function?>]]
    local numLines, lineInfo, itemInfo =
        spellBook.GetNumSpellBookSkillLines, spellBook.GetSpellBookSkillLineInfo, spellBook.GetSpellBookItemInfo
    if not numLines or not lineInfo or not itemInfo then return end
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, numLines() do
        local info = lineInfo(line) --[[@as { itemIndexOffset: number, numSpellBookItems: number }]]
        for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
            local item = itemInfo(slot, bank) --[[@as { name: string, itemType: number, isPassive: boolean }?]]
            if item and item.itemType == Enum.SpellBookItemType.Spell and not item.isPassive then
                names[item.name] = true
            end
        end
    end
end

---Every spell name worth suggesting, once: the class's own set and the player's spellbook.
---@return table<string, true>
local function SpellNames()
    ---@type table<string, true>
    local names = {}
    for _, trigger in ipairs(M.Defaults().triggers) do
        -- An event (Level up) is no spell to add.
        if not trigger.event then names[M.TriggerName(trigger)] = true end
    end
    AddSpellbook(names)
    return names
end

---The spells whose name holds `text`, whatever its case, and that are no trigger yet: those
---starting with it first, then alphabetical; at most MAX_SUGGESTIONS.
---@param text string
---@return string[]
function M.SpellSuggestions(text)
    local wanted = text:lower()
    ---@type table<string, true>
    local taken = {}
    for _, trigger in ipairs(M:ClassSet().triggers) do
        taken[M.TriggerName(trigger):lower()] = true
    end
    ---@type string[]
    local found = {}
    for name in pairs(SpellNames()) do
        local lower = name:lower()
        if lower:find(wanted, 1, true) and not taken[lower] then found[#found + 1] = name end
    end
    ---Starting with the text first, then alphabetical.
    ---@param a string
    ---@param b string
    ---@return boolean
    local function ByStart(a, b)
        local aStarts, bStarts = a:lower():sub(1, #wanted) == wanted, b:lower():sub(1, #wanted) == wanted
        if aStarts ~= bStarts then return aStarts end
        return a < b
    end
    table.sort(found, ByStart)
    for i = #found, MAX_SUGGESTIONS + 1, -1 do
        found[i] = nil
    end
    return found
end

---Shuts the box's list.
---@param box table
local function Shut(box)
    if box.pullout then
        box.pullout:Close()
        box.pullout:Clear()
    end
end

---Enters a suggestion: the box's text, and OnEnterPressed as if the player pressed Enter.
---@param item table the clicked suggestion
local function OnPick(item)
    local box = item:GetUserData("box") --[[@as table]]
    local name = item:GetText() --[[@as string]]
    box:SetText(name)
    box:Fire("OnEnterPressed", name)
    Shut(box)
end

---The player typed: suggest spells for what the box now holds, or shut the list.
---@param frame table the edit box's frame
---@param userInput boolean
local function OnTextChanged(frame, userInput)
    if not userInput then return end
    local box = frame.obj --[[@as table]]
    Shut(box)
    local text = frame:GetText() --[[@as string]]
    if #text < MIN_LETTERS then return end
    local names = M.SpellSuggestions(text)
    if #names == 0 then return end
    box.pullout = box.pullout or AceGUI:Create("Dropdown-Pullout")
    for _, name in ipairs(names) do
        local item = AceGUI:Create("Dropdown-Item-Execute")
        item:SetText(name)
        item:SetUserData("box", box)
        item:SetCallback("OnClick", OnPick)
        box.pullout:AddItem(item)
    end
    box.pullout:Open("TOPLEFT", frame, "BOTTOMLEFT", 0, 0)
end

local function Constructor()
    -- A plain table to this file: AceGUI's types mark the edit box's frame as its own.
    local box = AceGUI:Create("EditBox") --[[@as table]]
    box.type = TYPE
    box.editbox:HookScript("OnTextChanged", OnTextChanged)
    local release = box.OnRelease --[[@as fun(self: table)]]
    ---Shuts the list before AceGUI keeps the box for later.
    ---@param self table
    function box.OnRelease(self)
        Shut(self)
        release(self)
    end
    return box
end

AceGUI:RegisterWidgetType(TYPE, Constructor, VERSION)
