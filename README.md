<h1 align="center">Extraction</h1>

<p align="center"><b>An extraction shooter mode for <a href="https://noitagame.com/">Noita</a>.</b><br>
Gear up, drop in, grab every spell you can carry, and get out before the hunter finds you.</p>

![Your base, with the raid portal on the right](docs/base.png)

> [!NOTE]
> **This mod is 100% AI-made.** All of the code was made by AI.

## What is this?

Extraction swaps Noita's one long descent for short, high-stakes raids. You start in a safe underground base, choose what to bring, and step through a portal. Whatever you carry out is yours to keep. Die down there, and your gear stays behind.

Intact wands are rare. Most of them break apart into loose spells, so you'll be hunting for spells and building your own wands back at base.

## The raid

- **Loot.** Search for hidden caches, crack locked ones with keys, and take down the guard to open the vault.
- **Don't hang around.** The alarm goes off after about five minutes and enemies start coming in waves. At around ten, a hunter joins them.
- **Get out.** Find an exit portal and survive next to it for 25 seconds while enemies close in.
- **Or push your luck.** Instead of leaving, take the portal deeper for better loot and tougher fights.

![Holding the exit while the timer runs down](docs/extraction.png)

### When you die

Your run ends, and your gear is left in a grave in the zone where you fell. Start a new game in Extraction mode and you can go back for it, but die again first and it's usually gone for good.

You never lose your stash, the gold at your base, or the one item in your pocket. You can also insure a wand before a raid: the wand comes home without you, but its spells don't.

## Features

- **Six zones**, from the Mines to a custom boss arena. Beat a zone's guard and make it out to unlock the next one.
- **Depth levels** that raise both the danger and the rewards, up to depth 5. Beat the boss to unlock the next one.
- **Zone conditions** that change the rules, like *Darkness* (you can barely see, but there are twice as many spells).
- **Random encounters:** a wandering trader, falling meteorites, or a wounded survivor you can carry to safety.
- **A workshop** for upgrading wands, saving builds as blueprints, and merging spare spells into better ones.
- **A hideout to build up**, with an alchemy lab, key forge, scriptorium, scout post, mine and portal anchor.
- **Temporary perks** that last three raids, including eight new ones.
- **Quest lines** from four characters, plus random orders and a spell collection to fill.
- **Co-op** through an optional add-on.
- **11 languages:** English, Russian, German, French, Spanish, Italian, Portuguese, Polish, Chinese, Japanese and Korean.

![Part of the hideout](docs/hideout.png)

| Your gear and stash | Picking a raid |
|:---:|:---:|
| ![Gear screen](docs/gear.png) | ![Raid screen](docs/raid_select.png) |

## Installation

**The easy way (solo only):** subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865948722), then turn on **Extraction** in Noita's **Mods** menu and start a **New Game** in Extraction mode. Read the save warning below first.

**By hand (needed for co-op):**

1. Click the green **Code** button at the top of this page, choose **Download ZIP**, and unzip it.
2. Copy the `extraction` folder from `src` into your Noita `mods` folder. On Steam, that's usually:
   ```
   C:\Program Files (x86)\Steam\steamapps\common\Noita\mods
   ```
3. Launch Noita, open **Mods**, and turn on **Extraction**.
4. Start a **New Game** and pick **Extraction**.

> [!WARNING]
> Starting a new game replaces the run in your current save slot. Back up your saves first by copying this folder somewhere safe: `%USERPROFILE%\AppData\LocalLow\Nolla_Games_Noita`

**Updating:** Workshop mods update on their own. If you installed by hand, delete the old `extraction` folder from `mods` and copy in the new one. Your progress is saved separately, so you won't lose it.

## Controls

| Input | What it does |
|:---:|---|
| `B` | Open the base menu |
| `E` | Interact, or close the menu |
| `G` | Open your pocket |
| `1` to `7` | Switch tabs in the base menu |
| Drag | Move items around |
| Right-click | Quick move |
| `Shift` + click | Move a whole stack |

## Co-op

> [!IMPORTANT]
> Co-op is experimental. It has mostly been tested with two copies of the game on a single PC and simulated lag. It hasn't been tried between two separate PCs or through Steam lobbies yet, and three-player games have had very little testing.

Co-op runs on [Quant's Entangled Worlds](https://github.com/IntQuant/noita_entangled_worlds/releases) (tested with version 1.6.8). Everyone needs Entangled Worlds and the same version of this mod.

1. Copy `src/extraction` **and** `src_online/extraction_online` into your `mods` folder.
2. Start the Entangled Worlds app. The host creates a lobby with **Local health** selected and shares the code with everyone else.
3. In Noita's **Mods** menu, turn on **Extraction**, **Extraction Online** and **Quant's Entangled Worlds**. You'll need to allow unsafe mods.
4. Put the wands and potions you're holding into your stash, then everyone starts a new game in Extraction mode. A new game doesn't keep what's in your hands.

**Good to know:**

- Anyone can start a raid. The others get an invite: `Y` to join, `N` to stay behind. If you stay, you get one chance to catch up through the portal.
- The world, exits and caches are shared, so you decide who takes what. Gold and keys are picked up separately by each player.
- Everyone has their own stash, perks, quests and hideout.
- If you die, you go back to base and sit out the rest of that raid. The run continues for everyone else.
- Going deeper takes the whole team: everyone has to be at the portal and agree.
- Co-op has its own save, which starts as a copy of your solo progress. Your solo save is never touched.

## FAQ

**Can I play without the co-op add-on?**
Yes. `extraction` is the complete solo mod and doesn't need anything else.

**Can I start over?**
Yes. Open the base menu, go to **Growth → Permanent upgrades**, and choose **Start everything over**. Your old progress is set aside, and you can bring it back from the same place.

**Does it work with other mods?**
In solo, it has been tested with Goki's Things and Get a perk. Perks from Goki's Things can even show up for sale. Mods that let you edit wands anywhere won't do that here, because wand building is limited to the base. Other mods haven't been tested in co-op.

**How do I change the language?**
The mod follows your game's language. To pick another, click the language code at the bottom of the base menu.

## Contributing

Bug reports and pull requests are welcome. If something breaks, [open an issue](https://github.com/IlyaYuu/extractionNoita/issues) and include what you were doing and which other mods you had on.

| Path | What's there |
|---|---|
| [`src/extraction`](src/extraction) | The mod. All the balance numbers are in [`files/config.lua`](src/extraction/files/config.lua) |
| [`src_online/extraction_online`](src_online/extraction_online) | The co-op add-on |
| [`dev`](dev) | Tests, art generators and translation tools. Start with [`TESTING.md`](dev/TESTING.md) |

## License

**Do whatever you want with this mod.** Use it, change it, share it, build your own version. No permission or credit needed ([0BSD](LICENSE)).

This is an unofficial fan project and isn't affiliated with Nolla Games. Noita itself isn't covered by this license, and Nolla Games' modding agreement still applies: for example, Noita mods can't be sold without their permission.
