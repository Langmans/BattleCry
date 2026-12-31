local _, ns = ...

-- The sayings engine: a spell the player casts finds its trigger by name (every rank counts), and
-- Pick.lua chooses and sends a line. The class's set of triggers lives in the profile, copied from
-- Data\<Class>.lua the first time; the player's changes stay there.

---@type BattleCry
local BC = ns.BC
local L = BC.L

---@type BattleCrySayings
local M = BC:NewModule("Sayings")
-- roleplay false: only callouts go out, for raiders who want nothing else. Per character, trees:
-- per spec of a dual spec, how its talent tree is decided: nil is auto (a tree's own spell, else
-- the group role, else the points), "points" the points only, a number that tree (a retribution
-- paladin at level 20 has most of its points in Holy).
M.defaults = {
    profile = {
        roleplay = true,
        globalCooldown = 20,
        quietResting = true,
        accent = true,
        -- Kinds of line (BC.lineTags) switched on: false leaves them out.
        tags = { dadJoke = true, skyrim = true, comics = true, lotr = true, memes = true },
        classes = {},
    },
    char = { trees = {} },
}

---The active spec of a dual spec, 1 on a client without them.
---@return number
function M.SpecGroup()
    local get = C_SpecializationInfo.GetActiveSpecGroup
    return get and get() or 1
end

-- The player's class file. The client knows it as the addon loads, and the options page asks for
-- the class's set before the module runs.
---@type string
local playerClass = select(2, UnitClass("player"))

---The player's class file.
---@return string
function M.PlayerClass()
    return playerClass
end

---A talent tree's name as the options show it: each word capitalized ("beast mastery" gives
---"Beast Mastery").
---@param name string the lower-case name, as BC.classTrees keys it
---@return string
function M.TreeTitle(name)
    ---A word with its first letter capitalized.
    ---@param first string
    ---@param rest string
    ---@return string
    local function Capitalize(first, rest)
        return first:upper() .. rest
    end
    return (name:gsub("(%a)(%a*)", Capitalize))
end
-- The triggers by their spell's name in lower case, rebuilt when the set changes.
---@type table<string, BattleCryTrigger>
local byName = {}
-- The last UNIT_SPELLCAST_SENT: its cast GUID, the target's name, whether that is a friend or an
-- enemy (nil: not known), and what kind of opponent another player the player can attack is, for
-- the cast that follows.
---@type GameValue, GameValue, BattleCryCastOn?, BattleCryOpponent?
local sentGUID, sentTarget, sentReaction, sentOpponent
-- An opponent that is another player in world PvP, a battleground or an arena; a duel's is
-- BC.castOn.duel.
local OPPONENT_PLAYER = "player"
-- Units whose name may be the cast's target, beyond the player and the group: friend or enemy is
-- read from the one that has it.
local NAMED_UNITS = { "target", "mouseover", "focus", "pettarget" }

---A deep copy of plain data.
---@param value GameValue
---@return GameValue
local function Copy(value)
    if type(value) ~= "table" then return value end
    local source = value --[[@as table<GameValue, GameValue>]]
    ---@type table<GameValue, GameValue>
    local copy = {}
    for key, item in pairs(source) do
        copy[key] = Copy(item)
    end
    return copy
end

-- The player's race file, as the data's Races marks and the accents name it.
---@type string
local playerRace = select(2, UnitRace("player"))

---The player's race file (UnitRace's second return: "Dwarf", "Scourge").
---@return string
function M.PlayerRace()
    return playerRace
end

---Whether a trigger or line of the data is for this client (a trigger's mark) and the player's
---race: one without a client or races is for all.
---@param item BattleCryTrigger|BattleCryLine
---@return boolean
local function ForPlayerRace(item)
    local clients = item.clients --[[@as table<string, true>?]]
    if clients and not clients[BC.client] then return false end
    if not item.races then return true end
    for _, race in ipairs(item.races) do
        if race == playerRace then return true end
    end
    return false
end

---Copies into `lines` the data's lines for the player's race, without their race marks.
---@param lines BattleCryLine[]
---@param from BattleCryLine[]
local function AddRaceLines(lines, from)
    for _, line in ipairs(from) do
        if ForPlayerRace(line) then
            local copy = Copy(line) --[[@as BattleCryLine]]
            copy.races = nil
            lines[#lines + 1] = copy
        end
    end
end

---A copy of a data trigger for the player's race: its lines for that race, no race marks.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
local function RaceCopy(trigger)
    local lines = {}
    AddRaceLines(lines, trigger.lines)
    return {
        spell = trigger.spell,
        name = trigger.name,
        chance = trigger.chance,
        cooldown = trigger.cooldown,
        unlessLoaded = Copy(trigger.unlessLoaded) --[[@as string[]? ]],
        stacks = trigger.stacks,
        heals = trigger.heals,
        byPet = trigger.byPet,
        event = trigger.event,
        hides = trigger.hides,
        lines = lines,
    }
end

-- The defaults of the player's class and race, built once: the data does not change while the
-- game runs.
---@type BattleCryClassSet?
local defaults

---The player's defaults: the class's triggers, then the common ones (Data\Common.lua) of the
---player's race. A spell both have keeps the class's chance and cooldown, with the common lines
---first. Only lines and triggers for this client and the player's race come in. Shared: copy
---before changing it.
---@return BattleCryClassSet
function M.Defaults()
    if defaults then return defaults end
    ---@type BattleCryTrigger[]
    local triggers = {}
    ---@type table<string, BattleCryTrigger>
    local byDataName = {}
    for _, trigger in ipairs((BC.classDefaults[playerClass] or { triggers = {} }).triggers) do
        if ForPlayerRace(trigger) then
            local copy = RaceCopy(trigger)
            triggers[#triggers + 1] = copy
            byDataName[trigger.name] = copy
        end
    end
    for _, common in ipairs(BC.commonDefaults.triggers) do
        local own = byDataName[common.name]
        if own then
            local lines = {}
            AddRaceLines(lines, common.lines)
            for _, line in ipairs(own.lines) do
                lines[#lines + 1] = line
            end
            own.lines = lines
        elseif ForPlayerRace(common) then
            triggers[#triggers + 1] = RaceCopy(common)
        end
    end
    defaults = { triggers = triggers }
    return defaults
end

---The profile's sets of triggers, by class file.
---@return table<string, BattleCryClassSet>
local function Classes()
    return M.db.profile.classes --[[@as table<string, BattleCryClassSet>]]
end

---The data names of every default trigger, as a set's `seen`.
---@return table<string, true>
local function AllSeen()
    local seen = {}
    for _, trigger in ipairs(M.Defaults().triggers) do
        seen[trigger.name] = true
    end
    return seen
end

---Gives the saved trigger's lines without dialect versions the data's, where the data has a line of
---the same text: a line the player rewrote keeps their own words, plain.
---@param trigger BattleCryTrigger the saved one
---@param data BattleCryTrigger the data's of the same name
local function AddDialects(trigger, data)
    for _, line in ipairs(trigger.lines) do
        if not line.dialects then
            for _, dataLine in ipairs(data.lines) do
                if dataLine.dialects and dataLine.text == line.text then
                    line.dialects = Copy(dataLine.dialects) --[[@as table<string, string>]]
                end
            end
        end
    end
end

-- The sets checked for new defaults this session: once each, weak so a replaced set goes.
---@type table<BattleCryClassSet, true>
local checked = setmetatable({}, { __mode = "k" })

---Brings a saved set up to the data: adds the default triggers it has not seen yet, at the end, and
---tells the player (a new rune). One the player removed is in `seen` and stays out; so does one
---whose spell the set already has under another data name. A set saved before `seen` existed
---counts what it holds as seen. A trigger it has takes the data's unlessLoaded, which the player
---does not set (SmartRes2 support reaches a set saved before it), and its lines the data's dialect
---versions.
---@param set BattleCryClassSet
local function AddNewDefaults(set)
    checked[set] = true
    if not set.seen then
        set.seen = {}
        for _, trigger in ipairs(set.triggers) do
            set.seen[trigger.name] = true
        end
    end
    ---@type table<string, BattleCryTrigger>
    local byDataName = {}
    for _, trigger in ipairs(M.Defaults().triggers) do
        byDataName[trigger.name] = trigger
    end
    local seen, have = set.seen, {}
    for _, trigger in ipairs(set.triggers) do
        have[M.TriggerName(trigger)] = true
        local data = byDataName[trigger.name]
        if data then
            trigger.unlessLoaded = Copy(data.unlessLoaded) --[[@as string[]? ]]
            AddDialects(trigger, data)
        end
    end
    ---@type string[]
    local added = {}
    for _, trigger in ipairs(M.Defaults().triggers) do
        if not seen[trigger.name] then
            seen[trigger.name] = true
            local name = M.TriggerName(trigger)
            if not have[name] then
                set.triggers[#set.triggers + 1] = Copy(trigger) --[[@as BattleCryTrigger]]
                added[#added + 1] = name
            end
        end
    end
    if #added > 0 then BC:Print(L.NEW_DEFAULTS:format(table.concat(added, ", "))) end
end

---This class's set of triggers in the profile, made from the class's defaults (none: empty) the
---first time; a saved one gets the defaults it has not seen yet, once a session.
---@return BattleCryClassSet
function M:ClassSet()
    local classes = Classes()
    local set = classes[playerClass] --[[@as BattleCryClassSet?]]
    if not set then
        set = Copy(M.Defaults()) --[[@as BattleCryClassSet]]
        set.seen = AllSeen()
        classes[playerClass] = set
        checked[set] = true
    elseif not checked[set] then
        AddNewDefaults(set)
    end
    return set
end

---Replaces this class's set with a copy of `set`, every default counted as seen: the set the
---player chose (a reset, an import) gets no defaults added later but new ones.
---@param set BattleCryClassSet
function M:SetClassSet(set)
    local copy = Copy(set) --[[@as BattleCryClassSet]]
    copy.seen = AllSeen()
    checked[copy] = true
    Classes()[playerClass] = copy
    self:Rebuild()
end

---The trigger's spell name as the client gives it, or its English name; an event's own name.
---@param trigger BattleCryTrigger
---@return string
function M.TriggerName(trigger)
    if trigger.event then return L["EVENT_" .. trigger.event:upper()] or trigger.name end
    return C_Spell.GetSpellName(trigger.spell) or trigger.name
end
local TriggerName = M.TriggerName

---Whether one entry of unlessLoaded speaks now: an addon ("FeedPetEmotes") while it is loaded, an
---Ace3 addon's module ("Huntsworn:FeedEmotes") while that module is on, and with a third part
---("SmartRes2:Chat:singleResOutput") only while that setting of the module's profile is set and not
---"NONE": a boolean option counts while true, a missing one (an older version) as quiet.
---@param entry string
---@return boolean
local function Speaks(entry)
    local addon, module = entry:match("^([^:]+):(.+)$")
    if not addon then return C_AddOns.IsAddOnLoaded(entry) == true end
    if not C_AddOns.IsAddOnLoaded(addon) then return false end
    local name, setting = module:match("^([^:]+):(.+)$")
    local object = LibStub("AceAddon-3.0"):GetAddon(addon, true) ---@type AceAddon?
    local found = object and object.modules[name or module] ---@type AceModule?
    if found == nil or found:IsEnabled() ~= true then return false end
    if not setting then return true end
    local db = rawget(found --[[@as table]], "db") --[[@as { profile: table<string, any> }?]]
    ---@type string|boolean|nil
    local value = db and db.profile[setting]
    return value ~= nil and value ~= false and value ~= "NONE"
end

---Whether another addon already speaks for this trigger's spell (its unlessLoaded), so it stays
---quiet: Feed Pet while Huntsworn's Feed Emotes is on. Asked at every cast, so switching that
---module counts at once.
---@param trigger BattleCryTrigger
---@return boolean
function M.SpokenForElsewhere(trigger)
    for _, entry in ipairs(trigger.unlessLoaded or {}) do
        if Speaks(entry) then return true end
    end
    return false
end

-- The player's events: the casts (a cast of the pet's that went through too), and UNIT_AURA while a
-- trigger asks for a buff's stacks. Registered through a frame of its own, because AceEvent has no
-- unit events, and the client would otherwise hand over every cast and buff of every unit near by.
local CAST_EVENTS = { "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_SUCCEEDED" }
local PET_CAST_EVENTS = { UNIT_SPELLCAST_SUCCEEDED = true }
local casts = CreateFrame("Frame")

-- The triggers on events (those with an event) by their event; rebuilt with byName.
---@type table<string, BattleCryTrigger>
local eventTriggers = {}

---The switched-on trigger of an event (BC.events), nil for none (Events.lua).
---@param event string
---@return BattleCryTrigger?
function M.EventTrigger(event)
    local trigger = eventTriggers[event]
    if trigger and not trigger.off then return trigger end
end

-- The triggers of the pet's own spells (those with byPet) by their spell's name in lower case:
-- Seduction, Spell Lock. Rebuilt with byName; the player's own cast of the name says nothing.
---@type table<string, BattleCryTrigger>
local petByName = {}

-- The triggers on a buff's stacks (those with stacks): they speak as the player's buff of their
-- spell's name reaches that many, not on a cast. Rebuilt with byName.
---@type BattleCryTrigger[]
local stackTriggers = {}
-- The stack triggers whose buff has reached its stacks and not dropped below them since, so each
-- climb speaks once. Weak keys: a replaced set's triggers go.
---@type table<BattleCryTrigger, true>
local reached = setmetatable({}, { __mode = "k" })

---Rebuilds the lookups by spell name, of the pet's spells, of the events and of the stack triggers,
---and listens to the player's buffs only while a stack trigger is there.
function M:Rebuild()
    wipe(byName)
    wipe(petByName)
    wipe(eventTriggers)
    wipe(stackTriggers)
    for _, trigger in ipairs(self:ClassSet().triggers) do
        if trigger.event then
            eventTriggers[trigger.event] = trigger
        elseif trigger.stacks then
            stackTriggers[#stackTriggers + 1] = trigger
        elseif trigger.byPet then
            petByName[TriggerName(trigger):lower()] = trigger
        else
            byName[TriggerName(trigger):lower()] = trigger
        end
    end
    if #stackTriggers > 0 and self:IsEnabled() then
        casts:RegisterUnitEvent("UNIT_AURA", "player")
    else
        casts:UnregisterEvent("UNIT_AURA")
    end
end

---A buff of the player changed: a stack trigger speaks as its buff reaches its stacks, once, until
---they drop below them (a hit, standing still) or the buff goes. Hidden stacks change nothing.
function M:UNIT_AURA()
    for _, trigger in ipairs(stackTriggers) do
        local aura = C_UnitAuras.GetAuraDataBySpellName("player", TriggerName(trigger), "HELPFUL")
        local stacks = aura and aura.applications or 0
        if issecretvalue(stacks) then
            -- Unknown: neither reached nor dropped.
        elseif stacks < trigger.stacks then
            reached[trigger] = nil
        elseif not reached[trigger] and not trigger.off then
            reached[trigger] = true
            self:Say(trigger)
        end
    end
end

---The switched-on trigger of a spell, nil for none or a hidden ID. Classic names some ranks with
---a word in brackets ("Create Healthstone (Major)"): without a trigger of the full name, the name
---without the brackets counts, while Faerie Fire (Feral) keeps its own trigger.
---@param spellID GameValue
---@return BattleCryTrigger?
local function TriggerOf(spellID)
    if issecretvalue(spellID) then return nil end
    local name = C_Spell.GetSpellName(spellID --[[@as number]])
    if not name then return nil end
    name = name:lower()
    local trigger = byName[name] or byName[name:gsub(" %b()$", "")]
    if trigger and not trigger.off then return trigger end
end

---Whether this GUID is the cast UNIT_SPELLCAST_SENT last told of.
---@param castGUID GameValue
---@return boolean
local function IsSentCast(castGUID)
    return not issecretvalue(castGUID) and not issecretvalue(sentGUID) and castGUID == sentGUID
end

---Whether the unit of this name is a friend or an enemy, as the cast starts. UNIT_SPELLCAST_SENT
---names the target only, so the unit is found by name: the player and the group's members are
---friends; else target, mouseover or focus, whichever has the name, by whether the player can
---attack it. Nil when none has it or the client hides a name. Second, when it is another player the
---player can attack, what kind of opponent: "duel" for one of the player's own faction outside a
---battleground or arena (Classic duels only within a faction), else "player" (world PvP).
---@param name GameValue
---@return BattleCryCastOn? reaction
---@return BattleCryOpponent? opponent
local function ReactionOf(name)
    if name == nil or issecretvalue(name) or name == "" then return nil, nil end
    local who = name --[[@as string]]
    local me = UnitName("player")
    if (not issecretvalue(me) and who == me) or UnitInParty(who) or UnitInRaid(who) then
        return BC.castOn.friend, nil
    end
    for _, unit in ipairs(NAMED_UNITS) do
        local unitName = UnitName(unit)
        if not issecretvalue(unitName) and unitName == who then
            if not UnitCanAttack("player", unit) then return BC.castOn.friend, nil end
            if not UnitIsPlayer(unit) then return BC.castOn.enemy, nil end
            local _, kind = IsInInstance()
            local inPvP = kind == "pvp" or kind == "arena"
            local ownFaction = UnitFactionGroup(unit) == UnitFactionGroup("player")
            return BC.castOn.enemy, (ownFaction and not inPvP) and BC.castOn.duel or OPPONENT_PLAYER
        end
    end
    return nil, nil
end

---A cast begins: its target, and the buffs its lines ask about as they are now (a cast time may
---outlast them).
---@param _ string the event
---@param unit string
---@param target GameValue the target's name, "" without one
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_SENT(_, unit, target, castGUID, spellID)
    sentGUID, sentTarget = castGUID, target
    sentReaction, sentOpponent = ReactionOf(target)
    local trigger = TriggerOf(spellID)
    if trigger then self:NoteAuras(trigger) end
end

---The target of the cast with this GUID as UNIT_SPELLCAST_SENT gave it; nil without one or when the
---client hides it.
---@param castGUID GameValue
---@return string?
local function TargetOf(castGUID)
    if not IsSentCast(castGUID) then return nil end
    if issecretvalue(sentTarget) or sentTarget == "" then return nil end
    return sentTarget --[[@as string]]
end

---Whether the target of the cast with this GUID was a friend or an enemy as it started (nil when
---not known), and the kind of opponent when it was another player the player can attack.
---@param castGUID GameValue
---@return BattleCryCastOn? reaction
---@return BattleCryOpponent? opponent
local function ReactionAt(castGUID)
    if not IsSentCast(castGUID) then return nil, nil end
    return sentReaction, sentOpponent
end

-- A cast with a cast time speaks LEAD seconds before its end, while the player still casts: a line
-- waits for the next key press (Core\Chat.lua), and after a Hearthstone that press would come after
-- the teleport. One stopped before then says nothing. A cast of LEAD seconds or less, or of a
-- hidden length, speaks as it starts. An instant speaks as it goes through.
local LEAD = 2
-- The cast that spoke last, so its UNIT_SPELLCAST_SUCCEEDED stays quiet.
---@type GameValue
local spokenGUID
-- The cast waiting for its timer: its trigger, GUID, target, the target's reaction, and its kind of
-- opponent.
---@type BattleCryTrigger?, GameValue, string?, BattleCryCastOn?, BattleCryOpponent?
local pendingTrigger, pendingGUID, pendingTarget, pendingReaction, pendingOpponent

---Says a line of `trigger` for the cast with this GUID, once.
---@param trigger BattleCryTrigger
---@param castGUID GameValue
---@param target string?
---@param reaction BattleCryCastOn?
---@param opponent BattleCryOpponent?
local function Speak(trigger, castGUID, target, reaction, opponent)
    spokenGUID = not issecretvalue(castGUID) and castGUID or nil
    M:Say(trigger, target, reaction, opponent)
end

---The timer of a cast came due: it speaks if it is still being cast and has not spoken yet.
local function SpeakPending()
    local castID = select(7, UnitCastingInfo("player"))
    if issecretvalue(castID) or castID ~= pendingGUID or pendingGUID == spokenGUID then return end
    Speak(pendingTrigger --[[@as BattleCryTrigger]], pendingGUID, pendingTarget, pendingReaction, pendingOpponent)
end

---@param _ string the event
---@param unit string
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_START(_, unit, castGUID, spellID)
    local trigger = TriggerOf(spellID)
    if not trigger then return end
    local _, _, _, startMs, endMs = UnitCastingInfo("player")
    local wait = 0
    if not issecretvalue(startMs) and not issecretvalue(endMs) and startMs and endMs then
        wait = (endMs - startMs) / 1000 - LEAD
    end
    if wait <= 0 or issecretvalue(castGUID) then
        Speak(trigger, castGUID, TargetOf(castGUID), ReactionAt(castGUID))
        return
    end
    pendingTrigger, pendingGUID = trigger, castGUID
    pendingTarget, pendingReaction, pendingOpponent = TargetOf(castGUID), ReactionAt(castGUID)
    C_Timer.After(wait, SpeakPending)
end

---@param _ string the event
---@param unit string
---@param castGUID GameValue
---@param spellID GameValue
function M:UNIT_SPELLCAST_SUCCEEDED(_, unit, castGUID, spellID)
    if unit == "pet" then
        self:PetCast(spellID)
        return
    end
    local trigger = TriggerOf(spellID)
    if not trigger then return end
    if not issecretvalue(castGUID) and castGUID == spokenGUID then return end
    -- A cast whose start went unseen: its buffs as they are now.
    if not IsSentCast(castGUID) then self:NoteAuras(trigger) end
    Speak(trigger, castGUID, TargetOf(castGUID), ReactionAt(castGUID))
end

---The pet cast a spell, and it went through: its trigger speaks, at the pet's target as it is now
---(the pet's casts have no UNIT_SPELLCAST_SENT), a friend or an enemy as ReactionOf finds it.
---@param spellID GameValue
function M:PetCast(spellID)
    if issecretvalue(spellID) then return end
    local name = C_Spell.GetSpellName(spellID --[[@as number]])
    local trigger = name and petByName[name:lower()]
    if not trigger or trigger.off then return end
    local target = UnitName("pettarget")
    if issecretvalue(target) then target = nil end
    local reaction, opponent = ReactionOf(target)
    self:NoteAuras(trigger)
    self:Say(trigger, target --[[@as string?]], reaction, opponent)
end

---@param _ Frame
---@param event string
---@param ... GameValue the event's own arguments
local function OnCastEvent(_, event, ...)
    M[event](M, event, ...)
end
casts:SetScript("OnEvent", OnCastEvent)

function M:OnEnable()
    self:Rebuild()
    self:RegisterTriggerEvents()
    for _, event in ipairs(CAST_EVENTS) do
        if PET_CAST_EVENTS[event] then
            casts:RegisterUnitEvent(event, "player", "pet")
        else
            casts:RegisterUnitEvent(event, "player")
        end
    end
end

function M:OnDisable()
    for _, event in ipairs(CAST_EVENTS) do
        casts:UnregisterEvent(event)
    end
    casts:UnregisterEvent("UNIT_AURA")
end

---@param rest string a trigger's name
local function OnTest(rest)
    local trigger = byName[rest:lower()]
    if trigger then
        M:Test(trigger)
    else
        BC:Print(L.NO_TRIGGER:format(rest))
    end
end

local function OnList()
    for _, trigger in ipairs(M:ClassSet().triggers) do
        local count = #trigger.lines
        local text = (count == 1 and L.LIST_LINE or L.LIST_LINES):format(TriggerName(trigger), count)
        BC:Print(trigger.off and L.LIST_OFF:format(text) or text)
    end
end

---Switches every roleplay line on or off (callouts stay), and tells the rest of BattleCry with the
---message BATTLECRY_ROLEPLAY (on). `announce`: say so in chat, as the command and the broker do.
---@param on boolean
---@param announce boolean?
function M:SetRoleplay(on, announce)
    self.db.profile.roleplay = on
    if announce then BC:Print(on and L.ROLEPLAY_ON or L.ROLEPLAY_OFF) end
    BC:SendMessage("BATTLECRY_ROLEPLAY", on)
end

---Puts this class's triggers back to the class's defaults.
function M:Reset()
    self:SetClassSet(M.Defaults())
end

local function OnReset()
    M:Reset()
    BC:Print(L.RESET_DONE)
end

---@param rest string "on" or "off"
local function OnRoleplay(rest)
    if rest == "on" or rest == "off" then
        M:SetRoleplay(rest == "on", true)
    else
        BC:Print("/battlecry roleplay on | off")
    end
end

---@param rest string "auto", "points" or a tree's name
local function OnTree(rest)
    local trees = BC.classTrees[playerClass]
    if not trees then
        BC:Print(L.TREE_NONE)
        return
    end
    local name, group = rest:lower(), M.SpecGroup()
    if name == "auto" then
        M.db.char.trees[group] = nil
        BC:Print(L.TREE_SET_AUTO:format(group))
    elseif name == "points" then
        M.db.char.trees[group] = "points"
        BC:Print(L.TREE_SET_POINTS:format(group))
    elseif trees[name] then
        M.db.char.trees[group] = trees[name]
        BC:Print(L.TREE_SET_FIXED:format(group, M.TreeTitle(name)))
    else
        ---@type string[]
        local names = {}
        for treeName in pairs(trees) do
            names[#names + 1] = treeName
        end
        ---In the client's tree order.
        ---@param a string
        ---@param b string
        ---@return boolean
        local function ByIndex(a, b)
            return trees[a] < trees[b]
        end
        table.sort(names, ByIndex)
        BC:Print("/battlecry tree auto | points | " .. table.concat(names, " | "))
    end
end

BC:AddCommand("test", L.HELP_TEST, OnTest)
BC:AddCommand("tree", L.HELP_TREE, OnTree)
BC:AddCommand("list", L.HELP_LIST, OnList)
BC:AddCommand("reset", L.HELP_RESET, OnReset)
BC:AddCommand("roleplay", L.HELP_ROLEPLAY, OnRoleplay)
