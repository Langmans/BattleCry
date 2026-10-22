local _, ns = ...

-- The player's race's accent on a said or yelled line, as it goes out (Data\Accents.lua holds the
-- accents): its words swapped, and now and then a tag, an opening or a closing. Applied to the
-- line's own text before {target} is filled, so a name is never changed.

---@type BattleCry
local BC = ns.BC

---@type BattleCrySayings
local M = BC:GetModule("Sayings")

-- The words of the accent being applied; set by Accent before each gsub, so the swap needs no
-- closure of its own per line.
---@type table<string, string>
local words = {}

---A word in the accent's spelling, in the word's case: all capitals stay capitals, a capital first
---letter stays one. A placeholder in braces ({them}) stays as it is, for Fill to fill in.
---@param word string
---@return string
local function Swap(word)
    if word:sub(1, 1) == "{" then return word end
    local swapped = words[word:lower()]
    if not swapped then return word end
    if #word > 1 and word == word:upper() then return swapped:upper() end
    if word:sub(1, 1) ~= word:sub(1, 1):lower() then return swapped:sub(1, 1):upper() .. swapped:sub(2) end
    return swapped
end

---The text with an extra in its place: a tag before the closing punctuation, a cry before or
---after the line.
---@param text string
---@param extra BattleCryAccentExtra
---@return string
local function AddExtra(text, extra)
    if extra.kind == "before" then return extra.text .. " " .. text end
    if extra.kind == "after" then return text .. " " .. extra.text end
    local body, closing = text:match("^(.-)([%.!%?]*)$")
    return body .. extra.text .. closing
end

---A said or yelled line's text in the player's race's accent; the text as it is when the accent is
---switched off or the race has none.
---@param text string
---@return string
function M.Accent(text)
    local accent = BC.accents[M.PlayerRace()]
    if not accent or not M.db.profile.accent then return text end
    words = accent.words
    text = text:gsub("{?[%a']+}?", Swap)
    if #accent.extras > 0 and math.random(100) <= accent.chance then
        local extra = accent.extras[math.random(#accent.extras)]
        if not text:lower():find(extra.text:lower(), 1, true) then text = AddExtra(text, extra) end
    end
    return text
end
