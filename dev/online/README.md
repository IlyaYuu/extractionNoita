# Test stand

Runs the tests in separate copies of the game, over the network or solo.

```bash
bash dev/online/setup.sh                            # once: a clean copy of the game (1.6 GB) in ~/noita_stand; tells you where to put Entangled Worlds
bash dev/online/run.sh t2_coop 100 a                # network: test, seconds, letter of the pair
ROLES="H C D" bash dev/online/run.sh ...            # more players: H is the host, the rest are clients
ADD="" bash dev/online/run.sh ...                   # without extraction_online
ROLES="L G" bash dev/online/run.sh autotest17 60 a  # solo: roles are segments of the test and run at the same time
bash dev/online/qa.sh ...                           # same, but prints only a summary and failures; logs go to ~/noita_stand/qa
```

- Every pair has its own copies of the game and its own proxies (`t<pair>H`, `p<pair>H`...) and talks only over 127.0.0.1. Your real saves are never used: they are copied to `saves_ref_<pair>` before each run and compared at the end, which prints `REAL-SAVES-UNTOUCHED`. Different letters can run at the same time, six copies of the game at most.
- The working folder is `~/noita_stand`, or `STAND=`. A run won't start while your own Noita is open.
- To see that a new test really catches a bug, run it on an older mod: `MOD="$PWD/<folder with the old extraction>"`.
- A test is `lib.lua` + `<test>.lua`. Every player runs it, the role is in `ROLE`. `add( frames, fn )` is for everyone, `on( "C", ... )` for one role, `sync( name )` waits for the partner, `say/heard` pass a value, `check` prints PASS or FAIL, `finish()` ends the test. `TT.god` makes the player immortal, `TT.pos` holds them in place. Window shots are in `shots<pair><role>`, named `<time>_<frame of the last log line>.png`.
- `HUNG-LOAD` means Noita froze while loading. That happens without mods too: run again.
- Access to the logic: `EX.net` (peers, beat, call, plan, world, own), `EX.net_answer( true )`, `EX.launch`, `EX.descend`, `EX.extract`.

| Variable | Meaning |
|---|---|
| `NET="60 15 1"` | simulated internet for two players: one-way delay in ms, jitter in ms, loss in %. Good connection `30 8 0.5`, bad `60 15 1` |
| `RESTART=cont` / `new`, `WHO=C` | the player who logs QUIT closes the game and comes back with role `R`, continuing the run or starting a new one; `contp` and `newp` restart their proxy too |
| `LATE=true` | leave while still at the base (`q_leave`), or abandon a solo raid (`qa_prof.sh`) |
| `LANGX=ru` | language of the game, English by default |
| `GS` | extra text for `proxy.ron` |
| `KEEP` | command to run after the copies are laid out |

| Test | What it checks | Seconds |
|---|---|---|
| t1_baseline | Extraction without the add-on (`ADD=""`): everyone has their own raid | 60 |
| t2_coop | invite, raid, cache, guard, death, second raid, descent | 105 |
| t3_events | declining and catching up, locked cache, wounded, meteorite | 62 |
| t4_boss | arena, damage, reward, depth | 62 |
| t5_depth | health bonus and guard when the owner changes | 75 |
| t6_count, t6_alone | number of enemies compared with solo | 55 |
| t7_ui | network panels in every language (`LANGX=en`, `zh-cn`, `jp`, `ko`; `ROLES=H`) | 60 |
| t8_ping | message round trip | 65 |
| t11_bossparts | which boss parts vanish after it appears (`ROLES=H`) | 40 |
| q_* | independent QA checks. Run `q_leave` with `RESTART=cont WHO=C`; its terrain check uses an artificial pit and rarely fails by chance: run again | 60-110 |

`qa_prof.sh <pair>` runs the three stages of `q_profile` in one copy.
