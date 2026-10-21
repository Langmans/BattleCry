local _, ns = ...

-- Chat sent on the player's next key press or click: WoW: Forever lets an addon send chat only
-- inside a hardware event, and a spell's cast arrives outside one. Up to MAX_LINES lines wait,
-- each for at most MAX_WAIT seconds, and the next input sends them all; with MessageQueue loaded,
-- that addon does the waiting.

---@type BattleCry
local BC = ns.BC

local MAX_WAIT = 10 -- seconds
local MAX_LINES = 3

-- The waiting lines as three parallel lists: text, chat type, and when it came (GetTime).
---@type string[], string[], number[]
local texts, kinds, since = {}, {}, {}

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
end

---Sends every line still fresh, unless the client locks addon chat; empties the list either way.
---Called inside a hardware event.
local function Flush()
    keys:Hide()
    local locked = C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    local now = GetTime()
    for i = 1, #texts do
        if not locked and now - since[i] <= MAX_WAIT then
            if kinds[i] == BC.GAME_EMOTE then
                DoEmote(texts[i])
            else
                send(texts[i], kinds[i])
            end
        end
    end
    wipe(texts)
    wipe(kinds)
    wipe(since)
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
---BC.GAME_EMOTE, `text` is a game emote's token ("CHARGE") and DoEmote does it. With
---MAX_LINES lines waiting already, the oldest goes; a line not sent within MAX_WAIT seconds is
---dropped.
---@param text string
---@param kind string
function BC:SendOnInput(text, kind)
    if #texts == MAX_LINES then Drop(1) end
    texts[#texts + 1], kinds[#kinds + 1], since[#since + 1] = text, kind, GetTime()
    if MessageQueue and MessageQueue.Enqueue then
        MessageQueue.Enqueue(Flush)
    elseif propagating then
        keys:Show()
    end
    C_Timer.After(MAX_WAIT + 0.5, Expire)
end
