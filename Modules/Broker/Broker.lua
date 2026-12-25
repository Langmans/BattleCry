local _, ns = ...

-- BattleCry as a LibDataBroker-1.1 launcher ("BattleCry"), which displays such as Titan Panel,
-- ChocolateBar and ElvUI's datatexts show, and as a minimap button through LibDBIcon: a click opens
-- or closes the options, a right-click switches the roleplay lines (for a raid: callouts only).
-- Its icon greys while they are off; its tooltip tells the state.

---@type BattleCry
local BC = ns.BC
local L = BC.L

---@type BattleCryBroker
local M = BC:NewModule("Broker")
-- minimap: LibDBIcon's own table for the minimap button (hide, and minimapPos once dragged).
M.defaults = { profile = { minimap = { hide = false } } }

local NAME = "BattleCry"
local ICON = C_AddOns.GetAddOnMetadata(NAME, "IconTexture") --[[@as string]]
local GREY, FULL = 0.5, 1
local HINT_COLOR = { 0.5, 0.5, 0.5 }

---The sayings' settings.
---@return table
local function Sayings()
    local sayings = BC:GetModule("Sayings") --[[@as BattleCrySayings]]
    return sayings.db.profile --[[@as table]]
end

---Greys the icon while the roleplay lines are off.
local function Tint()
    if not M.object then return end
    local shade = Sayings().roleplay and FULL or GREY
    M.object.iconR, M.object.iconG, M.object.iconB = shade, shade, shade
end

---The tooltip a display shows on hover.
---@param tooltip GameTooltip
local function OnTooltipShow(tooltip)
    local sayings = Sayings()
    tooltip:AddLine(NAME)
    tooltip:AddLine(sayings.roleplay and L.BROKER_ROLEPLAY_ON or L.BROKER_ROLEPLAY_OFF, 1, 1, 1)
    tooltip:AddLine(L.BROKER_COOLDOWN:format(sayings.globalCooldown), 1, 1, 1)
    tooltip:AddLine(L.BROKER_CLICK, HINT_COLOR[1], HINT_COLOR[2], HINT_COLOR[3])
end

---A click opens or closes the options; a right-click switches the roleplay lines.
---@param _ Frame? the display's frame
---@param button string
local function OnClick(_, button)
    if button == "RightButton" then
        local sayings = BC:GetModule("Sayings") --[[@as BattleCrySayings]]
        sayings:SetRoleplay(not Sayings().roleplay, true)
    else
        BC:OpenOptions()
    end
end

function M:OnEnable()
    if not self.object then
        self.object = LibStub("LibDataBroker-1.1"):NewDataObject(NAME, {
            type = "launcher",
            label = NAME,
            icon = ICON,
            OnTooltipShow = OnTooltipShow,
            OnClick = OnClick,
        })
    end
    self:RegisterMessage("BATTLECRY_ROLEPLAY", Tint)
    Tint()
    self:ApplyMinimapButton()
end

function M:OnDisable()
    self:ApplyMinimapButton()
end

---The minimap button (LibDBIcon) for the data object: shown while the module is on and its switch
---says so. LibDBIcon keeps the profile's table; a profile change hands it the new one.
function M:ApplyMinimapButton()
    local icon = LibStub("LibDBIcon-1.0", true)
    if not icon or not self.object then return end
    local settings = self.db.profile.minimap --[[@as LibDBIcon.button.DB]]
    if icon:IsRegistered(NAME) then
        icon:Refresh(NAME, settings)
    else
        icon:Register(NAME, self.object, settings)
    end
    if self:IsEnabled() and not settings.hide then
        icon:Show(NAME)
    else
        icon:Hide(NAME)
    end
end

---The minimap button's switch on BattleCry's general page.
---@param root AceConfig.OptionsTable
function M:AddOptions(root)
    local pages = root.args --[[@as table<string, AceConfig.OptionsTable>]]
    local args = pages.general.args --[[@as table<string, AceConfig.OptionsTable>]]
    args.minimap = {
        type = "toggle",
        name = L.BROKER_MINIMAP,
        desc = L.BROKER_MINIMAP_DESC,
        order = 4,
        get = function()
            return not self.db.profile.minimap.hide
        end,
        ---@param _ table AceConfig's info about the option
        ---@param show boolean
        set = function(_, show)
            self.db.profile.minimap.hide = not show
            self:ApplyMinimapButton()
        end,
    }
end
