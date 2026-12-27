# DESYNC engineering progress

The original brief is preserved in DESYNC-Codex-Starter.txt. The sections below are chronological. Later test results supersede early smoke checks.

## Phase 1 — Foundation

- Verified the local Linux editor archive against the official release and extracted Godot 4.7.2 stable in self-contained mode. No system installation.
- Started the template download. There was no existing Godot project or asset inbox.
- Use a persistent application root, a session object, editor-owned area geometry, 60 physics ticks per second and one simulation coordinator.
- Remaining work covers movement, asset verification, the Camp, three mechanics, progression, regression testing and Web delivery.

Headless import passed after allowing local editor sockets. InputMap and physics checks passed (2/2), and the graphical launch used Intel UHD with OpenGL Compatibility. Web smoke test pending the matching template archive.

## Phase 2 — Player controller

- Implemented configurable run, variable jumps, coyote and buffer windows, wall slide and push, and a fractional final dash step. All three advanced moves have separate toggles.
- Godot retained floor contact at vertical walls in the collision fixture. Disabled floor snap and floor blocking on walls for this rectangle-only project, added ground dash support probes and stopped residual velocity into walls.
- 17 checks passed after reproducing and fixing the contact failures. Observed apex about 50.74 px and dash travel 33 px. Region geometry and full movement bypass checks remain for integration.

## Phase 3 — Assets

- All five free downloads succeeded. Verified ZIP integrity, creator license metadata, included readmes, image sizes and frame order. Recorded SHA-256 and a terrain author-name discrepancy in ASSET_CREDITS.md. Current pages and archive terms agree on CC0.
- Kept runtime PNG bytes unchanged. Atlas regions, facing, pose aliases and offsets live outside movement code. No fallback artwork or audio.
- Godot import and all 28 resource, pose and physics checks passed. World placement and visual review pending.

## Phase 4 — Camp and scene ownership

- Added four level scenes, independent TileMapLayer and StaticBody2D geometry, reusable gates, checkpoint, fall and collectible zones. Reused one zone bounds script instead of four copies of identical rectangle tests.
- Verified navigation to and from each region, return separation and nonempty tile maps. 37 checks passed. Desktop visual inspection caught a partly offscreen gate prompt, now repositioned. Development quick loading is grouped with the Phase 8 overlay.
- Remaining work includes all three regional challenges, final UI, real-input runs and browser delivery.

## Phase 5 — Forest

- One state controls the bridge visibility and collision mask. If the player intersects the appearing bridge, wait at zero until clear before starting all 240 active ticks.
- 48 checks passed including the optional --sweep. Verified 180/240 ticks, spam, pause, occupied activation, retry and real-body collection across the active bridge. Of 180 sampled jump/air-jump/dash timings the furthest closed-bridge run reached 287.75 px before a fall against a 352 px gap. This is a sampled check, not an exhaustive proof.
- Dunes, Mirror, pause UI and end-to-end tests remain.

## Phase 6 — Dunes

- Recorded 360 fixed-tick transforms and poses in a ring, copied independent playback snapshots, and evaluated the two foot sensors against plate shapes. The last sample remains visible for one tick and expires before the next occupancy evaluation.
- 55 checks passed including 1,100 inserts and overwrite, partial and empty history, held plate identity, reverse solution, repeated Q, latch and reset. A simulated player recorded six seconds on A and ran through the unlocked door to the crystal.
- Remaining systems are Mirror, final UI, integration testing and Web delivery.

## Phase 7 — Mirror

- Added two static, separately editable collision groups, a shared checkpoint and a mask swap after positive-area shape validation. Added full-height complementary barriers to require midair switching.
- 65 checks passed. Rejected partial/full overlap, accepted exact border contact, preserved velocity, dash time and charges. Real bodies failed early and no-switch approaches and collected after a midair switch.
- Reviewed all four scenes graphically. Move the Forest tree sprites from a fixed backdrop onto supported terrain during integration. UI and full-run checks remain.

## Phase 8 — Session and UI

- Added the functional HUD and standard pause menu with restart confirmation. Session crystals are keyed by region, and menu travel, fall, retry and revisit preserve them. F3 tuning and quick-load are debug-build only.
- Added opt-in diagnostic labels and engine collision geometry for development inspection. Release preset includes only the main scene and dependencies.
- 196 checks passed, including six visit orders with fixture positioning, safe reset, deduplication, focus and resume, confirmation and debug controls. Full input-only verification remains.
- The large official download stopped at 962 MiB, then resumed via HTTP Range. No unverified templates used.

## Phase 9 — System tests and fixes

- Added verify.sh, every-scene validation and controller-only keyboard routes in two orders. All 20 scenes loaded. 327 checks including sweep passed. First-frame support detection now preserves the air jump on an immediate spawn jump. Moved the forest tree frames onto supported ground.
- Six fixed-cadence runs finished at 2,345 physics ticks forward and 2,379 reverse. Three real graphical runs at measured 30/60/120 FPS reached 3/3 in 2,345 ticks each. These were automated tests, not human feel reviews.
- Template archive resumed successfully and matched its official SHA-256. The first debug PCK omitted script references with the selected-scene preset. Switched to all resources with explicit test and developer exclusions. The hidden engine splash now references a verified local sheet and an empty favicon avoids an unrelated 404.
- Chromium initially resumed motion on tab switching. Added browser visibility, window and canvas focus-loss listeners. Retest showed explicit pause at x=144 and stopped at x=148 after resume. Internal export loaded under WebGL 2 with no console errors. Release packaging, full browser verification and documentation remain.

## Phase 10 — Browser delivery

- Produced build/web/ and build/DESYNC-starter-web.zip (10,389,418 bytes). Debug output is isolated in build/web-internal/. Release checks verify 18 approved runtime PNGs, run the suite, exclude debug and test files, require every area, check the single-thread flag and validate the new archive. Godot notices are included.
- Corrected Firefox stripes by disabling automatic atlas padding. Moved Camp controls to a fixed UI layer. At sub-480×270 sizes, presentation uses proportional downscaling to avoid clipping. Larger windows use integer scaling.
- All 327 final checks, 20 scene loads and six scripted engine playthroughs passed. Final extracted ZIP contents matched build/web/ exactly. Chromium 156 and Firefox ESR 153 each completed the keyboard route to 3/3 and confirmed restart to 0/3 over HTTP. Both passed pause on focus loss and resizing without recorded console errors. See TEST_REPORT.md for methods and limits.
- Release SHA-256 is e6ad3188b25be7667a63487c9ce20dd85151dbaccd34c77abcff59e5b576bfd7.
- All ten engineering phases are complete. Nothing has been pushed or published. The human team still owns feel and first-play pacing review, second-device and itch.io tests, theme and registration checks, final credit links, disclosure and submission. The original five downloads are present, with different artist names in the two terrain readmes and pages noted in ASSET_CREDITS.md.

## 2026-12-26 · Local ZIP integration

- Connected Clockwork A and B and the combined Core A and B to the existing Camp and player. Preserved the three original crystal regions. Repair and Core puzzle facts persist within the run. Added a guarded rescue handoff and manual Camp seal.
- Fixed nested scene overrides lost in exported data. Release now checks the packaged route before publishing the local ZIP. The [integrated Web build](build/DESYNC-integrated-web.zip) is separate from the starter.
- Ran 589 checks with zero failures, nine keyboard playthroughs, clean import tests, graphical desktop and local Chromium and Firefox checks. A full route passed against the exported PCK. Browser coverage was partial.
- Remaining work includes the absent regions, encounters and evacuation, human pacing and input checks, a full browser run and live embed review. See [INTEGRATION_REPORT.md](INTEGRATION_REPORT.md) for scope, limitations, backup paths and test details.

## 2026-12-26 · Core test access

- Rechecked the two Core ZIPs against their integrated A and B scenes. Both are present. No new delivery was needed.
- Added F3 then 6 and the `--core-preview` user argument in the debug overlay. The separate preview session receives three test crystals. Repeat the shortcut to reload the original checkpoint and restore its progress and movement settings. The normal Core gate remains locked until 3/3.
- Re-ran `./verify.sh`. All 598 checks and nine routes passed. A desktop launch showed the Core entry ledge and the 3/3 test HUD. The preview process later ended with status 143 and no logged engine error. The running older window predates this shortcut. Release sources and ZIP are unchanged.

## 2026-12-26 · Fractured Timeline

- Integrated both Timeline ZIPs through the Camp gate between Clockwork and Core. Added three eras, the seed and crane puzzles, tower, lift, summit shortcut and Guardian. The separate Timeline crystal persists on disarm. The original three keys still unlock the Core.
- F3 then T enters Timeline. F3 then G opens the isolated Guardian preview. Repeat F3 then G to restore the prior checkpoint. Release exports exclude these shortcuts.
- Passed 772 checks, 34 scene loads and 12 playthroughs including the 3,645-tick Timeline route at 30, 60 and 120 FPS. Clean import and both exported PCK routes passed. Verified the opening Timeline puzzle and Camp return in Chromium and Firefox. See [the report](INTEGRATION_REPORT.md) for backup, original ZIPs, release, assumptions and remaining validation.
- Pending work at the time included the separate Depths handoff, full in-browser encounter and human difficulty review.

## 2026-12-26 · Echoing Depths

- Integrated both sections of `incoming/depths_section.zip` and preserved the original and [pre-change backup](backups/before-depths-20261226T180649Z.zip). All four delivered maps are accessible from Camp. E at the left campfire enters Depths. F3 then B enters directly in debug, F3 then C toggles the isolated Silent Choir preview.
- Completed pulse and fragile platforms, delayed pursuer, lure, false lamps, bell entry, three boss targets, two-way drain and Camp exits. Sound is a separate bonus. The existing movement, one-hit checkpoint retry and original three Core keys are unchanged. Only the Choir accepts J/K. Used layer 17 to avoid the bridge. Widened the sweep warning to 1.9 seconds for the shared movement speed.
- 870 checks, 36 scenes, 15 keyboard route runs, fresh import, graphical Depths route and three exported PCK routes passed. Tested opening controls, pulse and Camp return in Chromium and Firefox. [Report](INTEGRATION_REPORT.md) lists evidence and remaining work. No new game media. Pending human review of bells, clue, fight timing and visuals, full browser combat, live embed and submission.

## Four-world revision · phase 1

- Started at b54d493 on 2026-12-26 UTC. Godot 4.7.2.stable.official.ed1daf0bf, Web templates and 18 original runtime hashes checked. Original verification passed five suites (870 checks) and all 15 routes at 30/60/120 render Hz. The sandbox initially prevented Godot's editor socket. The same check passed with local socket access.
- Confirmed the Clockwork v2 archive and downloaded three free packs from the approved creator pages into the ignored inbox. Keep licensed source sheets out of public Git. No media generation.
- Next up are session migration and retired content removal, Camp and transitions, licensed boss presentation, Dunes, Clockwork, Depths, Timeline, UI and the release verification. Existing unrelated untracked archives and backups remain untouched.

## Phases 2–8 · four areas and encounters

- Replaced the portal and three-key scheme with one win flag per world and four physical pickups. Camp, Depths, Timeline, Clockwork and Dunes are the only area roots. Removed Forest, Mirror, Core, their exclusive mechanics, rescue flow and tests. Shared collision bits and combat gem references were retained or remapped.
- Camp has 48 px pits with descending foot crossings 24 px down and returns on the far side. Destination changes use a single paused-aware fade. Dunes uses a separate 180-tick replay. The shared swept-rectangle test came from the incoming clock body after Godot rejected an attempted Rect2 segment call.
- Clockwork v2 has the lift, hammer, three lock lanes, gears and Golem. Depths keeps the four-bell puzzle and three combat targets. Timeline uses the Future mark, Past feed and three Present J strikes. Boss frames come from verified creator downloads. Boss media stays local and is prepared from original sheets by prepare-bosses.py.
- Current checks passed 901 assertions across 31 scenes and the movement, state and regional tests. All four separate 60 Hz keyboard routes defeated the boss, left the crystal, returned and picked it up. Clockwork timing in the route was corrected to start running during the hammer rise. The route selector avoids the old debug launch arguments.
- Remaining work includes the guide menu and victory experience, complete runs in both directions, release tooling, browser checks and documentation.

## Phase 9 · pause, help and victory

- The map, controls, per-world help, return, confirmation and victory panel are integrated. Grounded E at the unlocked gate ends the run in Camp. Restart starts with zero crystals.
- The initial controls list measured 202 px in a 185 px space. Tightened table spacing and checked every panel across all five locations. Shared suite now passes 999 assertions. The dedicated Golem test passes six checks. Forward and reverse complete keyboard runs both passed at 60 Hz.
- Next are the release cadence matrix, packed resources and browser checks.
- Browser review found the default game font lacks the hamburger character, and the gate tiles obscured the label. Switched to a supported three-dot menu icon, moved the label above the door, added four gem indicators and stopped walking at the gate. The first Chromium iframe run entered all four pits and returned by menu with zero console or network failures. A graphical Godot run reached victory and restart. Replaced tiny alignment dots with Wait and LOCK cues. Camp now uses the existing sky and cloud layers and has a practice wall left of the fire.
- Added regression checks for the icon, door label, pickups, clock prompts, replay edge cases, focus, revisits and memory after 20 round trips. The extended keyboard route tests the gate at every crystal count.

## Phase 10 · Web candidate and handoff · 2026-12-27

- Completed the checks for all five playable roots, the three licensed views, the corrupted replay, retired paths, asset inventory, release exclusions and engine notices. The verification script now validates each suite's completion independently. The export script tests the actual packed game before promoting a fresh ZIP.
- Rebuilt after Firefox exposed excess letterboxing in a 400 × 225 iframe on a high-density display. The sizing check now consults visible browser dimensions when the window changes. Rechecked Firefox and Chromium with the new ZIP.
- Final verification passed 1,106 assertions, 31 scene loads and six complete keyboard runs in both orders at 30, 60 and 120 fixed render FPS. Both packed routes passed at 60. The repeated-travel check had 95 nodes and no reported static memory growth between trips 8 and 20.
- Both browsers exercised each pit and the locked gate. Chromium completed the Dunes encounter, left the reward waiting, returned for the pickup and reached Camp at 1/4. See TEST_REPORT.md for conditions, caveats and artifact hash.
- Refreshed the setup, project snapshot, ownership, integration, test, license and technical assistance records. Current deliverable is build/DESYNC-integrated-web.zip. No remote push.
- Remaining human work includes the actual itch.io embed and second-device run, a full browser 4/4 playthrough, creative and difficulty review, disclosure, credits and publication. Progress lasts only for the current session. The game is silent. Fresh source checkouts need the three creator downloads for final boss visuals.
