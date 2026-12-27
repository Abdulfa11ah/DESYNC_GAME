# DESYNC

**Four worlds, four bosses and one gate at the right end of Camp.** Drop into a pit to travel. Hold Space as you approach the rim to jump across instead. The four destinations can be played in any order.

Defeat a boss and **walk over its crystal**. A defeated boss stays down for the run. If you return to Camp early, that pit leads back to the waiting pickup. Press E at the exit or use Return to Camp. At 4/4, stand beside the final gate and press E. Victory and Restart Run happen in Camp.

## Play locally

Open `desync-starter/project.godot` with Godot **4.7.2 stable** and press F5. F6 on a region skips the game host. For browser play, serve the prepared release from the repository root and open [localhost](http://127.0.0.1:8000/).

```bash
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

Click inside the game to focus it. The upper-right **••• Menu** or Esc pauses and opens the map. Use the arrows and Enter or the mouse. Controls lists the bindings and How to Play explains the current puzzle and fight. Esc backs out. Losing focus pauses the game until you explicitly resume. This is a silent keyboard game. Progress is in memory and resets on reload or confirmed restart.

| Keys | Action |
|---|---|
| A / D or left / right | Move and face. Hold toward a wall while falling to slide. |
| Space | Jump, jump again in air, or push off a wall. Release early for a shorter jump. |
| Shift | Dash in the facing direction. Land to recharge. |
| E | Use a nearby device, leave or open the final gate. |
| Q | World ability. See the table below. |
| F | Pulse in Depths. |
| J / K | Strike during an opening. K shoots in the Choir encounter only. |
| R | Retry from the last checkpoint. |
| Esc | Menu, back or resume. |

## Pit order from the campfire

| Pit | Route and boss |
|---|---|
| 1 · Echoing Depths | F or Q reveals stones. Lure the pursuer onto the cracked floor and repeat the numbered bells. Dodge the Silent Choir, pulse during recovery and use J or K on the revealed target. Jump to shoot high. |
| 2 · Fractured Timeline | Q cycles eras. Plant in the Past and climb in the Future. Use the levers and ride the powered lift in the Present. Inspect the Future hammer mark with E, cut its feed in the Past and strike the NightBorne Warrior after dodging in the Present. |
| 3 · Clockwork Ruins | Pass the moving platforms and run under the rising hammer. E fires the volley and E freezes it when all three show LOCK. Climb, stand on a hub and use Q on aligned gears. Repair with E. Freeze the Mecha-Stone Golem's shot with Q at LOCK, then approach and strike with J. |
| 4 · Echoing Dunes | Double jump the gap. Stand on plate A for six seconds, press Q, then run to B. Against the corrupted echo, leave your recorded path, dodge its replay, turn toward it and press J during the opening. |

## Set up a checkout

The Git project excludes the three licensed boss sheets and derived frame resources. An editor build without them uses diagnostic labels. The release build requires the real sheets. The prepared Web ZIP already contains the imported resources.

1. Install Godot 4.7.2 and matching Web templates. Set `GODOT` to the executable path if using a different install location from the one below.
2. Get the three free packs through their creator pages in [ASSET_CREDITS.md](ASSET_CREDITS.md). Put the originals in `assets_inbox/` as `Mecha-stone Golem 0.1.zip`, `NightBorne.zip` and `Dead.rar`. Keep them out of Git.
3. Run `python3 prepare-bosses.py` from the repository root. It uses Python 3, the standard library and `unrar` for the RAR. It checks sheet hashes and prepares the local SpriteFrames resources. If the original archives are absent, the same verified sheets in `desync-starter/art/bosses/` can be reused.
4. Run `./verify.sh` for the complete local regression suite. Run `./export-web.sh` to repeat preparation and testing and package `build/DESYNC-integrated-web.zip`. The Linux scripts use Bash, coreutils, grep, diff, find, zip, zipinfo and unzip. The output directory and tools stay local.

For itch.io, use the fresh release ZIP as a browser-playable HTML game. Start with a 960 × 540 embed and enable fullscreen. Test the private preview on another device before publication. Do not submit the internal preset, unpacked source assets, incoming ZIPs or older builds.

## Work on the game

See [project snapshot](PROJECT_SNAPSHOT.md), [integration guide](INTEGRATION_GUIDE.md), [change record](INTEGRATION_REPORT.md), [verification](TEST_REPORT.md), [progress](PROGRESS.md) and [technical assistance log](AI_USE_LOG.md). The original starter brief and earlier commits document previous builds.

F3 toggles diagnostics in an editor or debug run. While visible, 1–5 visit Camp and the four pits in order. B and T enter Depths and Timeline. C and G start isolated Choir and Guardian previews. Toggle F3 again and use the same shortcut to return. Keys 7–9 toggle air jump, wall moves and dash. Brackets adjust speed, minus and equals adjust jump, and 0 restores default movement. Release exports exclude the diagnostic scripts.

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
