---@meta
-- BattleCry's own types. Not loaded by the client: the .toc does not list this folder.

---Any value the game hands over, before the addon checks its type.
---@alias GameValue string|number|boolean|table|nil

---The public addon object (ns.BC; LibStub("AceAddon-3.0"):GetAddon("BattleCry")). Methods
---defined in one core file and called from another are listed here, so every file knows them.
---@class BattleCry: AceAddon, AceConsole-3.0, AceEvent-3.0
---@field db AceDBObject-3.0 BattleCryDB; profile.modules[name] holds each module's switch
---@field modules table<string, BattleCryModule> AceAddon's own module table, by name
---@field SetModuleOn fun(self: BattleCry, name: string, on: boolean)
---@field Log fun(self: BattleCry, kind: "error"|"warn"|"info"|"debug", msg: string, ...: any)
---@field Count fun(self: BattleCry, name: string)
---@field ApplyDebugLevel fun(self: BattleCry)
---@field AddCommand fun(self: BattleCry, word: string, help: string, run: fun(rest: string))
---@field AddCommandAlias fun(self: BattleCry, alias: string, word: string) another word for a command, left out of the list
---@field SetupCommands fun(self: BattleCry)
---@field SendOnInput fun(self: BattleCry, text: string, kind: string, target: string?)
---@field channels BattleCryChannels Core\Enums.lua: channels.say is "say"
---@field GAME_EMOTE string Core\Enums.lua: SendOnInput's kind for a game emote (DoEmote)
---@field places BattleCryPlaces Core\Enums.lua: places.solo is "solo"
---@field roles table<string, string> Core\Enums.lua: roles.tank is "TANK", as UnitGroupRolesAssigned
---@field castOn BattleCryCastOnValues Core\Enums.lua: castOn.self is "self"
---@field callouts table<BattleCryChannel, true> Core\Enums.lua: the callout channels
---@field classDefaults table<string, BattleCryClassSet> by class file (PALADIN), from Data\
---@field classTrees table<string, table<string, number>> by class file: talent tree indexes by lower-case English name, from Data\
---@field classSpecTrees table<string, table<number, number>> by class file: the tree each of the game's specialization IDs means
---@field classTreeSpells table<string, number[][]> by class file, per tree index: spells only that tree gives
---@field classTreeRoles table<string, table<string, number>> by class file: the tree a group role means
---@field classTreeIcons table<string, table<number, string>> by class file, per tree index: its talent tab's icon
---@field Context fun(): BattleCryContext Core\Context.lua
---@field TreePoints fun(index: number): number Core\Talents.lua: points spent in a talent tree
---@field L table<string, string> the client language's strings (Locales\)
---@field Version string? the .toc's version, set for VersionCheck-1.0 when it is installed
---@field HasOAPDebug fun(): boolean
---@field SetDebugLevel fun(self: BattleCry, value: string)
---@field GetOptionsTable fun(self: BattleCry): AceConfig.OptionsTable Core\Options.lua
---@field SetupOptions fun(self: BattleCry)
---@field OpenOptions fun(self: BattleCry) opens or closes the options' own window

---The private namespace the client hands only to BattleCry's files (`local _, ns = ...`).
---@class BattleCryPrivate
---@field BC BattleCry the public addon object
---@field data BattleCryDataHelpers Data\Helpers.lua
---@field SelfKeyedEnum fun(values: string[]): table<string, string> Core\Addon.lua

---BC.channels, a SelfKeyedEnum.
---@class BattleCryChannels
---@field say BattleCryChannel
---@field yell BattleCryChannel
---@field emote BattleCryChannel
---@field game BattleCryChannel
---@field smart BattleCryChannel
---@field party BattleCryChannel
---@field raid BattleCryChannel
---@field instance BattleCryChannel

---BC.places, a SelfKeyedEnum.
---@class BattleCryPlaces
---@field solo BattleCryPlace
---@field group BattleCryPlace
---@field instance BattleCryPlace

---BC.castOn, a SelfKeyedEnum.
---@class BattleCryCastOnValues
---@field self BattleCryCastOn
---@field other BattleCryCastOn
---@field friend BattleCryCastOn
---@field enemy BattleCryCastOn

---What class data files build their sets with (Data\Helpers.lua).
---@class BattleCryDataHelpers
---@field Trigger fun(spell: number, name: string, chance: number, cooldown: number, lines: BattleCryLine[]): BattleCryTrigger
---@field Line fun(text: string, channel: BattleCryChannel, where: table<BattleCryPlace, boolean>, conditions: BattleCryConditions?): BattleCryLine
---@field ROLEPLAY table<BattleCryPlace, boolean> solo and group
---@field SOLO table<BattleCryPlace, boolean>
---@field CALLOUT table<BattleCryPlace, boolean> group and instance
---@field OFTEN number
---@field OFTEN_CD number
---@field SOMETIMES number
---@field SOMETIMES_CD number
---@field SELDOM number
---@field SELDOM_CD number
---@field OTHER BattleCryConditions the cast went on someone else
---@field SELF BattleCryConditions the cast went on the player
---@field FRIEND BattleCryConditions the cast went on a friend, the player too
---@field ENEMY BattleCryConditions the cast went on an enemy
---@field For fun(tree: number, on: BattleCryCastOn?): BattleCryConditions a line for one talent tree
---@field EvenHidden fun(line: BattleCryLine): BattleCryLine marks a line to go out even in stealth or PvP

---Where a line goes: say, yell, emote or a game emote (roleplay; game: the line's text is the
---emote's command, /charge), or a group's chat (a callout): smart picks it, party, raid and
---instance are that chat only.
---@alias BattleCryChannel "say"|"yell"|"emote"|"game"|"smart"|"party"|"raid"|"instance"
---Where the player is: alone, in a group in the open world, or in a group inside an instance.
---@alias BattleCryPlace "solo"|"group"|"instance"
---Whom a cast went to, for the "on" condition: the player or someone else; a friend (the player
---too) or an enemy.
---@alias BattleCryCastOn "self"|"other"|"friend"|"enemy"

---A line's conditions: within one kind any value will do, every kind named must hold.
---@class BattleCryConditions
---@field tree number[]? talent tree indexes; the tree with the most points must be one of them
---@field spell number[]? spell IDs; the player must know one of them
---@field role string[]? group roles (roles.tank, ...); the player's must be one of them
---@field on BattleCryCastOn[]? whom the cast went to
---@field aura number[]? buff or debuff spell IDs; one of them must be on the player as the cast starts

---One line a trigger may say.
---@class BattleCryLine
---@field text string may hold {target}
---@field channel BattleCryChannel
---@field where table<BattleCryPlace, boolean> the places it may go out
---@field conditions BattleCryConditions?
---@field evenHidden boolean? goes out even where it gives the player away (stealth, PvP): meant for the opponent

---A spell that makes the player say something, with its lines.
---@class BattleCryTrigger
---@field spell number a spell ID of it, any rank: every rank counts, matched by name
---@field name string its English name, used when the client does not know the ID
---@field chance number percent, for roleplay lines
---@field cooldown number seconds between this trigger's roleplay lines
---@field off boolean? switched off: it says nothing
---@field unlessLoaded string[]? addons (folder names) that speak for this spell themselves: while one is loaded it says nothing
---@field lines BattleCryLine[]

---A class's set of triggers, as Data\<Class>.lua gives it and the profile keeps it.
---@class BattleCryClassSet
---@field triggers BattleCryTrigger[]

---What decides which lines fit right now (Core\Context.lua). One table, refilled on each call.
---@class BattleCryContext
---@field place BattleCryPlace
---@field chats table<BattleCryChannel, string> per callout channel the chat type it goes to now (PARTY, RAID, INSTANCE_CHAT); nil where that chat is not there
---@field resting boolean
---@field hidden boolean in stealth, a battleground or an arena: a line around the player would give them away
---@field tree? number the talent tree with the most points; nil without points
---@field role? string the group's role, else tank while a tank aura is on; nil for neither
---@field specID? number the ID of the specialization the game says the player has; nil for none

---The sayings engine (Modules\Sayings).
---@class BattleCrySayings: BattleCryModule
---@field ClassSet fun(self: BattleCrySayings): BattleCryClassSet
---@field SetClassSet fun(self: BattleCrySayings, set: BattleCryClassSet)
---@field Rebuild fun(self: BattleCrySayings)
---@field TriggerName fun(trigger: BattleCryTrigger): string
---@field SpecGroup fun(): number the active spec of a dual spec
---@field PlayerClass fun(): string the player's class file
---@field TreeTitle fun(name: string): string a talent tree's name with each word capitalized
---@field Say fun(self: BattleCrySayings, trigger: BattleCryTrigger, target: string?, reaction: BattleCryCastOn?, atPlayer: boolean?) reaction: friend, enemy, nil unknown; atPlayer: at an attackable player
---@field Test fun(self: BattleCrySayings, trigger: BattleCryTrigger)
---@field NoteAuras fun(self: BattleCrySayings, trigger: BattleCryTrigger)
---@field TestLine fun(self: BattleCrySayings, line: BattleCryLine) shows one line in the player's own chat
---@field SetRoleplay fun(self: BattleCrySayings, on: boolean, announce: boolean?) roleplay lines on or off; sends BATTLECRY_ROLEPLAY
---@field Reset fun(self: BattleCrySayings) the class's triggers back to its defaults
---@field TriggerOptions fun(): AceConfig.OptionsTable the Triggers page (TriggerOptions.lua)
---@field SpellSuggestions fun(text: string): string[] spells to suggest for what was typed (SpellBox.lua)

---What a module may declare, besides what AceAddon gives it.
---@class BattleCryModule: AceModule, AceEvent-3.0
---@field enabledByDefault boolean? false: off until switched on
---@field defaults table? its AceDB namespace's defaults; db is that namespace
---@field AddOptions fun(self: BattleCryModule, root: AceConfig.OptionsTable)? adds its entries to the general page (root.args.general.args) and its own pages to root.args
---@field db AceDBObject-3.0

---@class BattleCryDevProbe: BattleCryModule

---The data broker launcher and minimap button (Modules\Broker).
---@class BattleCryBroker: BattleCryModule, AceEvent-3.0
---@field object table? its LibDataBroker data object, once made
---@field ApplyMinimapButton fun(self: BattleCryBroker)

---The Dev Probe's findings (Modules\DevProbe).
---@class BattleCryProbeData
---@field casts table[]
---@field actions table[]
---@field blocked table[]
