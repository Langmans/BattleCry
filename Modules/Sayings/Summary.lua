local _, ns = ...

-- The summary of a line on the Triggers page (dialogControl "BattleCry-Summary"): AceGUI's own
-- clickable label, which fills its tooltip itself. AceConfigDialog titles a tooltip with the
-- option's name, here the whole summary; with descStyle "custom" it leaves the tooltip alone, and
-- this label shows the option's desc instead: its first line as the title, the rest under it.
--
-- AceGUI keeps released widgets per type and hands them out again, so the label is made once with
-- this type of its own and its hook stays with it.

local _ = ns
local AceGUI = LibStub("AceGUI-3.0")
local TYPE, VERSION = "BattleCry-Summary", 1

---Shows the option's desc in AceConfigDialog's tooltip, which it gave this label as its owner.
---@param frame table the label's frame
local function OnEnter(frame)
    local option = frame.obj:GetUserData("option") --[[@as { desc: (fun(): string)? }?]]
    if not option or not option.desc then return end
    local desc = option.desc()
    local title, rest = desc:match("^[^\n]*") or "", desc:match("\n(.*)$") or ""
    local tooltip = LibStub("AceConfigDialog-3.0").tooltip --[[@as GameTooltip]]
    tooltip:SetText(title, 1, 0.82, 0, 1, true)
    if rest ~= "" then tooltip:AddLine(rest, 1, 1, 1, true) end
    tooltip:Show()
end

local function Constructor()
    local label = AceGUI:Create("InteractiveLabel") --[[@as table]]
    label.type = TYPE
    label.frame:HookScript("OnEnter", OnEnter)
    return label
end

AceGUI:RegisterWidgetType(TYPE, Constructor, VERSION)
