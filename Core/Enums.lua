local _, ns = ...

-- The fixed sets of values a trigger or line uses, so data and code name them instead of writing
-- bare strings. Constants only.

---@type BattleCry
local BC = ns.BC
local SelfKeyedEnum = ns.SelfKeyedEnum

-- Where a line goes: say, yell or emote are roleplay; the rest are callouts to a group's chat.
-- smart picks the chat as the game's chat box does; party, raid and instance are that chat only.
BC.channels = SelfKeyedEnum({ "say", "yell", "emote", "smart", "party", "raid", "instance" }) --[[@as BattleCryChannels]]

-- The callout channels, as a set.
BC.callouts = { smart = true, party = true, raid = true, instance = true }

-- Where the player is.
BC.places = SelfKeyedEnum({ "solo", "group", "instance" }) --[[@as BattleCryPlaces]]

-- Group roles, as UnitGroupRolesAssigned names them.
BC.roles = { tank = "TANK", healer = "HEALER", damager = "DAMAGER" }

-- Whom a cast went to.
BC.castOn = SelfKeyedEnum({ "self", "other" }) --[[@as BattleCryCastOnValues]]

-- Each class's set of triggers and its talent trees by name (index in the client's order), by
-- class file; Data\<Class>.lua adds its own.
BC.classDefaults = {}
BC.classTrees = {}
