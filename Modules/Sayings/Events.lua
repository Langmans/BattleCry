local _, ns = ...

-- Triggers on events instead of casts: a trigger with an event (BC.events) and no spell speaks on
-- a level up, the player's death, coming back to life, a duel won or lost, or a killing blow.
--
-- - Back to life: RESURRECT_REQUEST names who offers the rez; PLAYER_ALIVE (rezzed where they fell)
--   or PLAYER_UNGHOST (back at the body) then speaks, with that name as {target} while the offer
--   is recent. PLAYER_ALIVE also comes on releasing to a ghost, so it speaks only when alive.
-- - A duel's end: DUEL_FINISHED says nothing of who won, so the client's own message is read,
--   matched against its global strings in the client's language (the winner is %1$s, the loser
--   %2$s, in whatever order the language puts them).
-- - A killing blow: PARTY_KILL with the player's GUID; the victim's name only when it was the
--   player's target, the only unit a GUID can be matched to.

---@type BattleCry
local BC = ns.BC
local E = BC.events

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

-- How long a rez offer counts: after that, coming back was the spirit healer's doing.
local REZ_WINDOW = 120
-- Who offered the last rez, and when.
---@type string?, number
local rezzer, rezAt = nil, 0

---Speaks the trigger of an event, if there is one switched on.
---@param event string a BC.events value
---@param target string?
---@param reaction BattleCryCastOn?
---@param opponent BattleCryOpponent?
local function Speak(event, target, reaction, opponent)
    local trigger = M.EventTrigger(event)
    if trigger then M:Say(trigger, target, reaction, opponent) end
end

---@param _ string the event
---@param level number the new level
function M:PLAYER_LEVEL_UP(_, level)
    -- The client may still give the old level while this event comes.
    M.eventLevel = level
    Speak(E.levelUp)
    M.eventLevel = nil
end

function M:PLAYER_DEAD()
    Speak(E.death)
end

---@param _ string the event
---@param inviter GameValue who offers the rez
function M:RESURRECT_REQUEST(_, inviter)
    rezzer = not issecretvalue(inviter) and inviter --[[@as string]] or nil
    rezAt = GetTime()
end

---Back to life: rezzed where the player fell, or back at the body. Releasing to a ghost also
---brings PLAYER_ALIVE, and then the player is still dead.
function M:PLAYER_ALIVE()
    if UnitIsDeadOrGhost("player") then return end
    local by = GetTime() - rezAt <= REZ_WINDOW and rezzer or nil
    rezzer = nil
    Speak(E.resurrected, by, by and BC.castOn.friend or nil)
end
M.PLAYER_UNGHOST = M.PLAYER_ALIVE

---A duel message as a pattern with two captures, and whether the first is the winner.
---@param template GameValue a global string such as DUEL_WINNER_KNOCKOUT
---@return string? pattern
---@return boolean winnerFirst
local function DuelPattern(template)
    if type(template) ~= "string" then return nil, true end
    local first = template:match("%%(%d)%$s")
    local pattern = template:gsub("%%%d%$s", "%%s"):gsub("([%(%)%.%[%]%*%+%-%?%^%$])", "%%%1")
    return "^" .. pattern:gsub("%%s", "(.+)") .. "$", first ~= "2"
end

-- The duel messages as patterns, made once the client's strings are there.
---@type { pattern: string, winnerFirst: boolean }[]
local duelPatterns = {}
for _, name in ipairs({ "DUEL_WINNER_KNOCKOUT", "DUEL_WINNER_RETREAT" }) do
    local pattern, winnerFirst = DuelPattern(_G[name])
    if pattern then duelPatterns[#duelPatterns + 1] = { pattern = pattern, winnerFirst = winnerFirst } end
end

---A system message: a duel the player won or lost speaks, at the opponent.
---@param _ string the event
---@param text GameValue
function M:CHAT_MSG_SYSTEM(_, text)
    if issecretvalue(text) or type(text) ~= "string" then return end
    local me = UnitName("player")
    for _, duel in ipairs(duelPatterns) do
        local a, b = text:match(duel.pattern)
        if a then
            local winner, loser = a, b
            if not duel.winnerFirst then
                winner, loser = b, a
            end
            if winner == me then
                Speak(E.duelWon, loser, BC.castOn.enemy)
            elseif loser == me then
                Speak(E.duelLost, winner, BC.castOn.enemy)
            end
            return
        end
    end
end

---A kill in the party: the player's killing blow speaks, at the victim when it was the target.
---@param _ string the event
---@param attacker GameValue the killer's GUID
---@param victim GameValue the victim's GUID
function M:PARTY_KILL(_, attacker, victim)
    local me = UnitGUID("player")
    if issecretvalue(attacker) or issecretvalue(me) or attacker ~= me then return end
    local targetGUID = UnitGUID("target")
    if issecretvalue(victim) or issecretvalue(targetGUID) or victim ~= targetGUID then
        Speak(E.killingBlow)
        return
    end
    local opponent = UnitIsPlayer("target") and "player" or nil
    Speak(E.killingBlow, UnitName("target") --[[@as string?]], BC.castOn.enemy, opponent)
end

-- The events above, registered while the module runs (AceEvent drops them when it stops).
local EVENTS = {
    "PLAYER_LEVEL_UP",
    "PLAYER_DEAD",
    "RESURRECT_REQUEST",
    "PLAYER_ALIVE",
    "PLAYER_UNGHOST",
    "CHAT_MSG_SYSTEM",
    "PARTY_KILL",
}

---Registers the events the triggers on events listen to.
function M:RegisterTriggerEvents()
    for _, event in ipairs(EVENTS) do
        self:RegisterEvent(event)
    end
end
