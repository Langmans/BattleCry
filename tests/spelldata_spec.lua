-- The data against the game's own spell names, per client: every trigger on a client names its spell
-- as that client's spell data does. The data is ..\.spelldata\<product>\<version>\SpellName.csv in
-- the AddOns folder (wago.tools, see its README), so this runs on Ruben's machine only; without it,
-- in CI, each test says it skipped.

local sh = require("tests.sh")
local H = require("tests.sayings_helpers")

-- Each client BattleCry knows, by the product of its spell data.
local PRODUCTS = {
    forever = "wowf",
    classic = "wow_classic_era",
    sod = "wow_classic_era",
    tbc = "wow_anniversary",
    wrath = "wow_classic_titan",
    mists = "wow_classic",
}

-- Spells a client renamed later. The data keeps the old name, by which a saved set knows its triggers; in the
-- game the name comes from the client, by the spell's ID.
---@type table<string, table<number, string>>
local RENAMED = { forever = { [16166] = "Lightning Mastery", [437009] = "Totemic Call" } }

---The spell names of a product's newest build, by spell ID; nil without the spell data.
---@param product string
---@return table<number, string>?
local function SpellNames(product)
    local dir = "../.spelldata/" .. product
    if not sh.exists(dir) then return nil end
    local versions = sh.list(dir)
    table.sort(versions)
    local file = dir .. "/" .. versions[#versions] .. "/SpellName.csv"
    if not sh.exists(file) then return nil end
    ---@type table<number, string>
    local names = {}
    for line in sh.read(file):gmatch("[^\r\n]+") do
        local id, name = line:match('^(%d+),"?(.-)"?$')
        if id then
            names[
                tonumber(id) --[[@as number]]
            ] = name
        end
    end
    return names
end

describe("every trigger on a client", function()
    for kind, product in pairs(PRODUCTS) do
        local names, renamed = SpellNames(product), RENAMED[kind] or {}
        local title = kind .. ": names its spell as " .. product .. "'s spell data does"
        if not names then
            -- tests\output.lua cannot show busted's pending, so an empty test says it skipped.
            it(title .. ": skipped, no ..\\.spelldata here", function() end)
        else
            it(title, function()
                local client = NewClient({ client = kind }):login()
                ---@type string[]
                local wrong = {}
                for class, set in pairs(H.allSets(client)) do
                    for _, t in ipairs(set.triggers) do
                        if
                            not t.event
                            and (not t.clients or t.clients[kind])
                            and names[t.spell] ~= (renamed[t.spell] or t.name)
                        then
                            wrong[#wrong + 1] = ("%s: %s (%d) is %s"):format(
                                class,
                                t.name,
                                t.spell,
                                tostring(names[t.spell])
                            )
                        end
                    end
                end
                table.sort(wrong)
                assert.are.same({}, wrong)
            end)
        end
    end
end)
