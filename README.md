# DESYNC | Local integration

An editable, silent Godot 4.7.2 platformer prototype. Launch from the workspace root on Linux x86-64. The [integration report](INTEGRATION_REPORT.md) tracks the seven integrated ZIPs, four additional playable regions and missing encounters. See the [project snapshot](PROJECT_SNAPSHOT.md) for script signatures and the [local ZIP guide](INTEGRATION_GUIDE.md) for the next delivery.

## Run and verify

```bash
G="$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"
"$G" --version
"$G" --headless --path desync-starter --import
"$G" --editor --path desync-starter
"$G" --path desync-starter
./verify.sh
```

Use **Run Project (F5)** for the persistent application, camera, controls and session. Level scenes are individual editable fixtures. The root scripts also accept a full editor path in the GODOT environment variable. verify.sh checks imports, parses GDScript, loads scenes and runs regressions including fifteen keyboard playthroughs. It exits nonzero on failures. For a graphical run, change 60 to 30 or 120 as needed.

```bash
"$G" --path desync-starter --disable-vsync --max-fps 60 --script res://tests/world_route.gd
```

## Controls

| Keys | Action |
|---|---|
| A/D or arrows | Move. Push toward a wall to slide. |
| Space | Jump, air jump or wall jump. Release early for less height. |
| Shift | Horizontal dash |
| E | Use a gate, switch or lever, operate Core devices, knock, choose a side or close the Camp portal |
| Q | Replay in Dunes, shift in Mirror, transfer the Clockwork freeze, pulse or change to Past in the Core |
| F or Q | Pulse in Depths |
| J / K | Melee / ranged in the Silent Choir arena |
| R | Retry from the current checkpoint |
| Escape | Pause or resume. Use arrows and Enter or click menu buttons. |

The Camp has a movement practice area to the right. The first three gates to the right of spawn lead to the crystal regions in any order. In Forest, wait for the bridge and cross while active. In Dunes, record six seconds standing on either plate, press Q and reach the other one. In Mirror, leave the A ledge and switch after clearing the faint B obstruction. Each crystal region has an entrance return gate and an exit beyond the crystal.

- **Echoing Depths** is to the **left** of the Camp spawn by the fire. Press E. Go right and use F to reveal the hidden stones, then jump off the fragile one quickly. Run across the cracked tile and wait on the far side. The moving image trails the real pursuer by one second. For the optional Clockwork shortcut, go left from the Depths entrance and press E at the valve, then at the drain.
- **Bells**. Press E at Listen. Follow the numbers above the player and ignore the lamps. Press E at Answer to start, E at each bell in order and E at Answer again to submit. A wrong answer offers a replay.
- **Silent Choir**. Leave the marked strike zones, jump waves and use the SAFE lane. During recovery press F, face the OPEN bell, then press J up close or K at range. Jump for the high bell. Break three bells for the Sound bonus and continue right to Camp. A hit restarts from the arena checkpoint. The Sound and Timeline bonuses do not replace any of the three keys.
- **Clockwork Ruins** is the fourth gate to the right. E toggles the lift freeze field. Double jump to the checkpoint. Stand on a hub, face the next gear and press Q at OK. Jump to its tooth, then its hub. E resets at the first lever and repairs at the last. Repair opens the exit and persists for the run without awarding a crystal.
- **Fractured Timeline** is the fifth gate to the right. Q cycles Present → Future → Past. Plant the seed with E in Past, then climb in Future. Stop the crane in Past and cross the wall in Present. Restart the crane on the far side in Past and cross the bridge in Present. Use E at the tower door in Past, then ride the lift in Present. Jump across the Future debris to the summit.
- **Guardian**. Drop right into the arena in Future. Dodge the hammer, then press E on the yellow mark. In Past, press E at Feed 2. Return to Present. Jump over attacks and tap E near the Guardian when the Strike prompt appears. Six armor hits award a bonus crystal and open the right exit. A hit restarts the encounter from the summit.
- **The Core** opens at the sixth gate to the right with Forest, Dunes and Mirror. Press E on the starting ledge and Q to reveal the stones. Land on one before crossing. Use E to slow the orbit and E again to freeze at the top. Jump onto the aligned platform and across. At the station press Q for Past and E to freeze before contact. Press E at the pin, then Q to return to Present.
- **Rescue** takes place beyond the door. Press E twice in the middle about half a second apart. Press E at the side with three knocks. Walk left to the exit. Press E at the Camp portal to close it. The supplied rescue uses two logical survivors. The Core itself has no boss or crowd encounter yet.

Return to Camp from the pause menu at any time. Restart Run asks for confirmation. Progress lasts until restart or reload. Returning to the tab requires explicit resume.

## Editing and diagnostics

- Open `desync-starter/world/` and edit `camp.tscn`, `timeworn_forest.tscn`, `echoing_dunes.tscn`, `mirror_fracture.tscn` or `clockwork_ruins.tscn`. Depths uses `desync-starter/regions/depths/depths_greybox.tscn` with `b/depths_b.tscn`. The full Timeline is `desync-starter/regions/timeline/b/timeline_full.tscn`. The Core uses `desync-starter/regions/core/a/core_a.tscn` and `desync-starter/regions/core/b/core_b.tscn`. Move spawn markers and change camera width on the area. Keep support under all spawns.
- Resize the rectangle **shape** on each body, keeping unit transform scale and zero rotation. Paint the matching visual TileMapLayer separately with collision disabled. Switchable solids have their own physics layers. Keep the Echo plates separated and make their width match their visual cue.
- Tune `player/movement_default.tres` in the Inspector. The player's origin is its feet. All areas share one tuning set. The advanced movement switches are independent.
- F3 toggles the development overlay. While visible, 1–5 load Camp, Forest, Dunes, Mirror or Clockwork. Press B to enter Depths or C for an isolated Silent Choir preview. Repeat F3 then C to restore the previous run. Press T to travel to Timeline, or G to preview the Guardian at the summit. Repeat F3 then G to leave that preview. Press 6 to open The Core in a temporary test run with all three crystals. F3 then 6 again restores the previous run at its checkpoint. 7–9 toggle air jump, wall movement and dash. Brackets tune speed, minus/equal tune jump, and 0 restores defaults. These controls are disabled in release.
- For development geometry inspection, run `"$G" --path desync-starter --debug-collisions -- --inspection`. Keep diagnostic builds out of submission packages.

To start at the Depths entrance, run `"$G" --path desync-starter -- --depths`. Use F3 then C for the Silent Choir.

To start at the Timeline entrance, run `"$G" --path desync-starter -- --timeline`. Use F3 then G for the Guardian.

To start directly on the Core ledge in a debug window, run `"$G" --path desync-starter -- --core-preview`. Press E for Future, then Q to reveal the stones. The preview stays separate through retries and Camp returns. The release still requires the three earned crystals.

## Replace approved assets

See [asset credits](ASSET_CREDITS.md) for creators, licensing and mappings. Keep source ZIPs outside the project in assets_inbox/. Import only verified runtime PNGs into art/. In visuals/, edit the external SpriteFrames resources using **Add frames from a sprite sheet**. Inspect frame counts, margins, offsets and aliases in player_visual.tres. Change the TileSet atlas source and remap affected visual cells in the editor. Do not alter the player collider, respawn markers or puzzle scripts for art changes. Recheck alignment and movement. After human verification update credits and regenerate the approved file manifest with `find desync-starter/art -name '*.png' | sort | xargs sha256sum > runtime-assets.sha256`.

## Web release

```bash
./export-web.sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

Open http://127.0.0.1:8000/ in a fresh WebGL 2 desktop browser. The export script verifies assets and tests before producing build/DESYNC-integrated-web.zip with root index.html. It retains earlier builds separately. The runtime includes Godot's standard Web support files, including the engine's worklet scripts. The game has no audio assets or players.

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

See [integration tests](INTEGRATION_REPORT.md), [historical starter results](TEST_REPORT.md), [progress](PROGRESS.md) and [technical assistance log](AI_USE_LOG.md). Human review, device checks and itch.io submission are separate.
