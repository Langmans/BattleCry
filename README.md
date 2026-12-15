# BattleCry

Says a line in chat when you cast a spell: a paladin's Judgement, Divine
Shield, Lay on Hands; a hunter's Freezing Trap, Feign Death, Revive Pet.
Per class a set of lines, with a chance and a cooldown per spell, so it
stays fun instead of spam. Made for WoW: Forever, Classic Era (the
Season of Discovery included), Burning Crusade Classic and Wrath of the
Lich King Classic: one download for all, each with its own spells and
racials (Classic's Curse of Agony where Forever has Bane of Agony;
Penance on Forever and as a Season of Discovery rune; TBC's Shadowfury,
Draenei and Blood Elves; Wrath's Hands and Bladestorm).

> [!NOTE]
> **Inspiration:** the feeding emotes in my hunter addon Huntsworn. I wanted the same for my
> paladin: a line in chat now and then, with chances and cooldowns so it never turns into spam.

Early days: every class has its set, the options page changes every spell
and line, and a string shares them with other players.

![In the chat: a rez callout to the party, roleplay lines in say, yell and
emote, game emotes at the target; the minimap button's
tooltip](docs/images/in-game.svg)

![The options, Triggers tab: a filter and Add a spell above the spell list;
per spell its switch, chance and cooldown, and its lines folded to coloured
summaries, one open with its settings](docs/images/options-triggers.svg)

*Simulated screenshots, drawn after the real ones.*

## Use

- Cast a spell and BattleCry may say a line. The paladin's set covers every
  trainer and talent spell as Classic has them, the mounts and your
  Hearthstone; the hunter's likewise, except Auto Shot and tracking. Feed
  Pet speaks only while neither Huntsworn nor FeedPetEmotes, which have feed
  emotes of their own, is loaded. A rez (Resurrection, Redemption, Ancestral
  Spirit, Rebirth) stays quiet while SmartRes2 announces rezzes itself, and
  speaks when SmartRes2's rez message is set to None. The line
  goes out on your next key press or click: both clients only let an addon
  chat then. An instant spell speaks as it goes through; a spell with a cast
  time two seconds before its end, so a key press while you still cast sends
  it (a Hearthstone's line comes before the teleport). A cast you stop before
  then says nothing; one of two seconds or less speaks as it starts.
- `/battlecry options` (or `/battlecry config`) opens the options in a window of their own, which you
  can move and resize (and closes it again); the same pages are in the
  game's settings, AddOns tab. General: roleplay lines on or off, quiet
  while resting, the global cooldown, the talent tree per spec, and OAP
  Debug. Then:
  - **Triggers**: a page per spell, with its switch, chance, cooldown and
    lines. Each line has its text, channel, where it may go, its conditions,
    a test button that shows it in your own chat only, and a remove button.
    At the top, add any spell: type its name (pick it from the list that
    suggests spells from your spellbook and your class's set) or its ID,
    drag a spell or item onto the box (an item counts as the spell it
    casts, as the Hearthstone), or shift-click a spell. Or put your class's
    defaults back;
  - **Export / Import**: one spell or all of them as a string to copy
    (each spell's page has an Export button, the Triggers page Export
    all), and a box to paste one into. A spell you have already gets the
    string's new lines, or is replaced: you choose before each import. A
    string for another class is refused;
  - **Profiles**, as every Ace3 addon has them.
- The minimap button (or BattleCry in Titan Panel, ChocolateBar, ElvUI's
  datatexts and other data broker displays): click for the options,
  right-click to switch the roleplay lines; its icon greys while they are
  off. The General page hides the minimap button.
- `/battlecry roleplay off` keeps only the callouts, for raiding;
  `/battlecry roleplay on` brings the roleplay lines back.
- `/battlecry tree` decides your active spec's talent tree, for lines that
  ask for one. With a dual spec, each spec keeps its own.
  - `auto` (the default): the specialization the game says you have (on a
    client with chosen specs, `GetSpecializationSystem()`; not a starter
    spec), else a spell only one tree gives (Holy Shock, Holy
    Shield, Seal of Command), else your group role (tank: Protection,
    healer: Holy, damage: Retribution), else the tree with the most points;
  - `points`: only the tree with the most points;
  - a tree's name, such as `retribution`: that tree, whatever the rest says.
    Useful where the points mislead: a retribution paladin at level 20 has
    most of them in Holy.
- `/battlecry` lists the commands.
- `/battlecry list` shows your class's triggers and how many lines each has.
- `/battlecry test <spell>` shows a line that fits where you are in your own
  chat only, for instance `/battlecry test judgement`.
- `/battlecry reset` puts your class's triggers back to the defaults.
- Spells added to the defaults in a later version (a new rune) come into
  your saved set on the next login, at the end of the list, and chat says
  which. A trigger you removed stays removed.

## How a line is chosen

Each spell is a **trigger** with its own chance, cooldown and lines (every
rank counts).

A trigger with **stacks** does not speak when you cast. It speaks once when
your buff of that name reaches that many stacks, and again only after they
dropped. The tauren's Plainsrunning uses it: `/train` at full speed.

Each **line** has:

- a **channel**:
  - roleplay: **say**, **yell**, **emote**, or a **game emote** (its
    command as the text, such as `/charge`; the game adds animation and
    sound, aimed at your target);
  - callout: **smart** (group finder group, else raid, else party),
    **party**, **raid** or **instance**;
- **where**: solo, in a group, in an instance;
- **conditions** (optional; any value within a kind, every kind must hold):
  - **talent tree**, as `/battlecry tree` decides it;
  - **known spell**;
  - **role**: the group's; else tank while a tank aura is on; else the one
    your talent tree means (Holy: healer, Protection: tank; a tree no role
    names: damage), solo too;
  - **cast on**: yourself, someone else, a friend, an enemy, your duel
    opponent;
  - **buff** on you as the cast starts;
  - **pet**: the kind of pet you have out (hunters and warlocks);
- **Also in stealth (PvE)** and **Also when hidden** (see below);
- placeholders:
  - `{target}`: whom the spell went to;
  - `{mytarget}`: your own target, which differs on a mouseover cast;
  - `{pet}`: your pet's name;
  - `{zone}`, `{class}`, `{race}`, `{level}`: yours;
  - `{faction}`: Horde or Alliance. `/forthe{faction}` works as a game
    emote;
  - pronouns for you: as you choose them for this character on the General
    page, else by `UnitSex`, and "they" when it is not known:
    - `{they}`: he / she;
    - `{them}`: him / her;
    - `{their}`: his / her;
    - `{theirs}`: his / hers;
    - `{themself}`: himself / herself;
    - `{Their}`, with a capital, gives a capital;
  - the same for the spell's target: `{targetthey}`, `{targetthem}`,
    `{targettheir}`, from the unit of that name, or "they" for none.

  A verb after a pronoun does not change with it ("he have"), so a line
  should not need one to.

  A line with `{target}`, `{mytarget}` or `{pet}` only goes out when there
  is one.

### Callouts

- **Always** go out: no chance, no cooldown.
- Only on spells the group needs to know about: a cooldown spent on someone
  (Lay on Hands, Blessing of Protection, Power Infusion), crowd control
  (a trap, Sap, Polymorph, Banish), a stun, a rez, a tank's last resort.

### Roleplay lines

A roleplay line goes out when all of these hold:

- roleplay is on (`/battlecry roleplay`);
- the spell's cooldown and the global cooldown (20 s) have passed;
- the chance hits (low for what you cast all the time);
- you are not resting in a city or inn (can be switched off).

A spell can have both: Blessing of Protection always says "BoP on Bob" in
group chat, and now and then a roleplay line too.

### Staying hidden

A roleplay line stays quiet where it would give you away:

- in **stealth** (Shadowmeld and Prowl too);
- in **PvP**: a battleground, an arena, or at or fighting another player
  you can attack (world PvP, a duel).

Callouts still go: only your group reads them. Two marks let a line through:

- A spell that **hides** you (Feign Death, Vanish, Stealth, Shadowmeld,
  Prowl) also stays quiet while you are flagged for PvP. An enemy player
  who is not your target could be near, and would learn you are not dead or
  gone.
- **Also in stealth (PvE)**: in stealth, but never in PvP. For a spell cast
  while seen that ends in stealth: the rogue's Stealth and Vanish.
- **Also when hidden**: always, for one meant for the opponent: the rogue's
  Sap emotes (/bonk, /poke, /violin...) at a duel opponent only.

### Events

Some triggers speak on something that happens instead of a cast. They
are in the spell list as Level up, Death, Back to life, Duel won, Duel
lost and Killing blow:

- **Level up**: `{level}` is the new level.
- **Back to life**: `{target}` is whoever rezzed you, if a rez came within
  two minutes before. At the spirit healer there is none.
- **Duel won / lost**: `{target}` is your opponent. It is read from the
  game's own "has defeated ... in a duel" message, in your client's
  language.
- **Killing blow**: `{target}` is the victim, if it was your target.

### Pets

- A trigger marked **cast by your pet** speaks when your pet casts the
  spell, at your pet's target: a succubus's Seduction, a felhunter's Spell
  Lock, a boar's Charge, a cat's Prowl.
- A line can ask for a **kind of pet** out (a row of ticks for hunters and
  warlocks): a succubus line on Health Funnel, an imp line beside it.
- `{pet}` puts the pet's name in a line.

### Dad jokes, Skyrim and other kinds

Some lines are a kind of their own:

- a dad joke: "Ewe look different.";
- a Skyrim reference: "Then you took an arrow to the knee.";
- a comic book hero: "Avengers... assemble.", "Baby knife!";
- Lord of the Rings: "You shall not pass!";
- an old WoW meme: "LEEEROOOY JENKINS!".

A dad joke is followed by the game's `/lol` on the same key press. The
General page switches each kind off as a whole, and a line's box sets its
kind.

### Accents

A said or yelled line takes your race's accent as it goes out
(`Data\Accents.lua`), so the data stays plain English. Words are swapped:
a troll's "the" becomes "da", a dwarf's "you" becomes "ye". Now and then a
tag or cry is added: ", mon", "Zug zug.", "The ancestors watch over us."
Emotes, game emotes and callouts stay as written, and so does the
`{target}`'s name. "Speak with your race's accent" on the General page
switches it off.

A line can also have its own version per race, written out ("Dat be me
done, mon. See ya tomorrow."): that race says it instead of the swapped
line. In a line's settings, "Add a version for race" starts one from the
line's text; empty its box to remove it. The versions travel along in an
export string. The tags and cries are in the locale files, so they can be
translated.

### Variation

The lines go in rounds: each once, in a random order, then a new round in
a new order, never starting with the last one.

The class's set lives in your profile, copied from `Data\<Class>.lua` the
first time; your changes stay there.

## Development

### Two namespaces

- **Public**: the addon object, `LibStub("AceAddon-3.0"):GetAddon("BattleCry")`
  for other addons, `ns.BC` inside: settings, modules, the enums
  (`channels`, `callouts`, `places`, `roles`, `castOn`) and `classDefaults`.
- **Private**: `ns`, the table the client hands only to BattleCry's own files
  (`local _, ns = ...`). It holds `ns.BC` and what only those files share.
  Nothing on the addon object leads back to it.

### Adding a class

Create `Data\<Class>.lua`, list it in `Data\Data.xml` after `Helpers.lua`,
and build the set with the helpers in `ns.data`:

```lua
local _, ns = ...
local BC, D = ns.BC, ns.data
local C = BC.channels

-- Talent trees in the client's order, by lower-case English name; their
-- tab icons; for the automatic tree, the game's specialization IDs, the
-- spells only one tree gives, and the tree a group role means.
local ARCANE, FIRE, FROST = 1, 2, 3
BC.classTrees.MAGE = { arcane = ARCANE, fire = FIRE, frost = FROST }
BC.classTreeIcons.MAGE = {
    [ARCANE] = "Interface\\Icons\\Spell_Holy_MagicalSentry",
    [FIRE] = "Interface\\Icons\\Spell_Fire_FireBolt02",
    [FROST] = "Interface\\Icons\\Spell_Frost_FrostBolt02",
}
BC.classSpecTrees.MAGE = { [62] = ARCANE, [63] = FIRE, [64] = FROST }
BC.classTreeSpells.MAGE = { [ARCANE] = { 12042 }, [FIRE] = { 11129 }, [FROST] = { 11426 } }

BC.classDefaults.MAGE = {
    triggers = {
        D.Trigger(118, "Polymorph", D.SELDOM, D.SELDOM_CD, {
            D.Line("Baa, {target}.", C.say, D.ROLEPLAY),
            D.Line("turns {target} into something woolly.", C.emote, D.ROLEPLAY),
            D.Line("/chicken", C.game, D.ROLEPLAY),
            D.Line("Sheep on {target}", C.smart, D.CALLOUT),
        }),
        D.Trigger(122, "Frost Nova", D.SOMETIMES, D.SOMETIMES_CD, {
            D.Line("Chill out.", C.say, D.ROLEPLAY),
            D.Line("freezes everything around them in place.", C.emote, D.ROLEPLAY),
            D.Line("Stay frosty.", C.say, D.ROLEPLAY, D.For(FROST)),
        }),
    },
}
```

What every class says lives in `Data\Common.lua`: the Hearthstone and each
race's active racials. A player's set is their class's triggers plus those.
A spell both have, as the Hearthstone, speaks with the lines of both, at the
class's chance and cooldown.

`D.Races(line, BC.races.Dwarf)` keeps a line for those races only, and
`D.Racial(trigger, BC.races.Dwarf)` a whole trigger. `BC.races` holds
UnitRace's race files: Human, Dwarf, NightElf, Gnome, Orc, Scourge (the
Forsaken), Tauren, Troll, Skyborne. This gives four kinds of line:

- a line in `Common.lua` is for everyone;
- a `Races` line in `Common.lua` is per race;
- a line in a class file is per class;
- a `Races` line in a class file is per class and race.

Spell IDs are as Classic has them. `BC.client` says which client runs:
`forever`, `classic`, or `sod` for Classic Era in the Season of Discovery
(from `WOW_PROJECT_ID` and `C_Seasons.GetActiveSeason()`). Helpers keep a
client's own spells apart:

- `D.ForeverOnly(trigger)` and `D.ClassicOnly(trigger)` leave a trigger out
  of the set on the other client (Bane of Havoc; Curse of Shadow). The
  Season of Discovery counts as Classic;
- `D.ForeverAndSoD(trigger)`: Forever's, and a Season of Discovery rune
  teaches it under the same ID (Penance, Lava Burst); out on plain Classic;
- `D.ByClient(forever, classic)` picks a value that differs (Classic's for
  the Season of Discovery too): a name
  (`ByClient("Salvation", "Blessing of Salvation")`), a spell ID, or a
  racial's races (`Racial(t, unpack(ByClient({}, { R.Dwarf })))`, Fear Ward:
  every priest's on Forever, a dwarf's on Classic).

Classic names some ranks apart ("Create Healthstone (Major)"); a cast with
no trigger of its full name matches the name without the brackets.

`ns.data` also has:

- the places `ROLEPLAY`, `SOLO`, `CALLOUT`;
- the chance tiers `OFTEN`, `SOMETIMES`, `SELDOM`, each with its `_CD`;
- the conditions on whom the cast went to: `SELF`, `OTHER`, `FRIEND`,
  `ENEMY`, `DUEL`;
- `For(tree, on)`: the conditions of a line for one talent tree, and if
  given whom the cast went to (`For(HOLY, BC.castOn.other)`);
- `EvenHidden(line)`: marks a line to go out even in stealth or PvP, for
  one meant for the opponent (the rogue's Sap emotes, with `DUEL`);
- `EvenInStealth(line)`: marks a line to go out in stealth too, never in
  PvP (the rogue's Vanish);
- `OnStacks(trigger, n)`: the trigger speaks when the player's buff of its
  spell's name reaches `n` stacks, not on a cast;
- `Dialects(line, { [R.Troll] = "...", [R.Dwarf] = "..." })`: a said or
  yelled line's own version per race, instead of the accent's word swaps.

A trigger may name addons that speak for its spell themselves
(`trigger.unlessLoaded = { "Huntsworn:FeedEmotes", "FeedPetEmotes" }` on
the hunter's Feed Pet): while one is loaded, it says nothing. "Addon:Module"
names an Ace3 addon's module, which counts only while it is on;
"Addon:Module:setting" only while that setting of the module's profile is
not "NONE" (`D.SmartResRez(trigger)` sets `SmartRes2:Chat:singleResOutput`).
The data owns this list: a saved set takes it again on every login.

Every trigger needs at least three roleplay lines, a spell's name must be
the client's, and a game emote's token must be one the client has (specs
check all three); give callouts only to spells the group needs to know
about.

### Translations

`Locales\enUS.lua` holds every string the player reads, each with a comment
for translators saying where it shows and what its placeholders hold. It is
also the fallback for every other client language.

Each other language has its own file (`Locales\deDE.lua` and the others).
Each one is only an `@localization` tag. When the addon is packaged,
CurseForge fills it in from BattleCry's localization page there. A string
nobody has translated yet stays English. The class's roleplay lines are not
translated: players change them, or import someone else's.

### OAP Debug and _DebugLog

With [OAP Debug](https://www.curseforge.com/wow/addons/oap-debug) installed
(`/oapd`), BattleCry registers with it: its log lines go to the log tab,
its counts to the metrics tab, its Lua errors under its own name.
With _DebugLog (`/dl`) the same log lines go to a BattleCry tab there, as
text. `Core\Debug.lua` is the only file that talks to them. How much is sent is
`profile.oapDebug`: `errors`, `normal`, `metrics` (the default) or
`detailed`.

### The Dev Probe

`Modules\DevProbe` is one `--@debug@` block: the packager comments it out of
every release, so only a copy straight from the repository has it. Off until
`/battlecry probe on`. It keeps in `BattleCryDB.namespaces.DevProbe.global`,
and sends to OAP Debug, what the addon may read about the player's casts on
WoW: Forever, where the client hides some values in combat:

- `casts`: each `UNIT_SPELLCAST_SUCCEEDED` / `_FAILED` of the player, with
  the spell ID and name, `idAccess` (`canaccessvalue`), `idMatch` (whether the
  ID can be compared: `ok` or the error), the target's name and creature
  type, and `sinceAction`: ms since the last action button press.
- `actions`: each action button press, through `hooksecurefunc("UseAction")`
  (Blizzard's secure action buttons call that global), with the slot and what
  `GetActionInfo` says is on it.
- `blocked`: each `ADDON_ACTION_BLOCKED` raised against BattleCry.

A hidden value is kept as `"<secret>"`. `/battlecry probe send` makes the
next press send a test emote from inside the hook (`test` on that press:
`sent` or the error); `probe forget` empties the lists, `probe off` stops it.
Each list keeps its last 200.

### Tests and checks

The same setup as Huntsworn: Lua 5.1 with busted and luacov (pinned in
`battlecry-dev-1.rockspec`), StyLua and WoW Lua LS. Once:
`tests\setup-lua.ps1`. Then from the repository root:

- `.lua\bin\lua.exe tests\check.lua` runs lint, then the tests with the
  coverage check.
- `... tests\check.lua test`, `lint`, `format` or `libs` run one part.

Line coverage and type coverage are both held at 100%. The covered test
run takes about seven seconds:

- luacov's line hook runs in C (cluacov) instead of Lua, some eight times
  faster;
- the spec files are split by size over one busted process per processor
  at most, started together, each with its own luacov stats file and JUnit
  report, merged afterwards. `TEST_WORKERS` sets how many (1: one
  process). The slowest file (`options_spec.lua`, about 3.5 s) and starting
  the processes set the floor;
- a partial run (`test --filter=...`) stays one process.

With cluacov, luacov lists a file no test touched under its Windows path
as well; the report merges the two records by name.
`tests\wow.lua` is a simulated client: `NewClient()` loads every file the
.toc names (Ace3 included) into a fresh namespace, with `--@debug@` blocks
commented out unless the client asks for `dev`.
