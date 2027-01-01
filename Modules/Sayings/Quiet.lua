local _, ns = ...

-- The Quiet spells page: the spells of the player's set that say nothing now, each with its callout
-- and why, in a grid of LibDataGrid-1.0. The grid is an AceGUI widget of its own, so the page stays
-- an ordinary AceConfig one (dialogControl "BattleCry-Quiet" on a description). It fills itself each
-- time AceConfigDialog draws the page, so it shows what the other addons' settings are then.

---@type BattleCry
local BC = ns.BC
local L = BC.L

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local AceGUI = LibStub("AceGUI-3.0")
local DG = LibStub("LibDataGrid-1.0") --[[@as LibDataGrid]]

local TYPE, VERSION = "BattleCry-Quiet", 1
local HEIGHT = 320
-- The share of the width each column takes.
local SPELL_SHARE, CALLOUT_SHARE, WHY_SHARE = 2, 3, 4

---The text of a trigger's first callout, "" without one.
---@param trigger BattleCryTrigger
---@return string
local function CalloutOf(trigger)
    for _, line in ipairs(trigger.lines) do
        if BC.callouts[line.channel] then return line.text end
    end
    return ""
end

---The spells of the player's set that say nothing now, in the set's order.
---@return BattleCryQuietSpell[]
function M.QuietSpells()
    ---@type BattleCryQuietSpell[]
    local quiet = {}
    for _, trigger in ipairs(M:ClassSet().triggers) do
        local why = trigger.off and L.QUIET_OFF or M.SpokenForElsewhere(trigger)
        if why then quiet[#quiet + 1] = { spell = M.TriggerName(trigger), callout = CalloutOf(trigger), why = why } end
    end
    return quiet
end

---@return boolean
local function NoneQuiet()
    return #M.QuietSpells() == 0
end

---@return boolean
local function SomeQuiet()
    return not NoneQuiet()
end

---The page.
---@return AceConfig.OptionsTable
function M.QuietOptions()
    return {
        type = "group",
        name = L.QUIET,
        order = 15,
        args = {
            desc = { type = "description", name = L.QUIET_DESC, order = 0 },
            none = { type = "description", name = L.QUIET_NONE, order = 1, hidden = SomeQuiet },
            table = { type = "description", name = "", order = 2, hidden = NoneQuiet, dialogControl = TYPE },
        },
    }
end

-- What AceGUI and AceConfigDialog call on the widget.
local Widget = {}

function Widget:OnAcquire()
    self:SetHeight(HEIGHT)
end

---AceConfigDialog gives a description its text as it draws the page: the moment to read the spells.
function Widget:SetText()
    self.grid:SetRows(M.QuietSpells())
end

---The rows have the grid's own font.
function Widget:SetFontObject() end

---@return AceGUIWidget
local function Constructor()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:Hide()
    local view = DG:NewSchema({
        { key = "spell", label = L.QUIET_SPELL },
        { key = "callout", label = L.QUIET_CALLOUT },
        { key = "why", label = L.QUIET_WHY },
    }):NewView()
    view:SetSort({ { key = "spell" } })
    local grid = DG:CreateGrid(frame, view)
    grid:SetAllPoints()
    grid:AddFillColumn("spell", SPELL_SHARE)
    grid:AddFillColumn("callout", CALLOUT_SHARE)
    grid:AddFillColumn("why", WHY_SHARE)

    local widget = { type = TYPE, frame = frame, grid = grid }
    for name, method in pairs(Widget) do
        widget[name] = method
    end
    local made = widget --[[@as AceGUIWidget]]
    AceGUI:RegisterAsWidget(made)
    return made
end

AceGUI:RegisterWidgetType(TYPE, Constructor, VERSION)
