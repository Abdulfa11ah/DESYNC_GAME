# DESYNC four-world release verification

**27 December 2026.** Godot `4.7.2.stable.official.ed1daf0bf`, Linux x86-64, Compatibility renderer, 60 physics ticks/s. The earlier starter report is available at `git show b54d493:TEST_REPORT.md`. Results below are for the four-world revision. See [integration guide](INTEGRATION_GUIDE.md) for command examples.

## Automated checks

`./export-web.sh` completed with exit code 0. It ran `./verify.sh`, including editor import and script checks, then exported the release preset and tested the packed game. The release run had **1,106 assertions with zero failures** across the six suites.

| Suite | Checks |
|---|---:|
| `tests/run.gd` | 1,020 |
| `tests/clockwork/a/test_rates.gd` | 19 |
| `tests/clockwork/a/test_hammer.gd` | 6 |
| `tests/clockwork/a/test_volley.gd` | 39 |
| `tests/clockwork/b/test_gears.gd` | 15 |
| `tests/clockwork/test_golem.gd` | 7 |

- Loaded 31 scenes including fixtures and diagnostic scenes. Inspected collision rectangle configuration, tile references, input events, player states and view aliases. The measured full jump apex was about 50.74 px and the unimpeded dash traveled 33 px.
- Checked 24 collection permutations as state tests, duplicate and invalid awards, a boss win without collection, overlap on victory, checkpoint recovery, fade interruption, duplicate travel, modal cancellation, menu glyphs and content height at 480 × 270.
- Exercised friendly and hostile replay, recovery after missing a strike, moving contact, airborne recording endpoints, era changes and collision refusal, the lift, bell decoys and openings, rate overlaps, freeze safety, hammer and volley timing, gear selection and Golem vulnerability.
- In the repeated transfer fixture, 20 trips from a region to Camp and back to a region kept one active area. At trips 8 and 20 the tree had 95 nodes and the reported static-memory difference was 0 bytes. This is a bounded regression check.
- A separate clean Git archive at `5bdabf4` without the licensed sheets imported and passed all 1,020 shared assertions. This checked the development fallback before the last Web sizing adjustment. The actual release used all 22 verified PNGs.

## End-to-end routes

| Target | Depths → Timeline → Clockwork → Dunes | Dunes → Clockwork → Timeline → Depths |
|---|---|---|
| Project at 30 fixed render FPS | Pass | Pass |
| Project at 60 fixed render FPS | Pass | Pass |
| Project at 120 fixed render FPS | Pass | Pass |
| Final PCK at 60 fixed render FPS | Pass | Pass |

`tests/playthrough.gd` drives keyboard events in a running Main scene. It sends focus notifications and reads simulation state to synchronize movement. It uses no debug travel or direct progress writes. The complete routes test pit skips, the gate at counts 0 through 4, all four fights, selected deliberate deaths, the two-way drain, leaving and returning before each pickup, revisiting earlier cleared worlds, the victory panel and an empty restart. The Depths unit test uses a fixed random seed. Complete runs use normal random selection and print the successful attempt's seed.

The export script runs the forward route against `build/web/index.pck` using the native engine and an external test driver. The reverse route passed separately using the same command with `-- --reverse`. On the final pack the successful Choir seeds were `207957550150260171` and `750613520250286583`. These runs verify packed content. See the distinct browser coverage below.

A graphical Godot route on Intel UHD Graphics with Mesa 25.0.7 completed all four fights and restart during integration. Native captures were reviewed for boss placement, readable prompts and the gate. The final iteration changed Clockwork alignment text, strengthened encounter and revisit checks and adjusted Web sizing.

## Release artifact

- `build/DESYNC-integrated-web.zip` is 10,573,956 bytes. SHA-256 is `ef849d5fab84c97e93c2b25d06cd8bf60f062865415fc1e8aa989192b116c527`.
- `index.pck` is 467,156 bytes. `index.wasm` is 39,514,754 bytes. The ZIP is 72,512 bytes larger than the 10,501,444-byte integrated package retained before this revision.
- Verified asset hashes and inventory, all five area roots, nested sections, the Golem and corrupted replay, licensed sheets and boss resource remaps. The export log showed no test scripts, dev resources, retired scenes, source archives or engine errors. `GODOT_THREADS_ENABLED = false` in the exported HTML. No GDExtension.
- ZIP integrity passed. `index.html`, JavaScript, WASM, PCK and the engine's support files are at the root. The licenses folder includes Godot notices and the asset record. Each local browser test extracted a fresh copy and compared it recursively with `build/web/` before serving it.

## Browser evidence

Local HTTP on loopback in a fresh iframe, WebGL 2, Linux. Browser automation used the local testing tools outside the project. Chromium ran headless with software WebGL and Firefox ESR ran in a graphical session. Both reported a single-threaded build and no page, console or HTTP errors in the tested routes.

| Browser | Load indicator disappeared | Median / upper sample interval |
|---|---:|---:|
| Chromium 156.0.8078.149 | 1.422 s | 16.6 / 17.1 ms |
| Firefox 153.9.0 | 0.918 s | 16.7 / 33.3 ms |

These are observations from the four-pit runs. The timing sample used 40 animation-frame intervals after returning to Camp and resizing, with the 21st and 38th values in sorted order. Chromium's sampled JS heap was about 10.1 MB. This excludes much of engine, WebAssembly and GPU memory. No matching browser memory baseline was available. The older three-world report recorded about 2.3 s and 1.3 s for local startup in different conditions. These timings cannot predict remote load or sustained combat performance.

- Both browsers opened the clickable menu, visited guide pages, used keyboard controls, entered all four worlds by falling, returned to Camp by menu, tried the locked gate and exercised tab focus loss, explicit resume and resizing between 960 × 540 and 400 × 225.
- Chromium also exercised 480 × 270, fullscreen and canvas blur during a fade. The menu paused travel, disabled restart and resumed into Depths on request. Firefox previously displayed a 240 × 135 image inside the small embed. After switching the size check to visible iframe dimensions the game filled 400 × 225.
- A separate Chromium keyboard run jumped past the first three pits, entered Dunes, double-jumped the gap, used the six-second echo to unlock the door, retried, defeated the hostile echo, saw Crystal waiting, returned for the pickup and reached Camp with 1/4.

## Remaining manual checks

Play the full 4/4 route in the actual itch.io preview, including the other three boss encounters in-browser and victory. Repeat on another device. Ask a new tester to judge timing, guide clarity, visual readability and difficulty. Leave final design, attribution, disclosure and publishing to the human team. No live upload or submission was made.
