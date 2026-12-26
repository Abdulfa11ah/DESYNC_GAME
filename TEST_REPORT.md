# Verification record — DESYNC starter

This is the historical pre-integration record. For the current build, scripts, controls and test limits see [INTEGRATION_REPORT.md](INTEGRATION_REPORT.md).

2026-12-25, Linux x86-64, Godot 4.7.2.stable.official.ed1daf0bf, 480×270, Compatibility, 60 physics Hz. All playthroughs described here used automated input. Screenshots were inspected during development.

## Reproducible project tests

Run `./verify.sh` from this checkout. The final packaging run completed with 327 assertions, zero failures, 20 scene loads and no reported script/import errors. The checks include authored rectangle transforms and positive sizes, tile references, animation clips, controller behavior, session state and the regional systems.

- Full jump measured 50.74 px from the floor. A 110 ms unobstructed dash reached 33 px. Checked direction changes, braking, variable height, optional air jump, landing recharge, wall impact and slide, wall jump, coyote boundary, buffering and independent switches.
- Forest countdown and active window lasted 180 and 240 physics ticks. Repeated activation, pause, overlap clearance and reset checks passed. The 180 sampled movement combinations without the bridge reached up to 287.75 px before falling across a 352 px gap. The normal bridge run collected the crystal.
- Dunes covered 1,100 recorded poses, buffer overwrite during replay, empty and short recordings, ignoring Q during replay, distinct and shared plate occupancy, latch reset, and the complete six-second wait and run.
- Mirror covered edge contact, partial and full overlap, momentum and charge preservation and an airborne crossing. A premature switch and a no-switch attempt failed to collect as intended.
- All six visit orders were checked by positioning fixtures at checkpoints and collectibles. Checks include repeated awards, fall, retry, return to Camp, revisiting, canceling restart and confirming restart.
- Two separate playthroughs rely exclusively on mapped keyboard events. They traverse real collisions, including a deliberate failed jump and a pause. No debug travel or coordinate changes. The forward route uses Forest, Dunes, Mirror. The reverse uses Mirror, Dunes, Forest.

| Render cadence | Forward completion tick | Reverse completion tick |
|---|---:|---:|
| 30 fixed | 2345 | 2379 |
| 60 fixed | 2345 | 2379 |
| 120 fixed | 2345 | 2379 |

Separate desktop tests used Godot's Compatibility renderer on Intel UHD. Graphical forward runs reported 30, 60 and 120 FPS respectively at all three region return checkpoints and finished at tick 2345. This elapsed simulation time includes test waits and a deliberate retry. It does not establish the time a first-time player needs.

## Release validation

- Exported with the official matching single-threaded standard template, no GDExtension. Verified false thread flag in index.html. Inspected resource export logs for area scenes and exclusions. All five original archive checksums are recorded in ASSET_CREDITS.md. The selected file manifest is runtime-assets.sha256.
- Validated the ZIP directory and CRCs, extracted into a separate directory and compared with the export byte-for-byte. Root index.html, standard engine files and engine notices only. No game audio. ZIP size 10,389,418 bytes. Final package SHA-256 is `e6ad3188b25be7667a63487c9ce20dd85151dbaccd34c77abcff59e5b576bfd7`.
- A second project copy containing only tracked game and test files passed import, the 327 checks and six playthroughs without an existing .godot cache before the last small-window change. The final export reran verification from the main workspace.

## Browser tests on the extracted final ZIP

Served over loopback HTTP. Puppeteer Core drove independent fresh browser sessions against the actual exported page. Both browsers reported WebGL 2, single-threaded Emscripten and no extension support. No console errors, page exceptions or failed HTTP responses were recorded on the final runs.

| Desktop browser | Loading indicator removal over loopback | Observed outcome |
|---|---|---|
| Chromium 156 | 2.29–2.32 s | Forest, Dunes, Mirror, Camp at 3/3, confirmed restart at 0/3 |
| Firefox ESR 153 | 1.28–1.29 s | Forest, Dunes, Mirror, Camp at 3/3, confirmed restart at 0/3 |

Separate smoke runs used F3 in release, walked to the Forest gate and entered it, held movement during a tab change and released the key in the other tab. On return, each game displayed the pause menu. After explicit resume both displayed the game and HUD at 760×456 and 400×225. Firefox showed more letterboxing at the smallest size on this setup. No development overlay appeared in release.

To repeat the full browser route, use the README controls and walk right from spawn to each labeled gate in order. Jump both Forest gaps, activate the switch and cross, then take the gem and press E at the exit. Double jump the Dunes gap, stand on A for a full six seconds, press Q, run through B and continue to the gem and exit. In Mirror, reach the last A ledge, jump through the faint obstruction, press Q in the gap between the tall walls and air jump to extend the crossing. Return through the exit. Check 3/3, open Escape, select Restart Run and confirm. Expect 0/3 at the campfire.

## Problems found and corrected

| Observation | Correction and verification |
|---|---|
| Moving down a wall could refill dash | Disabled floor snap and wall blocking on these rectangular fixtures. Checked wall slide, wall impulse and stopped dash. |
| One input edge could happen before floor classification | Probe support on the first physics tick. Added a spawn-jump regression. |
| A hidden area or missing controller script could pass an editor-only check | Selected-scene export left out script dependencies. All resources are now exported with tests and development scripts excluded in release. Checked the export log and browser scene loads. |
| Browser lost key-up after changing tabs | Listen to visibility and blur in addition to Godot notifications. Observe pause, explicitly resume, verify braking. |
| Firefox displayed stripes instead of terrain despite a clean console | Disabled atlas padding for the two nearest-filtered TileSets. Inspected the terrain after re-export. |
| The third Camp return clipped instructions | Kept the instructions on a dedicated canvas layer. |
| Integer scaling cropped the HUD below the base resolution | Use fractional downscaling only for undersized windows. Check the display size in the presentation loop because the logical root viewport can stay constant. |

## Limits

No external publication, device farm, second physical device, live itch.io embed, AZERTY hardware, mobile/touch testing, dedicated browser RAM profiling or human first-play feel/timing review. These results cannot establish the 5–10 minute target, absence of every possible shortcut or jam eligibility. The rehearsed route takes much less than five minutes. The challenge dimensions are editable technical fixtures. The team should review input feel, registration and theme, actual device behavior, the listed pack credits, disclosure and final submission materials.
