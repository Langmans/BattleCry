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

![The options, Quiet spells tab: a warlock's table with a spell that is
switched off, a summoning ritual that WindTools announces and a soulstone
that SmartRes2 announces](docs/images/options-quiet.svg)

*Simulated screenshots, drawn after the real ones.*

## Use

- Cast a spell and BattleCry may say a line. The paladin's set covers every
  trainer and talent spell as Classic has them, the mounts and your
  Hearthstone; the hunter's likewise, except Auto Shot and tracking. The
  line goes out on your next key press or click: both clients only let an
  addon chat then. An instant spell speaks as it goes through; a spell with a cast
  time two seconds before its end, so a key press while you still cast sends
  it (a Hearthstone's line comes before the teleport). A cast you stop before
  then says nothing; one of two seconds or less speaks as it starts.
- Another addon that already speaks for a spell goes first, and BattleCry
  stays quiet on it. A change in that addon's settings counts at once:
  - a rez or a soulstone, while SmartRes2's rez message is not None;
  - Resurrection, Redemption, Ancestral Spirit and Revive, while
    Lightwork's "Say in the group's chat whom you resurrect" is on;
  - Feed Pet, while Huntsworn's Feed Emotes is on or FeedPetEmotes is
    loaded;
  - Ritual of Summoning, Ritual of Souls and a mage's portals, while ElvUI
    WindTools announces them.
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
  - **Quiet spells**: a table of the spells of your set that say nothing
    now, each with its callout and why: you switched it off, or another
    addon speaks for it. Click a header to sort;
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

## Read more

- [How a line is chosen](docs/01-how-a-line-is-chosen.md): triggers and stacks, callouts and roleplay lines, staying
  hidden, events, pets, the other kinds, accents.
- [Development](docs/02-development.md): adding a class, translations, tests.

## License

MIT. The libraries it brings keep [their own](https://github.com/Langmans/BattleCry/blob/main/Licenses/README.md).
