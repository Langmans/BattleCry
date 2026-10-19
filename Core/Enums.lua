local _, ns = ...

-- The fixed sets of values a trigger or line uses, so data and code name them instead of writing
-- bare strings. Constants only.

---@type BattleCry
local BC = ns.BC

-- Where a line goes: say, yell or emote are roleplay; group is a callout to the group's chat.
BC.channels = { say = "say", yell = "yell", emote = "emote", group = "group" }

-- Where the player is.
BC.places = { solo = "solo", group = "group", instance = "instance" }

-- Group roles, as UnitGroupRolesAssigned names them.
BC.roles = { tank = "TANK", healer = "HEALER", damager = "DAMAGER" }

-- Whom a cast went to.
BC.castOn = { self = "self", other = "other" }

-- Each class's set of triggers, by class file; Data\<Class>.lua adds its own.
BC.classDefaults = {}
