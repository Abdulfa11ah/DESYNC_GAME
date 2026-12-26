# DESYNC | Local ZIP integration guide

Use the same local baseline and [project snapshot](PROJECT_SNAPSHOT.md) for everyone. Deliver ZIPs to `incoming/` beside `desync-starter/`. The lead assembles one reviewed contribution at a time. [INTEGRATION_REPORT.md](INTEGRATION_REPORT.md) records the current deliveries, exceptions and verification evidence.

## 1. Prepare a handoff

- Use Godot `4.7.2.stable.official.ed1daf0bf`, GDScript, Compatibility, 480×270 and 60 physics ticks/s. Open `desync-starter/project.godot` and run F5. The live project is the source of truth.
- The lead owns Camp, the player, app, input, shared geometry, shared resources, UI, export settings and combined tests. Coordinate shared edits separately. Assign one writer per region root and one agreed owner for any mounted child scene. An update must start from the integrated files, including fixes to earlier deliveries.
- Package paths relative to `res://`. Include the region folder, required scripts and `.gd.uid` files, scenes, resources, approved source images with `.import` sidecars, local tests and a short handoff. Existing Clockwork code is under `regions/clockwork/` and its world root is `world/clockwork_ruins.tscn`. Timeline uses `regions/timeline/b/timeline_full.tscn` inheriting A and instancing B. Core lives under `regions/core/`. Echoing Depths uses `regions/depths/depths_greybox.tscn` and its child `regions/depths/b/depths_b.tscn`. Keep the standalone Depths project, adapter and devkit in the original ZIP. Put test doubles under `tests/`. List any intended deletion separately.
- Record the baseline identifier or file digests, delivery date, map ID, section, owner, dependencies, new or changed paths, external resource IDs, marker coordinates, entry clearance, inputs, reset behavior, progression keys, instructions for a real-input solution, test commands/results and unresolved issues. For updated files, provide the base copy or its hash so the lead can distinguish intentional changes from outdated files.
- Leave out caches, editor metadata, private configuration, credentials, generated builds, the asset inbox and unrelated maps. No automated replacement artwork, audio or procedural substitutes. Keep permission records for every human-made asset. The human team reviews creative decisions, jam requirements and public-facing credits and disclosure.

## 2. Validate and back up before edits

1. Read the current snapshot and this guide. Inventory `incoming/`, compare checksums and log arrival order and dependencies. Keep every original, including duplicates. Use `sha256sum incoming/*.zip` and list members without executing anything.
2. Inspect the ZIP directory before writing files. Reject absolute paths, drive prefixes, backslashes, traversal, empty or ambiguous components, links, special files, encrypted members, duplicate normalized or case-folded names and unbounded decompression. Establish reasonable size and file-count bounds for the specific handoff. Review unrecognized file types manually. Check CRCs after the size checks.
3. Use a new empty private directory per ZIP outside `desync-starter/`. Resolve each destination under its staging root, reject escapes and open output files exclusively. Copy bytes as ordinary files. Never open an unreviewed project in the editor or extract onto the live tree.
4. Compare every candidate to the active tree and previous delivered copy. For a full-project ZIP, use only intentional module changes. If a combined ZIP repeats a section, inspect the diff and retain one implementation. Compare scripts, global classes, UIDs, case-sensitive references, node paths, scenes, resource overrides, input capture, physics loops, camera ownership, progression and English text. Inspect test code before running it.
5. Save a uniquely named backup outside the game folder, under `backups/`. Include the whole active project, project-level scripts, documents, notices, manifests and existing outputs. Preserve original inputs. Verify the backup by comparing its contents with the source and test its archive integrity. Record its location and checksum. For rollback, unpack the verified baseline into an empty sibling location, compare changes, then restore only the required files. Keep any newer work.
6. Run `./verify.sh` from the workspace root and record baseline results. Reproduce the proposed module in an isolated copy first. Do not use a shared cache to conceal missing files.

## 3. Integrate one region at a time

- Read the exact signatures in the snapshot. `Main` owns one `RunState`, one settings copy, one active `PlayArea` in `WorldSlot` and one shared HUD. There are no application autoloads. A live section must not add another player, camera, HUD, input collector or independent simulation clock. Retain standalone harnesses only in tests.
- Register an area in `app/main.gd`. Each playable root uses `PlayArea` or a subclass. It has `Player/View`, `Camera2D`, `Spawns`, `Gates` and `FallZone`. Keep each marker on a safe floor outside active exit triggers. Respect the foot origin, 12×24 player body and identity transforms for collision rectangles. Use positive rectangle sizes. Keep visual TileMapLayer collisions off.
- Wire the Camp gate, return marker and shared pause return. Test attempts from both sides. `travel` chooses a marker and `queue_area` defers replacement. Keep invalid IDs out of routing. Only map to an existing destination. Unavailable boundaries stay out of the playable graph.
- Use `enter(session, tuning)` for restoring facts and injecting dependencies. Main connects travel, checkpoint, award and retry signals after entry. Restore state silently. Use the single fixed-step mechanics path. Reset temporary clocks, held inputs, riders, ghosts, local collision masks, attempts and encounter state on reload. Never change engine time scale for a local device.
- A owns any B handoff. Guard a missing child, mount once at an explicit marker and bind dependencies once. The current Core child binds through `bind_region(region, who)` and receives a return callable from `setup`. Clockwork uses an editor-instanced clock. No shared three-argument setup API exists. Keep signal ownership and resets local.
- Keep `RunState.REGIONS` limited to the three required Core keys. A route ID alone grants nothing. The Timeline Guardian emits its own bonus crystal once after disarm. Depths awards `sound` once after `depths.choir`. Keep both bonuses separate from the three Core keys. `drain_open` links Depths and Clockwork. Test both directions. Layer 17 is reserved for the Choir. The F, J and K actions have no effects outside Depths. `clockwork.gears` is a solved fact only. Revisit and retry restore `core.crossing`, `core.pin` and `core.door`. Confirming restart creates a new run.
- Preserve the rescue handshake. Check the actual survivor IDs, found state, evacuation clearance and open door. A request stays pending until successful Camp arrival. Failure releases the lock so the player can retry. Only E at the Camp portal after acknowledgment completes the run. Any new evacuation or boss system must replace the current empty-crowd assumption with its real completion event.
- Keep inherited shape and sprite overrides editable in the owning scene. Verify each `[editable path="…"]` entry or make the specialized geometry explicit. Check exported dimensions as well as local scenes. Keep UIDs for moved scripts. Resolve real conflicts with the editor. Never share a UID across two unrelated resources.
- Reuse the two approved terrain packs and existing frames where suitable. Keep the production export free of sandbox controllers and placeholders. Update `runtime-assets.sha256` and `ASSET_CREDITS.md` only after provenance review.

## 4. Verify, package and clean up

From the workspace root, use the local editor or set `GODOT` to a compatible executable with matching single-threaded templates.

```bash
G="$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"
"$G" --headless --path desync-starter --import
"$G" --headless --path desync-starter --fixed-fps 60 --script res://tests/world_route.gd
./verify.sh
./export-web.sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

1. After each delivery, run its tests, the Camp round trip, retry, pause and previous region suites. Extend `verify.sh` when adding folders or suites, including its expected result counts. Fail on script, import, resource, UID or node errors. Compare earlier test thresholds and expected timings.
2. Exercise real mapped keys, one player/camera/HUD, all crystal orders, duplicate awards, zero through three unique keys, persistent progress, failure recovery, re-entry and a complete restart. For new bosses, test death versus victory, repeated rewards and the exact checkpoint after each defeat. Report unavailable tests separately.
3. Verify a clean source copy without `.godot/`. Check for missing imported assets and stale references. Inspect the desktop build. The main test and three cadence runs use automated inputs and do not establish human pacing.
4. Keep `incoming/`, `backups/` and temporary staging outside `res://`. The release Web preset excludes `tests/*` and `dev/*`. Add new required scene remaps to `export-web.sh`. It runs the world, Timeline and Depths keyboard drivers on the emitted PCK, checks the package and writes `build/DESYNC-integrated-web.zip` with `index.html` at its root. Retain the original starter archive separately.
5. Inspect a fresh extracted copy over loopback HTTP in Chromium and Firefox. Check controls, focus pause and explicit resume, resizing, F3 exclusion, actual WebGL output, console and network errors. Test the complete finale in a browser and the live embed when available.
6. Record the result in the snapshot, integration report and technical assistance log. Compare original archive hashes. Remove only staging and temporary outputs created for this import. Keep the backup and submitted material.

## Still awaiting delivery

All four regional contributions are now connected. The Depths layout and bell order are provisional. The team has not supplied a sister clue or dedicated media. Clockwork's remaining encounters and the final boss have no playable handoffs here. The train, additional bosses, full evacuation encounter, cross-map powers and general combat interfaces remain future work. Preserve the current starter routes until replacements arrive. Do not alias the proposed regions to the starter maps or grant nonexistent boss rewards. The game is silent. Human review is still required for any creative assets, audio and accessibility decisions, final gameplay pacing, real device testing and submission.
