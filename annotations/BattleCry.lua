---@meta
-- BattleCry's own types. Not loaded by the client: the .toc does not list this folder.

---Any value the game hands over, before the addon checks its type.
---@alias GameValue string|number|boolean|table|nil

---The addon object, which is also the files' namespace (`local _, ns = ...`). Methods defined in
---one core file and called from another are listed here, so every file knows them.
---@class BattleCry: AceAddon, AceConsole-3.0, AceEvent-3.0
---@field db AceDBObject-3.0 BattleCryDB; profile.modules[name] holds each module's switch
---@field modules table<string, BattleCryModule> AceAddon's own module table, by name
---@field SetModuleOn fun(self: BattleCry, name: string, on: boolean)
---@field Log fun(self: BattleCry, kind: "error"|"warn"|"info"|"debug", msg: string, ...: any)
---@field ApplyDebugLevel fun(self: BattleCry)
---@field AddCommand fun(self: BattleCry, word: string, help: string, run: fun(rest: string))
---@field SetupCommands fun(self: BattleCry)

---What a module may declare, besides what AceAddon gives it.
---@class BattleCryModule: AceModule, AceEvent-3.0
---@field enabledByDefault boolean? false: off until switched on
---@field defaults table? its AceDB namespace's defaults; db is that namespace
---@field db AceDBObject-3.0

---@class BattleCryDevProbe: BattleCryModule

---The Dev Probe's findings (Modules\DevProbe).
---@class BattleCryProbeData
---@field casts table[]
---@field actions table[]
---@field blocked table[]
