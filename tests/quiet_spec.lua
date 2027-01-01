-- The Quiet spells page (Modules\Sayings\Quiet.lua): a table of the spells in the player's set that
-- say nothing now, each with its callout and why.

local L

---A logged-in warlock with the default set.
---@param before fun()? runs between loading and logging in, for another addon
---@return table client
---@return BattleCrySayings sayings
local function warlock(before)
    local client = NewClient({ class = "WARLOCK" })
    if before then before() end
    client:login()
    L = client.addon.L
    return client, client.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
end

---SmartRes2 with its rez message on.
local function smartRes2()
    local chat = LibStub("AceAddon-3.0"):NewAddon("SmartRes2"):NewModule("Chat")
    chat.db = { profile = { singleResOutput = "WHISPER" } }
    return chat
end

---The set's trigger of this name.
---@param sayings BattleCrySayings
---@param name string
---@return BattleCryTrigger
local function find(sayings, name)
    for _, trigger in ipairs(sayings:ClassSet().triggers) do
        if trigger.name == name then return trigger end
    end
    error("no trigger " .. name)
end

---The texts of a grid line's cells.
---@param line table
---@return string[]
local function texts(line)
    local out = {}
    for i, cell in ipairs(line.cells) do
        out[i] = cell:GetText()
    end
    return out
end

describe("the Quiet spells page", function()
    it("has no rows while every spell can speak", function()
        local client, sayings = warlock()
        assert.are.same({}, sayings.QuietSpells())
        local args = client.addon:GetOptionsTable().args.quiet.args
        assert.is_false(args.none.hidden())
        assert.is_true(args.table.hidden())
    end)

    it("names the spell, its callout and the addon that speaks for it, with the setting", function()
        local client, sayings = warlock(smartRes2)
        assert.are.same({
            { spell = "Soulstone Resurrection", callout = "Soulstone on {target}", why = L.QUIET_SMARTRES2 },
        }, sayings.QuietSpells())
        local args = client.addon:GetOptionsTable().args.quiet.args
        assert.is_true(args.none.hidden())
        assert.is_false(args.table.hidden())
    end)

    it("names a spell that is switched off, whoever else speaks for it", function()
        local _, sayings = warlock(smartRes2)
        find(sayings, "Soulstone Resurrection").off = true
        find(sayings, "Ritual of Doom").off = true
        local why = {}
        for _, row in ipairs(sayings.QuietSpells()) do
            why[row.spell] = row.why
        end
        assert.are.same({ ["Soulstone Resurrection"] = L.QUIET_OFF, ["Ritual of Doom"] = L.QUIET_OFF }, why)
    end)

    it("leaves the callout empty for a spell without one", function()
        local _, sayings = warlock()
        find(sayings, "Ritual of Doom").off = true
        assert.are.equal("", sayings.QuietSpells()[1].callout)
    end)

    it("gives every addon its own reason", function()
        local _, sayings = warlock(function()
            LibStub("AceAddon-3.0"):NewAddon("Huntsworn"):NewModule("FeedEmotes")
        end)
        assert.are.equal(L.QUIET_HUNTSWORN, sayings.SpokenForElsewhere({ spell = 6991 }))
        assert.is_nil(sayings.SpokenForElsewhere({ spell = 698 }))
    end)

    it("shows them in a table that is filled again each time the page opens", function()
        local client, sayings = warlock(smartRes2)
        local option = client.addon:GetOptionsTable().args.quiet.args.table
        assert.are.equal("BattleCry-Quiet", option.dialogControl)
        assert.is_nil(option.width, "AceConfigDialog then gives it the full width")

        local AceGUI = LibStub("AceGUI-3.0")
        local widget = AceGUI:Create("BattleCry-Quiet")
        -- As AceConfigDialog does for a description.
        widget:SetText(option.name)
        widget:SetFontObject()
        widget.grid:SetSize(700, 200)
        widget.grid:Layout()
        local lines = widget.grid.lines
        assert.are.same({ "Soulstone Resurrection", "Soulstone on {target}", L.QUIET_SMARTRES2 }, texts(lines[1]))
        assert.is_false(lines[2]:IsShown())

        find(sayings, "Ritual of Doom").off = true
        widget:SetText(option.name)
        assert.are.equal("Ritual of Doom", lines[1].cells[1]:GetText(), "by name")
        assert.is_true(lines[2]:IsShown())
        AceGUI:Release(widget)
    end)
end)
