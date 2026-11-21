# ICU

**For World of Warcraft: Forever only** (Interface 16001). Other clients (Retail, Classic) are not supported.

ICU ("I see you") warns you when enemy players show up:

- a sound by the enemy's level color (grey, green, yellow, orange, red), or a sound of its own when the player or
  their guild is on your blacklist;
- a compact list of nearby enemies: level, class color, blacklist marks, who is targeting you, who went into stealth;
- a sound when an enemy targets you, and when a visible enemy stealths;
- killing blow sounds, one for each kill of a streak (up to 5), and a "Killing Blow!" text.

Everything is set in game with `/icu`. Texts are in English by default; Portuguese (Brazil) can be picked in the
settings window (Language / Idioma), followed by a reload.

## What it can and cannot see

ICU only sees players the game shows you: their nameplate (about 40 yards, on screen), your target, focus or
mouseover. Enemy nameplates must be on. An enemy off screen, or already stealthed when he arrives, is not detected;
no addon can see them.

## Install

Link (or copy) this folder as `Interface/AddOns/ICU` inside the `_forever_` folder of the game:

```sh
ln -s ~/projects/ICU ".../World of Warcraft/_forever_/Interface/AddOns/ICU"
```

## Commands

| Command | What it does |
|---|---|
| `/icu` | Opens or closes the settings window |
| `/icu demo` | Shows (or hides) the list with sample enemies in every state |
| `/icu test <case>` | Plays the sound of a case: `grey`, `green`, `yellow`, `orange`, `red`, `blacklistPlayer`, `blacklistGuild`, `targeting`, `stealth`, `kill1`…`kill5`, `killMulti` |
| `/icu sounds` | Lists the game sounds available on this client |

## The list

- Left click on a row targets that player. During combat, rows keep their order; players who arrive during combat are
  added at the end with a red lock and cannot be clicked until combat ends (the game does not let addons change
  click-to-target buttons in combat).
- Right click on a row, or on an enemy player's portrait, adds or removes the player or their guild from the
  blacklists.
- A struck-out grey row is a player not seen for a while; the list hides itself when empty.
- Settings → List & timers → **Move list** shows sample rows so you can drag the list.

## Your own sounds

1. Copy `.ogg` or `.mp3` files to `Sounds/Custom/` in this folder. That folder is ignored by git.
2. Restart the game: new files are only seen when the game starts.
3. `/icu` → **My sounds**: type the file name and a short name, then **Add**. It plays once to confirm.
4. The short name now shows up in every sound list.

## Tests

The logic that does not touch the game API is tested outside the game, and a smoke test loads the whole addon
against a minimal fake of the API:

```sh
lua5.1 tests/run.lua
lua5.1 tests/smoke.lua
```
