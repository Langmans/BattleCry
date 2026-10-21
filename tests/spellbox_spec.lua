-- The spell box (Modules\Sayings\SpellBox.lua): the Add a spell box on the Triggers page, AceGUI's
-- edit box with a list under it that suggests spells as the player types, from the class's own set
-- and the spellbook.

local JUDGEMENT = 20271

---A logged-in client whose paladin set holds only Judgement.
---@return table client
---@return BattleCrySayings sayings
local function client()
    local c = NewClient():login()
    local sayings = c.addon:GetModule("Sayings") --[[@as BattleCrySayings]]
    sayings:SetClassSet({
        triggers = { { spell = JUDGEMENT, name = "Judgement", chance = 0, cooldown = 0, lines = {} } },
    })
    return c, sayings
end

---Types `text` into the box as the player would: the edit box's text changes by user input.
---@param box table
---@param text string
local function typeInto(box, text)
    box.editbox:SetText(text)
    for _, hook in ipairs(box.editbox.hooks.OnTextChanged or {}) do
        hook(box.editbox, true)
    end
end

---The texts of the suggestions shown under the box, none while the list is shut.
---@param box table
---@return string[]
local function shown(box)
    local texts = {}
    if box.pullout and box.pullout.frame.shown then
        for _, item in box.pullout:IterateItems() do
            texts[#texts + 1] = item:GetText()
        end
    end
    return texts
end

describe("the spell box", function()
    it("suggests the class's spells and the spellbook's, starts first, without those already there", function()
        local c, sayings = client()
        c.spellbook = { 20271, 7294, 6603 } -- Judgement, Retribution Aura, Auto Attack
        local names = sayings.SpellSuggestions("ret")
        assert.are.same({ "Retribution Aura" }, names)
        assert.are.same(
            { "Swift Judgement" },
            sayings.SpellSuggestions("judge"),
            "Judgement is a trigger already, Swift Judgement is not"
        )
        assert.are.same({ "Redemption" }, sayings.SpellSuggestions("redemp"), "from the class's set")
        names = sayings.SpellSuggestions("HOLY")
        assert.are.equal("Holy Light", names[1], "names starting with it first, alphabetical")
        assert.is_true(#sayings.SpellSuggestions("a") <= 10, "at most ten")
        assert.are.same({}, sayings.SpellSuggestions("zzz"))
    end)

    it("shows them under the box from two letters on, and a click adds that spell", function()
        client()
        local box = LibStub("AceGUI-3.0"):Create("BattleCry-SpellBox")
        local entered
        box:SetCallback("OnEnterPressed", function(_, _, text)
            entered = text
        end)
        typeInto(box, "e")
        assert.are.same({}, shown(box), "one letter: nothing yet")
        typeInto(box, "exo")
        assert.are.same({ "Exorcism" }, shown(box))
        for _, item in box.pullout:IterateItems() do
            item:Fire("OnClick")
        end
        assert.are.equal("Exorcism", entered)
        assert.are.equal("Exorcism", box.editbox:GetText())
        assert.are.same({}, shown(box), "shut after the click")
        typeInto(box, "zzz")
        assert.are.same({}, shown(box), "nothing fits: shut")
    end)

    it("shuts its list when the box goes", function()
        client()
        local AceGUI = LibStub("AceGUI-3.0")
        local box = AceGUI:Create("BattleCry-SpellBox")
        typeInto(box, "exo")
        AceGUI:Release(box)
        assert.are.same({}, shown(box))
        assert.are.equal(box, AceGUI:Create("BattleCry-SpellBox"), "used again as a spell box")
    end)

    it("is the Triggers page's Add a spell box", function()
        local c = client()
        local add = c.addon:GetOptionsTable().args.triggers.args.add
        assert.are.equal("BattleCry-SpellBox", add.dialogControl)
    end)
end)
