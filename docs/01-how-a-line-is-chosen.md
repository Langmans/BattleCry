# How a line is chosen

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

## Callouts

- **Always** go out: no chance, no cooldown.
- Only on spells the group needs to know about: a cooldown spent on someone
  (Lay on Hands, Blessing of Protection, Power Infusion), crowd control
  (a trap, Sap, Polymorph, Banish), a stun, a rez, a tank's last resort.

## Roleplay lines

A roleplay line goes out when all of these hold:

- roleplay is on (`/battlecry roleplay`);
- the spell's cooldown and the global cooldown (20 s) have passed;
- the chance hits (low for what you cast all the time);
- you are not resting in a city or inn (can be switched off).

A spell can have both: Blessing of Protection always says "BoP on Bob" in
group chat, and now and then a roleplay line too.

## Staying hidden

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

## Events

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

## Pets

- A trigger marked **cast by your pet** speaks when your pet casts the
  spell, at your pet's target: a succubus's Seduction, a felhunter's Spell
  Lock, a boar's Charge, a cat's Prowl.
- A line can ask for a **kind of pet** out (a row of ticks for hunters and
  warlocks): a succubus line on Health Funnel, an imp line beside it.
- `{pet}` puts the pet's name in a line.

## Dad jokes, Skyrim and other kinds

Some lines are a kind of their own:

- a dad joke: "Ewe look different.";
- a Skyrim reference: "Then you took an arrow to the knee.";
- a comic book hero: "Avengers... assemble.", "Baby knife!";
- Lord of the Rings: "You shall not pass!";
- an old WoW meme: "LEEEROOOY JENKINS!".

A dad joke is followed by the game's `/lol` on the same key press. The
General page switches each kind off as a whole, and a line's box sets its
kind.

## Accents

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

## Variation

The lines go in rounds: each once, in a random order, then a new round in
a new order, never starting with the last one.

The class's set lives in your profile, copied from `Data\<Class>.lua` the
first time; your changes stay there.
