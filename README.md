# BattleCry

Says a line in chat when you cast a spell: a paladin's Judgement, Divine
Shield, Lay on Hands. Per class a set of lines, with a chance and a cooldown
per spell, so it stays fun instead of spam. Made for WoW: Forever.

Early days: what is here now is the frame (settings, the `/battlecry`
command, the bridge to OAP Debug) and a development probe. The sayings
themselves come next.

## Use

- `/battlecry` lists the commands.

## Development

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
