local addonName, ns = ...

-- The addon object, its saved settings and the module switches.
--
-- Two namespaces. The addon object (BC) is public: other addons reach it through
-- LibStub("AceAddon-3.0"):GetAddon("BattleCry"). `ns`, the table the client hands only to
-- BattleCry's own files, is private: it holds BC (ns.BC) and what only those files share, such as
-- the class data helpers (ns.data, Data\Helpers.lua). Nothing on BC leads back to ns.
--
-- Every feature is an AceAddon module (NewModule). The core owns the switch: profile.modules[name]
-- says whether a module runs, and SetModuleOn is the one way to change it. A module never enables
-- itself, and its OnDisable must undo what its OnEnable did.

---@type BattleCry
local BC = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0", "AceEvent-3.0")
ns.BC = BC
BC.L = LibStub("AceLocale-3.0"):GetLocale(addonName)

---A string enum whose keys are its values: { "say", "yell" } gives { say = "say", yell = "yell" },
---so each value is written once (Core\Enums.lua).
---@param values string[]
---@return table<string, string>
function ns.SelfKeyedEnum(values)
    local enum = {}
    for _, value in ipairs(values) do
        enum[value] = value
    end
    return enum
end

-- Every module can register events; anything else it embeds it lists itself.
BC:SetDefaultModuleLibraries("AceEvent-3.0")

function BC:OnInitialize()
    -- A module is on unless it says otherwise; the saved file keeps only switches that differ.
    ---@type table<string, boolean>
    local switches = {}
    for name, module in pairs(self.modules) do
        switches[name] = module.enabledByDefault ~= false
    end
    self.db = LibStub("AceDB-3.0"):New("BattleCryDB", {
        profile = {
            modules = switches,
            -- How much goes to OAP Debug when it is installed (Core\Debug.lua).
            oapDebug = "metrics",
        },
    }, true)

    for name, module in pairs(self.modules) do
        if module.defaults then module.db = self.db:RegisterNamespace(name, module.defaults) end
        module:SetEnabledState(self:IsModuleOn(name))
    end

    self:ApplyDebugLevel()
    self:SetupCommands()
    self:SetupOptions()

    -- Optional: VersionCheck-1.0 tells the player once when a guildmate runs a newer BattleCry. It
    -- reads the version from the addon object; "@project-version@", a copy straight from the
    -- repository, it takes for a development build and stays quiet about.
    local versionCheck = LibStub("VersionCheck-1.0", true) --[[@as { Enable: fun(self: table, addon: BattleCry)? }?]]
    if versionCheck and versionCheck.Enable then
        self.Version = C_AddOns.GetAddOnMetadata(addonName, "Version")
        versionCheck:Enable(self)
    end
end

---Whether the current profile has this module switched on.
---@param name string
---@return boolean
function BC:IsModuleOn(name)
    return self.db.profile.modules[name] == true
end

---Switches a module on or off in the current profile and starts or stops it now.
---@param name string
---@param on boolean
function BC:SetModuleOn(name, on)
    self.db.profile.modules[name] = on
    self:Log("info", on and "module {1} on" or "module {1} off", name)
    local module = self.modules[name]
    if on then
        module:Enable()
    else
        module:Disable()
    end
end
