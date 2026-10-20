local _, ns = ...

-- /battlecry: the first word picks a command a module added with AddCommand, which gets the
-- rest of the line; anything else lists the commands.

---@type BattleCry
local BC = ns.BC

---Command word -> { help, run }, and the words in the order they were added. An alias shares its
---command's entry but is not in the order, so the list leaves it out.
---@type table<string, { help: string, run: fun(rest: string) }>
local commands = {}
---@type string[]
local order = {}

---Adds `/battlecry <word> ...`; `run` gets the rest of the line, trimmed.
---@param word string lower case
---@param help string what it does, for the list
---@param run fun(rest: string)
function BC:AddCommand(word, help, run)
    if not commands[word] then order[#order + 1] = word end
    commands[word] = { help = help, run = run }
end

---Adds `/battlecry <alias> ...` doing what `/battlecry <word>` does, left out of the list (the
---command's help names it). `word` must be added already.
---@param alias string lower case
---@param word string
function BC:AddCommandAlias(alias, word)
    commands[alias] = commands[word]
end

---Prints every command with what it does.
local function Usage()
    for _, word in ipairs(order) do
        BC:Print(("/battlecry %s - %s"):format(word, commands[word].help))
    end
end

---@param line string
local function OnSlash(line)
    local word, rest = strsplit(" ", strtrim(line), 2)
    local command = commands[word:lower()]
    if command then
        command.run(strtrim(rest or ""))
    else
        Usage()
    end
end

function BC:SetupCommands()
    self:RegisterChatCommand("battlecry", OnSlash)
end
