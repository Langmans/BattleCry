local _, ns = ...

-- Choosing a trigger's line and sending it. A line fits when its place, channel, {target} and
-- conditions allow it; a callout also needs its group chat to be there (the context's chats). A
-- fitting callout (for what the raid needs to know) always goes out. A fitting roleplay line goes out when the player has roleplay on, neither the
-- trigger's cooldown nor the global cooldown holds it, the chance hits, and the player is not
-- resting while asking for quiet.
-- Between fitting lines the pick goes in rounds: each line once, in a random order, then a new
-- round in a new order that does not start with the line that went out last.

---@type BattleCry
local BC = ns.BC
local L = BC.L
local M = BC:GetModule("Sayings") --[[@as BattleCrySayings]]

local C, CALLOUTS = BC.channels, BC.callouts
local CHAT_TYPES = { [C.say] = "SAY", [C.yell] = "YELL", [C.emote] = "EMOTE" }
local LABELS = {
    [C.say] = L.CHANNEL_SAY,
    [C.yell] = L.CHANNEL_YELL,
    [C.emote] = L.CHANNEL_EMOTE,
    [C.game] = L.CHANNEL_GAME,
    [C.smart] = L.CHANNEL_SMART,
    [C.party] = L.CHANNEL_PARTY,
    [C.raid] = L.CHANNEL_RAID,
    [C.instance] = L.CHANNEL_INSTANCE,
}
-- The game emote after a dad joke: /lol, whose token is LAUGH.
local DAD_LAUGH = "LAUGH"
-- The {target} a test fills in.
local TEST_TARGET = L.TEST_TARGET

-- Reused lists of the indexes of fitting lines: callouts, roleplay lines, both, and the ones a
-- pick may choose from.
---@type number[], number[], number[], number[]
local callouts, roleplay, both, candidates = {}, {}, {}, {}
-- Per trigger: the lines that went out this round (index -> true), the line that went out last,
-- and when its last roleplay line went out. Weak keys: a replaced set's triggers go.
---@type table<BattleCryTrigger, table<number, true>>
local round = setmetatable({}, { __mode = "k" })
---@type table<BattleCryTrigger, number>
local lastLine = setmetatable({}, { __mode = "k" })
---@type table<BattleCryTrigger, number>
local lastSaid = setmetatable({}, { __mode = "k" })
-- When the last roleplay line that counts for the global cooldown went out.
local globalAt = -math.huge
-- The buffs the current cast's lines ask about that were on the player as it started, by spell ID.
---@type table<number, true>
local aurasAtStart = {}
-- What a missing list gives: a line without buffs to ask about, a class without spec IDs, tree
-- spells or roles.
local NONE = {}

---Whether `list` holds `value`.
---@param list GameValue[]
---@param value GameValue
---@return boolean
local function Has(list, value)
    for _, item in ipairs(list) do
        if item == value then return true end
    end
    return false
end

---Whether the player knows any of these spells.
---@param spells number[]
---@return boolean
local function KnowsAny(spells)
    for _, spellID in ipairs(spells) do
        if C_SpellBook.IsSpellKnown(spellID) then return true end
    end
    return false
end

---Notes which of the buffs the trigger's lines ask about are on the player now: called as a cast
---starts, so a buff that runs out during the cast time still counts.
---@param trigger BattleCryTrigger
function M:NoteAuras(trigger)
    wipe(aurasAtStart)
    for _, line in ipairs(trigger.lines) do
        for _, spellID in ipairs(line.conditions and line.conditions.aura or NONE) do
            if C_UnitAuras.GetPlayerAuraBySpellID(spellID) then aurasAtStart[spellID] = true end
        end
    end
end

---Whether any of these buffs was on the player as the cast started.
---@param auras number[]
---@return boolean
local function HadAny(auras)
    for _, spellID in ipairs(auras) do
        if aurasAtStart[spellID] then return true end
    end
    return false
end

-- Whom the cast being sorted went to: the player (true), someone else (false), or no target (nil);
-- and friend or enemy, nil when not known. A cast on the player is one on a friend too. And
-- whether a line around the player would give them away now.
---@type boolean?, BattleCryCastOn?, boolean, boolean
local castOnSelf, castReaction, castInPvP, castInDuel = nil, nil, false, false

---Whether the cast went to any of these: self, other, friend, enemy.
---@param values BattleCryCastOn[]
---@return boolean
local function WentToAny(values)
    for _, value in ipairs(values) do
        if value == BC.castOn.self and castOnSelf then return true end
        if value == BC.castOn.other and castOnSelf == false then return true end
        if value == BC.castOn.duel and castInDuel then return true end
        if value == castReaction then return true end
    end
    return false
end

---Whether a line's conditions hold: any value within a kind, every kind named.
---@param conditions BattleCryConditions?
---@param context BattleCryContext
---@return boolean
local function Holds(conditions, context)
    if not conditions then return true end
    if conditions.tree and not Has(conditions.tree, context.tree) then return false end
    if conditions.spell and not KnowsAny(conditions.spell) then return false end
    if conditions.role and not Has(conditions.role, context.role) then return false end
    if conditions.on and not WentToAny(conditions.on) then return false end
    if conditions.aura and not HadAny(conditions.aura) then return false end
    if conditions.pet and not Has(conditions.pet, context.petFamily) then return false end
    return true
end

---The name of a unit when there is one and it may be read: the pet for {pet}, the player's own
---target for {mytarget}.
---@param unit string
---@return string?
local function ReadableName(unit)
    local name = UnitName(unit)
    if name ~= nil and not issecretvalue(name) then
        return name --[[@as string]]
    end
end

---Whether a line may go out here and now.
---@param line BattleCryLine
---@param context BattleCryContext
---@param target string?
---@return boolean
local function Fits(line, context, target)
    if not line.where[context.place] then return false end
    if line.tag and M.db.profile.tags[line.tag] == false then return false end
    if CALLOUTS[line.channel] and not context.chats[line.channel] then return false end
    -- Where a line others around can see or hear would give the player away, only one marked for
    -- it goes; a callout to the group always. In PvP (a battleground, an arena, at or fighting an
    -- attackable player) only one marked even hidden; in stealth also one marked even in stealth.
    if not CALLOUTS[line.channel] and not line.evenHidden then
        if castInPvP then return false end
        if context.stealthed and not line.evenInStealth then return false end
    end
    if not target and line.text:find("{target}", 1, true) then return false end
    if line.text:find("{pet}", 1, true) and not ReadableName("pet") then return false end
    if line.text:find("{mytarget}", 1, true) and not ReadableName("target") then return false end
    return Holds(line.conditions, context)
end

---Whether a line may go out though the player went into stealth before the key press sends it.
---@param line BattleCryLine
---@return boolean
local function StealthToo(line)
    return line.evenHidden == true or line.evenInStealth == true
end

---Fills `callouts` and `roleplay` with the trigger's lines that fit.
---@param trigger BattleCryTrigger
---@param context BattleCryContext
---@param target string?
---@param reaction BattleCryCastOn? friend or enemy, nil when not known
---@param opponent BattleCryOpponent? the target is another player the player can attack: in a duel or else
local function Sort(trigger, context, target, reaction, opponent)
    wipe(callouts)
    wipe(roleplay)
    if target then
        castOnSelf = target == UnitName("player")
    else
        castOnSelf = nil
    end
    castReaction = reaction
    -- A spell that hides the player (Feign Death, Vanish) counts as PvP while they are flagged.
    castInPvP = context.pvp or opponent ~= nil or (trigger.hides == true and context.flagged == true)
    castInDuel = opponent == BC.castOn.duel
    for index, line in ipairs(trigger.lines) do
        if Fits(line, context, target) then
            local list = CALLOUTS[line.channel] and callouts or roleplay
            list[#list + 1] = index
        end
    end
end

---Chooses one of `pool` (line indexes) at random among those that have not gone out this round.
---When all have, a new round starts, without the last one first; the only one is the only choice.
---@param trigger BattleCryTrigger
---@param pool number[]
---@return BattleCryLine
local function Pick(trigger, pool)
    local had = round[trigger]
    if not had then
        had = {}
        round[trigger] = had
    end
    wipe(candidates)
    for _, index in ipairs(pool) do
        if not had[index] then candidates[#candidates + 1] = index end
    end
    if #candidates == 0 then
        wipe(had)
        for _, index in ipairs(pool) do
            if index ~= lastLine[trigger] then candidates[#candidates + 1] = index end
        end
    end
    local chosen = #candidates > 0 and candidates[math.random(#candidates)] or pool[1]
    had[chosen], lastLine[trigger] = true, chosen
    return trigger.lines[chosen]
end

---A game emote's token from its line's text, as the player types the command: "/charge" and
---"charge" both give "CHARGE". {faction} becomes the faction's English name, as the tokens have
---it: "/forthe{faction}" gives "FORTHEHORDE" or "FORTHEALLIANCE".
---@param text string
---@return string
local function EmoteToken(text)
    local faction = UnitFactionGroup("player") or ""
    local command = strtrim(text):gsub("{faction}", faction)
    return (command:gsub("^/", ""):match("^%S*") or ""):upper()
end

-- What each placeholder becomes, refilled for every line Fill fills.
---@type table<string, string|number|nil>
local placeholders = {}

-- Pronouns by UnitSex (2 male, 3 female); they for anyone else or not known.
local HE = { they = "he", them = "him", their = "his", theirs = "his", themself = "himself" }
local SHE = { they = "she", them = "her", their = "her", theirs = "hers", themself = "herself" }
local THEY = { they = "they", them = "them", their = "their", theirs = "theirs", themself = "themself" }
local PRONOUNS = { [2] = HE, [3] = SHE }
-- The pronouns a player may choose for their character instead (db.char.pronouns).
local CHOSEN = { he = HE, she = SHE, they = THEY }
-- Units whose name the spell's target may have, for its pronouns.
local NAMED_UNITS = { "player", "target", "focus", "mouseover", "pettarget", "party1", "party2", "party3", "party4" }

---The pronouns of a unit, they when there is none or its sex is hidden or not known.
---@param unit string?
---@return table<string, string>
local function PronounsOf(unit)
    local sex = unit and UnitSex(unit)
    if issecretvalue(sex) then return THEY end
    return PRONOUNS[sex] or THEY
end

---The unit that has this name now, among the player, their targets and their party; nil for none.
---@param name string?
---@return string?
local function UnitNamed(name)
    if not name then return nil end
    for _, unit in ipairs(NAMED_UNITS) do
        local unitName = UnitName(unit)
        if not issecretvalue(unitName) and unitName == name then return unit end
    end
end

---The value of one placeholder; a word in braces that is none stays as it is. A capital first
---letter gives a capital first letter: {Their} becomes "His".
---@param name string
---@return string?
local function Placeholder(name)
    local value = placeholders[name]
    if value == nil then
        value = placeholders[name:sub(1, 1):lower() .. name:sub(2)]
        if value == nil then return nil end
        value = tostring(value)
        return value:sub(1, 1):upper() .. value:sub(2)
    end
    return tostring(value)
end

---The line's text with its placeholders filled in: {target} whom the spell went to, {mytarget} the
---player's own target (another unit on a mouseover cast), {pet} the pet's name, {zone} where the
---player is, {class} and {race} theirs as the client names them, {level}, {faction} as the client
---names it ("Horde", "Alliance"), and pronouns: {they} {them} {their} {theirs} {themself} for the player,
---{targetthey} and so on for the spell's target. Fits keeps out a line asking for a target, own
---target or pet there is none of.
---@param text string
---@param target string?
---@return string
local function Fill(text, target)
    if not text:find("{", 1, true) then return text end
    local _, faction = UnitFactionGroup("player")
    placeholders.target = target
    placeholders.mytarget = ReadableName("target")
    placeholders.pet = ReadableName("pet")
    placeholders.zone = GetZoneText()
    placeholders.class = UnitClass("player")
    placeholders.race = UnitRace("player")
    -- A level up's new level, while the client may still give the old one (Events.lua).
    placeholders.level = M.eventLevel or UnitLevel("player")
    placeholders.faction = faction
    local own = CHOSEN[M.db.char.pronouns] or PronounsOf("player")
    local theirs = PronounsOf(UnitNamed(target))
    for word, pronoun in pairs(own) do
        placeholders[word] = pronoun
        placeholders["target" .. word] = theirs[word]
    end
    return (text:gsub("{(%a+)}", Placeholder))
end

---A line's text as the player speaks it: a said or yelled line in their race's accent, its own
---version for that race if it has one, else with the accent's word swaps (Accent.lua); anything
---else as written.
---@param line BattleCryLine
---@return string
local function Spoken(line)
    if line.channel ~= C.say and line.channel ~= C.yell then return line.text end
    local own = M.db.profile.accent and line.dialects and line.dialects[M.PlayerRace()] --[[@as string?]]
    return own or M.Accent(line.text)
end

---The tree the automatic choice finds: the one the game's chosen specialization means (a starter
---spec or an ID the class data lacks means none), else one whose own spell the player knows (the
---first in tree order), else the one the group role means; nil for none of them.
---@param context BattleCryContext
---@return number?
local function AutoTree(context)
    local class = M.PlayerClass()
    local fromSpec = context.specID and (BC.classSpecTrees[class] or NONE)[context.specID]
    if fromSpec then return fromSpec end
    for tree, spells in ipairs(BC.classTreeSpells[class] or NONE) do
        if KnowsAny(spells) then return tree end
    end
    return context.role and (BC.classTreeRoles[class] or NONE)[context.role] or nil
end

---The group role a talent tree means for this cast: the one the class data gives the tree; for a
---hybrid tree (Discipline) healer on a spell that heals unless it went to an enemy (Penance and
---Holy Nova heal and hit alike), damage on any other; damage for a tree no role names (Arms,
---Shadow, every mage tree).
---@param tree number
---@param trigger BattleCryTrigger
---@param reaction BattleCryCastOn? friend or enemy, nil when not known
---@return string
local function RoleOfTree(tree, trigger, reaction)
    local class = M.PlayerClass()
    if (BC.classHybridTrees[class] or NONE)[tree] then
        local healing = trigger.heals and reaction ~= BC.castOn.enemy
        return healing and BC.roles.healer or BC.roles.damager
    end
    for role, roleTree in pairs(BC.classTreeRoles[class] or NONE) do
        if roleTree == tree then return role end
    end
    return BC.roles.damager
end

---The context now for this trigger's spell, its talent tree decided as the player set it for the
---active spec: a fixed tree, the points only, or auto (the chosen spec, else a tree's own spell,
---else the group role, else the points). Without a role from the group or a tank aura (solo, or a
---group that gave none), the role is the one that tree means for the spell, so a healer or damage
---line can go out solo too.
---@param trigger BattleCryTrigger
---@param reaction BattleCryCastOn? whether the cast went to a friend or an enemy, nil when not known
---@return BattleCryContext
local function Now(trigger, reaction)
    local context = BC.Context()
    local setting = M.db.char.trees[M.SpecGroup()] --[[@as number|string|nil]]
    if type(setting) == "number" then
        context.tree = setting
    elseif setting ~= "points" then
        context.tree = AutoTree(context) or context.tree
    end
    if not context.role and context.tree then context.role = RoleOfTree(context.tree, trigger, reaction) end
    return context
end

---Sends a trigger's line for a cast, if one fits and nothing holds it back.
---@param trigger BattleCryTrigger
---@param target string? the cast's target's name
---@param reaction BattleCryCastOn? whether that target is a friend or an enemy, nil when not known
---@param opponent BattleCryOpponent? the target is another player the player can attack: "duel", or "player" (world PvP, a battleground)
function M:Say(trigger, target, reaction, opponent)
    if M.SpokenForElsewhere(trigger) then return end
    local context = Now(trigger, reaction)
    Sort(trigger, context, target, reaction, opponent)
    if #callouts > 0 then
        local callout = Pick(trigger, callouts)
        BC:SendOnInput(Fill(callout.text, target), context.chats[callout.channel] --[[@as string]])
        BC:Count("callout")
    end
    if #roleplay == 0 then return end
    local settings = self.db.profile
    if not settings.roleplay or (context.resting and settings.quietResting) then return end
    local now = GetTime()
    if now - globalAt < settings.globalCooldown then return end
    if lastSaid[trigger] and now - lastSaid[trigger] < trigger.cooldown then return end
    if math.random(100) > trigger.chance then return end
    local line = Pick(trigger, roleplay)
    if line.channel == C.game then
        -- At the cast's target: "You point at Defias Pillager."
        BC:SendOnInput(EmoteToken(line.text), BC.GAME_EMOTE, target, StealthToo(line))
    else
        BC:SendOnInput(Fill(Spoken(line), target), CHAT_TYPES[line.channel], nil, StealthToo(line))
        -- A dad joke laughs at itself, on the same key press.
        if line.tag == BC.lineTags.dadJoke then BC:SendOnInput(DAD_LAUGH, BC.GAME_EMOTE, nil, StealthToo(line)) end
    end
    BC:Count("roleplay")
    lastSaid[trigger], globalAt = now, now
end

---Shows a line of the trigger that fits here in the player's own chat, sending nothing: chance and
---cooldowns do not count, and {target} is a stand-in.
---@param trigger BattleCryTrigger
function M:Test(trigger)
    self:NoteAuras(trigger)
    Sort(trigger, Now(trigger), TEST_TARGET)
    wipe(both)
    for _, index in ipairs(callouts) do
        both[#both + 1] = index
    end
    for _, index in ipairs(roleplay) do
        both[#both + 1] = index
    end
    if #both == 0 then
        BC:Print(L.TEST_NONE:format(M.TriggerName(trigger)))
        return
    end
    self:TestLine(Pick(trigger, both))
end

---Shows this one line as it would go out, in the player's own chat only.
---@param line BattleCryLine
function M:TestLine(line)
    BC:Print(("[%s] %s"):format(LABELS[line.channel], Fill(Spoken(line), TEST_TARGET)))
end
