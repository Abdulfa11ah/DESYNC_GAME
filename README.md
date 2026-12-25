# DESYNC starter

An editable, silent Godot 4.7.2 platformer prototype. Launch from the repository root on Linux x86-64.

## Run and verify

```bash
G="$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"
"$G" --version
"$G" --headless --path desync-starter --import
"$G" --editor --path desync-starter
"$G" --path desync-starter
./verify.sh
```

Use **Run Project (F5)** for the persistent application, camera, controls and session. Level scenes are individual editable fixtures. The root scripts also accept a full editor path in the GODOT environment variable. verify.sh checks imports, parses GDScript, loads scenes and runs regressions including six keyboard playthroughs. It exits nonzero on failures. For a graphical run, change 60 to 30 or 120 as needed.

```bash
"$G" --path desync-starter --disable-vsync --max-fps 60 --script res://tests/playthrough.gd
```

## Controls

| Keys | Action |
|---|---|
| A/D or arrows | Move. Push toward a wall to slide. |
| Space | Jump, air jump or wall jump. Release early for less height. |
| Shift | Horizontal dash |
| E | Enter a gate or activate the Forest switch |
| Q | Replay in Dunes or shift in Mirror |
| R | Retry from the current checkpoint |
| Escape | Pause or resume. Use arrows and Enter or click menu buttons. |

The Camp has a movement practice area to the right. Its three gates lead to the three regions. In Forest, wait for the bridge and cross while active. In Dunes, record six seconds standing on either plate, press Q and reach the other one. In Mirror, leave the A ledge and switch after clearing the faint B obstruction. Each region has an entrance return gate and an exit beyond the crystal. Return to Camp from the pause menu at any time. Restart Run asks for confirmation. Progress lasts until restart or reload. Returning to the tab requires explicit resume.

## Editing and diagnostics

- Open `desync-starter/world/` and edit `camp.tscn`, `timeworn_forest.tscn`, `echoing_dunes.tscn` or `mirror_fracture.tscn`. Move spawn markers and change camera width on the area. Keep support under all spawns.
- Resize the rectangle **shape** on each body, keeping unit transform scale and zero rotation. Paint the matching visual TileMapLayer separately with collision disabled. Switchable solids have their own physics layers. Keep the Echo plates separated and make their width match their visual cue.
- Tune `player/movement_default.tres` in the Inspector. The player's origin is its feet. All areas share one tuning set. The advanced movement switches are independent.
- F3 toggles the development overlay. While visible, 1–4 load Camp, Forest, Dunes or Mirror. 7–9 toggle air jump, wall movement and dash. Brackets tune speed, minus/equal tune jump, and 0 restores defaults. These controls are disabled in release.
- For development geometry inspection, run `"$G" --path desync-starter --debug-collisions -- --inspection`. Keep diagnostic builds out of submission packages.

## Replace approved assets

See [asset credits](ASSET_CREDITS.md) for creators, licensing and mappings. Keep source ZIPs outside the project in assets_inbox/. Import only verified runtime PNGs into art/. In visuals/, edit the external SpriteFrames resources using **Add frames from a sprite sheet**. Inspect frame counts, margins, offsets and aliases in player_visual.tres. Change the TileSet atlas source and remap affected visual cells in the editor. Do not alter the player collider, respawn markers or puzzle scripts for art changes. Recheck alignment and movement. After human verification update credits and regenerate the approved file manifest with `find desync-starter/art -name '*.png' | sort | xargs sha256sum > runtime-assets.sha256`.

## Web release

```bash
./export-web.sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

Open http://127.0.0.1:8000/ in a fresh WebGL 2 desktop browser. The export script verifies assets and tests before producing build/DESYNC-starter-web.zip with root index.html. It retains earlier builds separately. The runtime includes Godot's standard Web support files, including the engine's worklet scripts. The game has no audio assets or players.

To produce a separate internal debug build:

```bash
mkdir -p build/web-internal
"$G" --headless --path desync-starter --export-debug "Web Internal" "$PWD/build/web-internal/index.html"
```

## Recover the local engine on a fresh checkout

Use the [official archive](https://godotengine.org/download/archive/4.7.2-stable/) and [published digests](https://github.com/godotengine/godot-builds/releases/expanded_assets/4.7.2-stable). The full template archive is about 1.19 GB. Run in Bash from the repository root.

```bash
set -e
base=https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable
dir=.tools/godot-4.7.2
mkdir -p "$dir"
curl -fL -C - "$base/Godot_v4.7.2-stable_linux.x86_64.zip" -o .tools/editor.zip
echo 'cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4  .tools/editor.zip' | sha256sum -c -
unzip -n .tools/editor.zip -d "$dir"
touch "$dir/_sc_"
curl -fL -C - "$base/Godot_v4.7.2-stable_export_templates.tpz" -o .tools/templates.tpz
echo 'f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011  .tools/templates.tpz' | sha256sum -c -
unzip -nj .tools/templates.tpz 'templates/web_nothreads_*.zip' templates/version.txt -d "$dir/editor_data/export_templates/4.7.2.stable"
"$dir/Godot_v4.7.2-stable_linux.x86_64" --version
```

See [verification results](TEST_REPORT.md), [progress](PROGRESS.md) and [technical assistance log](AI_USE_LOG.md). Human review, device checks and itch.io submission are separate.
