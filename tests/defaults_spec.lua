-- The data every class gets (Data\): a set for every class, spell names as the client has them,
-- enough lines per trigger, only game emotes and talent trees the client knows; and the hunter's.

local H = require("tests.sayings_helpers")
local allSets = H.allSets

describe("every class's defaults", function()
    it("are there for every class of the old clients", function()
        local client = NewClient():login()
        for _, class in ipairs({
            "PALADIN",
            "HUNTER",
            "WARRIOR",
            "PRIEST",
            "ROGUE",
            "MAGE",
            "WARLOCK",
            "DRUID",
            "SHAMAN",
        }) do
            assert.is_table(client.addon.classDefaults[class], class)
        end
    end)

    it("give the warrior's and priest's tree by group role", function()
        local addon = NewClient():login().addon
        assert.are.same({ TANK = 3 }, addon.classTreeRoles.WARRIOR)
        assert.are.same({ HEALER = 2, DAMAGER = 3 }, addon.classTreeRoles.PRIEST)
        assert.are.same({ TANK = 2, HEALER = 3 }, addon.classTreeRoles.DRUID)
        assert.are.same({ HEALER = 3 }, addon.classTreeRoles.SHAMAN)
    end)

    for _, kind in ipairs({ "forever", "classic", "sod" }) do
        it(kind .. ": name each spell as that client does, once, and give every trigger room to vary", function()
            local client = NewClient({ client = kind }):login()
            assert.are.equal(kind, client.addon.client)
            for class, set in pairs(allSets(client)) do
                local seen = {}
                for _, t in ipairs(set.triggers) do
                    -- The other client's triggers are left out of the set here.
                    if not t.clients or t.clients[kind] then
                        if t.event then
                            assert.are.equal(t.event, client.addon.events[t.event], class .. ": " .. t.name)
                        else
                            assert.are.equal(t.name, C_Spell.GetSpellName(t.spell), class .. ": " .. t.name)
                        end
                        assert.is_nil(seen[t.name], class .. ": " .. t.name .. " twice")
                        seen[t.name] = true
                        local roleplay = 0
                        for _, line in ipairs(t.lines) do
                            assert.is_truthy(client.addon.channels[line.channel], line.text)
                            -- The client puts the player's name and a space in front of an emote.
                            if line.channel == "emote" then assert.is_nil(line.text:match("^'"), line.text) end
                            if not client.addon.callouts[line.channel] then roleplay = roleplay + 1 end
                        end
                        local short = class .. ": " .. t.name .. " has fewer than three roleplay lines"
                        assert.is_true(roleplay >= 3, short)
                    end
                end
            end
        end)
    end

    it("write out dialect versions for races BattleCry knows: trolls, dwarves, orcs, the Forsaken", function()
        local client = NewClient():login()
        local count = {}
        for class, set in pairs(allSets(client)) do
            for _, t in ipairs(set.triggers) do
                for _, line in ipairs(t.lines) do
                    for race, text in pairs(line.dialects or {}) do
                        assert.are.equal(race, client.addon.races[race], class .. ": " .. line.text)
                        assert.is_string(text)
                        assert.is_true(line.channel == "say" or line.channel == "yell", line.text)
                        count[race] = (count[race] or 0) + 1
                    end
                end
            end
        end
        for _, race in ipairs({ "Troll", "Dwarf", "Orc", "Scourge" }) do
            assert.is_true((count[race] or 0) >= 5, race .. " has fewer than five")
        end
    end)

    it("do only game emotes the client has", function()
        -- Tokens from Blizzard's ChatEmoteConstants.lua (EMOTE1_TOKEN to EMOTE171_TOKEN, those of the
        -- old clients, and the faction speech emotes), as far as the defaults use them.
        local known = {}
        for token in
            ([[CHARGE ROAR OPENFIRE PRAY POINT DANCE FLEX KNEEL SALUTE BOW THREATEN SHOO WAVE
            LAYDOWN FLEE WAIT WHISTLE SOOTHE GROWL CHICKEN TAUNT MOCK VICTORY READY LAUGH GLOAT PLEAD CHEER
            COMFORT CACKLE SHY PONDER BYE GRIN DUCK COWER BONK YAWN POKE TICKLE VIOLIN PITY RASP SNICKER
            GOLFCLAP PAT GIGGLE CHUCKLE NO EAT DRINK COLD BECKON BLEED SIGH FLIRT HUG SLEEP PURR SNARL
            FORTHEALLIANCE FORTHEHORDE TRAIN WINK HOWL THANK MOO SIT]]):gmatch("%u+")
        do
            known[token] = true
        end
        local client = NewClient():login()
        for class, set in pairs(allSets(client)) do
            for _, t in ipairs(set.triggers) do
                for _, line in ipairs(t.lines) do
                    if line.channel == "game" then
                        for _, faction in ipairs({ "Alliance", "Horde" }) do
                            local token = line.text:gsub("{faction}", faction):gsub("^/", ""):upper()
                            assert.is_true(known[token] == true, class .. ": " .. t.name .. ": " .. line.text)
                        end
                    end
                end
            end
        end
    end)

    it("ask only for talent trees the class has, each with an icon and its own spells", function()
        local client = NewClient():login()
        for class, set in pairs(client.addon.classDefaults) do
            local trees = {}
            for _, index in pairs(client.addon.classTrees[class]) do
                trees[index] = true
                assert.is_string(client.addon.classTreeIcons[class][index], class .. " tree " .. index)
                assert.is_table(client.addon.classTreeSpells[class][index], class .. " tree " .. index)
            end
            for _, t in ipairs(set.triggers) do
                for _, line in ipairs(t.lines) do
                    for _, tree in ipairs(line.conditions and line.conditions.tree or {}) do
                        assert.is_true(trees[tree], line.text)
                    end
                end
            end
        end
    end)
end)

describe("the hunter", function()
    it("says its own lines, and its trees by name", function()
        local client = NewClient({ class = "HUNTER" }):login()
        local sayings = client.addon:GetModule("Sayings")
        sayings.db.profile.globalCooldown = 0
        client:castAt(19801, "Core Hound") -- Tranquilizing Shot, solo: roleplay only
        client:pressKey()
        assert.are.equal(1, #client.chatSent)
        client:slash("tree beast mastery")
        assert.is_true(client:printedContains("fixed to Beast Mastery"))
        local tree = client.addon:GetOptionsTable().args.general.args.trees.args.spec1
        assert.are.equal("Beast Mastery", tree.values()["beast mastery"])
    end)

    it("speaks on Feed Pet only while neither Huntsworn's Feed Emotes nor FeedPetEmotes is on", function()
        local FEED_PET = 6991
        local function feed(client)
            local before = #client.chatSent
            client:advance(60):castAt(FEED_PET, "Fluffy"):pressKey()
            return #client.chatSent - before
        end
        local function fed(opts)
            local client = NewClient(opts):login()
            client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
            return feed(client), client
        end
        assert.are.equal(1, fed({ class = "HUNTER" }))
        assert.are.equal(0, fed({ class = "HUNTER", loaded = { "FeedPetEmotes" } }), "FeedPetEmotes speaks for it")
        assert.are.equal(1, fed({ class = "HUNTER", loaded = { "Huntsworn" } }), "Huntsworn without Feed Emotes")
        local client = NewClient({ class = "HUNTER", loaded = { "Huntsworn" } })
        local beastkeeper = LibStub("AceAddon-3.0"):NewAddon("Huntsworn")
        local emotes = beastkeeper:NewModule("FeedEmotes")
        client:login()
        client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
        assert.are.equal(0, feed(client), "Feed Emotes on: Huntsworn speaks for it")
        emotes:SetEnabledState(false)
        assert.are.equal(1, feed(client), "switched off, at once")
    end)
end)

describe("a rez", function()
    ---Whether the trigger makes way for this entry of unlessLoaded.
    local function makesWayFor(trigger, entry)
        for _, other in ipairs(trigger.unlessLoaded or {}) do
            if other == entry then return true end
        end
        return false
    end

    it("speaks only while SmartRes2 announces no rez itself", function()
        local RESURRECTION = 2006
        local client = NewClient({ class = "PRIEST", loaded = { "SmartRes2" } })
        local chat = LibStub("AceAddon-3.0"):NewAddon("SmartRes2"):NewModule("Chat")
        chat.db = { profile = { singleResOutput = "WHISPER" } }
        client:login()
        client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
        ---How many lines went out on a rez, chat and game emotes (/pray) alike.
        local function rez()
            local before = #client.chatSent + #client.emotesDone
            client:advance(60):castAt(RESURRECTION, "Bob"):pressKey()
            return #client.chatSent + #client.emotesDone - before
        end
        assert.are.equal(0, rez(), "SmartRes2 whispers the dead player")
        chat.db.profile.singleResOutput = "NONE"
        assert.are.equal(1, rez(), "SmartRes2 says nothing on a rez: BattleCry does, at once")
        chat.db.profile.singleResOutput = "GROUP"
        chat:SetEnabledState(false)
        assert.are.equal(1, rez(), "SmartRes2's chat switched off")
        for class, name in pairs({ PALADIN = "Redemption", SHAMAN = "Ancestral Spirit", DRUID = "Rebirth" }) do
            for _, t in ipairs(client.addon.classDefaults[class].triggers) do
                if t.name == name then assert.is_true(t.unlessLoaded[1] == "SmartRes2:Chat:singleResOutput", name) end
            end
        end
    end)

    it("makes way for SmartRes2 only under the spell IDs its library knows, a soulstone's too", function()
        local function marked(client, class, name)
            for _, t in ipairs(NewClient({ client = client }):login().addon.classDefaults[class].triggers) do
                if t.name == name then return makesWayFor(t, "SmartRes2:Chat:singleResOutput") end
            end
        end
        assert.is_true(marked("forever", "WARLOCK", "Soulstone Resurrection"))
        assert.is_false(marked("forever", "DRUID", "Revive"), "437138: SmartRes2 does not announce it")
        assert.is_false(marked("sod", "DRUID", "Revive"), "437138 too")
        assert.is_true(marked("mists", "DRUID", "Revive"), "50769, which it knows")
        assert.is_false(marked("forever", "HUNTER", "Revive Pet"), "its whisper reaches no pet")
    end)

    it("speaks only while Lightwork does not tell the group whom it resurrects", function()
        local RESURRECTION = 2006
        local client = NewClient({ class = "PRIEST", loaded = { "Lightwork" } })
        local rescues = LibStub("AceAddon-3.0"):NewAddon("Lightwork"):NewModule("Rescues")
        rescues.db = { profile = { announce = true } }
        client:login()
        client.addon:GetModule("Sayings").db.profile.globalCooldown = 0
        local function rez()
            local before = #client.chatSent + #client.emotesDone
            client:advance(60):castAt(RESURRECTION, "Bob"):pressKey()
            return #client.chatSent + #client.emotesDone - before
        end
        assert.are.equal(0, rez(), "Lightwork announces the rez")
        rescues.db.profile.announce = false
        assert.are.equal(1, rez(), "announce switched off: BattleCry speaks")
        rescues.db.profile.announce = nil
        assert.are.equal(1, rez(), "an older Lightwork without the setting")
        rescues.db.profile.announce = true
        rescues:SetEnabledState(false)
        assert.are.equal(1, rez(), "the Rescues module switched off")
        local announced = { Resurrection = true, Redemption = true, ["Ancestral Spirit"] = true, Revive = true }
        for class, set in pairs(client.addon.classDefaults) do
            for _, t in ipairs(set.triggers) do
                local lightwork = makesWayFor(t, "Lightwork:Rescues:announce")
                assert.are.equal(announced[t.name] == true, lightwork, class .. ": " .. t.name)
            end
        end
    end)
end)
