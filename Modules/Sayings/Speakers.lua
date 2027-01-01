local _, ns = ...

-- The other addons that say something on a spell themselves, each behind an adapter of
-- LibAskAround-1.0. Before a line goes out they are asked one question, SpeaksFor(spell ID): one that
-- answers why, in words for the player, keeps BattleCry quiet; nil leaves it to the next. Each reads
-- its addon's settings at that moment, so a change there counts at once. One that breaks costs only
-- its own answer.

---@type BattleCry
local BC = ns.BC
local L = BC.L

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

local speakers = LibStub("LibAskAround-1.0"):New({
    ---@param adapter LibAskAroundAdapter
    ---@param question string
    ---@param message string
    onError = function(adapter, question, message)
        BC:Log("error", "speakers: {1} {2}: {3}", adapter.name, question, message)
    end,
}) --[[@as LibAskAroundList]]

---An adapter's Get for an Ace3 addon that speaks through one of its modules: that module while it is on.
---@param addonName string
---@param moduleName string
---@return fun(): table?
local function ModuleOf(addonName, moduleName)
    return function()
        local addon = LibStub("AceAddon-3.0"):GetAddon(addonName, true) --[[@as AceAddon?]]
        local module = addon and addon:GetModule(moduleName, true) --[[@as AceModule?]]
        return module and module:IsEnabled() and module or nil
    end
end

---The spell IDs of these lists as one set.
---@param ... number[]
---@return table<number, true>
local function Spells(...)
    ---@type table<number, true>
    local set = {}
    for _, list in ipairs({ ... } --[[@as number[][] ]]) do
        for _, spell in ipairs(list) do
            set[spell] = true
        end
    end
    return set
end

-- Every rank: a trigger the player made holds the ID of any of them.
local RESURRECTION = { 2006, 2010, 10880, 10881, 20770, 25435, 48171 }
local REDEMPTION = { 7328, 10322, 10324, 20772, 20773, 48949, 48950 }
local ANCESTRAL_SPIRIT = { 2008, 20609, 20610, 20776, 20777, 25590, 49277 }
local FEED_PET = 6991

-- What SmartRes2 announces, from the spell list of its LibResInfo-2.0, which keeps it to itself. That
-- does not hold Forever's Revive. Left out here: Revive Pet, whose whisper reaches no pet.
local SMARTRES2_SPELLS = Spells(
    RESURRECTION,
    REDEMPTION,
    ANCESTRAL_SPIRIT,
    { 20484, 20739, 20742, 20747, 20748, 26994, 48477 }, -- Rebirth
    { 50769, 61999, 115178 }, -- Mists' Revive, Raise Ally, Resuscitate
    { 20707, 20762, 20763, 20764, 20765, 27239, 47883 } -- Soulstone
)

speakers:Add({
    key = "smartres2",
    name = "SmartRes2",
    Get = ModuleOf("SmartRes2", "Chat"),
    ---@param chat { db: { profile: { singleResOutput: string } } }
    ---@param spell number
    ---@return string?
    SpeaksFor = function(chat, spell)
        return SMARTRES2_SPELLS[spell] and chat.db.profile.singleResOutput ~= "NONE" and L.QUIET_SMARTRES2 or nil
    end,
})

-- Lightwork says nothing on a rez in a fight.
local LIGHTWORK_SPELLS =
    Spells(RESURRECTION, REDEMPTION, ANCESTRAL_SPIRIT, { 437138, 1237948, 1237949, 1237950, 1237951 }) -- Forever's Revive

speakers:Add({
    key = "lightwork",
    name = "Lightwork",
    Get = ModuleOf("Lightwork", "Rescues"),
    ---@param rescues { db: { profile: { announce: boolean? } } } nil in a version without the setting
    ---@param spell number
    ---@return string?
    SpeaksFor = function(rescues, spell)
        return LIGHTWORK_SPELLS[spell] and rescues.db.profile.announce and L.QUIET_LIGHTWORK or nil
    end,
})

speakers:Add({
    key = "huntsworn",
    name = "Huntsworn",
    Get = ModuleOf("Huntsworn", "FeedEmotes"),
    ---@param _ table the module: on is enough
    ---@param spell number
    ---@return string?
    SpeaksFor = function(_, spell)
        return spell == FEED_PET and L.QUIET_HUNTSWORN or nil
    end,
})

speakers:Add({
    key = "feedpetemotes",
    name = "FeedPetEmotes",
    ---@return boolean
    IsUsable = function()
        return C_AddOns.IsAddOnLoaded("FeedPetEmotes")
    end,
    ---@param spell number
    ---@return string?
    SpeaksFor = function(spell)
        return spell == FEED_PET and L.QUIET_FEEDPETEMOTES or nil
    end,
})

-- WindTools' utility announcements: the kind each spell's general setting goes by. Ritual of Summoning,
-- Ritual of Souls, and the portals up to Mists.
---@type table<number, "spell"|"portal">
local WINDTOOLS_KINDS = { [698] = "spell", [29893] = "spell" }
local PORTALS = Spells(
    { 10059, 11416, 11419, 32266, 33691, 49360, 88345, 132620 }, -- the Alliance's
    { 11417, 11418, 11420, 32267, 35717, 49361, 88346, 132626 }, -- the Horde's
    { 53142, 120146 } -- Dalaran, old and new
)
for spell in pairs(PORTALS) do
    WINDTOOLS_KINDS[spell] = "portal"
end

speakers:Add({
    key = "windtools",
    name = "WindTools",
    Get = ModuleOf("ElvUI_WindTools", "Announcement"),
    ---@param announcement BattleCryWindToolsAnnouncement
    ---@param spell number
    ---@return string?
    SpeaksFor = function(announcement, spell)
        local kind = WINDTOOLS_KINDS[spell]
        if not kind or not announcement.initialized then return nil end
        local utility = announcement.db.utility
        local setting = utility.custom[tostring(spell)] or utility.general[kind]
        return setting.enable and announcement:GetChannel(utility.channel) ~= "NONE" and L.QUIET_WINDTOOLS or nil
    end,
})

---Which other addon already speaks for this trigger's spell, so it stays quiet: a sentence for the
---player, nil for none.
---@param trigger BattleCryTrigger
---@return string?
function M.SpokenForElsewhere(trigger)
    return (speakers:First("SpeaksFor", trigger.spell)) --[[@as string?]]
end
