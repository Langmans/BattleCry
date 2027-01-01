# Development

## Two namespaces

- **Public**: the addon object, `LibStub("AceAddon-3.0"):GetAddon("BattleCry")`
  for other addons, `ns.BC` inside: settings, modules, the enums
  (`channels`, `callouts`, `places`, `roles`, `castOn`) and `classDefaults`.
- **Private**: `ns`, the table the client hands only to BattleCry's own files
  (`local _, ns = ...`). It holds `ns.BC` and what only those files share.
  Nothing on the addon object leads back to it.

## Adding a class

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

The data says nothing of other addons. Which of them already speaks for a
spell is known in `Modules\Sayings\Speakers.lua`, one adapter of
[LibAskAround-1.0](https://github.com/Langmans/LibAskAround-1.0) per addon.
At every cast each is asked `SpeaksFor(source, spellID)`, where `source` is
what its `Get` gave. Its answer is why BattleCry stays quiet, a sentence
from `Locales\enUS.lua` that the options' Quiet spells tab shows
(`Quiet.lua`); `nil` is no answer.

| Adapter | Speaks for | While |
|---|---|---|
| SmartRes2 | the rezzes and soulstones its LibResInfo-2.0 knows, so not Forever's Revive | its Chat module is on and `singleResOutput` is not `NONE` |
| Lightwork | the rezzes out of a fight | its Rescues module is on with `announce` |
| Huntsworn | Feed Pet | its FeedEmotes module is on |
| FeedPetEmotes | Feed Pet | it is loaded |
| WindTools | Ritual of Summoning, Ritual of Souls, the mage's portals | its utility announcement for the spell is on and has a channel where you are |

For another addon, add an adapter there and a case to
`tests/speakers_spec.lua`. An adapter for an Ace3 addon's module takes its
`Get` from `ModuleOf(addon, module)`.

Every trigger needs at least three roleplay lines, a spell's name must be
the client's, and a game emote's token must be one the client has (specs
check all three); give callouts only to spells the group needs to know
about.

## Translations

`Locales\enUS.lua` holds every string the player reads, each with a comment
for translators saying where it shows and what its placeholders hold. It is
also the fallback for every other client language.

Each other language has its own file (`Locales\deDE.lua` and the others).
Each one is only an `@localization` tag. When the addon is packaged,
CurseForge fills it in from BattleCry's localization page there. A string
nobody has translated yet stays English. The class's roleplay lines are not
translated: players change them, or import someone else's.

## OAP Debug and _DebugLog

With [OAP Debug](https://www.curseforge.com/wow/addons/oap-debug) installed
(`/oapd`), BattleCry registers with it: its log lines go to the log tab,
its counts to the metrics tab, its Lua errors under its own name.
With _DebugLog (`/dl`) the same log lines go to a BattleCry tab there, as
text. `Core\Debug.lua` is the only file that talks to them. How much is sent is
`profile.oapDebug`: `errors`, `normal`, `metrics` (the default) or
`detailed`.

## The Dev Probe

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

## Tests and checks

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
