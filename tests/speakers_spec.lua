-- Another addon that speaks for a spell itself (Modules\Sayings\Speakers.lua): BattleCry makes way,
-- by that addon's own settings as they are at each cast.

local RESURRECTION, FEED_PET, RITUAL_OF_SUMMONING, PORTAL_STORMWIND = 2006, 6991, 698, 10059

---A client of this class next to an Ace3 addon with one module, which has these settings.
---@param class string
---@param addon string
---@param module string
---@param profile table?
---@return table client
---@return table module
local function nextTo(class, addon, module, profile)
    local client = NewClient({ class = class })
    local other = LibStub("AceAddon-3.0"):NewAddon(addon):NewModule(module)
    other.db = { profile = profile }
    client:login()
    client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
    return client, other
end

---How many lines go out on a cast, chat and game emotes alike.
---@param client table
---@param spell number
---@return number
local function linesOn(client, spell)
    local before = #client.chatSent + #client.emotesDone
    client:advance(60):castAt(spell, "Bob"):pressKey()
    return #client.chatSent + #client.emotesDone - before
end

---The names of the triggers, of every class, that BattleCry leaves to another addon now.
---@param client table
---@return string names sorted, with ", " between them
local function leftToOthers(client)
    local sayings = client.addon:GetModule("Sayings")
    local names = {}
    for _, set in pairs(client.addon.classDefaults) do
        for _, trigger in ipairs(set.triggers) do
            if sayings.SpokenForElsewhere(trigger) then names[#names + 1] = trigger.name end
        end
    end
    table.sort(names)
    return table.concat(names, ", ")
end

describe("another addon that speaks for a spell", function()
    it("is nobody while none of them is there", function()
        assert.are.equal("", leftToOthers(NewClient():login()))
    end)

    it("is SmartRes2 on a rez, unless its rez message is None or its chat is off", function()
        local client, chat = nextTo("PRIEST", "SmartRes2", "Chat", { singleResOutput = "WHISPER" })
        assert.are.equal(0, linesOn(client, RESURRECTION), "SmartRes2 whispers the dead player")
        chat.db.profile.singleResOutput = "NONE"
        assert.are.equal(1, linesOn(client, RESURRECTION), "at once")
        chat.db.profile.singleResOutput = "GROUP"
        chat:SetEnabledState(false)
        assert.are.equal(1, linesOn(client, RESURRECTION))
    end)

    it("is SmartRes2 only for the spell IDs its library knows, a soulstone's too", function()
        local function names(version)
            local client = NewClient({ client = version })
            local chat = LibStub("AceAddon-3.0"):NewAddon("SmartRes2"):NewModule("Chat")
            chat.db = { profile = { singleResOutput = "WHISPER" } }
            return leftToOthers(client:login())
        end
        -- Not Revive Pet: its whisper reaches no pet. Not Revive under 437138, which it does not know.
        local everywhere = "Ancestral Spirit, Raise Ally, Rebirth, Redemption, Resurrection, Resuscitate, "
        assert.are.equal(everywhere .. "Soulstone Resurrection", names("forever"))
        assert.are.equal(everywhere .. "Soulstone Resurrection", names("sod"))
        assert.are.equal(everywhere .. "Revive, Soulstone", names("mists"), "50769, a Revive it knows")
    end)

    it("is Lightwork on a rez out of a fight, while it tells the group whom it resurrects", function()
        local client, rescues = nextTo("PRIEST", "Lightwork", "Rescues", { announce = true })
        assert.are.equal(0, linesOn(client, RESURRECTION))
        assert.are.equal("Ancestral Spirit, Redemption, Resurrection, Revive", leftToOthers(client))
        rescues.db.profile.announce = false
        assert.are.equal(1, linesOn(client, RESURRECTION))
        rescues.db.profile.announce = nil
        assert.are.equal(1, linesOn(client, RESURRECTION), "an older Lightwork without the setting")
        rescues.db.profile.announce = true
        rescues:SetEnabledState(false)
        assert.are.equal(1, linesOn(client, RESURRECTION), "its Rescues module off")
    end)

    it("is Huntsworn on Feed Pet, while its Feed Emotes is on", function()
        local client, emotes = nextTo("HUNTER", "Huntsworn", "FeedEmotes")
        assert.are.equal(0, linesOn(client, FEED_PET))
        assert.are.equal("Feed Pet", leftToOthers(client))
        emotes:SetEnabledState(false)
        assert.are.equal(1, linesOn(client, FEED_PET), "at once")
        assert.are.equal(1, linesOn(nextTo("HUNTER", "Huntsworn", "SomethingElse"), FEED_PET), "one without it")
    end)

    it("is FeedPetEmotes on Feed Pet", function()
        assert.are.equal("Feed Pet", leftToOthers(NewClient({ loaded = { "FeedPetEmotes" } }):login()))
    end)

    describe("is WindTools", function()
        ---A client next to WindTools with its settings as they come, but for these.
        local function nextToWindTools(class)
            local client, announcement = nextTo(class, "ElvUI_WindTools", "Announcement")
            announcement.initialized = true
            announcement.db = {
                utility = {
                    channel = { solo = "NONE", party = "PARTY" },
                    general = { portal = { enable = true } },
                    custom = { ["698"] = { enable = true }, ["29893"] = { enable = true } },
                },
            }
            announcement.place = "party"
            function announcement:GetChannel(channels)
                return channels[self.place]
            end
            return client, announcement
        end

        it("on the warlock's rituals and the mage's portals", function()
            local client = nextToWindTools("WARLOCK")
            assert.are.equal(0, linesOn(client, RITUAL_OF_SUMMONING))
            local portals = "Portal: Darnassus, Portal: Ironforge, Portal: Orgrimmar, Portal: Shattrath, "
                .. "Portal: Stormwind, Portal: Thunder Bluff, Portal: Undercity"
            assert.are.equal(portals .. ", Ritual of Souls, Ritual of Summoning", leftToOthers(client))
        end)

        it("only where it has a channel", function()
            local client, announcement = nextToWindTools("WARLOCK")
            announcement.place = "solo"
            assert.are.equal(1, linesOn(client, RITUAL_OF_SUMMONING))
        end)

        it("only for what its settings announce", function()
            local client, announcement = nextToWindTools("MAGE")
            local utility = announcement.db.utility
            utility.general.portal.enable = false
            assert.are.equal(1, linesOn(client, PORTAL_STORMWIND))
            utility.custom["10059"] = { enable = true }
            assert.are.equal(0, linesOn(client, PORTAL_STORMWIND), "the spell's own setting goes first")
            announcement.initialized = false
            assert.are.equal(1, linesOn(client, PORTAL_STORMWIND), "its announcements off")
        end)
    end)

    it("costs nothing when it breaks: BattleCry speaks, and the log tells once", function()
        _G.DLAPI = { DebugLog = spy.new(function() end) }
        finally(function()
            _G.DLAPI = nil
        end)
        local client = nextTo("PRIEST", "SmartRes2", "Chat", nil)
        client.addon:SetDebugLevel("normal")
        _G.DLAPI.DebugLog:clear()
        assert.are.equal(1, linesOn(client, RESURRECTION))
        assert.are.equal(1, linesOn(client, RESURRECTION))
        local told = 0
        for _, call in ipairs(_G.DLAPI.DebugLog.calls) do
            for _, value in ipairs(call.vals) do
                if tostring(value):find("SmartRes2", 1, true) then told = told + 1 end
            end
        end
        assert.are.equal(1, told)
    end)
end)
