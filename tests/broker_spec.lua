-- Data Broker (Modules\Broker): BattleCry as a LibDataBroker-1.1 launcher, for Titan Panel,
-- ChocolateBar, ElvUI's datatexts and the like, and as a minimap button through LibDBIcon: a click
-- opens the options, a right-click switches roleplay lines, its icon greys while they are off.

---BattleCry's data object.
---@return table
local function broker()
    return LibStub("LibDataBroker-1.1"):GetDataObjectByName("BattleCry")
end

---The tooltip a display shows for it: the texts of its lines.
---@param client table
---@return string[]
local function tooltip(client)
    client.tooltipLines = {}
    broker().OnTooltipShow(GameTooltip)
    local texts = {}
    for _, line in ipairs(client.tooltipLines) do
        texts[#texts + 1] = line.text
    end
    return texts
end

describe("Data Broker", function()
    it("is a launcher with BattleCry's icon", function()
        NewClient():login()
        local object = broker()
        assert.are.equal("launcher", object.type)
        assert.are.equal("BattleCry", object.label)
        assert.are.equal("Interface\\Icons\\Spell_Holy_RighteousFury", object.icon)
    end)

    it("opens the options on a click, and switches roleplay lines on a right-click", function()
        local client = NewClient():login()
        local dialog = LibStub("AceConfigDialog-3.0")
        broker().OnClick(nil, "LeftButton")
        assert.is_table(dialog.OpenFrames.BattleCry)
        local sayings = client.addon:GetModule("Sayings")
        broker().OnClick(nil, "RightButton")
        assert.is_false(sayings.db.profile.roleplay)
        assert.are.same({ 0.5, 0.5, 0.5 }, { broker().iconR, broker().iconG, broker().iconB }, "greyed")
        assert.is_true(client:printedContains("Roleplay lines off"))
        broker().OnClick(nil, "RightButton")
        assert.is_true(sayings.db.profile.roleplay)
        assert.are.same({ 1, 1, 1 }, { broker().iconR, broker().iconG, broker().iconB })
    end)

    it("greys its icon when roleplay is switched off elsewhere too", function()
        local client = NewClient():login()
        client:slash("roleplay off")
        assert.are.equal(0.5, broker().iconR, "by the command")
        client.addon:GetOptionsTable().args.general.args.roleplay.set({}, true)
        assert.are.equal(1, broker().iconR, "by the options")
    end)

    it("tells the state in its tooltip", function()
        local client = NewClient():login()
        local lines = tooltip(client)
        assert.are.equal("BattleCry", lines[1])
        assert.are.equal("Roleplay lines: on", lines[2])
        assert.are.equal("Global cooldown: 20 s", lines[3])
        assert.are.equal("Click: options. Right-click: roleplay lines on or off.", lines[#lines])
        client:slash("roleplay off")
        assert.are.equal("Roleplay lines: off (callouts only)", tooltip(client)[2])
    end)

    it("has a minimap button, which the General page hides", function()
        local client = NewClient():login()
        local button = LibStub("LibDBIcon-1.0"):GetMinimapButton("BattleCry")
        assert.is_true(button.shown)
        local option = client.addon:GetOptionsTable().args.general.args.minimap
        assert.is_true(option.get())
        option.set({}, false)
        assert.is_false(button.shown)
        assert.is_false(client.addon:GetOptionsTable().args.general.args.minimap.get())
        option.set({}, true)
        assert.is_true(button.shown)
        client.addon:SetModuleOn("Broker", false)
        assert.is_false(button.shown, "gone while the module is off")
    end)
end)
