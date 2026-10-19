local _, ns = ...

-- The fixed sets of values a trigger or line uses, so data and code name them instead of writing
-- bare strings. Constants only.

---@type BattleCry
local BC = ns.BC
local SelfKeyedEnum = ns.SelfKeyedEnum

-- Where a line goes: say, yell or emote are roleplay; group is a callout to the group's chat.
BC.channels = SelfKeyedEnum({ "say", "yell", "emote", "group" }) --[[@as BattleCryChannels]]

-- Where the player is.
BC.places = SelfKeyedEnum({ "solo", "group", "instance" }) --[[@as BattleCryPlaces]]

-- Group roles, as UnitGroupRolesAssigned names them.
BC.roles = { tank = "TANK", healer = "HEALER", damager = "DAMAGER" }

-- Whom a cast went to.
BC.castOn = SelfKeyedEnum({ "self", "other" }) --[[@as BattleCryCastOnValues]]

-- Each class's set of triggers, by class file; Data\<Class>.lua adds its own.
BC.classDefaults = {}
