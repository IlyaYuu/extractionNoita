# Extraction: a Noita mod

**Extraction turns [Noita](https://noitagame.com/) into an extraction shooter.** Gear up at your base, raid a zone for spells, and get out alive. If you die, you lose what you took with you.

![The base: workbench, stash, spell cauldron, trader, order board and raid portal](docs/base.png)

> [!NOTE]
> **This mod was made entirely by AI.** AI wrote all the code, drew the art, and wrote the translations, the tests and this README. A human came up with the idea, chose the direction and playtested it.

## How a raid works

1. **Prepare.** Pick wands, spells and potions from your stash. Anything you leave at the base is safe.
2. **Raid.** Choose a zone and search it for caches and the guarded vault. Most wands you find turn into loose spells, so spells are the main loot.
3. **Watch the clock.** After about 5 minutes the alarm starts and enemies come in waves. After about 10 minutes a hunter comes for you.
4. **Extract.** Reach an exit and hold out by the portal for 25 seconds. You can also descend deeper for better loot and harder enemies.
5. **Spend.** Sell loot, upgrade wands, build up the hideout and go again.

![Holding out at the exit portal during a raid](docs/extraction.png)

**If you die**, the run ends and your gear stays in a grave in that zone. You can go back for it, but dying again normally erases it. The item in your pocket, your stash and the gold at the base are safe. An insured wand comes back without its spells. Start a new game in the Extraction mode to return to your base.

## What's in the mod

- **6 zones**, from the Mines to a boss arena, with up to 5 depth levels
- **Raid conditions** such as Darkness, Horde and Gold vein: more risk, better rewards
- **Raid events:** a wandering trader, a wounded survivor to carry out, meteorites and locked caches
- **A workshop** to upgrade wands, save wand blueprints and merge three spells into one of a higher level
- **A hideout** with 6 buildings: alchemy laboratory, key forge, scriptorium, scout post, mine and portal anchor
- **Temporary perks** that last 3 raids, including 8 made for this mod
- **Quest chains** from 4 characters, plus random orders and a spell collection
- **Co-op** through a separate add-on
- **11 languages:** English, Russian, German, French, Spanish, Italian, Portuguese, Polish, Chinese, Japanese and Korean

![The hideout: scout post, scriptorium, key forge and alchemy laboratory](docs/hideout.png)

| Gear and stash | Choosing a raid |
|---|---|
| ![Gear screen with wands, spells and stash](docs/gear.png) | ![Raid screen with zones, depth and conditions](docs/raid_select.png) |

## Install

1. On this page, click **Code → Download ZIP** and unpack it.
2. Close Noita. Back up your saves: copy the folder `%USERPROFILE%\AppData\LocalLow\Nolla_Games_Noita` somewhere safe.
3. Copy the folder `src/extraction` into Noita's `mods` folder, usually `C:\Program Files (x86)\Steam\steamapps\common\Noita\mods`. Don't rename it.
4. Start Noita, open **Mods** and enable **Extraction**.
5. Start a **New Game** and choose the **Extraction** mode. This replaces the current run in that save slot.

To update, delete the old `mods/extraction` folder and copy the new one. Your stash and progress are stored separately, so they stay.

## Controls

| Key | Action |
|---|---|
| `B` | Open the base menu |
| `E` | Use what you're standing next to, or close a menu |
| `G` | Open the pocket (one item that survives death) |
| `1`–`7` | Switch menu sections |
| Left mouse | Drag items |
| Right mouse | Quick move |
| `Shift` | Move the whole stack |

You can change the language with the button at the bottom of the base menu.

## Co-op (experimental)

Every player needs the same version of:

- `src/extraction`
- `src_online/extraction_online`
- [Quant's Entangled Worlds](https://github.com/IntQuant/noita_entangled_worlds/releases) (tested with 1.6.8)

To play:

1. Copy both Extraction folders into `mods`.
2. Everyone starts the Entangled Worlds proxy. The host creates a lobby and shares the code.
3. Enable all three mods. Entangled Worlds needs unsafe mods to be allowed.
4. Everyone starts a new game in the Extraction mode.

You share the world and its caches, but each player has their own gold, stash, quests and hideout. Co-op progress is separate from solo: it starts as a copy, and your solo progress isn't changed.

**So far co-op has mostly been tested with two copies of the game on one PC**, with simulated lag. Play over the internet between two PCs and through Steam lobbies hasn't been tested. There is a [detailed co-op guide in Russian](ONLINE.md).

## For developers

| Folder | What's inside |
|---|---|
| `src/extraction` | The mod itself. Balance settings are in [`files/config.lua`](src/extraction/files/config.lua) |
| `src_online/extraction_online` | The co-op add-on. It patches the main mod in memory and changes no files |
| `dev` | Automated tests, art generators and a translation checker. Start with [`dev/TESTING.md`](dev/TESTING.md) |

Code comments and some of the developer notes are in Russian. Russian text is also the key for every translation. After changing any text, run `perl dev/lang/keys.pl check`.

Found a bug? [Open an issue](https://github.com/IlyaYuu/extractionNoita/issues) and say what you were doing and which other mods were on.

## License

[MIT](LICENSE): you can use, change and share this mod, as long as you keep the license text.

This is an unofficial fan mod. Noita belongs to Nolla Games and isn't covered by this license. You need your own copy of the game.
