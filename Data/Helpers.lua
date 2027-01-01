local _, ns = ...

-- What every class's data file builds its set with, in the private namespace (ns.data) so other
-- addons do not see it: Trigger and Line, where a line may go, how often a spell speaks, and the
-- "on myself / on someone else" conditions. Loaded before the class files.

---@type BattleCry
local BC = ns.BC
local ON = BC.castOn

---@type BattleCryDataHelpers
local data = {}
ns.data = data

---A trigger's table.
---@param spell number any rank's spell ID
---@param name string the English name, for a client that does not know the ID
---@param chance number percent, for roleplay lines
---@param cooldown number seconds between this trigger's roleplay lines
---@param lines BattleCryLine[]
---@return BattleCryTrigger
function data.Trigger(spell, name, chance, cooldown, lines)
    return { spell = spell, name = name, chance = chance, cooldown = cooldown, lines = lines }
end

---A roleplay or callout line.
---@param text string may hold {target}
---@param channel BattleCryChannel
---@param where table<BattleCryPlace, boolean>
---@param conditions BattleCryConditions?
---@return BattleCryLine
function data.Line(text, channel, where, conditions)
    return { text = text, channel = channel, where = where, conditions = conditions }
end

-- Where lines may go: roleplay alone and in groups, a yell only alone, callouts in groups and
-- instances.
data.ROLEPLAY = { solo = true, group = true }
data.SOLO = { solo = true }
data.CALLOUT = { group = true, instance = true }

-- Chance and cooldown for a spell cast all the time, now and then, or seldom.
data.OFTEN, data.OFTEN_CD = 5, 90
data.SOMETIMES, data.SOMETIMES_CD = 30, 30
data.SELDOM, data.SELDOM_CD = 100, 0

-- Conditions on whom the cast went to.
data.OTHER = { on = { ON.other } }
data.SELF = { on = { ON.self } }
data.FRIEND = { on = { ON.friend } }
data.ENEMY = { on = { ON.enemy } }
data.DUEL = { on = { ON.duel } }

---Marks a line to go out even where it gives the player away (in stealth, a battleground or arena,
---at an attackable player): one meant for the opponent, as /bonk on a Sap in a duel.
---@param line BattleCryLine
---@return BattleCryLine
function data.EvenHidden(line)
    line.evenHidden = true
    return line
end

---Marks a line to go out in stealth too, but never in PvP: for a spell cast while seen that ends
---in stealth, as Vanish, where the mobs around do not read chat.
---@param line BattleCryLine
---@return BattleCryLine
function data.EvenInStealth(line)
    line.evenInStealth = true
    return line
end

-- Races and Racial mark a line or trigger for these races only (BC.races: BC.races.Dwarf,
-- BC.races.Scourge). It goes into the set of a player of one of them, and is left out for any other. Data
-- only: the set the profile keeps has no races.

---A trigger only WoW: Forever has: left out of the set on the Classic clients.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.ForeverOnly(trigger)
    trigger.clients = { [BC.clients.forever] = true }
    return trigger
end

-- The Classic clients after each one, in the order of their expansions (the Season of Discovery
-- is Classic Era's): a spell a client has, the later ones have too, unless Until says otherwise.
local LATER = {
    [BC.clients.classic] = { BC.clients.tbc, BC.clients.wrath, BC.clients.mists },
    [BC.clients.sod] = { BC.clients.tbc, BC.clients.wrath, BC.clients.mists },
    [BC.clients.tbc] = { BC.clients.wrath, BC.clients.mists },
    [BC.clients.wrath] = { BC.clients.mists },
    [BC.clients.mists] = {},
}

---The clients from this Classic client on: it and every later one.
---@param client string a BC.clients value
---@return table<string, true>
local function From(client)
    local clients = { [client] = true }
    for _, later in ipairs(LATER[client]) do
        clients[later] = true
    end
    return clients
end

---A trigger the Classic clients have (Classic Era, the Season of Discovery and every later Classic
---client) and WoW: Forever does not.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.ClassicOnly(trigger)
    trigger.clients = From(BC.clients.classic)
    trigger.clients[BC.clients.sod] = true
    return trigger
end

---A trigger gone from the Classic clients after this one: Wrath dropped the priest racials and
---Seal of the Crusader. A trigger without a client mark keeps every other client.
---@param trigger BattleCryTrigger
---@param client string the last BC.clients value that has it
---@return BattleCryTrigger
function data.Until(trigger, client)
    local clients = trigger.clients
    if not clients then
        clients = {}
        for _, each in pairs(BC.clients) do
            clients[each] = true
        end
        trigger.clients = clients
    end
    for _, later in ipairs(LATER[client]) do
        clients[later] = nil
    end
    return trigger
end

---A trigger WoW: Forever has and a Season of Discovery rune teaches under the same ID (Penance):
---left out of the set on plain Classic Era.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.ForeverAndSoD(trigger)
    trigger.clients = { [BC.clients.forever] = true, [BC.clients.sod] = true }
    return trigger
end

---A trigger only a Season of Discovery rune teaches (Chimera Shot): left out of the set everywhere
---else.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.SoDOnly(trigger)
    trigger.clients = { [BC.clients.sod] = true }
    return trigger
end

---A trigger Burning Crusade Classic brought (Shadowfury, Cyclone): TBC's and the later Classic
---clients', left out everywhere else.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.FromTbc(trigger)
    trigger.clients = From(BC.clients.tbc)
    return trigger
end

---A trigger Wrath of the Lich King Classic brought (Bladestorm, Hex): Wrath's and the later Classic
---clients', left out everywhere else.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.FromWrath(trigger)
    trigger.clients = From(BC.clients.wrath)
    return trigger
end

---A trigger Mists of Pandaria Classic brought (Templar's Verdict, Hand of Gul'dan): Mists' only.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.FromMists(trigger)
    trigger.clients = From(BC.clients.mists)
    return trigger
end

---Marks the set's triggers of these names as this Classic client's and the later ones' too, under
---the client's own spell ID.
---@param set BattleCryClassSet
---@param ids table<string, number> the client's spell ID by trigger name
---@param from string a BC.clients value
local function Also(set, ids, from)
    for _, trigger in ipairs(set.triggers) do
        local id, clients = ids[trigger.name], trigger.clients
        -- A trigger without clients is on every client already.
        if id and clients then
            clients[from] = true
            local here = BC.client == from
            for _, later in ipairs(LATER[from]) do
                clients[later] = true
                here = here or BC.client == later
            end
            if here then trigger.spell = id end
        end
    end
end

---Marks the set's triggers of these names as Burning Crusade Classic's and the later Classic
---clients' too: SoD runes' and WoW: Forever's spells (Prayer of Mending, Ice Lance) that TBC teaches
---as well, under TBC's own spell ID (the later clients keep it).
---@param set BattleCryClassSet
---@param ids table<string, number> TBC's spell ID by trigger name
function data.AlsoTbc(set, ids)
    Also(set, ids, BC.clients.tbc)
end

---As AlsoTbc, for spells Wrath of the Lich King Classic brought (Divine Storm, Living Bomb), under
---Wrath's spell ID.
---@param set BattleCryClassSet
---@param ids table<string, number> Wrath's spell ID by trigger name
function data.AlsoWrath(set, ids)
    Also(set, ids, BC.clients.wrath)
end

---What a Classic client changed in a set, by trigger name, for it and the later ones: false for a
---spell it no longer has, else the spell's name or ID there, or the addons that speak for it there.
---@param set BattleCryClassSet
---@param changes table<string, BattleCryClientChange>
---@param client string the BC.clients value that changed them
---@param before string the one before it, the last that still has a spell it dropped
local function Changes(set, changes, client, before)
    local here = From(client)[BC.client]
    for _, trigger in ipairs(set.triggers) do
        local change = changes[trigger.name]
        if change == false then
            data.Until(trigger, before)
        elseif change and here then
            trigger.name = change.name or trigger.name
            trigger.spell = change.spell or trigger.spell
            trigger.unlessLoaded = change.unlessLoaded or trigger.unlessLoaded
        end
    end
end

---What Wrath of the Lich King Classic changed in a set (and Mists keeps): the priest racials and
---Seal of the Crusader gone, Blessing of Freedom became Hand of Freedom, Shadowmeld moved to 58984.
---@param set BattleCryClassSet
---@param changes table<string, BattleCryClientChange>
function data.OnWrath(set, changes)
    Changes(set, changes, BC.clients.wrath, BC.clients.tbc)
end

---What Mists of Pandaria Classic changed in a set, as OnWrath.
---@param set BattleCryClassSet
---@param changes table<string, BattleCryClientChange>
function data.OnMists(set, changes)
    Changes(set, changes, BC.clients.mists, BC.clients.wrath)
end

---The value for the client the addon runs on: a spell ID or name that differs between them. The
---Season of Discovery is Classic Era here; a later Classic client takes the value before it unless
---its own is given (Mists: `mists`, else `wrath`, else `tbc`, else `classic`).
---@generic T
---@param forever T
---@param classic T
---@param tbc T?
---@param wrath T?
---@param mists T?
---@return T
function data.ByClient(forever, classic, tbc, wrath, mists)
    local client = BC.client
    if client == BC.clients.forever then return forever end
    if client == BC.clients.mists and mists ~= nil then return mists end
    if From(BC.clients.wrath)[client] and wrath ~= nil then return wrath end
    if From(BC.clients.tbc)[client] and tbc ~= nil then return tbc end
    return classic
end

---A dad joke: the General page switches them off as a whole.
---@param line BattleCryLine
---@return BattleCryLine
function data.DadJoke(line)
    line.tag = BC.lineTags.dadJoke
    return line
end

---A Skyrim reference: the General page switches them off as a whole.
---@param line BattleCryLine
---@return BattleCryLine
function data.Skyrim(line)
    line.tag = BC.lineTags.skyrim
    return line
end

---A comic book hero's line ("Avengers... assemble."): switched off as a whole on the General page.
---@param line BattleCryLine
---@return BattleCryLine
function data.Comics(line)
    line.tag = BC.lineTags.comics
    return line
end

---A Lord of the Rings line ("You shall not pass!"): switched off as a whole on the General page.
---@param line BattleCryLine
---@return BattleCryLine
function data.Lotr(line)
    line.tag = BC.lineTags.lotr
    return line
end

---An old WoW meme ("Leeroy Jenkins!"): switched off as a whole on the General page.
---@param line BattleCryLine
---@return BattleCryLine
function data.Meme(line)
    line.tag = BC.lineTags.memes
    return line
end

---A said or yelled line's own version per race, written out ("Dis be da end, mon." for a troll):
---said instead of the accent's word swaps while the accent is on.
---@param line BattleCryLine
---@param versions table<string, string> by race file (BC.races)
---@return BattleCryLine
function data.Dialects(line, versions)
    line.dialects = versions
    return line
end

---A line for these races only, such as "Back to Ironforge" for a dwarf.
---@param line BattleCryLine
---@param ... string race files
---@return BattleCryLine
function data.Races(line, ...)
    line.races = { ... }
    return line
end

---A racial: a trigger for these races only; with none given, for every race (a racial on one
---client only: `Racial(t, unpack(ByClient({}, { R.Dwarf })))`).
---@param trigger BattleCryTrigger
---@param ... string race files
---@return BattleCryTrigger
function data.Racial(trigger, ...)
    trigger.races = select("#", ...) > 0 and { ... } or nil
    return trigger
end

---Marks the set's triggers of these names as hiding the player (Feign Death, Vanish, Stealth):
---their roleplay stays quiet while the player is flagged for PvP, where an unseen enemy player
---would learn they are not dead or gone.
---@param set BattleCryClassSet
---@param ... string trigger names
function data.MarkHiding(set, ...)
    ---@type string[]
    local names = { ... }
    for _, trigger in ipairs(set.triggers) do
        for _, name in ipairs(names) do
            if trigger.name == name then trigger.hides = true end
        end
    end
end

---A trigger on an event instead of a cast (BC.events): no spell, its name the event's English one.
---@param event string a BC.events value
---@param name string
---@param chance number
---@param cooldown number
---@param lines BattleCryLine[]
---@return BattleCryTrigger
function data.OnEvent(event, name, chance, cooldown, lines)
    local trigger = data.Trigger(0, name, chance, cooldown, lines)
    trigger.event = event
    return trigger
end

---A rez SmartRes2 announces itself (its spell list is LibResInfo's): quiet while SmartRes2's chat
---module sends something on a rez, whisper or group; speaking while its rez output is "None".
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.SmartResRez(trigger)
    trigger.unlessLoaded = { "SmartRes2:Chat:singleResOutput" }
    return trigger
end

---A rez out of a fight that Lightwork announces itself ("Resurrecting Bob."): quiet while the
---announce option of its Rescues module is on. Lightwork says nothing on a rez in a fight.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.LightworkRez(trigger)
    trigger.unlessLoaded = trigger.unlessLoaded or {}
    table.insert(trigger.unlessLoaded, "Lightwork:Rescues:announce")
    return trigger
end

---A trigger of a spell the pet casts (a succubus's Seduction), not the player: it speaks as the pet's
---cast goes through, at the pet's target.
---@param trigger BattleCryTrigger
---@return BattleCryTrigger
function data.ByPet(trigger)
    trigger.byPet = true
    return trigger
end

---A trigger that speaks when the player's buff of its spell's name reaches this many stacks, not
---on a cast: Plainsrunning at full speed.
---@param trigger BattleCryTrigger
---@param stacks number
---@return BattleCryTrigger
function data.OnStacks(trigger, stacks)
    trigger.stacks = stacks
    return trigger
end

---The conditions of a line for one talent tree, and if given whom the cast went to.
---@param tree number the tree's index in the client's order
---@param on BattleCryCastOn?
---@return BattleCryConditions
function data.For(tree, on)
    return { tree = { tree }, on = on and { on } or nil }
end
