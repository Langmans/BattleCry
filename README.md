# BattleCry

Says a line in chat when you cast a spell: a paladin's Judgement, Divine
Shield, Lay on Hands; a hunter's Freezing Trap, Feign Death, Revive Pet.
Per class a set of lines, with a chance and a cooldown per spell, so it
stays fun instead of spam. Made for WoW: Forever.

Early days: the paladin, hunter, warrior, priest and rogue have their sets,
and the options page changes every spell and line. Export/import comes
next.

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
  Pet speaks only while neither Kennel nor FeedPetEmotes, which have feed
  emotes of their own, is loaded. The line
  goes out on your next key press or click: WoW: Forever only lets an addon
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

## How a line is chosen

Each spell is a **trigger** with its own chance, cooldown and lines; every
rank of the spell counts. Each **line** has:

- a **channel**: say, yell, emote or a **game emote** for roleplay (a game
  emote's text is its command, such as `/charge` or `/openfire`, which the
  game then does with its own text, animation and sound); smart, party, raid or
  instance for a callout. **Smart** picks the chat: instance chat in a group
  the group finder made (everyone you fight beside, also when you are in a
  group with a friend elsewhere), else raid, else party. **Party**, **raid**
  and **instance** go only to that chat, and the line only fits where it is
  there; instance only on a client with group finder groups;
- **where** it may go out: solo, in a group, in an instance;
- optional **conditions**: the talent tree (as `/battlecry tree` decides it),
  a spell you
  know, your role (the group's; without one, tank while Bear Form,
  Righteous Fury, Defensive Stance or another tank aura is on, solo too),
  whether the cast went on
  yourself or someone else, or a buff on you as the cast starts (a bubble
  still counts when it runs out during a Hearthstone's ten second cast). Within one kind any value will do; every kind
  named must hold;
- `{faction}` for your faction, Horde or Alliance;
- `{target}` for the name of whom the spell went to. Without a target (or
  one the client hides in combat) only lines without `{target}` fit.

Callouts are only on spells the group needs to know about: Lay on Hands,
Blessing of Protection, Freedom, Sacrifice, Divine Intervention, a stun or
Repentance, a rez. When
you cast one, a fitting **callout** goes out, always: no chance, no
cooldown. A **roleplay** line goes out when roleplay is on, the trigger's
cooldown and the global cooldown (20 s, for every trigger) have passed, the
chance hits, and you are not resting in a city or inn (that can be switched
off). A roleplay line never goes out where others around could see or hear
where you are: in stealth (Shadowmeld and Prowl too, any class), in a
battleground or an arena, or when the spell went to another player you can
attack (a duel, world PvP). Callouts still do: only your group reads them.
A line marked "Also when hidden" goes out even then: one meant for your
opponent, as the rogue's game emotes on a Sap (/bonk, /yawn, /poke,
/violin, /laugh and more), which go only at your duel opponent: in a duel
they know who you are anyway. A spell can have both: in a group, Blessing of Protection always says
"BoP on Bob" in group chat, and now and then a roleplay line too. What a
paladin casts all the time (heals, seals, blessings) has a low chance. The
lines go in rounds: each fitting line once, in a random order, then a new
round in a new order, which never starts with the line that went out last.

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

-- Talent trees in the client's order, by lower-case English name; for the
-- automatic tree, the spells only one tree gives and the tree a role means.
BC.classTrees.WARRIOR = { arms = 1, fury = 2, protection = 3 }
BC.classSpecTrees.WARRIOR = { [71] = 1, [72] = 2, [73] = 3 } -- the game's specialization IDs
BC.classTreeSpells.WARRIOR = { [1] = { 12294 }, [2] = { 23881 }, [3] = { 23922 } }
BC.classTreeRoles.WARRIOR = { [BC.roles.tank] = 3, [BC.roles.damager] = 1 }

BC.classDefaults.WARRIOR = {
    triggers = {
        D.Trigger(100, "Charge", D.SOMETIMES, D.SOMETIMES_CD, {
            D.Line("Charge!", C.yell, D.SOLO),
            D.Line("Here I come, {target}!", C.say, D.ROLEPLAY, D.OTHER),
            D.Line("lowers their shoulder and runs at {target}.", C.emote, D.ROLEPLAY),
        }),
    },
}
```

`ns.data` also has the places (`ROLEPLAY`, `SOLO`, `CALLOUT`), the chance
tiers (`OFTEN`, `SOMETIMES`, `SELDOM`, each with its `_CD`) and the
conditions `OTHER` and `SELF`. Every trigger needs at least three roleplay
lines (a spec checks it); give callouts only to spells the group needs to
know about.

### OAP Debug

With [OAP Debug](https://www.curseforge.com/wow/addons/oap-debug) installed
(`/oapd`), BattleCry registers with it: its log lines go to the log tab,
its counts to the metrics tab, its Lua errors under its own name.
`Core\Debug.lua` is the only file that talks to it. How much is sent is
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

The same setup as Kennel: Lua 5.1 with busted and luacov (pinned in
`battlecry-dev-1.rockspec`), StyLua and WoW Lua LS. Once:
`tests\setup-lua.ps1`. Then from the repository root:

- `.lua\bin\lua.exe tests\check.lua` runs lint, then the tests with the
  coverage check.
- `... tests\check.lua test`, `lint`, `format` or `libs` run one part.

Line coverage and type coverage are both held at 100%.
`tests\wow.lua` is a simulated client: `NewClient()` loads every file the
.toc names (Ace3 included) into a fresh namespace, with `--@debug@` blocks
commented out unless the client asks for `dev`.
