local _, ns = ...

-- Chat sent on the player's next key press or click: WoW: Forever lets an addon send chat only
-- inside a hardware event, and a spell's cast arrives outside one. Up to MAX_LINES lines wait,
-- each for at most MAX_WAIT seconds, and the next input sends them all; with MessageQueue loaded,
-- that addon does the waiting.

---@type BattleCry
local BC = ns.BC

local MAX_WAIT = 10 -- seconds
local MAX_LINES = 3

-- The waiting lines as parallel lists: text, chat type, when it came (GetTime), a game emote's
-- target's name (false for none, so the lists keep no holes), whether it may go out even in
-- stealth, and whether the player laughs at it afterwards.
---@type string[], string[], number[], (string|false)[], boolean[], boolean[]
local texts, kinds, since, targets, evenHidden, laughs = {}, {}, {}, {}, {}, {}
-- What others around see or hear: these stay quiet if the player went into stealth meanwhile (a
-- Vanish before the key press); a group's chat does not give them away.
local SEEN_AROUND = { SAY = true, YELL = true, EMOTE = true, [BC.GAME_EMOTE] = true }

-- The laugh after a line (/lol) waits until others have read it: LAUGH_BASE seconds plus
-- LAUGH_PER_WORD per word (about 240 words a minute), at most LAUGH_MAX. A game emote needs no
-- hardware event, so it can go out on a timer.
local LAUGH_BASE, LAUGH_PER_WORD, LAUGH_MAX = 0.75, 0.25, 4
-- Whether the laugh on its way may go out in stealth, as the line it laughs at.
local laughHidden = false

---Laughs (/lol), unless addon chat is locked or the player went into stealth meanwhile.
local function Laugh()
    if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
    if IsStealthed() == true and not laughHidden then return end
    (C_ChatInfo.PerformEmote or DoEmote)("LAUGH")
end

-- Shown only while a line waits; it passes every key on. Passing keys on is restricted in combat,
-- so loaded in combat it stays hidden until combat ends (it would swallow keys) and only clicks
-- send meanwhile.
local keys = CreateFrame("Frame", "BattleCryChatKeys", UIParent)
keys:Hide()
keys:EnableKeyboard(true)
local propagating = false

local function Propagate()
    keys:SetPropagateKeyboardInput(true)
    propagating = true
end
if InCombatLockdown() then
    local waiter = CreateFrame("Frame")
    waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
    waiter:SetScript("OnEvent", function()
        waiter:UnregisterAllEvents()
        Propagate()
    end)
else
    Propagate()
end

---Removes the waiting line at `index`.
---@param index number
local function Drop(index)
    table.remove(texts, index)
    table.remove(kinds, index)
    table.remove(since, index)
    table.remove(targets, index)
    table.remove(evenHidden, index)
    table.remove(laughs, index)
end

---Sends every line still fresh, unless the client locks addon chat; empties the list either way.
---Called inside a hardware event.
local function Flush()
    keys:Hide()
    local locked = C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    -- Retail keeps DoEmote only as a deprecated fallback; older clients have only that.
    local perform = C_ChatInfo.PerformEmote or DoEmote
    local now = GetTime()
    local stealthed = IsStealthed() == true
    for i = 1, #texts do
        local seen = SEEN_AROUND[kinds[i]] and stealthed and not evenHidden[i]
        if not locked and not seen and now - since[i] <= MAX_WAIT then
            if kinds[i] == BC.GAME_EMOTE then
                perform(texts[i], targets[i] or nil)
            else
                send(texts[i], kinds[i])
            end
            if laughs[i] then
                -- gsub's second result counts the words without building a table.
                local _, words = texts[i]:gsub("%S+", "")
                laughHidden = evenHidden[i]
                C_Timer.After(math.min(LAUGH_MAX, LAUGH_BASE + LAUGH_PER_WORD * words), Laugh)
            end
        end
    end
    wipe(texts)
    wipe(kinds)
    wipe(since)
    wipe(targets)
    wipe(evenHidden)
    wipe(laughs)
end

keys:SetScript("OnKeyDown", Flush)
WorldFrame:HookScript("OnMouseDown", function()
    if #texts > 0 then Flush() end
end)

---Drops the lines that waited too long; with none left, puts the key frame away.
local function Expire()
    local now = GetTime()
    for i = #texts, 1, -1 do
        if now - since[i] > MAX_WAIT then Drop(i) end
    end
    if #texts == 0 then keys:Hide() end
end

---Sends `text` as `kind` ("SAY", "PARTY", ...) on the player's next key press or click; with kind
---BC.GAME_EMOTE, `text` is a game emote's token ("CHARGE"), done at `target` (a name) when given.
---With MAX_LINES lines waiting already, the oldest goes; a line not sent within MAX_WAIT seconds is
---dropped.
---@param text string
---@param kind string
---@param target string? a game emote's target's name
---@param hiddenToo boolean? say, yell, emote or game emote: goes out even if the player went into stealth meanwhile
---@param laughAfter boolean? the player laughs (/lol) once others have read it
function BC:SendOnInput(text, kind, target, hiddenToo, laughAfter)
    if #texts == MAX_LINES then Drop(1) end
    texts[#texts + 1], kinds[#kinds + 1], since[#since + 1] = text, kind, GetTime()
    targets[#targets + 1], evenHidden[#evenHidden + 1] = target or false, hiddenToo == true
    laughs[#laughs + 1] = laughAfter == true
    if MessageQueue and MessageQueue.Enqueue then
        MessageQueue.Enqueue(Flush)
    elseif propagating then
        keys:Show()
    end
    C_Timer.After(MAX_WAIT + 0.5, Expire)
end
