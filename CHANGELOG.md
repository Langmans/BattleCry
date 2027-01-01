# Changelog

## Unreleased

### Classes

- **Paladin**: every trainer and talent spell, Holy Strike (WoW: Forever's
  paladin strike), the mounts and the Hearthstone. Lines per talent tree,
  bubble jokes while Divine Protection or Divine Shield is up, Holy Shock
  for a friend and for an enemy.
- **Hunter**: shots, stings, melee, traps, aspects, the pet's spells and
  the Hearthstone. Feed Pet only while neither Huntsworn's Feed Emotes
  module is on nor FeedPetEmotes is loaded: both have feed emotes of their
  own. Switching Feed Emotes counts at once.
- **Warrior**: stances, charges, strikes, the tank's spells, shouts and
  rage.
- **Priest**: heals, shields and buffs, dispels, Holy and Shadow damage,
  control, and the racial priest spells.
- **Rogue**: strikes, finishers, stealth openers, escapes, cooldowns and
  lockpicking; game emotes on a Sap only at a duel opponent.
- **Mage**: arcane, fire and frost spells, armors, conjured food and water,
  every city's teleport and portal (a portal is a callout).
- **Warlock**: shadow and fire, curses, drains, control, demons, stones and
  the summoning ritual; callouts for a soulstone, a summon, Banish, Fear
  and Enslave.
- **Druid**: heals, gifts, balance spells, forms, bear and cat abilities,
  Prowl (in stealth too, never in PvP), Teleport: Moonglade; callouts for a
  battle rez, Innervate, Tranquility, Hibernate, Roots, Bash and
  Challenging Roar.
- **Shaman**: heals, shocks and lightning, weapon imbues, every totem (with
  lines of its element: earth, fire, water, air), Ghost Wolf and Astral
  Recall; callouts for a rez, Mana Tide and Tremor Totem.
- **WoW: Forever's own spells** for every class up to level 30 (Seal of
  Fury, Victory Rush, Summon Hawk, Venom, Penance, Riptide, Arcane Blast,
  Bane of Havoc, Wild Growth and more), its names (Salvation, the
  warlock's banes, Subjugate Demon), and its racial priest spells per race.
  Spells Forever dropped are left out.
- **Dad jokes** for every class, the signature spells first (Divine
  Shield, Polymorph, Vanish...), each followed by `/lol`; **Skyrim
  references** (an arrow to the knee, Fus Ro Dah, the sweetroll), **comic
  book heroes** (Avengers assemble, I am Groot, Baby knife), **Lord of the
  Rings** (You shall not pass, Fly you fools) and **old WoW memes** (Leeroy
  Jenkins, Many whelps). The General page switches each kind off.
- **Pets**: the warlock's demons and the hunter's pet families speak on
  their own spells (Seduction, Lash of Pain, Spell Lock, Consume Shadows, a
  boar's Charge, Prowl, Furious Howl, Screech...), and some lines name the
  pet or ask for a kind of pet.
- **Every race**: its active racials as WoW: Forever has them (Will to
  Survive, Stoneform, Shadowmeld, Elune's Light, Eureka!, Blood Fury,
  Shatter Curse, War Stomp, Berserking, Rapid Regeneration, Will of the
  Forsaken, Cannibalize, and the Skyborne's), and Hearthstone lines per race
  beside the class's own. The tauren's Plainsrunning speaks at full speed
  (/train).
- Callouts only where the group needs to know: a cooldown spent on someone,
  crowd control, a rez, a tank's last resort.

### Sayings

- A line in chat when you cast a spell: roleplay lines (say, yell, emote,
  or a game emote such as /charge, /openfire, /roar) with a chance and
  cooldowns, and callouts to your group's chat, which always go out.
- Callouts to smart, party, raid or instance chat; smart puts the group
  finder's group first.
- A line fits by place (solo, group, instance) and conditions: talent tree,
  known spell, group role (without one from the group: tank from a tank
  aura, else the role your talent tree means, solo too), cast on yourself,
  someone else, a friend, an enemy or your duel opponent, a buff as the cast
  starts.
- Placeholders:
  - `{target}`: whom the spell went to;
  - `{mytarget}`: your own target (a mouseover cast goes elsewhere);
  - `{pet}`, `{zone}`, `{class}`, `{race}`, `{level}`;
  - `{faction}`: For the Horde, or the Alliance;
  - pronouns: `{their}`, `{them}`, `{they}`, `{themself}` for you, and
    `{targettheir}` and so on for the target: his or her by their sex. The
    class lines' emotes use them. Your character's pronouns can be chosen
    on the General page (he, she or they), per character.
- A said or yelled line's accent leaves placeholders alone.
- Triggers on events instead of casts, with lines for every class: Level
  up, Death, Back to life (thanking whoever rezzed you), Duel won, Duel
  lost and Killing blow.
- A trigger can speak on a spell your pet casts, and a line can ask for a
  kind of pet (a succubus, an imp, a cat...).
- A hybrid talent tree (Discipline, Feral) takes its role from the spell:
  healer on a heal unless it goes to an enemy, else damage; a bear tanks.
- A trigger can speak on a buff's stacks instead of a cast: once when your
  buff of that name reaches them, again after they dropped.
- Said and yelled lines speak with your race's accent: a troll's "da" and
  ", mon", a dwarf's "ye" and "aye", an orc's "Zug zug.", a tauren's
  ancestors. It can be switched off on the General page.
- The lines of a spell go in rounds: each once, in a random order, then a
  new round in a new order.
- One global cooldown for roleplay lines, quiet while resting, and
  `/battlecry roleplay off` for callouts only.
- No roleplay line where it would give you away: in stealth, in a
  battleground or arena, or at another player you can attack (a duel, world
  PvP). Callouts to the group still go out, and so does a line marked "Also
  when hidden": the rogue's Sap emotes at a duel opponent.
- A spell with a cast time speaks two seconds before its end, so the line
  goes out on a key press while you still cast (a Hearthstone's before the
  teleport); a cast stopped before then says nothing.
- The talent tree per spec of a dual spec: automatic (the game's chosen
  spec, a tree's own spell, the group role, then the points), most points,
  or a tree you fix. Points are read from WoW: Forever's talent tree.

### Options

- A window of its own (`/battlecry options` or `config`), resizable, with
  tabs General, Triggers, Export / Import and Profiles; the same pages in the game's
  settings, AddOns tab.
- General: roleplay lines, quiet while resting, the global cooldown, the
  talent tree per spec, the minimap button and OAP Debug.
- Triggers: a filter over the spell list, and Add a spell, which suggests
  spells as you type and takes a dragged spell or item or a shift-clicked
  link. Per spell its switch, chance, cooldown and lines; each line folds to
  a summary in its chat's colour with icons for its conditions, and its
  tooltip lists its settings.
- Quiet spells: a table of the spells that say nothing now, each with its
  callout and why: switched off, or another addon speaks for it, with the
  setting of that addon that decides it.
- Export / Import: one spell or every spell of your class as a string to
  share; an import adds new spells, and gives a spell you have its new
  lines or replaces it, as you choose. A string for another class is
  refused.

### Commands

- `/battlecry list`, `test <spell>`, `reset`, `roleplay on | off`,
  `tree auto | points | <tree>`, `options` (or `config`).

### Translations

- Every text in the options and in chat can be translated on CurseForge;
  until a language has its translation, it shows English.

### Integrations

- A minimap button and a data broker launcher: click for the options,
  right-click to switch the roleplay lines.
- OAP Debug: log lines, counts and Lua errors under BattleCry's own name.
- _DebugLog: the same log lines in a tab under `/dl`.
- VersionCheck-1.0, when installed: you hear once when a guildmate runs a
  newer BattleCry.
- MessageQueue, when installed, does the waiting for the next key press.
- SmartRes2 and Lightwork: a rez stays quiet while one of them announces
  it, next to SmartRes2 a soulstone too. Lightwork counts while its "Say in the group's chat whom you
  resurrect" is on, for Resurrection, Redemption, Ancestral Spirit and
  Revive; not for a rez in a fight, which Lightwork does not announce.
- ElvUI WindTools: Ritual of Summoning, Ritual of Souls and a mage's
  portals stay quiet while WindTools announces them to your group.
