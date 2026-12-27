# Four-world integration guide

Read [PROJECT_SNAPSHOT.md](PROJECT_SNAPSHOT.md) for the scene contracts and declarations. [README.md](README.md) covers installation, play and source sheets. The previous multi-region workflow is available at `git show b54d493:INTEGRATION_GUIDE.md`. It describes an older game.

## Ownership

| Lead | Write set |
|---|---|
| A · integration | `app/`, `player/`, `dev/`, shared files in `world/`, `world/components/`, Camp, `mechanics/region_mechanic.gd`, project and export settings, shared tests, release scripts, manifests and documentation |
| B · Clockwork | `world/clockwork_ruins.tscn`, `regions/clockwork/`, `tests/clockwork/`, `tests/clockwork_route.gd` |
| C · Depths, Timeline and imported views | `regions/depths/`, `regions/timeline/`, their unit and route tests, `art/`, `visuals/` and `prepare-bosses.py` |
| D · Dunes and UI | `world/echoing_dunes.tscn`, `mechanics/replay/`, `ui/`, `tests/test_replay.gd`, `tests/dunes_route.gd`, `tests/test_menu.gd` |

A coordinates changes to common code, `tests/world_route.gd`, `tests/playthrough.gd` and the shared shell of `app/main.tscn`. B and C coordinate both ends of the drain. For two engineers combine A with D and B with C. Review each scene diff with its owner before merging. Keep existing `.gd.uid` files alongside scripts and `.png.import` files alongside redistributable textures.

## Prepare and merge

1. Start from the same revision. Record `git status --short` and test results before editing. Keep user ZIPs, unrelated changes and backups outside `desync-starter/`. Inspect any incoming archives before extracting to a separate temporary directory.
2. Adapt region code to `PlayArea` and the current scene tree. Keep authoring data in editable scenes. Preserve one `Player`, one `Camera2D`, local spawn markers, positive unscaled rectangular shapes and separate visual tiles. Keep the parent in charge of input, pause, transitions and time. Keep the collection and gate decisions in the existing host.
3. Use stable IDs and the exact signal declarations in the snapshot. Check local versus global coordinates in nested levels. Register new collision bits with A before use. Avoid changes to shared controller timing for a single obstacle. Check restored progress, retry, menu return and arriving with a waiting reward.
4. For approved replacement assets, record the creator, page, permissions and archive checksum before import. Keep original sheets out of public Git when required. Update clip definitions, anchors and references as a unit. Compare the runtime inventory with `runtime-assets.sha256` and review each intended change. A changed hash needs an actual source review.
5. Import with the matching engine. Exercise the affected section first, then run `./verify.sh`. In integration, run `./export-web.sh` and play the resulting ZIP over HTTP. The local `build/verification.log` and the latest `build/export.*/export.log` and `pack-test.log` record results. A failed export leaves the prior working candidate in place.
6. Record test evidence, unresolved issues, AI programming assistance and any third-party assets. Inspect `git diff --check` and staged paths. Keep source archives, backup folders, local development tools, licensed boss sheets and build outputs out of commits.

## Run a targeted test

```bash
engine="${GODOT:-$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64}"
"$engine" --headless --path desync-starter --import
"$engine" --headless --path desync-starter --fixed-fps 60 --script res://tests/run.gd
"$engine" --headless --path desync-starter --fixed-fps 60 --script res://tests/playthrough.gd -- --only=clockwork
"$engine" --headless --path desync-starter --fixed-fps 60 --script res://tests/playthrough.gd -- --reverse
```

The other selectors are `--only=depths`, `--only=timeline` and `--only=dunes`. Route files are strategies loaded by the SceneTree driver. On failure save the engine version, commit, render cadence, route, tick, recent keys, region, checkpoint, state flags and seed. Reproduce in the smallest fixture, add a failing regression, fix the owner and rerun the targeted and integrated suites. Depths uses randomized slots in real runs. The isolated test sets its own seed.

## Release review

Compare an extracted ZIP with `build/web/`. Check all four entry pits, the exit at the right, menu focus and Return to Camp in both browsers. Do a fresh human run including every fight and the full 4/4 ending in the private itch.io embed. Check another device, readability, difficulty, asset credit links, human design signoff and disclosure before upload or publication. The editor-only collision diagnostics are useful for development and must stay out of release exports.
