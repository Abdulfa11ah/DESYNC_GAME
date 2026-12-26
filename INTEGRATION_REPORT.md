# DESYNC | Local integration report

**2026-12-26 · Godot 4.7.2.stable.official.ed1daf0bf · Linux x86-64 · Compatibility · 60 Hz physics**

## Echoing Depths integration · 2026-12-26

**Current build** · [DESYNC-integrated-web.zip](build/DESYNC-integrated-web.zip) · 10,501,444 bytes · SHA-256 `aebba1e7ccbb2f58e586bc3571cc702aee429fd38d92b41294628b9ac8e17683`. All four contributed regions are now linked from Camp, alongside the original three crystal routes. The public upload and live itch.io embed have not been attempted.

- [Original delivery](incoming/depths_section.zip) · SHA-256 `080be14eb406267b777a82f41f6ff3032996f2d2fa9181ce778b074842bbbc90`. The standalone project has 25 files. Checked paths, duplicates, types, size, encryption, CRC and original bytes. Read the handoffs and inspected the code before starting it in an isolated directory. The team listed it as previously unrun. No incoming UID sidecars. Retained all seven ZIPs, including older deliveries.
- [Verified backup](backups/before-depths-20261226T180649Z.zip) · 1,972 files · SHA-256 `147f48d380f877f3a5dd65a4e88ae35774913ccc51f201cac9e45bdf3f64acf3`. The project, scripts, docs, archives and existing outputs were saved and verified before edits. The integration was staged outside the active project. Only reviewed differences were copied back after checking the source baseline. The [previous build](build/export.fPiS9OEj/previous.zip) remains available separately.

### Map and decisions

Walk left to the fire in Camp and press E at Echoing Depths. Press F or Q to reveal the path. Cross the fragile stone quickly. Run over the cracked tile and wait beyond it to trap the pursuer. In the bell room listen with E, start an answer with E, ring the bells in device order and submit at Answer. The original handoff order is 3,1,4,2. The lamps are intentionally wrong. Avoid the Silent Choir's strike, wave, double strike or lane sweep. Pulse during recovery and use J or K facing the open target. Jump for the upper bell. After the third break the Sound bonus is awarded once. E at the right exit returns to Camp. The left valve also connects both ends of the Clockwork drain. F3 then B travels in the current debug run. F3 then C toggles a separate arena preview.

- Kept the authored A and B layout and moved the local origin to (384,208). Added the world bounds, regular gates, safe spawn markers, common fall zone and player. The B scene is mounted once in the editor. Mapped host calls to PlayArea signals and RunState. No devkit player, host, new HUD, separate input polling, test rigs or second game loop. R, pits and lethal hits reload the checkpoint. The discardable host had five HP. The integrated game follows the existing encounter policy of one hit per attempt and movement-only dash. Solved facts persist for the run. The three Core keys remain unchanged.
- Kept the hidden stones solid until collapse, prevented overlap on restoration, and matched landing and attack tests to Runner's feet origin. Replaced layer 3 (already Bridge) with 17 for 30×30 Choir targets. Melee and projectiles are local to this arena. Lengthened sweep warning from 1.4 to 1.9 seconds for the 145 px/s Runner crossing a 232 px lane. Fixed a device cue type mismatch, kept active projectiles in world space during slot shuffles, and framed the four lamps and full arena with the shared camera.
- Used only existing approved terrain, backgrounds, character frames and gems. Functional text and colored controls show echo order, footstep positions, bell IDs, warnings, late images and exposed targets. The handoff had no final art, recorded audio or sister clue. No story text or media was generated. Layout, level difficulty, cue readability, provisional bell sequence, final art, optional audio and disclosure remain for human review. Clockmaker and Core boss encounters, train, a full evacuation simulation and shared weapons or health still have no integrated gameplay delivery.

### Changed files

All paths in this list are relative to `desync-starter/` unless identified as workspace files.

- Added `regions/depths/depths_greybox.tscn` and `depths_region.gd`. Under `regions/depths/a/` added `cracked_tile.gd`, `depths_cues.gd`, `depths_gate.gd`, `depths_pulse.gd`, `echo_pursuer.gd` and `echo_surface.gd`. Under `regions/depths/b/` added `depths_b.tscn`, `depths_b.gd`, `boss_bell.gd`, `choir_bell.gd`, `choir_combat.gd` and `silent_choir.gd`. New tests are `tests/test_depths.gd` and `tests/depths_route.gd`. All 14 new GDScripts have Godot UID sidecars.
- Updated `app/main.gd`, `app/game_input.gd`, `app/run_state.gd`, `project.godot`, `ui/hud.gd`, `dev/debug_overlay.gd`, `dev/debug_overlay.tscn`, `world/camp.tscn`, `world/clockwork_ruins.tscn`, `regions/clockwork/clockwork_area.gd`, `regions/clockwork/clockwork_controller.gd`, `tests/run.gd` and `tests/world_route.gd`. The one-player assertion exempts only the named non-player pursuer in Depths.
- Updated workspace `verify.sh`, `export-web.sh`, `README.md`, `PROJECT_SNAPSHOT.md`, `INTEGRATION_GUIDE.md`, `INTEGRATION_REPORT.md`, `PROGRESS.md`, `AI_USE_LOG.md` and `ASSET_CREDITS.md`.

### Test evidence and limits

- Baseline 772 checks. [Full run](build/verification.log) passed 870 checks (790 shared, Clockwork 19 and 15, Core 25 and 21), 73 scripts, 36 scenes and 15 keyboard routes at 30, 60 and 120 fixed FPS. Depths took 5,274, 5,279 and 5,200 physics ticks respectively. Randomized slots affect route duration. A fresh source copy without the cache passed all five suites and three integrated routes at 60. The active graphical run passed at 5,220 ticks on Intel UHD. Inspected selected rendered frames, including the wrong lamps and the real exposed bell.
- Keyboard testing covered the Camp gates, drain round trip, pit, fragile warning, pursuit death, lure and tile return, wrong sequence and replay, correct answer, arena pause, strike and wave deaths, high ranged shot, melee, randomized copies, adjacent safe lane, win, retry, return, revisit and restart. Focused tests checked pulse timings, delay history, restoration, isolation and duplicate reward prevention. Original routes still cover the three keys, Clockwork repair, Timeline, Core rescue and manual portal closure.
- [Export log](build/export.fPiS9OEj/export.log) and [pack log](build/export.fPiS9OEj/pack-test.log) confirm both Depths scenes and the three integrated drivers on the actual Web PCK using desktop Godot. Nine extracted files matched the deployed folder. Chromium 156 and Firefox 153 loaded the extracted package over loopback HTTP. Verified Camp entry, reveal, loss-of-focus pause, explicit resume, retry and small-window Camp return. Windowed Chromium lost focus mid-test, so the complete Chromium check was repeated headlessly. No browser console, page or HTTP errors were reported. The full encounter was tested in Godot only. A live browser boss run, human playtest and itch.io verification remain open.

## Fractured Timeline integration · 2026-12-26

**Previous Timeline build** · [Retained ZIP](build/export.fPiS9OEj/previous.zip) · 10,452,321 bytes · SHA-256 `c3d7b7a274f06462b429472d7535da714a011a33d1ab86bc56f788918684ec11`. The [pre-Timeline backup](backups/before-timeline-20261226T121816Z.zip) contains 1,938 files, including the live game, prior exports, inputs, documentation and existing asset records. Its SHA-256 is `8ef6e481cd56dc480eeaa4e5a8f75be65379d13471d26d3d3bc7aa57a9837f29`. The original ZIPs were retained. No remote operations.

- `incoming/timeline-A.zip` · SHA-256 `d6efabe0326127545a3db4528013936eb656137da31c057f5416cec89f9c7285`. The workshop, tree and crane.
- `incoming/timeline-B.zip` · SHA-256 `d035bfd56063002d479f2100790f354b68c0889f959aa0bb765c8ad24d73f95f`. The tower, summit and Guardian.
- Both supplied ZIPs had seven flat files, including handoffs, and no UID sidecars. Each was checked for unsafe paths, duplicate names, links, encryption, type, size and CRC. Each was extracted privately, reviewed, then placed under its expected folder in an isolated copy. Both supplied harnesses started in Godot. The team described these as untested fixtures. Original harnesses and gray-box rendering remain in the ZIPs only. `incoming/depths_section.zip` arrived separately after the backup. It is outside this Timeline change.

### Play and progression

Use E at Fractured Timeline, between Clockwork Ruins and the Core. The map keeps the team's A geometry, full B extension and four attack patterns. Main handles the only player, camera, pause, input, retry and HUD path. `F3` then `T` travels to Timeline, `F3` then `G` opens an isolated Summit preview and repeating that preview shortcut restores the previous run at its checkpoint. Developer shortcuts are excluded from the release.

Q cycles Present, Future and Past. Plant in Past, climb in Future, stop the crane in Past, cross the wall in Present, restart the crane in Past and cross the bridge in Present. Open the tower door in Past, ride the lift in Present and cross debris in Future. A hit returns the player to the checkpoint, clearing the active fight. Dodge the Future hammer, press E on the yellow mark and cut Feed 2 in Past. During recovery press E near the Guardian once per opening. The sixth armor hit disarms the Guardian and opens the right Camp exit.

The lead-facing placeholders were replaced with `RunState` flags and the normal crystal signal. The Timeline award is separate from the established three Core keys. The HUD shows `+ Timeline` in Camp and Timeline, avoiding a 4/3 counter. A regular retreat preserves the planted seed, crossing, tower door, summit and disarm. A full restart clears them. The second pre-tower return gate still goes to Camp. No train connection was supplied.

### Changed files and fixes

- Added `desync-starter/regions/timeline/a/` with `timeline_a_fixture.tscn`, `timeline_area.gd` and `era_controller.gd`. Added `desync-starter/regions/timeline/b/` with `timeline_full.tscn`, `section_b.tscn`, `timeline_b_controller.gd` and `guardian.gd`. Added `desync-starter/tests/test_timeline.gd` and `desync-starter/tests/timeline_route.gd`. All six new scripts have generated Godot UID sidecars.
- Changed `desync-starter/app/main.gd`, `app/run_state.gd`, `ui/hud.gd`, `world/camp.tscn`, `project.godot`, `dev/debug_overlay.gd` and `tests/run.gd` under the game root. Registered the new destination, gate and return, five extra layer names, isolated previews and regression coverage. `verify.sh` and `export-web.sh` exercise both routes and require the Timeline scene remaps.
- Fixed narrow checkpoint sensors that jumps could skip, camera framing in the arena, a high jump cancelling attacks, lift rider clearance, pre-victory exit access and missing post-victory return. The supplied one-hit retry and E strike are scoped to this encounter. Existing cyborg frames, terrain, backdrops and gem animation are reused. UI controls indicate hazard bounds, warnings and timing. No generated media, new dependencies, new movement abilities or global time-scale changes.
- Updated `README.md`, `PROJECT_SNAPSHOT.md`, `INTEGRATION_GUIDE.md`, `INTEGRATION_REPORT.md`, `PROGRESS.md`, `ASSET_CREDITS.md` and `AI_USE_LOG.md`. See the snapshot for every script declaration, project setting, marker and state boundary.

### Results and limits

- Baseline passed 598 checks. The suite then passed 772 checks with zero failures (692 shared, 19 and 15 Clockwork, 25 and 21 Core), 59 scripts and 34 scenes. All twelve fixed-cadence playthroughs passed at 30, 60 and 120 FPS. A clean reimport passed all five suites and the two long routes at 60. The integrated Timeline route took 3,645 physics ticks. It covered two Camp returns before victory, a real fall, moving lift restrictions, a lethal lunge, retry, wrong feed, six armor hits, bonus award, final exit, peaceful revisit and restart. Focused tests covered all four attack types, interruption, the debris safe lane, correct reward isolation and the Guardian preview.
- The staged graphical run on Intel UHD completed the Timeline route. Inspected selected frames. [Release export](build/export.5QlYhlBn/export.log) and [pack tests](build/export.5QlYhlBn/pack-test.log) confirmed the Timeline and original integrated routes using the Web PCK in desktop Godot. The nine extracted files match `build/web/` byte for byte. The previous integrated archive remains at `build/export.5QlYhlBn/previous.zip`.
- Local Chromium 156 and Firefox ESR 153 tests on the extracted ZIP confirmed Camp gate access, changing eras, planting, retry, Future branches, focus pause and resume, Camp return and small-window rendering. No console, page or HTTP failures were reported. The complete fight has not been played in a browser. Human difficulty review, alternate traversal attempts, final art decisions and live embed testing remain open. No separate boss artwork or dedicated audio was supplied. The game remains silent.

## Historical record before Timeline

The following reports describe the earlier Clockwork and Core builds. Their counts, file lists and limitations apply to those revisions.

The four delivered ZIPs cover **two** of the intended destinations. Both are connected to Camp in [the active project](desync-starter/project.godot). The tested route includes Clockwork repair, the three original crystal challenges, the Core, rescue, manual portal closure and restart. [Prior Web package](build/export.5QlYhlBn/previous.zip). It has not been published.

## Playable scope

| Area | Integrated behavior | Missing work or boundary |
|---|---|---|
| The Camp | Five working connections, practice terrain, return markers, Core lock and final E interaction | A new run or reload clears progress. |
| Timeworn Forest, Echoing Dunes, Mirror Fracture | Existing delay, echo and reality puzzles with one collectible per ID. Any order. | These are still the three crystal owners. |
| Clockwork Ruins | Local rates, lift, shuttle, freeze field, gear freeze transfer, levers, checkpoint and repair exit. E toggles the field or uses a lever. Q transfers the freeze from a hub. | The repair persists but grants no crystal. No further Clockwork encounter, boss or reward was delivered. |
| The Core | Guarded entry, Future stones, timed alignment, Past press, welded door, three solved milestones, knock clues, survivor check, transfer and seal | The two named survivors travel as logical state. No boss, separate crowd or independently moving escorts. |
| Echoing Depths, Fractured Timeline | No ZIPs supplied | No aliases, replacement designs or inactive gates were added. |

**Progression decision.** The Core's default test keys have no producers in the game. Its live activation receives `RunState.REGIONS`, requiring `forest`, `dunes` and `mirror` individually. Completing Clockwork is independent. This preserves the playable original routes without fabricating missing rewards. Change this contract only when the team supplies the intended reward sources.

**Rescue limitation.** After the welded door is open and the player passes x=650, the host assumes no additional crowd remains. Two knocks 10–90 ticks apart reveal the two side counts on the HUD. Choose the side with three knocks using E, then walk left through the threshold. The delivered room reports both named survivor IDs together. Main requires the door fact, discovery, both IDs and clearance. Transfer to Camp at `from_core` must succeed before E can close the portal. A regular return or pause-menu retreat cannot finish the run. Replace the temporary clearance and paired crossing reports when the encounters arrive.

## Inputs and recovery

The starter was inspected before edits. Each input was checked for safe paths and file types, duplicates, size limits, encryption, links and CRC integrity, then opened in its own temporary staging tree outside the game. All four were region-only handoffs with scripts, UID files, scenes, test fixtures and comments. There were no separate handoff documents, art, audio, plugins or copies of the starter. An existing duplicate of `clockwork_a_slice1.zip` in the workspace root was retained. The two Core ZIPs arrived after the first backup.

| Preserved file | Selection or purpose | SHA-256 |
|---|---|---|
| `incoming/clockwork_a_slice1.zip` | Lift, shuttle and local fields | `2cfeb6c8881de7c7aecc03bf17f2f92003e6cf7a7e25f3f4c8c23779256a755e` |
| `incoming/clockwork_b_section3.zip` | Gear room and repair | `8274c15ab751d553c1904e9192239acc7a236f97e97860d4d9264888f29e37b7` |
| `incoming/core_a.zip` | Compared with combined A | `ac3c0c67ee4e18798874517fdbd6536e25773cc69830cf1ae29bba889780ef3c` |
| `incoming/core_a_and_b.zip` | Selected compatible A plus B | `fae01b405e0352628b8e2ec106eb06552970e9cb0b3b30850bdb1ba1f23dc472` |
| [Initial backup](backups/before-clockwork-20261226T111958Z.zip) | 1,848 files including the entire original Godot directory, import cache, documentation, original build, inbox, first two ZIPs, scripts and licenses. Excludes tooling, private configuration, version control and backup directories. | `03ef47f85f08e1cddd9f3d702b74bb7df0fb5831d6d44df4c3fcea0c41335f7f` |
| [Pre-Core checkpoint](backups/before-core.zip) | 267 files including the Clockwork-integrated Godot tree, verification and export scripts and all four ZIPs | `01cbb1fc0100a33529c209eab1250be3c02ed19b646ae365fed9dd1b896b8d8b` |

Both backups were compared with the local files at creation and passed integrity rechecks. For rollback, unpack the relevant backup into an empty sibling folder and review the diff before restoring selected files. Preserve later deliveries. Verified and removed the temporary extraction trees, disposable test copies, diagnostic captures and two superseded intermediate exports. Kept the original user archives, both backups, original Web output, current Web build and test logs. No remote or branch operations were used.

## Integration decisions and bugs fixed

1. **Overlapping Core versions.** Only `regions/core/a/core_a.gd` differed between the two A payloads. The combined version provides Past, extra safe floors and era, rate and step signals required by B. Integrated that version once. All 17 distinct submitted script UID values are present exactly once. No duplicate global types.
2. **Competing controllers.** The development sandboxes had their own players, input and tick paths. Moved those and test doubles under `tests/`, corrected references and used the existing Runner, camera, HUD, input and scene tick for play. Each area owns its local mechanics. Clockwork calls both stages from the same before-move hook. Core mounts B once at the delivered marker and steps it through A.
3. **Incomplete scene roots.** Adapted the Clockwork fixture into a PlayArea with a 64 px entrance offset, the clock at x=544, a safe retry position, final floor extension and separate exit. Retained the existing Core markers under Spawns, added the required bounds, shared fall recovery, return gate, camera and after-door spawn. Reused approved terrain and backdrops. Functional labels separate overlapping rates and explain the controls in English.
4. **Shared routing and state.** The Camp and Core use PlayArea subclasses. Hidden gates no longer accept E. A single pending load blocks repeat transfers. The Core guard applies to the Camp gate and direct queued travel. Run facts preserve repair, crossing, pin and door while map reloads clear temporary clocks, masks and rescue attempts. Main confirms successful arrival before freeing the outgoing rescue. A missing rescue marker cancels the transfer. An unsuccessful request re-arms after leaving the threshold. This avoids retrying every tick. The pin must still be armed at the exit. Local door retry state clears on reset.
5. **Export-only collision regression.** Browser inspection and inspection of the original exported data showed inherited dimensions reverting to defaults. Clock fields became 64×32, teeth widened to 48 px, and the 44 px Core Back overlapped spawn. Marked nested overrides editable in the owning scenes. Rechecked fields at 80×86, 80×30, 90×40 and 90×40, tooth collision and sprite crops at 32×8 and Core Back at 16×44. The export script now validates remaps and runs the external route driver against the emitted PCK before packaging. Debug UI loading also checks resource availability.
6. **Source and asset boundary.** No new dependencies, autoloads, project settings, player movement parameters, artwork, sprites, music, effects or recorded voices. The 18 PNGs match the existing approved manifest. See [asset credits](ASSET_CREDITS.md) and [assistance log](AI_USE_LOG.md). The field tint and text are functional indicators. No separate assets were supplied for bosses, survivors or audio cues.

## Verification

| Stage | Observed result |
|---|---|
| Starter baseline | 327 checks, 20 scenes, six original keyboard runs. |
| Clockwork A | 24 scenes, 359 shared checks and 19 rate checks. Camp round trip and original routes passed. |
| Clockwork B | 27 scenes, 426 shared checks, 19 rate and 15 gear checks. Combined 4,001-tick route and both original orders at 30/60/120 fixed FPS. Gear search timings retained in the fixture with an optional `--search` rerun. |
| Core preflight | 25 A and 21 B checks in isolation. Compared the duplicate A source before use. |
| [Final verification](build/verification.log) | 53 scripts parsed. 31 scenes loaded. **589 checks, 0 failures** across 509 shared/host, 19 rate, 15 gear, 25 Core A and 21 Core B checks. No reported parse, import or resource error in the final run. |
| Input runs | Nine passes at fixed render cadences 30, 60 and 120 with 60 Hz physics. Forward 2,345 ticks, reverse 2,379 and combined 5,011 at every cadence. All six crystal orders also exercised using fixture positioning. |
| Clean import and desktop | Reimported a separate copy without the cache. Five suites and the 60 Hz combined route passed. All 182 source and metadata files compared equal. The graphical desktop route reached tick 5,011 on Intel UHD / OpenGL Compatibility. Inspected selected frames. |
| [Release export](build/export.wTy0gXvn/export.log) and [PCK test](build/export.wTy0gXvn/pack-test.log) | Single-threaded Web. Required maps and Core B present. Excluded tests, dev tools and staging. External desktop Godot driver finished the 5,011-tick route against the final Web data. ZIP integrity, nine files, root `index.html` and byte equality to `build/web/` verified. |
| Missing-marker test | In a disposable project copy, renamed Camp’s `from_core` marker. Two separate attempts produced exactly two expected warnings, no repeat requests while standing still, no premature arrival or completion, and no locked state. Leaving and re-entering re-armed the request. Retry restored `after_door`. This extra check is outside the 589. |
| Browser smoke | Chromium 156 and Firefox ESR 153, local HTTP, WebGL 2, extracted release ZIP. Observed Clockwork entry and field behavior, R, Camp return, 0/3 Core lock, focus pause, explicit resume, F3 exclusion and 400×225 resize. No page, console or HTTP failures recorded on final runs. A timed left movement was initially inconclusive. Repeated with the arrow key and then A, visually confirming the return gate and Camp in both browsers. |

The combined driver uses mapped keyboard events. It checks single player, active camera, one HUD, tuning and global time scale, spawn clearance, local freeze, pause, a real fall, checkpoint recovery, gear traversal, one-time repair, three collectibles, revisit, retry and retreat. It then tests Core entry and return, stones, pin, press, door, saved checkpoints, wrong and correct sides, arrival, repeat seal and restart. Host tests separately exercise missing survivors, missing clearance, refusal without proof, duplicate requests and all three lock counts. The movement sweep measured a 50.74 px jump, 33 px dash and maximum sampled unsupported Forest travel of 287.75 px across a 352 px gap. These checks establish the tested routes only.

**Current Web artifact** · [previous.zip](build/export.5QlYhlBn/previous.zip) · 10,425,994 bytes · SHA-256 `aed9eeb0338b5e266d672f61448d1fad6d1fb60139d2637939117871f82376b0`. Preserve `build/DESYNC-starter-web.zip` as historical. The pre-existing Web directory is retained in `build/export.yoOLEbZI/previous-web/`. The old `build/web-internal/` is not this release.

## Open work and manual checks

- No unresolved failure on the recorded route. Missing regions, combat, enemy death, boss defeats, defeat persistence, the remaining Clockwork sections, a full evacuation and corresponding presentation could not be exercised. No drain, train or Clockmaker encounter was provided. The lift is an exercise without a mandatory completion flag.
- Run a full playthrough in the target browser and on a second physical device, including the Core finale and live embed. Check letterboxing, small text, key layouts including physical AZERTY, focus recovery and natural jump timing. The full PCK run used desktop Godot. Mobile/touch, sustained browser memory and live itch.io execution are unverified.
- Human players should try the gear jumps without the recorded input timing, attempt alternate routes and shortcuts, retry at each solved milestone and retreat between finding survivors and crossing. Check feedback and pacing of the silent clues. Human asset, disclosure, accessibility and submission review remain open.
- Reproduce with `./verify.sh` and `./export-web.sh`. See [the snapshot](PROJECT_SNAPSHOT.md) for the controls, exact scene paths and method signatures and [the local guide](INTEGRATION_GUIDE.md) for staging the next ZIPs.

## File inventory

Compared the working files byte-for-byte against the original backup, excluding Godot's generated cache. Of 125 original game files, 118 are unchanged, seven modified and none deleted. Added 57 game files, including UID sidecars, for a total of 182. Paths below are workspace-relative. Release files, logs and backups are listed separately above.

### Existing files changed

| Path | Change |
|---|---|
| `desync-starter/app/main.gd` | Destination table, routing guard, rescue request, arrival and interruption handling, release-safe debug panel lookup. |
| `desync-starter/app/run_state.gd` | Per-run flags, crystal query and Core unlock, rescue and checkpoint state. |
| `desync-starter/dev/debug_overlay.gd` | Shortcut 5 for Clockwork in debug builds. |
| `desync-starter/tests/playthrough.gd` | Extracted the existing crystal route into a reusable helper. |
| `desync-starter/tests/run.gd` | Included the new host suite. |
| `desync-starter/world/area.gd` | Skip invisible gates and route through an overridable action. |
| `desync-starter/world/camp.tscn` | Camp subclass, two gates and return markers. |
| `verify.sh`, `export-web.sh` | Parse regional scripts, run local suites and routes, check releases and package separately. |
| `PROJECT_SNAPSHOT.md`, `INTEGRATION_GUIDE.md` | Actual architecture, source declarations, pending systems and local workflow. |
| `README.md`, `PROGRESS.md`, `TEST_REPORT.md` | Controls, current build, project status and historical test boundary. |
| `AI_USE_LOG.md`, `ASSET_CREDITS.md` | Technical assistance and reuse of verified files. |

### New files

`INTEGRATION_REPORT.md` is new in the workspace root. The following files are new under `desync-starter/`, with the exact folder in the first column and all basenames in the second.

| Folder | Files |
|---|---|
| `desync-starter/regions/clockwork/` | `clockwork_area.gd`, `clockwork_area.gd.uid`, `clockwork_controller.gd`, `clockwork_controller.gd.uid` |
| `desync-starter/regions/clockwork/a/` | `clock_field.gd`, `clock_field.gd.uid`, `clock_field.tscn`, `clocked_mover.gd`, `clocked_mover.gd.uid`, `clocked_mover.tscn`, `clockwork_mechanic.gd`, `clockwork_mechanic.gd.uid` |
| `desync-starter/regions/clockwork/b/` | `gear.gd`, `gear.gd.uid`, `gear.tscn`, `giant_clock.gd`, `giant_clock.gd.uid`, `giant_clock.tscn` |
| `desync-starter/regions/core/` | `core_area.gd`, `core_area.gd.uid` |
| `desync-starter/regions/core/a/` | `core_a.gd`, `core_a.gd.uid`, `core_a.tscn`, `pin_platform.gd`, `pin_platform.gd.uid` |
| `desync-starter/regions/core/b/` | `core_b.gd`, `core_b.gd.uid`, `core_b.tscn`, `rescue.gd`, `rescue.gd.uid` |
| `desync-starter/tests/` | `world_route.gd`, `world_route.gd.uid` |
| `desync-starter/tests/clockwork/a/` | `sandbox.gd`, `sandbox.gd.uid`, `sandbox.tscn`, `test_rates.gd`, `test_rates.gd.uid` |
| `desync-starter/tests/clockwork/b/` | `sandbox.gd`, `sandbox.gd.uid`, `sandbox.tscn`, `test_gears.gd`, `test_gears.gd.uid` |
| `desync-starter/tests/core/` | `test_host.gd`, `test_host.gd.uid` |
| `desync-starter/tests/core/a/` | `test_core.gd`, `test_core.gd.uid`, `test_double.gd`, `test_double.gd.uid`, `test_double.tscn` |
| `desync-starter/tests/core/b/` | `test_double.gd`, `test_double.gd.uid`, `test_double.tscn`, `test_finale.gd`, `test_finale.gd.uid` |
| `desync-starter/world/` | `camp.gd`, `camp.gd.uid`, `clockwork_ruins.tscn` |

## Follow-up · Core preview, 2026-12-26

After the above integration, the same two Core archives were rechecked. The debug-only `desync-starter/dev/debug_overlay.gd` now supports F3 then 6 and `--core-preview` to launch the existing Core A and B route in an isolated session. Repeat the shortcut to restore the original checkpoint. `desync-starter/tests/test_progress.gd` now covers isolation and restoration. The backup for this change is `backups/before-core-preview-20261226T120959Z.zip`. No production resource changed. The current [test log](build/verification.log) includes 518 main checks plus 80 regional checks, all passing, and all nine route passes. The earlier 589-check log is in that backup. See [README.md](README.md) for the launch command.
