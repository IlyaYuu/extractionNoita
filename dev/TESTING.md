# Testing Extraction

Paths like `dev/...` are relative to the `Extraction` folder.

Runner for every test: `dev/online/run.sh` (see `dev/online/README.md`), segments are given as `ROLES="D H"`. Item loss (disabled mod, floor of the base, pocket, insurance, grave, death): `dev/autotest17.lua`, segments L and G; it fails on the version of 2026-12-26.

Arrival, waves and the end of the boss fight: `dev/autotest18.lua`. Segments A (very fast click), B, C (button held): controls and health after launch, descent and extraction; S1-S5: dangers at the landing point of each zone; W1-W5: distance and number of wave enemies; X: no enemies after the boss. `BiomeMapLoad_KeepPlayer` makes a NEW player entity from a copy taken at the moment of the call and removes the old one on the next frame: anything set on the old entity after the call is lost.

Test the mod only in a copy of the game started with `-always_store_userdata_in_workdir -gamemode 0`. Never pick a game mode through the in-game New Game menu there: Noita relaunches itself WITHOUT that flag and uses the real save slot 0.

**Why:** on 2026-12-22 this happened and 4 map chunks of the user's own run were re-saved. Computer-use `open_application` on the exe drops the flag too.
**How to apply:** back up `LocalLow\Nolla_Games_Noita` first; drive tests with the Lua autopilot (`dev/autotest*.lua`) instead of menus. The user plays with Get a perk, gkbrkn_noita and edit_wands_always enabled. Dev exe asserts on SetWorldSeed mid-run; noita.exe does not.

Test-copy config (`save_shared/config.xml`) needs `mods_sandbox_enabled="0"` or the autopilot silently never starts. Test perk code together with the user's gkbrkn_noita: it overrides `perk_pickup` and drops its 6th argument, so the mod applies perks itself.

Autopilot pitfalls: `logger.txt` is cut off when the game is killed, so Lua errors go missing. Wrap the mod's OnWorldPostUpdate/OnPlayerDied in pcall in the test copy and close the window normally. Teleporting straight into ungenerated chunks can kill the player with a map explosion; approach from ~330 px first. The player's inventory is already partly emptied inside OnPlayerDied.

UI clicks: keys and wheel sent with PostMessage always reach a test window, but posted mouse moves only stick while the real cursor is inside that window (otherwise SDL resets the position). So `dev/autotest9.lua` simulates the mouse in Lua by wrapping `UI.hit` and the `Input*` functions; segments C, D, E print PASS/FAIL per button. Do not move the user's real cursor. In PowerShell helpers never name a function like an alias (`Mv` ran Move-Item).

Input lock: gkbrkn_noita re-enables ControlsComponent every frame in its OnWorldPreUpdate, so test any "disable controls" code with it on.

Drag-and-drop tests: `dev/autotest9.lua` (segments C, D, E, screenshots in A and M). Check `tasklist` for noita.exe first: the user may be playing, then neither test nor install. The engine restores `inventory_slot` of wands and potions in hand per entity, so reordering them means recreating the entities.

Perk regression: `dev/autotest11.lua` segment M applies and strips every perk with the user's mods and diffs the player. `edit_wands_always` was disabled in the user's mod_config on 2026-12-23 at their request (they want wand editing only at the base); Get a perk and gkbrkn_noita stay on.

Base look: `dev/autotest12.lua` (segments N new game, R raid and back, O old base upgraded in place, M user's save and mods); art generators are in `dev/base_art/`. A SpriteComponent's non-zero offset_x/offset_y REPLACES the sprite xml's own offset, it is not added.

Descent, quests, hideout: `dev/autotest13.lua` (segments D, H, Q, W, X death on level 2; M and MD with the user's save and mods). Up to 6 game copies at once hold 60 FPS on this PC. A test expectation tied to tab numbers or the LOOK value must be updated when tabs or the base picture change.
Alchemy uses only vanilla liquids on purpose: the author of Chemical Curiosities (mod id Hydroxide) forbids using its content with AI, so do not copy its materials or recipes; the tank accepts any liquid, so the mod works by itself if the user subscribes.

Languages: the English strings in the code are the keys, `files/lang/<code>.lua` holds the other 10 languages, `files/lang/list.lua` lists them, `files/lang.lua` has `TR`, `TF( "Depth {1}", n )` and `EX.plural( n, "key|keys" )`. A dictionary writes word forms through `|`, `#` marks the place of the number when it does not come first. Never glue text with `..`, use `TF`. After adding or changing a string run `perl dev/lang/keys.pl`: it lists strings without translations, translations without strings and broken placeholders; short one-word strings it cannot tell from identifiers, so add those by hand. If one English word needs two different translations, make the English texts differ. `dev/autotest16.lua` (segment = any letter + language code, the game language comes from `language=` in the copy's `config.xml`: en, ru, de, fr-fr, es-es, it, pt-br, pl, zh-cn, jp, ko) opens every page, hovers everything and logs LEAK (untranslated), OVERLAP, OUT, CUT. The other tests compare English text, so they run with the game in English. The pixel font has no `ò` and no typographic quotes or dashes. The mod follows the game language.

Online: `src/extraction` is the solo mod and stays frozen (the user asked for that on 2026-12-26; git tag `solo-2026-12-26`; since then only bug fixes). Everything for co-op is in `src_online/extraction_online`, which patches Extraction in memory only when Quant's Entangled Worlds is enabled. If a patched line in `src/extraction` changes, `init.lua` of the add-on finds nothing to patch and prints a warning instead of half-working. Two-player stand and scenarios: `dev/online/README.md`.

Entangled Worlds facts that cost time: it caches the components of an entity when it starts tracking it, so marks added later may never travel; change a new enemy in `on_new_entity`, before tracking. When ownership moves, the enemy is recreated and loses what we added; the only stable id is the `ew_gid_lid` value. `proxy_send( "reset_world" )` clears terrain, stored entities and one-time spawn flags on that player's proxy. Entangled Worlds itself spawns about 25% more enemies than the solo game on the same seed, also with one player. Never judge network behaviour on localhost alone, use `NET="60 15 1"`.
