# DESYNC | Project snapshot for four developers

**Local integration · 2026-12-26** · Open `desync-starter/project.godot` and run F5. `res://` is `desync-starter/`. Scripts, docs, source archives and backups outside this directory do not load as Godot game resources.

Camp links to three original crystal challenges, Clockwork Ruins, Fractured Timeline, Echoing Depths and the gated Core. The Timeline Guardian and Silent Choir award separate Timeline and Sound crystals. The three original keys still open the Core. Clockwork repair remains independent. The Core boss and full evacuation are pending.

Share this snapshot and the same working files with every contributor. [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md) covers local ZIP delivery, [INTEGRATION_REPORT.md](INTEGRATION_REPORT.md) records the import and test evidence, and [DESYNC-Codex-Starter.txt](DESYNC-Codex-Starter.txt) describes the original baseline. [Declarations](#declarations) contains exact source headers. [Runtime](#runtime), [Player](#player), [Maps](#maps), [Assets](#assets) and [Verification](#verification) describe how to use them.

## Ownership

Use a single writer per map root, with shared changes routed through the integration lead. The four regional roles below correspond to the intended destinations. The team has not assigned personal names here. The lead can also hold a map role. Keep the original maps available until the team approves an explicit replacement.

| Responsibility | Write set and boundary |
|---|---|
| Integration lead | `app/`, `player/`, `dev/`, `ui/`, `art/`, `visuals/`, shared `world/` files and components, Camp, `mechanics/region_mechanic.gd`, shared tests, project and export settings, packaging and docs. Maintains the original three maps and their mechanic folders unless separately delegated. |
| Echoing Depths | `regions/depths/`, `tests/test_depths.gd` and `tests/depths_route.gd`. Coordinate drain changes with the Clockwork owner. Echoing Dunes is a different map. |
| Clockwork Ruins | `world/clockwork_ruins.tscn`, `regions/clockwork/` and `tests/clockwork/`. Changes to Camp routing and shared run facts go through the lead. |
| Fractured Timeline | `regions/timeline/` including both sections, `tests/test_timeline.gd` and `tests/timeline_route.gd`. Coordinate the shared HUD, Camp access and crystal rules with the lead. |
| The Core | `regions/core/` and `tests/core/`. Coordinate requirements, rescue return, end conditions and the combined route with the lead. |

All other paths are read-only for the regional contributor. Keep each script with its `.gd.uid` and each PNG with its `.png.import`. No independent alteration of the eight-scene preload table, collision numbers, shared resources or runner. Include handoff dependencies, changed files, test results and unresolved conflicts with each ZIP.

## Build identity

| Setting | Verified value |
|---|---|
| Engine | Local Linux x86-64 binary `.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` reports `4.7.2.stable.official.ed1daf0bf`. Self-contained installation with `_sc_`. Standard GDScript project. |
| Project | `res://project.godot`, `config_version=5`, name `DESYNC`, features `"4.7"` and `"GL Compatibility"`, main scene `res://app/main.tscn`. Splash image hidden, reference `res://art/crystals/forest.png`. |
| Display | Logical 480×270, window override 960×540. Stretch `viewport`, aspect `keep`, scale mode `integer`. Each rendered frame `_fit_window` compares the physical window against the logical size, switching to fractional only if either dimension is too small. |
| Rendering | `gl_compatibility` for default and mobile, default canvas texture filter 0 (nearest), 2D transform pixel snap enabled. Clear color `Color(0.08,0.12,0.16,1)`. |
| Simulation | 60 physics ticks/s. Authored units are pixels, +x right, +y down, 16×16 tiles, unscaled geometry. Movement uses physics delta. Several clocks and text conversions assume exactly 60 Hz. |
| Runtime dependencies | Godot built-ins, GDScript, local scenes, resources and PNGs. No autoloads, plugins, C#, external game libraries, GDExtensions, runtime downloads, audio players or save files. Web focus handling uses the built-in JavaScript bridge and the standard page's `canvas` element. |
| Files under the project root | 227 source and metadata files excluding the import cache. 73 GDScripts with 73 UID sidecars, 36 scenes, 7 external resources, 18 PNGs with 18 import sidecars, project settings and export presets. |
| Web target | `res://export_presets.cfg` defines `Web` (runnable, excludes `tests/*,dev/*`) and `Web Internal` (non-runnable preset flag, excludes `tests/*`). Both use `all_resources`, empty include filter, threads and extensions off, canvas resize policy 2, canvas focus on start, icon export off, empty data favicon, PWA off. Single-threaded desktop WebGL 2 / WebAssembly target. |

## Runtime

### Scene tree and ownership of state

`res://app/main.tscn` persists. Its root is named `Main` and uses `res://app/main.gd`. There is no global `Main` type or singleton. The following paths are relative to this root. The names Main, HUD, Pause, Diagnostics, Mechanic and Echo in this guide refer to node instances. They are not static interfaces.

```text
Main                                Node, always processes
├── GameInput                       Node, GameInput
├── WorldSlot                       Node2D, pausable
│   └── Camp / Forest / Dunes / Mirror / Clockwork / Timeline / DepthsRegion / CoreA   one PlayArea
└── Interface                       CanvasLayer, layer 2
    ├── HUD                         Label, res://ui/hud.tscn
    ├── Pause                       PanelContainer, res://ui/pause_menu.tscn
    │   ├── Options                 Title, Resume, Camp, Restart
    │   └── Confirm                 Title, Cancel, Restart
    └── Diagnostics                 Label, res://dev/debug_overlay.tscn, debug builds only
```

- `Main` owns `AREAS` (eight preloaded PackedScenes), `DEFAULT_CONFIG`, a duplicated `tuning`, one `session`, `area`, `pending`, `controls`, `menu`, `debug_panel`, `inspecting`, `transfer` and `web_focus_callback`. The callback reference is retained on the host. See the declaration index for types and initializers.
- `RunState` is per-run. `region` and `checkpoint` start at `camp` and `Entry`. `crystals` stores true by StringName. `award` accepts each original key from `REGIONS` (forest, dunes, mirror) once and checks `BONUS_FLAGS` for optional awards. `timeline` requires `timeline.guardian` and `sound` requires `depths.choir`. Both are unique. `has_crystal` tests membership and `can_enter_core` requires all three plus no pending rescue or completed ending. `flags` stores `drain_open`, `depths.lure`, `depths.bells`, `depths.choir`, `timeline.seed`, `timeline.crossed`, `timeline.door`, `timeline.summit`, `timeline.guardian`, `clockwork.gears`, `core.crossing`, `core.pin` and `core.door` via `set_flag` and `has_flag`. `rescue_pending`, `rescue_arrived` and `game_complete` start false. All facts disappear on restart or reload.
- The 12 `class_name` definitions register types. None creates a process-wide game object. All script fields are listed below, including local mechanic state. No global event bus, global mutable script variables or persistent player node. Pause is the scene tree's `paused` property.
- `PlayArea` owns the active player, view, camera, optional mechanic, checkpoint and crystal, plus `reached` and `prompt`. `enter` receives a session and tuning, reads the session and assigns the tuning to the player. The Camp, Depths and Core subclasses also keep their run reference. The Core accepts a bound return callback. Mechanics use sibling paths or exported node references.

The input node runs `res://app/game_input.gd`. The session type lives in `res://app/run_state.gd`. HUD, Pause and Diagnostics use `res://ui/hud.gd`, `res://ui/pause_menu.gd` and `res://dev/debug_overlay.gd` respectively. The host calls their methods directly. No signal carries the HUD count or status.

### Shared signals and connections

Signal declarations below match the source. The pause buttons use the engine's built-in `pressed` signal. Connections are made in scripts.

| Emitter | Signal | Receiver on Main | Effect |
|---|---|---|---|
| PlayArea | `travel_requested(destination: StringName)` | `travel` | Select destination marker and queue replacement |
| PlayArea | `checkpoint_reached(marker: StringName)` | `_checkpoint` | Replace the active checkpoint name |
| PlayArea | `crystal_collected(region: StringName)` | `_collect` | Call the current session's `award` |
| PlayArea | `retry_requested` | `retry` | Reload active region and marker |
| Pause | `resume_requested` | `pause.bind(false)` | Resume and clear input |
| Pause | `return_requested` | `return_to_camp` | Resume and request Camp immediately |
| Pause | `restart_confirmed` | `restart` | New session, fresh tuning, Camp entry |

`Options/Resume` and `Options/Camp` emit the first two menu signals. `Options/Restart` calls `confirm(true)` and focuses `Confirm/Cancel`. Cancel or Escape in confirmation calls `confirm(false)` and focuses `Options/Resume`. `Confirm/Restart` emits the last signal. Escape on the main pause screen resumes. Both opening and closing pause clear the input dictionaries, release gameplay actions and zero the player's jump buffer. The scene tree freezes gameplay while paused. The always-processing host still handles Escape, presentation and the menu.

Window or application focus loss pauses the game. On Web, window blur, canvas blur and document visibility changes also route to `_browser_blur`. A visibility change to visible is ignored. Focus gain never resumes automatically.

### Travel, arrival, checkpoints and reset

Startup loads Camp Entry. `travel` selects a destination marker. `retry` uses the current marker. Both call `queue_area`, which ignores duplicates, rejects locked Core entry and warns on unknown IDs. The actual queue, routing and rescue request in `res://app/main.gd` are below.

```gdscript
func queue_area(id: StringName, marker: StringName) -> void:
	if pending:
		return
	if id == &"core" and not session.can_enter_core():
		return
	if not AREAS.has(id):
		push_warning("Unknown area: %s" % id)
		return
	pending = true
	_load_area.call_deferred(id, marker)

func travel(id: StringName) -> void:
	var marker := &"Entry"
	if id == &"camp" and session.region != &"camp":
		marker = &"from_core" if session.region == &"core" else session.region
	elif id == &"clockwork" and session.region == &"depths" and session.has_flag(&"drain_open"):
		marker = &"from_depths"
	elif id == &"depths" and session.region == &"clockwork" and session.has_flag(&"drain_open"):
		marker = &"from_clockwork"
	elif id == &"timeline":
		if session.has_flag(&"timeline.summit"):
			marker = &"Summit"
		elif session.has_flag(&"timeline.crossed"):
			marker = &"Crossed"
	elif id == &"core":
		marker = session.core_entry()
	queue_area(id, marker)

func begin_rescue_return() -> bool:
	if pending or session.region != &"core" or not session.can_enter_core():
		return false
	var section = area.mechanic.get("mounted")
	if not section or not section.opened or not session.has_flag(&"core.door"):
		return false
	var rescue = section.rescue
	if not rescue.pending or not rescue.found or not rescue.others_clear:
		return false
	if not rescue.EVACUEES.all(func(id): return rescue.crossed.has(id)):
		return false
	transfer = rescue
	session.rescue_pending = true
	queue_area(&"camp", &"from_core")
	return true
```

1. Main blocks new input, movement and additional queued loads while pending. `_load_area` instantiates the destination and checks its spawn. A missing ordinary marker logs an error and falls back to Entry. A missing rescue marker preserves the outgoing scene and invokes `transfer_failed`. All production scenes supply `Spawns` and `Entry`.
2. Controls clear. Main detaches the previous area and queues it for freeing. It assigns region and checkpoint, adds the incoming scene, sets the Core return callback where needed and calls `enter`. Child readiness runs before entry. Base entry applies tuning, copies the local marker position, resets velocity and configures the camera. It restores the Retry label and hides owned gems.
3. Main acknowledges a queued rescue only after Camp entry, while the outgoing node still exists. It connects the four PlayArea signals once per new area, clears pending and refreshes. Regular travel has no boolean result or arrival signal. Never keep old actors between maps.
4. R and falls replace the whole active map, resetting local clocks, masks, actors and charges. The active checkpoint and session facts survive. Camp trips to each original region, Depths and Clockwork use Entry. After `drain_open`, traveling directly between Clockwork and Depths selects `from_clockwork` or `from_depths` according to origin. Timeline revisits resume at Summit, Crossed or Entry. Core restores the farthest solved checkpoint via `core_entry`. A normal Core retreat goes to Camp `from_core` without marking rescue. Other regions return to the lowercase ID. R in Camp repeats its last arrival marker.
5. Restart Run requires confirmation and replaces both session and tuning. Restart is ignored during a pending transfer. `3/3` grants Core entry until rescue or completion. Free movement elsewhere remains available. Only the Camp portal interaction completes the run.

### One physics tick

`Main._physics_process` skips pending or paused work. Otherwise it consumes one input frame, calls `PlayArea.step` and refreshes the HUD and visible debug panel. Within `step` the order is significant.

1. The Core subclass handles its local controls before the base step unless retrying. Clear the prompt. R emits retry and returns before any movement or ability.
2. Optional `Mechanic.before_move` receives the input dictionary. `Runner.simulate` moves once. `PlayerView.advance` updates the pose and frame.
3. Sample `player.bounds()`. A fall emits retry and returns before post-move processing, checkpoint, gem or gate.
4. Optional `Mechanic.after_move` runs. Check checkpoint first, then collect a visible overlapping gem automatically by hiding it and emitting the area ID.
5. Inspect visible gates in child order. An interact edge invokes `use_gate` on the first overlapping destination. Default behavior emits travel. Camp intercepts Core requests to check access or close the portal. A gem can be collected on a travel tick.
6. The HUD shows the three-key count, excluding both bonuses. `+ Timeline` and `+ Sound` appear in Camp and their respective regions when earned. Timeline and Depths status use a second line. Base status prioritizes a gate prompt then mechanic text. Camp and Core override status for progression and cues. Functional English text is in the scenes and scripts.

## Player

### Instance and input

Every map instances `res://player/player.tscn` as a direct child named `Player`. From inside the Main script use `area.player`. In Forest the runtime node path relative to Main is `WorldSlot/Forest/Player`. The map's `Camera2D` is a sibling of Player. The body, view and camera have separate jobs.

```text
Player                      CharacterBody2D, Runner, res://player/player.gd
├── BodyShape               CollisionShape2D, RectangleShape2D 12×24 at (0,-12)
└── View                    Node2D, PlayerView, res://player/player_view.tscn
    └── AnimatedSprite2D    centered at (0,-16), starts on idle
```

The origin is the center of the feet. At (x,y) the standing body spans [x−6,x+6] and [y−24,y]. The computed `feet()` rectangle is 10×2, inset one pixel from either side at the bottom. All poses use the same collider. `floor_snap_length` is 0 and `floor_block_on_wall` is false. Outside the Timeline fight and the Depths bell room and arena the camera clamps `roundf(player.position.x) + 40` between 240 and `width - 240`, holds y at 135, uses limits (0,0) to (width,270) and has smoothing disabled.

All nine configured actions use `InputEventKey.keycode` with deadzone 0.5. No controller or touch bindings are provided. Pause menu navigation also uses built-in UI behavior.

| InputMap action | Keys and encoded values | Gameplay behavior |
|---|---|---|
| `move_left` | A 65, Left 4194319 | Negative horizontal axis |
| `move_right` | D 68, Right 4194321 | Positive horizontal axis |
| `jump` | Space 32 | Ground/coyote, wall or air jump. Hold for full rise. |
| `dash` | Shift 4194325 | Horizontal burst in facing direction |
| `interact` | E 69 | Gates, Forest switch, Clockwork freeze and levers, Core era/rate/interaction and Camp seal, Timeline use or strike, Depths valve, chase reset and bells |
| `ability` | Q 81 | Dunes replay, Mirror shift, Clockwork freeze transfer, Core pulse or Past toggle, Timeline era cycle or Depths pulse. |
| `retry` | R 82 | Reload active region and checkpoint |
| `pulse` | F 70 | Depths pulse, equivalent to Q there |
| `melee` | J 74 | Silent Choir short-range strike |
| `ranged` | K 75 | Silent Choir projectile |
| `pause` | Escape 4194305 | Handled by Main before gameplay capture |
| `debug_toggle` | F3 4194334 | Development overlay only |

`GameInput.capture` accepts non-echo key events for the first ten actions. `held` maps each reported keycode to its action. `edges` stores true per pressed action, so multiple presses of the same action before a tick coalesce. Release removes the key from `held`. `consume` hands off the old edges dictionary, replaces it, and adds `axis` (right minus left, −1/0/+1) and `jump_held` (bool). Missing edge keys mean false. Holding two keys for one direction retains the direction until both are released. Opposing directions cancel. `clear` releases the ten gameplay actions as well as clearing both dictionaries.

**Combat scope.** Two local encounters support combat. At the Timeline Guardian, E strikes during an opening after the correct feed is cut. In Depths, face the exposed bell and strike with J or fire with K. In either region overlapping a live attack triggers `retry_requested`. Dash is movement only. No general weapons, health, damage, immunity or inventory system. The original movement inputs are shared by every map.

### Movement values and priority

`res://player/movement_default.tres` references `res://player/movement_config.gd` without property overrides. The exported script defaults below therefore apply. Main duplicates this resource once per run and shares that copy across areas. The player also has a default resource for standalone fixtures.

| Group | Defaults in pixels and seconds |
|---|---|
| Run | Speed 145 px/s. Ground acceleration 1500 and brake 2000 px/s². Air acceleration 1100 and brake 900 px/s². Reversal rate 2400 px/s² on either surface. |
| Jump | Gravity 1000 px/s², terminal fall 480 px/s. Ground and air launches −310 px/s. Release multiplier 0.45. Coyote 0.10 s, buffer 0.12 s, air jump enabled. |
| Wall | Enabled. Slide cap 70 px/s, push 175 px/s away, lift −290 px/s, steering lock 0.10 s. |
| Dash | Enabled. 300 px/s for 0.11 s, fractional final tick. Unobstructed travel 33 px. |

- The first simulation tick tests downward support by 0.2 px. A jump edge refreshes `buffered` even during a dash. When free to steer, an axis updates facing. The jump test consumes a buffered press in priority order of floor or grace, a wall on a different side from `last_push_side`, then one available air jump. A wall jump faces away and locks steering. A successful jump clears grace and buffer and prevents starting a simultaneous dash.
- Otherwise a dash edge starts a ready, enabled dash. While active it overrides vertical velocity, suppresses gravity and walking, and scales speed down for the partial final tick. A wall in the dash direction ends it. End speed is clamped to run speed. A buffered jump can still expire during the dash.
- Normal movement approaches target speed using the relevant rate. A launch skips gravity that tick. Releasing jump while rising multiplies upward velocity once. Sliding requires enabled wall movement, airborne descent and axis toward the contacted wall. One `move_and_slide()` resolves motion. A ceiling cuts ascent. Wall contact cancels inward velocity.
- Leaving support gives coyote time. Ground contact restores air jump, clears the air pose and last wall side, and restores dash on a non-dashing grounded tick. Slide alone never refills it. State selection after movement is `DASH` while time remains, then `GROUNDED`, `WALL_SLIDE`, otherwise `RISING` for negative y velocity or `FALLING`.
- `use_terrain` replaces the **whole** body collision mask. On change, it rechecks grounded and wall contacts with 0.2 px probes. Losing support can start grace. The call does not reset momentum, dash time or remaining charges.

The recorded full jump rose **50.74 px** in the movement fixture. The regression permits a rise between 46 and 53 px. No independently measured wall-jump apex, double-jump apex or universal maximum safe gap is recorded. Air jump resets vertical speed, so total height depends on timing. Use the actual tested map gaps below and repeat traversal after any tuning change.

### Collision matrix

Layer numbers are one-based. Layer values and masks are decimal bitfields. These are scene defaults plus the player's runtime combinations.

| Layer | Value | Name | Mask | Bodies or zones |
|---:|---:|---|---|---|
| 1 | 1 | Common | 0 | Common solids, movers, pin platform, gear teeth and closed Core door |
| 2 | 2 | Player | 1 by default | Runner. Core Future uses 33, Present and Past use 1. Forest active 5, Dunes closed 9, Mirror A 17 or B 33. |
| 3 | 4 | Bridge | 0 | Forest temporary solid or Timeline Past barrier |
| 4 | 8 | Door | 0 | Dunes door or Timeline Future branches |
| 5 | 16 | RealityA | 0 | Mirror A solids or Timeline wall |
| 6 | 32 | RealityB | 0 | Mirror B solids, Core Future stones or Timeline bridge in separate maps |
| 7 | 64 | Interaction | 2 or 0 | Gate, Checkpoint, Switch and Timeline zones use 2. Clock fields, levers and Core zones use 0 with direct queries. |
| 8 | 128 | Plate | 2 | PlateA and PlateB |
| 9 | 256 | Echo | 128 | Echo's FootSensor only |
| 10 | 512 | Collectible | 2 | Crystal |
| 11 | 1024 | FallZone | 2 | FallZone |
| 12 | 2048 | TimelineDoor | 0 | Tower door while locked |
| 13 | 4096 | TimelineLift | 0 | Lift in Present |
| 14 | 8192 | TimelineDebris | 0 | Future platforms |
| 15 | 16384 | TimelineShortcut | 0 | Summit shortcut |
| 16 | 32768 | TimelineExit | 0 | Stairs after victory |
| 17 | 65536 | ChoirBell | 0 | Enabled on one exposed bell, only queried by Depths attacks |

The Depths pursuer is a second CharacterBody2D, layer 0 and mask 1 (0 when falling). It compares its current 24×40 rectangle to the Runner directly. Its delayed PlayerView has no collision. All Depths surface and gate solids use layer 1, mask 0. Hidden stones retain collision until collapse. The boss checks live rectangular hazards against player bounds in world coordinates.

`FixtureZone.contains` tests the global rectangle of `Shape` against an explicit body or feet rectangle. All these Area2D sensors have monitoring off. The echo sensor also has monitorability off. Positive overlap is required, flush contact is safe. The table alone does **not** authorize interactions. Code explicitly tests echo feet only against plates. `SolidGroup.intersects` scans enabled direct CollisionShape2D children. `SolidGroup.display` changes visibility and opacity only. Inactive solids remain on their layers and are excluded by the player's mask. A second physical actor would need its own filtering.

`ShapeBounds.of` assumes a RectangleShape2D and an identity global basis. Keep positive rectangle sizes, unit scale, zero skew/rotation and no mirrored collider parents. Change shape sizes in the Inspector. Visual tiles have collision disabled and must be repainted separately. Do not make terrain solid twice.

## Maps

### Shared area contract

All eight roots are Node2D with `res://world/area.gd` (PlayArea) or a subclass. Each supplies `id`, `title`, `width`, `Spawns`, `Gates`, `Player/View`, `FallZone` and `Camera2D`. The four original maps use a SolidGroup Terrain with separate visual tiles, 16 px side walls, a ceiling ending at y=0 and Entry (104,192). Keep Spawns untransformed because entry copies local coordinates. Clockwork uses a different floor and Core has Bounds and SafeLedges.

| Reusable scene | Local structure and effect |
|---|---|
| `res://world/components/gate.tscn` | `Gate` uses `gate.gd` extending `FixtureZone`, `Shape` 44×44 centered 22 px above the anchor and `Label`. Defaults to destination `camp`, title `Camp`. The label uses the exported title. |
| `res://world/components/checkpoint.tscn` | `Checkpoint` uses `zone.gd`, `Shape` 48×320 centered 160 px above the anchor and `Label`. The tall trigger catches jumps. Actual retry position comes from the separate marker. |
| `res://world/components/crystal.tscn` | `Crystal` uses `zone.gd`, `Shape` 22×34 centered 17 px above the anchor and `Gem` at (0,−20). Touch once. The visible flag gates collection. |
| `res://world/components/fall_zone.tscn` | `FallZone` uses `zone.gd`, `Shape` 4096×64 centered 32 px above the anchor. Placed at (width/2,330), so the danger strip covers y=266…330. |

The three original crystal regions also have `Spawns/Retry`, `Checkpoint`, `Crystal`, `Gates/Back`, `Gates/Exit` and a single `Mechanic` node. `res://mechanics/region_mechanic.gd` supplies empty pre- and post-move hooks and an empty status. The area drives it explicitly. No separate simulation loop or mechanic registration exists.

### Exact routes and markers

The first table uses x coordinates in pixels at y=192 for markers, gates, crystals and checkpoint anchors. Names are case sensitive. Original Camp gates and return markers use their lowercase ID in separate containers. Both gates in each original challenge return unconditionally. Depths, Clockwork and Core use the exceptions below. The pause menu also offers an unconditional return.

| ID and title | Root and scene | Width | Camp gate → Camp return | Entry | Retry and Checkpoint | Crystal | Back / Exit |
|---|---|---:|---|---:|---:|---:|---|
| `camp` · The Camp | `Camp` · `res://world/camp.tscn` | 1536 | Seven gates | 104 | — | — | — |
| `forest` · Timeworn Forest | `Forest` · `res://world/timeworn_forest.tscn` | 1424 | `forest` 160 → 116 | 104 | 560 | 1248 | 36 / 1360 |
| `dunes` · Echoing Dunes | `Dunes` · `res://world/echoing_dunes.tscn` | 1184 | `dunes` 288 → 244 | 104 | 400 | 1040 | 36 / 1120 |
| `mirror` · Mirror Fracture | `Mirror` · `res://world/mirror_fracture.tscn` | 1232 | `mirror` 416 → 372 | 104 | 560 | 1088 | 36 / 1176 |

| Additional map | Camp gate → return (y=192) | Local coordinates |
|---|---|---|
| `depths` · Echoing Depths · `DepthsRegion` · `res://regions/depths/depths_greybox.tscn` · 3208 px | `depths` 48 → `depths` 84 | y=208 for all. Entry 444, from_clockwork 164, section_2 976, section_3_door 1778, depths_arena 2428. Back 384, Drain 32, Exit 3140. |
| `clockwork` · Clockwork Ruins · `Clockwork` · `res://world/clockwork_ruins.tscn` · 1152 px | `clockwork` 544 → `clockwork` 500 | Entry (104,240), from_depths (112,240), Drain (248,240), Back (36,240), checkpoint and Retry (582,170), repaired Exit (1100,170) |
| `timeline` · Fractured Timeline · `Timeline` · `res://regions/timeline/b/timeline_full.tscn` · 2592 px | `timeline` 616 → `timeline` 580 | Entry (104,192), Back (36,192), NearSide (584,192), FarSide (744,192), Crossed (1232,192), Return (1408,192), TowerStart (1464,248), Summit (2080,64), Exit (2548,248) |
| `core` · The Core · `CoreA` · `res://regions/core/a/core_a.tscn` · 890 px | `core` 688 → `from_core` 644 | Entry and from_camp (30,200), Back (10,200), mid (245,200), pre_door (452,200), after_door (665,200) |

The following two excerpts from `res://world/timeworn_forest.tscn` show the working root and its entry marker. The scene binds external resource `1` to `res://world/area.gd`. Keep the names and local coordinate convention intact.

```text
[node name="Forest" type="Node2D" ]
script = ExtResource("1")
id = &"forest"
title = "Timeworn Forest"
width = 1424
```

```text
[node name="Spawns" type="Node2D" parent="."]


[node name="Entry" type="Marker2D" parent="Spawns"]
position = Vector2(104, 192)
```

For example, `Camp/Gates/forest` sends `forest`. `Forest/Spawns/Entry` is the destination. `Forest/Checkpoint` stores `Retry`, which resolves to `Forest/Spawns/Retry`. Both `Forest/Gates/Back` and `Forest/Gates/Exit` return to `Camp/Spawns/forest`. The Timeline return sits 36 px left of its gate and 36 px right of Clockwork. The Depths gate is left of the fire with its return 36 px to the right. Other Camp return anchors sit 44 px left of their gates, leaving 16 px horizontal clearance after subtracting half-widths 22 and 6. The three crystal regions and Clockwork start 68 px right of Back. Core overrides Back to 16×44, leaving 6 px clearance. Keep the editable override on export.

### The Camp

`res://world/camp.gd` extends PlayArea. On entry the portal label reflects access, pending rescue or completion. `use_gate` sends ordinary travel through its parent. After arrival the Core gate consumes E locally to set `game_complete` and clear `rescue_pending`. `rescue_arrived` remains true. The portal then stays closed for the rest of that run.

The campfire at (64,179) is an animated decoration. `Spawns/Entry` determines the initial location. No mechanic, saved checkpoint trigger or gem. Flat ground runs x=0…736 at y=192. Steps start at x=736,784,832 with tops y=176,160,144. The top platform ends at x=896. Ledges x=960…1040 and 1168…1232 have tops y=144, leaving 64 and 128 px practice gaps. Lower floor x=896…1536 at y=240 catches misses. Walls at x=1328…1360 and 1440…1472 rise to y=96. `Instructions` is a fixed CanvasLayer at layer 1 with `Controls1` and `Controls2`. `Practice`, `JumpTip` and `WallTip` are world labels.

### Timeworn Forest

`Mechanic` uses `res://mechanics/delay/delay_controller.gd` and expects sibling `Player`, `Switch` and `Bridge`. The movement gaps are x=224…288 (top y=192 to 176) and x=432…496 (176 to 192). `Switch` at (720,192) instances `res://mechanics/delay/delay_switch.tscn` with a 52×40 trigger, `Shape` and `Label`. `Bridge` instances `res://mechanics/delay/timed_bridge.tscn` at (784,192). Its `Block1` spans x=784…1136, y=192…208, with matching `Tiles`.

- `IDLE` hides the bridge, mask 1. E inside the switch at the start of a tick enters `PENDING` with `left=180`. Subsequent ticks count down. Repeated presses have no effect.
- At zero, an overlapping body enters `WAITING_CLEAR`. Keep testing every tick until clear. Touching the top edge is allowed. Then `ACTIVE` shows the bridge and sets mask 5 for 240 ticks, followed by `IDLE`. The status shows the delay, active time or clearance prompt. This is a local tick counter with no delayed callback.
- Existing sweep results cover 180 timings, with a furthest sampled reach of 287.75 px against a 352 px gap. This bounds the tested attempts only. Keep the switch reachable from Retry and retest any gap or movement changes.

### Echoing Dunes

`Mechanic` uses `res://mechanics/replay/replay_controller.gd`. It expects `Player`, `Player/View`, `Echo`, `PlateA`, `PlateB` and `Door` as paths from the area. A 128 px gap x=224…352 separates equal-height floors at y=192. Plates at (512,192) and (800,192) instance `res://mechanics/replay/plate.tscn` with a 32×4 `Shape`, `Label` and `Pad`. `res://mechanics/replay/door.tscn` at (896,0) contains `Block1` x=896…928, y=0…192 and `Tiles`. Initial player mask is 9.

- `EchoBuffer` stores 360 global positions, facing directions, clip names and frame indices in parallel arrays. `write` wraps, `count` saturates. Each post-move sample uses the live player's resolved sprite frame. Q before movement takes an independent chronological copy of available prior samples. Empty history does nothing. Short histories are allowed. New recording continues during playback.
- `res://mechanics/replay/echo.tscn` is a hidden Node2D at alpha 0.52 with a shared View and a `FootSensor/Shape` 10×2 at (0,−1) relative to its origin. It displays one stored transform and pose per physics tick. It never integrates physics. Input during playback cannot replace it. The last sample remains for one tick, then the next pre-move hook hides it, clears echo occupancy and releases playback.
- After movement, occupancy masks use 1 for player and 2 for echo, independent of physics layers. Labels show the occupant or both. Player and echo must occupy opposite plates simultaneously in either order. The latch hides the door and sets mask 1 for the attempt. Retry closes the door and clears both buffers. A reproducible solution is to wait six seconds on A, press Q and run to B. The HUD reports history and replay seconds.

### Mirror Fracture

`Mechanic` uses `res://mechanics/shift/reality_controller.gd` and expects `Player`, `RealityA` and `RealityB`. Gaps x=208…256 and 400…496 lead up to y=160 then back to y=192. Common floors x=496…704 and 992…1232 support the retry and destination. Both reality groups are `SolidGroup` nodes authored in the map with direct `Block1`, `Block2` and `Tiles` children.

- A has a platform x=704…800 at y=192…224 and a wall x=896…928 at y=0…288. B has a wall x=768…816 at y=0…288 and a landing x=896…992 at y=192…224. A starts solid (mask 17). The inactive group is visible at alpha 0.25.
- Q checks the **destination** group's enabled rectangles against the entire current player body before movement. Positive penetration rejects the change, preserving layer and mask. The feedback counter is 45 ticks and does not lock input. Exact edge contact is accepted. Success changes the mask to 33 for B or 17 for A and updates opacity. Position, velocity, charges and remaining dash time are preserved by the switch itself.
- Jump off A and shift while airborne between the barriers. At body center x=822 the left edge clears the B wall. The keyboard route shifts around x=842 and air jumps. There is no scripted airborne requirement. Geometry enforces the intended route. Retry starts in A.

### Echoing Depths

- `res://regions/depths/depths_region.gd` extends PlayArea. `Layout` at (384,208) preserves the supplied offsets. `Layout/MountB` at local (1504,0) holds exactly one editor instance of `res://regions/depths/b/depths_b.tscn`. The lure barrier stays shut if B is absent. `enter` restores flags, registers surfaces, binds the child, player and boss and connects signals. `step` first calls the base movement and gate checks, then runs local interactions, cues, pulse, surfaces, chase, trap, puzzle and boss. All advance only through Main. E at the valve (224,208) sets `drain_open` and exposes both E gates. Camp is always available via pause.
- F or Q sends a pulse. Range 640, near threshold 160, cooldown 1.5 s, first response 0.35 s and each next after 0.15 s, ordered by closest point on the responding surface. `pulsed` arms the real boss only during recovery. `responded` and `cue_emitted` identify source and order. Each stone is revealed for 2 s. Stone A x=624…720 and Fragile B x=768…864 are solid while hidden. A grounded landing on B starts a 0.7 s warning via `collapse_started`. Restore after 3 s with no overlapping Runner. The next safe ledge starts at x=912.
- First chase checkpoint at x=976. Reset with E at 1128 before solving. Approaching x=1358 within 50 starts a 0.6 s delay before pursuit at 90 px/s. History holds 61 transforms and directions, seeded on reset. Step labels indicate the real position every 0.4 s. Contact with that body requests retry. Cross the tile at x=1424…1520 and wait beyond it. The pursuer triggers `fell`, saves `depths.lure`, opens the barrier and falls. The tile comes back after 4 s once clear. The second checkpoint lies beyond the gate.
- The four bells are local to B, world origin (1888,208). Use E at Listen x=90. One beat per second, device numbers above the player tell the truth. The next lamp lights instead. E at Answer x=450 enters INPUT. Ring bells at 170,240,310,380 in the supplied order 3,1,4,2. E at Answer submits. LISTEN ignores E. A wrong attempt can be replayed at Answer. Correct submission sets `depths.bells`, opens Door and stores `depths_arena`. The camera pans to show both posts and all lamps. At x≥680 the gate at 590 closes and the shared camera zooms to 2/3 for the full arena.
- The Silent Choir cycles strike and wave. Avoid active rectangles and pulse during 2.5 s recovery. A returning echo opens one intact bell for 3 s. Face it and press J (40×48 box, 0.35 s cooldown) or K (12×12 shot, 520 px/s up to 420 px, 0.45 s cooldown). Jump to reach the upper bell. Only the exposed 30×30 target accepts `take_hit` once. The real machine changes slots among x=780,970,1160 after the first break. The two copies and delayed attack images cannot hurt or receive damage. Phase two cycles double strike, adjacent safe lane sweep (1.9 s warning), strike and wave. Warning zones are yellow, live zones red, safe lane green, echoes blue. The HUD reports bells remaining and timing.
- The last strike emits `defeated` then `cleared`. A sets `depths.choir` and emits `crystal_collected` with `sound`. The victory exit returns to Camp. Death or R rebuilds temporary state including unsolved attempts, boss health, hazards, pulse and shots. The drain, lure, solved bells and win persist through retries and visits. The handoff's sister clue remains empty pending team text.

### Clockwork Ruins

- `res://regions/clockwork/clockwork_area.gd` owns entry and connects `Clock.gears_repaired` once. Repair stores `clockwork.gears`, enables the Exit and updates lever labels. Re-entering restores that flag. Retry reconstructs moving elements. No crystal, enemy or boss is attached to this challenge.
- `res://regions/clockwork/clockwork_controller.gd` is the one Mechanic. It extends `res://regions/clockwork/a/clockwork_mechanic.gd`. It gives the editor-instanced Clock the same player, handles the left-side E toggle outside Back, the open Drain and the hubs, steps A, then steps the gears. The player moves once afterward. Time rates are local to mechanisms.
- `Fields` and `Movers` are offset +64 on x for entrance clearance. `res://regions/clockwork/a/clock_field.tscn` and `res://regions/clockwork/a/clocked_mover.tscn` supply the field and platform instances. Enabled overlaps resolve by freeze, then higher rank, then lexicographically smaller node name. Supported rates are 0, 0.25, 1, 2 and 4. Empty space runs at 1. Lift starts (184,224) with 72 px vertical travel. Shuttle starts (324,208) with 150 px horizontal travel. Rider movement uses bounded substeps. The entrance floor continues below the moving platforms. Double jump up to the first hub. There is no enforced lift objective in this delivery.
- `res://regions/clockwork/b/giant_clock.tscn` is `Clock` at (544,0), with three `res://regions/clockwork/b/gear.tscn` instances. From a fixed hub face the nearest gear ahead by more than 24 px. Q transfers one freeze. Gear index 2 starts held. AIM identifies the target, OK means a tooth is within 10° of the landing angle (180°), HELD marks a freeze. Each gear has four 32×8 teeth. E on the grounded reset lever restores gear phases before repair. E at the master lever repairs once. It checks the player position, grounded state and repair bit, with no additional puzzle history requirement.

### Fractured Timeline

- The registered full map inherits `res://regions/timeline/a/timeline_a_fixture.tscn` and instances `res://regions/timeline/b/section_b.tscn` at (1440,0). A supplies `res://regions/timeline/a/timeline_area.gd`, one player, camera, spawn nodes, gates and the shared fall zone. The inherited overrides move the right wall, center the fall zone, extend the spawn and gate sets and install the B controller. The original `MountB` and `from_clockwork` marker have no active train connection. `Return` leads to Camp. Use the full map for play.
- `res://regions/timeline/b/timeline_b_controller.gd` extends `res://regions/timeline/a/era_controller.gd`. `enter` calls `bind_session` after base spawn. `recovery_reached` forwards to `checkpoint_reached`. Q cycles Present → Future → Past → Present, with 12 ticks between attempts. Reject switches into solid bodies or while riding a moving lift. `era_changed` calls the Guardian’s `set_era` synchronously to cancel stale attacks. The player mask is common bit 1 plus active local groups. No other area's clock, powers or collision state is reused.
- E at the soil (220,192) in Past saves the seed. Climb the Future branches at x=316, 360 and 404. Cross the workshop, stop the crane in Past at x=624 and walk through the wall in Present. Before crossing the wall, a NearSide retry restores power. Beyond the wall, a FarSide retry keeps it off. Use the Past lever at x=800, then return to Present and cross the bridge. A solved crossing removes the wall and Past barrier and preserves the bridge in every era.
- The Past door switch at x=1480 opens the tower. In Present stand at x=1544 on the lift and press E. It travels from y=248 to 96 at 1 px/tick. Calls are at x=1600 and 1616. Cross the Future debris at x=1740, 1848 and 1948. Reaching the summit saves the checkpoint and enables the shortcut once clear of the player.
- `res://regions/timeline/b/guardian.gd` shares one encounter across eras. The camera frames the entire 464 px arena. Warning zones are yellow and active zones red. Present uses lunge, Future hammer. Dodge a hammer, press E at the marked impact point during recovery, then disable Feed 2 in Past. Wrong feeds are reversible. After the cut, Present adds shockwaves and Future adds debris with one safe lane. Use E within 48 px of the Guardian during recovery, once per opening, for six armor hits. The HUD reads `fraction()`. `bar_changed` also emits on identification, cut and successful strikes.
- `player_struck` requests retry. The hit, feed and armor state reset. The door and summit flags persist. `disarmed` calls `_on_disarmed`, which records `timeline.guardian`, emits `crystal_collected` with the bonus ID and `guardian_disarmed`, enables the right Camp exit and queues the stairs until clear. Interaction precedes the current tick's hazard check. Re-entry restores peace without another award. A confirmed restart clears all these run facts.

### The Core

- `res://regions/core/core_area.gd` is the PlayArea adapter. It supplies the B scene, host callback and signal wiring. `res://regions/core/a/core_a.gd` is the RegionMechanic. `activate(run.has_crystal, RunState.REGIONS)` uses real crystal IDs. The default `KEYS` values `sound`, `speed` and `timeline` are only defaults for standalone calls. A failed activation emits `return_requested`. Main guards access before spawning. `spawn_id` belongs to A and stops at pre_door. Production uses `RunState.core_entry` to include after_door.
- E on a safe ledge before the crossing toggles Future. Present Q emits `distant_cue`. Future Q reveals the stones at x=115 and 175 for 120 ticks. While in Future they stay solid after fading. Era changes require grounded safe ledges and entering Future rejects body overlap with a stone. Touch down on at least one stone and reach FarZone grounded. `crossing_solved` sets `core.crossing`, `scarf_clue` prompts the HUD and `checkpoint_requested` forwards `mid` through the area.
- E now cycles 1 → 0.25 → 0 → 1. `res://regions/core/a/pin_platform.gd` keeps a horizontal platform on a 40 px orbit around (355,240). `aligned` drives a 12-tick marker and `pin_cue`. No audio listener. Freeze within 18° of 270°, land on that frozen platform and reach ExitZone grounded. `pin_solved` sets `core.pin` and the checkpoint becomes `pre_door`. A direct jump skipping the required surface does not solve either puzzle. Use R if stranded.
- A instantiates `res://regions/core/b/core_b.tscn` once at `MountB` (470,200), invokes `bind_region` then emits `section_mounted`. `res://regions/core/b/core_b.gd` adds its floor to `extra_ledges` and listens to A's `stepped`, `era_changed` and `rate_changed`. The adapter calls `setup`, connects the door, checkpoint and rescue signals and restores the door. There is no second simulation loop.
- In B, Q switches Past/Present on safe ground. E at x=510 freezes or thaws the press. In Past the press takes 3 s to contact and holds 1 s at normal speed. Freeze before contact and use E at x=570 while grounded to remove the pin. Q back to Present clears the door at x=610. `door_opened` sets `core.door`, `checkpoint_requested` saves `after_door`. Restoring a solved door clears its layer without replaying the award.
- `res://regions/core/b/rescue.gd` has two survivor IDs, `sister` and `injured_villager`. **Temporary assumption** — no crowd or boss was supplied. Once through the opened door at x>650 the adapter sets `others_clear` and starts the search. In the middle of the room use E twice 10–90 physics ticks apart. `knock_cue` sends counts to the HUD, by default two on the left and three on the right. E at the three-knock side (x=870, left alternative x=680) emits `located`. A wrong choice is recoverable. Walk left to the threshold at x=630. B reports both survivors together there. They have no separate sprites, navigation or escort physics.
- `request_return` sets its local pending bit before calling Main. Main checks the active area, door flag, opened state, evacuation, discovery and both IDs. A refused or failed transfer emits `transfer_failed_notice`. Leave and re-enter the threshold to retry. The Camp arrival acknowledgment and manual seal are separate steps. Leaving before rescue resets local search progress, while the door and earlier facts persist. Camp return via pause never completes a rescue by itself.

## Assets

The source and license record is [ASSET_CREDITS.md](ASSET_CREDITS.md). It records CC0 1.0 and creator-page declarations of no generative AI for all five packs on 2026-12-25. [runtime-assets.sha256](runtime-assets.sha256) pins the 18 selected PNGs. Each matches a file in its original local archive byte for byte. This audit checked local records and bytes, without rechecking live license pages. `assets_inbox/` contains originals and unused material outside the Godot project. No approved starter pack is missing.

| Pack recorded in credits | Creator attribution | Selected files |
|---|---|---|
| [Sci-fi Lab Cyborg Platformer](https://foozlecc.itch.io/sci-fi-lab-cyborg) | aimen23b via Foozle | Five player sheets |
| [Critters – Flower Woods](https://foozlecc.itch.io/critters-flower-woods) | David on page, Baldur in readme, via Foozle | Terrain and background |
| [Cave and Desert Tileset](https://foozlecc.itch.io/cave-and-desert-tileset) | David on page, Baldur in readme, via Foozle | Terrain and six backdrop layers |
| [Chromatic Campfires](https://idylwild.itch.io/campfires) | Idylwild | Campfire sheet |
| [Animated Gems](https://karsiori.itch.io/free-pixel-art-gem-pack) | karsiori | Three gem sheets |

### Animation contract

The first six clips use `res://visuals/player_frames.tres`, the next uses `res://visuals/campfire_frames.tres` and the last three use `res://visuals/crystal_frames.tres`. Columns below are zero-based source cells, read left to right. All frames have duration multiplier 1.0. The sprite's frame **index** starts at zero within its clip.

| Actual clip | Runtime PNG | Sheet px | Cells used | Frames | FPS | Loop |
|---|---|---|---|---:|---:|---|
| `idle` | `res://art/player/idle.png` | 256×32 | 32×32, 0–7 | 8 | 8 | yes |
| `run` | `res://art/player/run.png` | 256×32 | 32×32, 0–7 | 8 | 13 | yes |
| `jump` | `res://art/player/jump.png` | 352×32 | 32×32, 2–5 | 4 | 14 | no |
| `fall` | `res://art/player/jump.png` | 352×32 | 32×32, 6–8 | 3 | 10 | no |
| `wall_slide` | `res://art/player/wall_slide.png` | 192×32 | 32×32, 0–5 | 6 | 9 | yes |
| `double_jump` | `res://art/player/double_jump.png` | 224×32 | 32×32, 0–6 | 7 | 16 | no |
| `fire` | `res://art/campfire/campfires.png` | 256×560 | 48×48, 0–3 at y=144 | 4 | 9 | yes |
| `forest` | `res://art/crystals/forest.png` | 180×30 | 18×30, 0–9 | 10 | 12 | yes |
| `dunes` | `res://art/crystals/dunes.png` | 180×30 | 18×30, 0–9 | 10 | 12 | yes |
| `mirror` | `res://art/crystals/mirror.png` | 180×30 | 18×30, 0–9 | 10 | 12 | yes |

`Runner.pose` selects grounded `run` when absolute horizontal speed exceeds 1, otherwise `idle`. Rising uses `jump` or `double_jump` according to `air_pose`. Other poses are `wall_slide`, `dash` and `fall`. `res://visuals/player_visual.tres` uses `res://visuals/player_visual_config.gd`, offset (0,−16), right-facing source and alias `dash` → `run`. There is no dash clip. `PlayerView` pauses automatic sprite playback, resolves aliases, falls back to `idle` for an unknown clip and advances frame time in physics ticks. `show_sample` sets flip, actual clip and frame directly, also for Echo. Preserve a valid idle and keep player and echo resources compatible. Campfire autoplays `fire`. The crystal defaults to `forest` until area entry selects its ID.

### Terrain and backgrounds

| Resource or texture | Dimensions and consumers |
|---|---|
| `res://visuals/flower_woods_tileset.tres` → `res://art/flower_woods/terrain.png` | 352×240, 32 defined atlas cells. Camp, Forest and bridge. |
| `res://art/flower_woods/background.png` | 512×256. Camp and Forest `Backdrop/Tree0` and `Tree2` use (96,0,80,96), `Tree1` uses (176,0,64,96). World-space sprites. |
| `res://visuals/cave_desert_tileset.tres` → `res://art/cave_desert/terrain.png` | 1024×576, 112 defined atlas cells. Dunes, door, Mirror, both realities, Clockwork and Depths. The new rooms also use direct terrain crops. The plate's `Pad` also samples (384,0,32,4) directly from this PNG. |
| `res://art/cave_desert/desert5.png`, `res://art/cave_desert/desert4.png`, `res://art/cave_desert/desert2.png`, `res://art/cave_desert/desert1.png` | 512×288 each, Dunes `Backdrop` in that order on CanvasLayer −2. Core reuses desert5 and desert4. |
| `res://art/cave_desert/underground5.png`, `res://art/cave_desert/underground3.png` | 512×512 each, Mirror `Backdrop` in that order on CanvasLayer −2. Clockwork, Depths and Timeline reuse both. |

Both TileSets use atlas source 0, tile and texture region size 16×16 and `use_texture_padding=false`. The original nine visual TileMapLayers contain 531 Camp, 363 Forest, 22 bridge, 396 Dunes, 24 door, 318 Mirror common, 48 A, 66 B and 102 Clockwork cells (1,870 total). Depths adds nine layers with 513 cells in A and four with 475 cells in B. These all use the approved terrain atlas. All 18 image imports use the texture importer, CompressedTexture2D, compression mode 0, no mipmaps and alpha border fixing. Godot recreates imported cache files on import.

**Replacement and jam boundary.** The integration lead coordinates any human-approved asset change. Keep the player collider and movement independent of sheet dimensions. Update the external frames, offsets, aliases, atlas mapping and direct sprite crops together. Review permissions, update credits and the manifest, then retest. The brief limits AI assistance to programming and debugging. No generated art, procedural replacement art, audio, voice or promotional material. Timeline uses approved Cave and Desert terrain and Underground backgrounds, the cyborg idle/run frames for the Guardian forms and the Mirror gem clip for its reward. Its functional hit zones are Control nodes. Depths uses the same approved terrain, Underground backgrounds, cyborg views for pursuer and Choir, Mirror gem for bell targets and Dunes gem for shots. Dedicated encounter art is pending. Silence is intentional. Collision inspection and text diagnostics are development aids only. They cannot repair a missing preloaded resource. Keep human creative work, disclosure review and submission with the team. See [AI_USE_LOG.md](AI_USE_LOG.md).

## Pending systems

| Missing delivery or capability | Boundary for later work |
|---|---|
| Depths final content | Provisional sequence and layout from the ZIP. Awaiting approved clue text, dedicated art and any audio. |
| Remaining Clockwork encounters and rewards | The drain now links to Depths. No train, Clockmaker boss, volley or boss reward. Current repair only opens the return gate. No implicit fourth crystal. |
| General combat and boss UI | Timeline and Depths use encounter-local attacks, checkpoint retries and stored defeat flags. General health, weapons and a shared boss bar remain pending. |
| Core boss and evacuation | Replace the temporary no-crowd assumption in `_room_controls` and paired threshold report in `_step` with actual encounter and survivor events. Preserve the guard, acknowledgment and seal tests. |
| Shared items and presentation | No cross-map power inventory, narrative bell sequence, dedicated character or encounter art, recorded audio, accessibility menu or disk saves. Use regional controls and approved assets only. |

## Integration risks

1. `Main.AREAS` includes eight destinations. `RunState.REGIONS` lists the three required crystal owners. Timeline and Sound are separate rewards. The HUD denominator is 3. `PlayArea.enter` runs before Main connects the area's travel, reward, retry and checkpoint signals. Use state restoration during entry. Do not rely on early emissions.
2. The same E edge passes through pre-move logic and post-move gates. Keep zones separate and test movement across the boundary on E. Q and mask writers must remain local to the active area. Timeline, Core and Mirror share bit 32 only because the maps never coexist.
3. A test scene running in the editor can retain nested collision overrides that disappear from an exported pack. Maintain editable paths on Clockwork fields, gear teeth and Core Back. Keep the release pack route test.
4. Camera bounds, marker coordinates and explicit rectangle checks are tied to the authored world space. Recheck rising, landing, freeze, high-speed carry and retry after a geometry or movement change. A keyboard solution demonstrates reachability, not the absence of all shortcuts.
5. Use one writer per shared asset and compare updates with the last delivered ZIP and the integrated version. Keep temporary data outside `res://`. Check the explicit folders in `verify.sh` and mandatory scene remaps in `export-web.sh` after adding a module.

## Verification

### Commands for the next developer

Run these from the workspace root on Linux. The self-contained editor's matching templates are under `.tools/godot-4.7.2/editor_data/export_templates/4.7.2.stable/` with `version.txt`, `web_nothreads_debug.zip` and `web_nothreads_release.zip`. [README.md](README.md) includes recovery commands and official digests. Import, verification and export write caches or build output.

```bash
G="$PWD/.tools/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"
"$G" --version
"$G" --headless --path desync-starter --import
"$G" --editor --path desync-starter
"$G" --path desync-starter
./verify.sh
```

Use F5. Running a single map alone omits Main's input, ticking and session setup. For a focused check after import, run one of the following.

```bash
"$G" --headless --path desync-starter --fixed-fps 60 --script res://tests/run.gd -- --sweep
"$G" --headless --path desync-starter --fixed-fps 60 --script res://tests/playthrough.gd -- --reverse
"$G" --path desync-starter --disable-vsync --max-fps 60 --script res://tests/playthrough.gd
"$G" --headless --path desync-starter --fixed-fps 60 --script res://tests/world_route.gd
"$G" --path desync-starter --debug-collisions -- --inspection
```

F3 toggles diagnostics in debug builds. While visible, 1–5 queue Camp, Forest, Dunes, Mirror or Clockwork at Entry. B travels to Depths, C toggles an isolated Silent Choir preview. Launch with `-- --depths` for the normal Depths entry. T travels to Timeline in the current run. G toggles an isolated Guardian preview at Summit. 6 toggles the Core preview. Any preview key restores the saved run if one is active. Launch with `-- --timeline` to start in Timeline in a debug build. 7–9 toggle air jump, wall moves and dash. Brackets change speed by 5 within 40…350. Minus/equal change ground jump speed by 10 within 100…600. 0 restores default tuning and reassigns it to the current player. The overlay shows area, checkpoint, FPS, position, velocity, state, contacts, charges, timers, tuning and mechanic status. Inspection adds a warning and labels. The release excludes `dev/`.

**Core preview** · Press F3 and then 6 in a debug build, or launch with `"$G" --path desync-starter -- --core-preview`. Diagnostics saves the current session, tuning and window title. A separate RunState receives the three test crystals and travels through the regular gated Core route. The overlay hides automatically. Camp returns and retries remain in the preview. F3 and then 6 again restores the original run and tuning and reloads its checkpoint. Temporary area state and exact player position are reset on that reload. The release has no preview code.

### Test coverage and reproduction

| File | What to inspect if a test fails |
|---|---|
| `res://tests/run.gd` | SceneTree harness, physics frequency, exact key list, scene sweep, map entry/return and gate clearance, resources, pose aliases, suite orchestration and exit status. |
| `res://tests/test_scenes.gd` | Recursive scene loading and instantiation, axis-aligned positive rectangles, populated noncolliding tile layers, valid atlas cells. |
| `res://tests/test_movement.gd`, `res://tests/fixtures/movement_fixture.tscn` | Static floor 400×32 at (0,16), wall 12×240 at (156,−120), Player at origin. Checks run, braking, dash, jump, charge, wall, grace, buffer, spawn and capability toggles. |
| `res://tests/test_delay.gd`, `res://tests/test_crossing.gd` | Countdown, pause, repeat presses, active duration, overlap and reset. Optional `--sweep` tests closed gap attempts and active bridge crossing. |
| `res://tests/test_replay.gd` | Buffer wrap and snapshot independence, empty and short replay, occupancy, repeat Q, cleanup, both plate orders, latch, retry, timed traversal. |
| `res://tests/test_reality.gd` | Overlap rejection, edge acceptance, velocity, resources, ongoing dash and three approach timings. |
| `res://tests/test_progress.gd` | Debug settings, Core preview entry and isolation, focus loss, all six region orders with fixture positioning, checkpoint, repeated award, fall, retry, return, revisit, cancel and confirmed restart. |
| `res://tests/playthrough.gd` | Independent keyboard-only forward and reverse routes including a fall, R, pause and 3/3. Reports failing tick, region, position and velocity. |

Additional checks for the integrated world

| Driver | Coverage |
|---|---|
| `res://tests/clockwork/a/test_rates.gd` and `res://tests/clockwork/a/sandbox.tscn` | Local clocks, overlapping fields, movement, riding and reset. |
| `res://tests/clockwork/b/test_gears.gd` and `res://tests/clockwork/b/sandbox.tscn` | Gear alignment, transfer, reset and repair. Optional `-- --search` recomputes landing attempts. |
| `res://tests/core/a/test_core.gd` and `res://tests/core/a/test_double.tscn` | Activation, safe era switching, visibility, pin, mount and checkpoints. |
| `res://tests/core/b/test_finale.gd` and `res://tests/core/b/test_double.tscn` | Press, door, rescue and transfer guards. |
| `res://tests/core/test_host.gd` | Runs inside the main suite. Gate and direct entry checks at 0–2, repeated awards, restore, single mount, proof, arrival and closure. |
| `res://tests/test_depths.gd` | Pulse timing, pause, visibility, restoration, lag, lure reset, preview isolation, duplicate hits, copies, bonus gating. |
| `res://tests/depths_route.gd` | Keyboard trip through the two-way drain, pit, chase, bells, boss, victory, revisit and restart. |
| `res://tests/test_timeline.gd` | Era safety, retries, lift obstruction, preview, all four attacks, interruption, safe lane and one-time bonus rules. |
| `res://tests/timeline_route.gd` | Keyboard route from Camp through the workshop, bridge, tower, Guardian, victory exit, revisit and restart. |
| `res://tests/world_route.gd` | Keyboard-driven path through Clockwork, three crystals, Core, rescue, closure and restart. Extends the original playthrough driver. |

`./verify.sh` uses Bash, Godot and standard shell utilities. It imports, parses all 73 scripts, runs the five suites with the movement sweep in the main harness, then exercises all five routes at fixed render cadences 30, 60 and 120 with physics at 60 Hz. `build/verification.log` is overwritten on each run. Record the first failing tick, map, marker, input, velocity, mask and mechanic state. Reproduce with the same tuning and cadence. Add a regression and repeat the combined suite.

### Web packaging and evidence

```bash
./export-web.sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:8000/`. The script checks the Godot version, approved hashes and regressions, exports with the Web preset, verifies scene remaps, exclusions and thread flag, runs world, Timeline and Depths drivers against the actual `index.pck`, includes `licenses/Godot-LICENSE.txt` and `licenses/Godot-COPYRIGHT.txt` and tests the ZIP. Use `build/DESYNC-integrated-web.zip` with root `index.html`. The original starter archive is historical.

**2026-12-26** · 870 checks, zero failures, 36 scenes. Fifteen fixed-cadence route passes. Forward 2,345 ticks, reverse 2,379, original integrated route 5,011, Timeline 3,645. Depths took 5,274, 5,279 and 5,200 ticks at 30, 60 and 120 FPS. Slot choices affect duration. All three long routes passed on exported data. Complete browser runs, live embed and human playtesting remain open. See [INTEGRATION_REPORT.md](INTEGRATION_REPORT.md).

## Declarations

Script-scope declarations and exact function headers copied from the integrated sources. Bodies, local variables and engine members are omitted. Underscore-prefixed methods and test helpers are internal. The index includes 73 scripts, 12 named types, 488 fields, 78 constants, 9 enums, 44 signal declarations and 440 function headers. Each script has a sibling file with the additional suffix `.uid`.

### `app/`

#### `res://app/game_input.gd`

```gdscript
class_name GameInput
extends Node
const ACTIONS = [&"move_left", &"move_right", &"jump", &"dash", &"interact", &"ability", &"retry", &"pulse", &"melee", &"ranged"]
var held := {}
var edges := {}
func capture(event: InputEvent) -> void:
func consume() -> Dictionary:
func clear() -> void:
```

#### `res://app/main.gd`

```gdscript
extends Node
const AREAS = {
	&"camp": preload("res://world/camp.tscn"),
	&"forest": preload("res://world/timeworn_forest.tscn"),
	&"dunes": preload("res://world/echoing_dunes.tscn"),
	&"mirror": preload("res://world/mirror_fracture.tscn"),
	&"clockwork": preload("res://world/clockwork_ruins.tscn"),
	&"depths": preload("res://regions/depths/depths_greybox.tscn"),
	&"timeline": preload("res://regions/timeline/b/timeline_full.tscn"),
	&"core": preload("res://regions/core/a/core_a.tscn")
}
const DEFAULT_CONFIG := preload("res://player/movement_default.tres")
var tuning: MovementConfig = DEFAULT_CONFIG.duplicate()
var session := RunState.new()
var area: PlayArea
var pending := false
var transfer: Node
@onready var controls: GameInput = $GameInput
@onready var menu := $Interface/Pause
var debug_panel
var inspecting := false
var web_focus_callback: JavaScriptObject
func _ready() -> void:
func _load_area(id: StringName, marker: StringName) -> void:
func _checkpoint(id: StringName) -> void:
func _collect(id: StringName) -> void:
func queue_area(id: StringName, marker: StringName) -> void:
func travel(id: StringName) -> void:
func begin_rescue_return() -> bool:
func retry() -> void:
func _input(event: InputEvent) -> void:
func _notification(what: int) -> void:
func pause(value: bool) -> void:
func return_to_camp() -> void:
func restart() -> void:
func _physics_process(dt: float) -> void:
func refresh() -> void:
func _bind_browser_focus() -> void:
func _browser_blur(args: Array) -> void:
func _process(_delta: float) -> void:
func _fit_window() -> void:
```

#### `res://app/run_state.gd`

```gdscript
class_name RunState
extends RefCounted
const REGIONS = [&"forest", &"dunes", &"mirror"]
const BONUS_FLAGS = {&"timeline": &"timeline.guardian", &"sound": &"depths.choir"}
var region: StringName = &"camp"
var checkpoint: StringName = &"Entry"
var crystals: Dictionary[StringName, bool] = {}
var flags: Dictionary[StringName, bool] = {}
var rescue_pending := false
var rescue_arrived := false
var game_complete := false
func has_flag(key: StringName) -> bool:
func set_flag(key: StringName) -> void:
func award(id: StringName) -> bool:
func has_crystal(id: StringName) -> bool:
func can_enter_core() -> bool:
func core_entry() -> StringName:
```

### `world/`

#### `res://world/area.gd`

```gdscript
class_name PlayArea
extends Node2D
signal travel_requested(destination: StringName)
signal checkpoint_reached(marker: StringName)
signal crystal_collected(region: StringName)
signal retry_requested
@export var id: StringName
@export var title: String
@export var width := 1440
@onready var player: Runner = $Player
@onready var view: PlayerView = $Player/View
@onready var camera: Camera2D = $Camera2D
@onready var mechanic: RegionMechanic = get_node_or_null("Mechanic")
@onready var checkpoint: FixtureZone = get_node_or_null("Checkpoint")
@onready var crystal: FixtureZone = get_node_or_null("Crystal")
var reached := false
var prompt := ""
func enter(session: RunState, tuning: MovementConfig) -> void:
func follow() -> void:
func step(frame: Dictionary, dt: float) -> void:
func use_gate(destination: StringName) -> void:
func status() -> String:
```

#### `res://world/camp.gd`

```gdscript
extends PlayArea
var run: RunState
func enter(session: RunState, tuning: MovementConfig) -> void:
func _update_portal() -> void:
func use_gate(destination: StringName) -> void:
func status() -> String:
```

#### `res://world/components/gate.gd`

```gdscript
extends FixtureZone
@export var destination: StringName = &"camp"
@export var title := "Camp"
func _ready() -> void:
```

#### `res://world/components/zone.gd`

```gdscript
class_name FixtureZone
extends Area2D
func contains(rect: Rect2) -> bool:
```

#### `res://world/shape_bounds.gd`

```gdscript
class_name ShapeBounds
extends RefCounted
static func of(node: CollisionShape2D) -> Rect2:
```

#### `res://world/solid_group.gd`

```gdscript
class_name SolidGroup
extends StaticBody2D
func intersects(rect: Rect2) -> bool:
func display(active: bool, faint := false) -> void:
```

### `player/`

#### `res://player/movement_config.gd`

```gdscript
class_name MovementConfig
extends Resource
@export_group("Run")
@export var speed := 145.0
@export var acceleration := 1500.0
@export var brake := 2000.0
@export var reverse := 2400.0
@export var air_acceleration := 1100.0
@export var air_brake := 900.0
@export_group("Jump")
@export var gravity := 1000.0
@export var terminal_speed := 480.0
@export var jump_speed := 310.0
@export var air_jump_speed := 310.0
@export_range(0, 1) var jump_cut := 0.45
@export var coyote_seconds := 0.1
@export var buffer_seconds := 0.12
@export var enable_air_jump := true
@export_group("Wall")
@export var enable_wall := true
@export var slide_speed := 70.0
@export var wall_push := 175.0
@export var wall_lift := 290.0
@export var steer_lock := 0.1
@export_group("Dash")
@export var enable_dash := true
@export var dash_speed := 300.0
@export var dash_seconds := 0.11
```

#### `res://player/player.gd`

```gdscript
class_name Runner
extends CharacterBody2D
enum State { GROUNDED, RISING, FALLING, WALL_SLIDE, DASH }
@export var config: MovementConfig
var state := State.FALLING
var facing := 1
var grounded := false
var first_step := true
var wall_side := 0
var last_push_side := 0
var air_ready := true
var dash_ready := true
var dash_left := 0.0
var grace := 0.0
var buffered := 0.0
var steer_left := 0.0
var jump_cuttable := false
var air_pose := false
func bounds() -> Rect2:
func feet() -> Rect2:
func _supported() -> bool:
func use_terrain(mask: int) -> void:
func _jump() -> bool:
func _walk(axis: int, dt: float) -> void:
func simulate(frame: Dictionary, dt: float) -> void:
func _sliding(axis: int) -> bool:
func pose() -> StringName:
```

#### `res://player/player_view.gd`

```gdscript
class_name PlayerView
extends Node2D
@export var appearance: PlayerVisualConfig
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var elapsed := 0.0
func _ready() -> void:
func show_sample(direction: int, animation: StringName, index: int) -> void:
func advance(direction: int, pose: StringName, dt: float) -> void:
```

### `visuals/`

#### `res://visuals/player_visual_config.gd`

```gdscript
class_name PlayerVisualConfig
extends Resource
@export var frames: SpriteFrames
@export var offset := Vector2(0, -16)
@export var faces_right := true
@export var aliases: Dictionary[StringName, StringName] = {&"dash": &"run"}
```

### `mechanics/`

#### `res://mechanics/delay/delay_controller.gd`

```gdscript
extends RegionMechanic
enum Phase { IDLE, PENDING, WAITING_CLEAR, ACTIVE }
@export var delay_ticks := 180
@export var active_ticks := 240
@onready var player: Runner = $"../Player"
@onready var bridge: SolidGroup = $"../Bridge"
@onready var switch_zone: FixtureZone = $"../Switch"
var phase := Phase.IDLE
var left := 0
func _ready() -> void:
func _set_phase(next: Phase, ticks: int) -> void:
func before_move(frame: Dictionary) -> void:
func status() -> String:
```

#### `res://mechanics/region_mechanic.gd`

```gdscript
class_name RegionMechanic
extends Node
func before_move(_frame: Dictionary) -> void:
func after_move() -> void:
func status() -> String:
```

#### `res://mechanics/replay/echo.gd`

```gdscript
extends Node2D
func display(history: EchoBuffer, index: int) -> void:
func feet() -> Rect2:
```

#### `res://mechanics/replay/echo_buffer.gd`

```gdscript
class_name EchoBuffer
extends RefCounted
const CAPACITY := 360
var positions := PackedVector2Array()
var facing := PackedInt32Array()
var clips: Array[StringName] = []
var frames := PackedInt32Array()
var count := 0
var write := 0
func _init() -> void:
func record(point: Vector2, direction: int, animation: StringName, frame: int) -> void:
func snapshot() -> EchoBuffer:
```

#### `res://mechanics/replay/replay_controller.gd`

```gdscript
extends RegionMechanic
const PLAYER := 1
const ECHO := 2
@onready var player: Runner = $"../Player"
@onready var view: PlayerView = $"../Player/View"
@onready var echo = $"../Echo"
@onready var a: FixtureZone = $"../PlateA"
@onready var b: FixtureZone = $"../PlateB"
@onready var door: SolidGroup = $"../Door"
var history := EchoBuffer.new()
var replay: EchoBuffer
var cursor := 0
var latched := false
var occupants_a := 0
var occupants_b := 0
func _ready() -> void:
func before_move(frame: Dictionary) -> void:
func after_move() -> void:
func _read(plate: FixtureZone) -> int:
func _labels() -> void:
func status() -> String:
```

#### `res://mechanics/shift/reality_controller.gd`

```gdscript
extends RegionMechanic
@onready var player: Runner = $"../Player"
@onready var a: SolidGroup = $"../RealityA"
@onready var b: SolidGroup = $"../RealityB"
var in_a := true
var blocked := 0
func _ready() -> void:
func _apply() -> void:
func before_move(frame: Dictionary) -> void:
func status() -> String:
```

### `regions/clockwork/`

#### `res://regions/clockwork/a/clock_field.gd`

```gdscript
extends FixtureZone
@export_enum("Grey 0x:0", "Blue 0.25x:1", "White 1x:2", "Orange 2x:3", "Red 4x:4") var kind := 2
@export var rank := 0
@export var enabled := true
@export var label_offset := Vector2(2, 0)
const RATES: Array[float] = [0.0, 0.25, 1.0, 2.0, 4.0]
const NAMES: Array[String] = ["0x", "0.25x", "1x", "2x", "4x"]
const TINTS: Array[Color] = [Color(0.6, 0.6, 0.6, 0.3), Color(0.2, 0.4, 1, 0.3),
	Color(1, 1, 1, 0.2), Color(1, 0.55, 0.1, 0.3), Color(1, 0.15, 0.15, 0.3)]
func _ready() -> void:
func rate() -> float:
func set_enabled(value: bool) -> void:
static func resolve(rect: Rect2, fields: Array) -> float:
static func _beats(a: FixtureZone, b: FixtureZone) -> bool:
```

#### `res://regions/clockwork/a/clocked_mover.gd`

```gdscript
extends StaticBody2D
const ClockField := preload("res://regions/clockwork/a/clock_field.gd")
const MAX_RATE := 4.0
const MAX_STEP := 2.0
@export var travel := Vector2(0, -72)
@export var speed := 30.0
var rate := 1.0
var distance := 0.0
var direction := 1
@onready var start := position
func bounds() -> Rect2:
func reset() -> void:
func step(dt: float, fields: Array, player: Runner) -> void:
func _move(target: Vector2, player: Runner) -> bool:
```

#### `res://regions/clockwork/a/clockwork_mechanic.gd`

```gdscript
extends RegionMechanic
@export var player: Runner
@export var fields_root: Node
@export var movers_root: Node
func before_move(_frame: Dictionary) -> void:
func reset() -> void:
func status() -> String:
```

#### `res://regions/clockwork/b/gear.gd`

```gdscript
extends Node2D
const ClockField := preload("res://regions/clockwork/a/clock_field.gd")
const MAX_STEP := 2.0
@export_enum("Grey 0x:0", "Blue 0.25x:1", "White 1x:2", "Orange 2x:3", "Red 4x:4") var kind := 2
@export var base_speed := 0.8 ## radians per second at 1x
@export var radius := 48.0
@export_range(0, 360) var start_degrees := 0.0
var angle := 0.0
var frozen := false ## Owned by the giant clock: at most one gear.
@onready var teeth: Array = $Teeth.get_children()
func _ready() -> void:
func reset() -> void:
func aligned(landing: float, tolerance: float) -> bool:
func step(dt: float, player: Runner) -> void:
func _offset(at: float, index: int) -> Vector2:
func _turn(next: float, player: Runner) -> bool:
```

#### `res://regions/clockwork/b/giant_clock.gd`

```gdscript
extends RegionMechanic
signal gears_repaired ## Emitted once. The host records clockwork.gears.
@export var player: Runner
@export var gears_root: Node
@export var hubs: SolidGroup ## Freeze can only be moved while standing here.
@export var reset_lever: FixtureZone
@export var master_lever: FixtureZone
@export var initial_held := 2
@export var landing_degrees := 180.0
@export var tolerance_degrees := 10.0
var held := 0
var target := -1
var repaired := false
func _ready() -> void:
func reset() -> void:
func on_hub() -> bool:
func is_aligned(index: int) -> bool:
func before_move(frame: Dictionary) -> void:
func _find_target() -> int:
func _hold(index: int) -> void:
func _show() -> void:
func status() -> String:
```

#### `res://regions/clockwork/clockwork_area.gd`

```gdscript
extends PlayArea
const REPAIR := &"clockwork.gears"
func enter(session: RunState, tuning: MovementConfig) -> void:
func _repair(session: RunState) -> void:
func _show_repair() -> void:
```

#### `res://regions/clockwork/clockwork_controller.gd`

```gdscript
extends "res://regions/clockwork/a/clockwork_mechanic.gd"
@onready var freeze: FixtureZone = $"../Fields/Freeze"
@onready var back: FixtureZone = $"../Gates/Back"
@onready var drain: FixtureZone = $"../Gates/Drain"
@onready var clock = $"../Clock"
func _ready() -> void:
func before_move(frame: Dictionary) -> void:
func status() -> String:
```

### `regions/core/`

#### `res://regions/core/a/core_a.gd`

```gdscript
extends RegionMechanic
signal return_requested ## A key is missing: the host sends the player to Camp.
signal distant_cue ## Present-day pulse.
signal scarf_clue ## Once, at the far side.
signal crossing_solved ## Host records core.crossing.
signal pin_cue ## Audible cue ID. The device marker appears on the same tick.
signal pin_solved ## Host records core.pin.
signal checkpoint_requested(marker_id: StringName)
signal section_mounted(section: Node)
signal era_changed ## Read `future` and `past`.
signal rate_changed(value: float)
signal stepped(frame: Dictionary) ## B ticks from this, so pause stops both.
const KEYS: Array[StringName] = [&"sound", &"speed", &"timeline"]
const STONE_LAYER := 32
const REVEAL_TICKS := 120
const PinPlatform := preload("res://regions/core/a/pin_platform.gd")
@export var player: Runner
@export var safe_ledges: SolidGroup ## Era changes are allowed only here.
@export var stones: SolidGroup
@export var platform: PinPlatform
@export var far_zone: FixtureZone
@export var exit_zone: FixtureZone
@export var b_scene: PackedScene ## Optional. Empty keeps the threshold closed.
@export var mount_b: Marker2D
var active := false
var future := false
var past := false
var extra_ledges: Array[SolidGroup] = [] ## B registers its safe floors.
var reveal_left := 0
var marker_left := 0
var crossed := false
var pinned := false
var armed := false ## True only while frozen inside the alignment window.
var mounted: Node
var used_stones := false ## Jumping the whole gap earns no progress.
var used_platform := false
func _ready() -> void:
func activate(has_crystal: Callable, required: Array = KEYS) -> bool:
func restore(was_crossed: bool, was_pinned: bool) -> void:
func reset() -> void:
func spawn_id() -> StringName:
func pulse() -> void:
func set_era(value: bool) -> bool:
func set_past(value: bool) -> bool:
func set_rate(value: float) -> void:
func before_move(frame: Dictionary) -> void:
func after_move() -> void:
func _mount() -> void:
func _on_aligned() -> void:
func _on_safe_ledge() -> bool:
func _apply_era(value: bool) -> void:
func _show() -> void:
func status() -> String:
```

#### `res://regions/core/a/pin_platform.gd`

```gdscript
extends StaticBody2D
signal aligned
@export var centre := Vector2(355, 240)
@export var radius := 40.0
@export var turn_speed := 3.0 ## radians per second at 1x
@export var pin_degrees := 270.0 ## 270 is the top of the circle.
@export var window_degrees := 18.0
@export_range(0, 360) var start_degrees := 90.0
var angle := 0.0
var rate := 1.0
func _ready() -> void:
func reset() -> void:
func in_window() -> bool:
func step(dt: float, player: Runner) -> void:
func _move(target: Vector2, player: Runner) -> bool:
func _place(target: Vector2) -> void:
```

#### `res://regions/core/b/core_b.gd`

```gdscript
extends Node2D
signal door_opened ## Once. The host records core.door.
signal checkpoint_requested(marker_id: StringName)
const Rescue := preload("res://regions/core/b/rescue.gd")
@export var press_seconds := 3.0 ## From rest to contact at 1x.
@export var hold_seconds := 1.0 ## Stays in contact, then starts over.
@onready var floors: SolidGroup = $Floor
@onready var door: StaticBody2D = $Door
@onready var rescue: Rescue = $Rescue
var core: Node ## Core A mechanic.
var player: Runner
var progress := 0.0 ## 1.0 is contact.
var held := 0.0
var rate := 1.0
var pin_removed := false
var opened := false
var retry_door := false
var requested := false ## Re-arm only after leaving the threshold on failure.
func bind_region(region: Node, who: Runner) -> void:
func setup(begin_return: Callable) -> void:
func restore(door_was_opened: bool) -> void:
func reset() -> void:
func _on_era() -> void:
func _open(announce: bool) -> void:
func _step(frame: Dictionary) -> void:
func _interact() -> void:
func _in(zone: FixtureZone) -> bool:
func _place() -> void:
func status() -> String:
```

#### `res://regions/core/b/rescue.gd`

```gdscript
extends Node
signal knock_cue(side: int, knocks: int) ## Play and show both, even when muted.
signal located
signal transfer_failed_notice
const ARRIVAL := &"from_core"
const EVACUEES: Array[StringName] = [&"sister", &"injured_villager"]
const MIN_GAP := 10 ## Ticks between the two deliberate knocks.
const MAX_GAP := 90
@export_enum("Left:-1", "Right:1") var true_side := 1
var started := false
var heard := false
var found := false
var pending := false
var arrived := false
var others_clear := false ## Phase 1 evacuation sets this.
var crossed := {}
var since_knock := -1
var begin_return := Callable() ## host.begin_rescue_return() -> bool
func tick() -> void:
func start() -> void:
func knock() -> void:
func choose(side: int) -> bool:
func evacuee_crossed(id: StringName) -> void:
func request_return() -> bool:
func acknowledge_arrival() -> void:
func transfer_failed() -> void:
func reset() -> void:
```

#### `res://regions/core/core_area.gd`

```gdscript
extends PlayArea
const SECTION := preload("res://regions/core/b/core_b.tscn")
const RATES := [1.0, 0.25, 0.0]
var begin_return: Callable
var run: RunState
var section
var rate_index := 0
var cue := ""
var cue_ticks := 0
var knocks := {}
@onready var core = $Mechanic
func enter(session: RunState, tuning: MovementConfig) -> void:
func _attach(room: Node) -> void:
func _door_open() -> void:
func _knock(side: int, count: int) -> void:
func _notice(message: String) -> void:
func step(frame: Dictionary, dt: float) -> void:
func _room_controls(frame: Dictionary) -> void:
func status() -> String:
```

### `regions/depths/`

#### `res://regions/depths/a/cracked_tile.gd`

```gdscript
extends "res://regions/depths/a/echo_surface.gd"
@export var restore_after := 4.0  ## Reopens the way back after a lure.
var pursuer: CharacterBody2D
var _used := false
func _shows_cracks() -> bool:
func tick(delta: float) -> void:
```

#### `res://regions/depths/a/depths_cues.gd`

```gdscript
extends Node2D
signal cue_emitted(cue_id: StringName, source_id: StringName, source_position: Vector2, order: int)
const Surface := preload("res://regions/depths/a/echo_surface.gd")
const ECHO_NEAR := &"depths.echo.near"
const ECHO_FAR := &"depths.echo.far"
const ECHO_FRAGILE := &"depths.echo.fragile"
const STEP_LEFT := &"depths.step.left"
const STEP_RIGHT := &"depths.step.right"
const STONE_WARNING := &"depths.stone.warning"
const CAPTIONS := {
	ECHO_NEAR: "Near", ECHO_FAR: "Far", ECHO_FRAGILE: "Fragile",
	STEP_LEFT: "< Step", STEP_RIGHT: "Step >", STONE_WARNING: "Jump!",
}
var echoes := PackedStringArray()
var _markers: Array[Dictionary] = []
static func caption(parent: Node, at: Vector2, message: String, font_size := 11) -> Label:
static func gem(parent: Node, at: Vector2, clip: StringName) -> AnimatedSprite2D:
func emit_cue(cue_id: StringName, source: CanvasItem, order: int = 0, show_marker: bool = true) -> void:
func tick(dt: float) -> void:
```

#### `res://regions/depths/a/depths_gate.gd`

```gdscript
extends Node2D
@export var size := Vector2(16, 320)
@onready var art: TileMapLayer = $Tiles
@export_flags_2d_physics var solid_layer := 1
var _shape: CollisionShape2D
var _open := false
func _ready() -> void:
func set_open(open: bool) -> void:
```

#### `res://regions/depths/a/depths_pulse.gd`

```gdscript
extends Node
signal pulsed(origin: Vector2)
signal responded(target: Node2D, cue_id: StringName, order: int)
const Cues := preload("res://regions/depths/a/depths_cues.gd")
@export var near_threshold := 160.0
@export var max_range := 640.0  ## 0 = unlimited.
@export var cooldown := 1.5
@export var response_delay := 0.35
@export var response_gap := 0.15  ## Spacing between echoes, nearest first.
@export var reveal_seconds := 2.0
var listener: Node2D
var cues: Node2D
var _targets: Array = []
var _pending: Array[Dictionary] = []
var cooldown_left := 0.0
func _ready() -> void:
func register_target(target: Node2D) -> void:
func unregister_target(target: Node2D) -> void:
func try_pulse() -> bool:
func reset() -> void:
func tick(delta: float) -> void:
```

#### `res://regions/depths/a/echo_pursuer.gd`

```gdscript
extends CharacterBody2D
signal fell
signal contact_hit(damage: int)
enum State { IDLE, CHASING, FALLING, GONE }
const Cues := preload("res://regions/depths/a/depths_cues.gd")
@export var body_size := Vector2(24, 40)
@export var speed := 90.0
@export var leash := Vector2(-80, 560)  ## Min and max X offset from spawn.
@export var start_delay := 0.6
@export var image_delay := 1.0
@export var step_interval := 0.4
@export var fall_seconds := 0.8
@export var contact_damage := 1
@export var contact_repeat := 1.0
@export var reset_depth := 400.0  ## Reset if it drops this far below spawn.
@export_flags_2d_physics var floor_mask := 1
var target: Runner
var cues: Node2D
var _state := State.IDLE
var _spawn := Transform2D.IDENTITY
var _history: Array[Dictionary] = []
var _face := 1
var _wait := 0.0
var _step_left := 0.0
var _contact_left := 0.0
var _fall_left := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _image: PlayerView
func _ready() -> void:
func reset(available: bool) -> void:
func activate() -> void:
func is_chasing() -> bool:
func fall() -> void:
func tick(delta: float) -> void:
func _move(delta: float) -> void:
func _footsteps(delta: float) -> void:
func _contact(delta: float) -> void:
func _show_image(sample: Dictionary, dt: float) -> void:
```

#### `res://regions/depths/a/echo_surface.gd`

```gdscript
extends Node2D
signal collapse_started(surface: Node2D)
enum State { SOLID, WARNING, COLLAPSED, RESTORING }
@export var surface_id: StringName = &""
@export var size := Vector2(96, 16)
@export var fragile := false
@export var always_visible := false  ## Stable retry ledges.
@export var responds_to_pulse := true
@onready var art: TileMapLayer = $Tiles
@export var warning_seconds := 0.7
@export var restore_seconds := 3.0
@export_flags_2d_physics var solid_layer := 1
var player: Runner
var _body: StaticBody2D
var _shape: CollisionShape2D
var _rect := RectangleShape2D.new()
var _state := State.SOLID
var _state_left := 0.0
var _reveal_left := 0.0
func _ready() -> void:
func can_echo() -> bool:
func is_fragile() -> bool:
func echo_distance(from: Vector2) -> float:
func on_echo(seconds: float) -> void:
func collapse(seconds_until_restore: float) -> void:
func tick(delta: float) -> void:
func _player_stands_here() -> bool:
func _is_clear() -> bool:
func _is_present() -> bool:
func _shown() -> bool:
func _shows_cracks() -> bool:
func _refresh() -> void:
```

#### `res://regions/depths/b/boss_bell.gd`

```gdscript
extends Area2D
signal struck(index: int)
var index := 0
var exposed := false
var _shape: CollisionShape2D
func setup(new_index: int, hit_layer: int, radius: float) -> void:
func set_exposed(value: bool) -> void:
func take_hit(_amount: int, _source: Node) -> bool:
```

#### `res://regions/depths/b/choir_bell.gd`

```gdscript
extends Node2D
const Cues := preload("res://regions/depths/a/depths_cues.gd")
@export var bell_id: StringName
@export var cue_id: StringName
@export_range(1, 4) var number := 1
var _struck_left := 0.0
var _lit_left := 0.0
var _lamp: Label
var _gem: AnimatedSprite2D
func _ready() -> void:
func strike() -> void:
func light(seconds: float) -> void:
func tick(dt: float) -> void:
```

#### `res://regions/depths/b/choir_combat.gd`

```gdscript
extends Node2D
const Cues := preload("res://regions/depths/a/depths_cues.gd")
const HIT_LAYER := 1 << 16
const RANGE := 420.0
const SHOT_SPEED := 520.0
var _melee_wait := 0.0
var _ranged_wait := 0.0
var _shots: Array[Dictionary] = []
var _slash: Label
func _ready() -> void:
func tick(player: Runner, frame: Dictionary, dt: float) -> void:
func _strike(at: Vector2, size: Vector2, player: Runner) -> bool:
func clear() -> void:
```

#### `res://regions/depths/b/depths_b.gd`

```gdscript
extends Node2D
signal cleared
signal puzzle_state_changed(state: int)
signal clue_revealed(text_id: StringName, text: String)
const Cues := preload("res://regions/depths/a/depths_cues.gd")
enum State { LISTEN, PRACTICE, INPUT, SOLVED }
const FLAG_BELLS := &"depths.bells"
const CRYSTAL := &"sound"
const CLUE_ID := &"depths.sister_clue"
@export_group("Four bells")
@export var bells_root: Node2D
@export var listen_post: Marker2D
@export var answer_post: Marker2D
@export var reference_sequence: Array[StringName] = []  ## Four bell IDs, from the team.
@export var light_sequence: Array[StringName] = []  ## Empty = a mismatch is derived.
@export var beat_seconds := 1.0
@export var use_reach := Vector2(32, 96)
@export_group("Arena")
@export var door: Node2D
@export var arena_gate: Node2D
@export var arena_checkpoint: Marker2D
@export var arena_trigger_x := 680.0
@export var boss: Node2D
@export_group("Team text")
@export var sister_clue := ""
var region: Node
var player: Runner
var state := State.PRACTICE
var attempt: Array[StringName] = []
var _lights: Array[StringName] = []
var _after_listen := State.PRACTICE
var _beat := -1
var _beat_left := 0.0
var _offer_replay := false
var _wrong_left := 0.0
var _bound := false
var _won := false
var _past_door := false
var _device: Label
func _ready() -> void:
func bind_region(new_region: Node, new_player: Runner) -> void:
func interact() -> void:
func start_listen() -> void:
func submit() -> void:
func tick(frame: Dictionary, delta: float) -> void:
func status() -> String:
func _play_beat(delta: float) -> void:
func _ring(bell: Node2D) -> void:
func _use_answer_post() -> void:
func _on_boss_defeated() -> void:
func _register_checkpoint() -> void:
func _set_state(value: State) -> void:
func _bell_by_id(id: StringName) -> Node2D:
func _bell_in_reach() -> Node2D:
func _in_reach(target: Node2D) -> bool:
func _problem() -> String:
func _mismatch(sequence: Array[StringName]) -> Array[StringName]:
```

#### `res://regions/depths/b/silent_choir.gd`

```gdscript
extends Node2D
signal defeated
signal health_changed(intact: int, total: int)
signal fight_changed(active: bool)
const BossBell := preload("res://regions/depths/b/boss_bell.gd")
enum Step { DORMANT, GAP, WARNING, ACTIVE, RECOVERY, OPENING, DEFEATED }
enum Attack { STRIKE, WAVE, DOUBLE, SWEEP }
const Combat := preload("res://regions/depths/b/choir_combat.gd")
const Cues := preload("res://regions/depths/a/depths_cues.gd")
const TOTAL := 3
const BELL_OFFSETS: Array[Vector2] = [Vector2(-44, -36), Vector2(0, -84), Vector2(44, -36)]
const BELL_RADIUS := 15.0
const RIPPLE_SECONDS := 1.2
const CUE_STRIKE := &"depths.choir.strike"
const CUE_WAVE := &"depths.choir.wave"
const CUE_SWEEP := &"depths.choir.sweep"
const CUE_OPEN := &"depths.choir.open"
@export_group("Arena")
@export var arena_left := 600.0
@export var arena_right := 1296.0
@export var slot_x := PackedFloat32Array([780.0, 970.0, 1160.0])
@export var home_slot := 2
@export_group("Timing (seconds)")
@export var intro_seconds := 1.2
@export var warn_seconds := 0.9
@export var second_warn_seconds := 0.7
@export var sweep_warn_seconds := 1.9  # A full lane at the shared Runner speed plus braking margin.
@export var hit_seconds := 0.25
@export var recovery_seconds := 2.5
@export var opening_seconds := 3.0
@export var gap_seconds := 0.8
@export var image_delay := 1.0  ## Harmless late copy of each attack.
@export_group("Attacks")
@export var strike_size := Vector2(96, 140)
@export var wave_size := Vector2(36, 24)
@export var wave_speed := 260.0
@export var sweep_height := 64.0
var region: Node
var player: Runner
var _step := Step.DORMANT
var _attack := Attack.STRIKE
var _attack_count := 0
var _volleys_left := 0
var _left := 0.0
var _active_seconds := 0.0
var _intact: Array[bool] = [true, true, true]
var _bells: Array = []
var _hazards: Array[Dictionary] = []
var _images: Array[Dictionary] = []
var _safe := Rect2()
var _slot := 2
var _copies := false
var _was_hit := false
var _armed := false
var _exposed := -1
var _ripple_left := 0.0
var _marker: Node2D
var _rng := RandomNumberGenerator.new()
var _combat := Combat.new()
var _actors: Array[PlayerView] = []
var _gems: Array[AnimatedSprite2D] = []
var _zones: Array[ColorRect] = []
var _labels: Array[Label] = []
var _hint: Label
func _ready() -> void:
func setup(new_region: Node, new_player: Runner) -> void:
func is_fighting() -> bool:
func start_fight() -> void:
func show_defeated() -> void:
func on_pulse(_origin: Vector2) -> void:
func can_echo() -> bool:
func is_fragile() -> bool:
func echo_distance(from: Vector2) -> float:
func on_echo(_seconds: float) -> void:
func tick(frame: Dictionary, delta: float) -> void:
func _advance(delta: float) -> void:
func _enter(step: Step, seconds: float) -> void:
func _next_attack() -> void:
func _warn(seconds: float) -> void:
func _add_hazard(rect: Rect2, speed: float) -> void:
func _go_live() -> void:
func _run_hazards(delta: float) -> void:
func _after_volley() -> void:
func _touches_player(rect: Rect2) -> bool:
func _expose() -> void:
func _hide_opening() -> void:
func _on_bell_struck(bell_index: int) -> void:
func _shuffle_origins() -> void:
func _go_home() -> void:
func _clear_hazards() -> void:
func _intact_count() -> int:
func _update_images(delta: float) -> void:
func _parent_2d() -> Node2D:
func _arena_position(at: Vector2) -> Vector2:
func _local_rect(rect: Rect2) -> Rect2:
func status() -> String:
func _build_indicators() -> void:
func _mark(index: int, rect: Rect2, color: Color, text: String) -> void:
func _show_state(dt: float) -> void:
```

#### `res://regions/depths/depths_region.gd`

```gdscript
extends PlayArea
const Cues := preload("res://regions/depths/a/depths_cues.gd")
const FLAG_DRAIN := &"drain_open"
const FLAG_LURE := &"depths.lure"
@onready var pulse := $Pulse
@onready var cues := $Cues
@onready var pursuer := $Layout/Pursuer
@onready var tile := $Layout/CrackedTile
@onready var section := get_node_or_null("Layout/MountB/DepthsB")
@onready var surfaces := $Layout/Surfaces.get_children()
var run: RunState
var _caught := false
func enter(session: RunState, tuning: MovementConfig) -> void:
func _refresh_gates() -> void:
func step(frame: Dictionary, dt: float) -> void:
func _near(marker: Marker2D, reach: float) -> bool:
func _on_contact(_damage: int) -> void:
func _on_warning(surface: Node2D) -> void:
func _on_lured() -> void:
func _on_clear() -> void:
func _frame_arena(active: bool) -> void:
func follow() -> void:
func status() -> String:
```

### `regions/timeline/`

#### `res://regions/timeline/a/era_controller.gd`

```gdscript
extends RegionMechanic
signal era_changed(era: Era)
signal recovery_reached(marker: StringName)
enum Era { PAST, PRESENT, FUTURE }
const ERA_NAMES: Array[String] = ["Past", "Present", "Future"]
@export var debounce_ticks := 12
@export var message_ticks := 60
@onready var player: Runner = $"../Player"
@onready var past_barrier: SolidGroup = $"../PastBarrier"
@onready var tree: SolidGroup = $"../FutureTree"
@onready var wall: SolidGroup = $"../Wall"
@onready var bridge: SolidGroup = $"../Bridge"
@onready var soil: FixtureZone = $"../Soil"
@onready var near_lever: FixtureZone = $"../NearLever"
@onready var far_lever: FixtureZone = $"../FarLever"
@onready var near_side: FixtureZone = $"../NearSide"
@onready var far_side: FixtureZone = $"../FarSide"
@onready var goal: FixtureZone = $"../Goal"
@onready var sapling: CanvasItem = $"../Sapling"
var era := Era.PRESENT
var seeded := false
var power := true
var crossed := false
var lever_used := false
var cooldown := 0
var message := ""
var message_left := 0
var marker: StringName = &"Entry"
var run: RunState
var extra: Array[Dictionary] = [] # Solids registered by section 3.
func _ready() -> void:
func bind_session(session: RunState) -> void:
func register_solid(group: SolidGroup, eras: Array[Era]) -> void:
func can_switch_to(target: Era) -> bool:
func _solids(target: Era) -> Array[SolidGroup]:
func _apply() -> void:
func before_move(frame: Dictionary) -> void:
func _switch(target: Era) -> void:
func _interact() -> void:
func after_move() -> void:
func _remember(next: StringName) -> void:
func _say(text: String) -> void:
func status() -> String:
```

#### `res://regions/timeline/a/timeline_area.gd`

```gdscript
extends PlayArea
@onready var eras = $Mechanic
func _ready() -> void:
func enter(session: RunState, tuning: MovementConfig) -> void:
func follow() -> void:
```

#### `res://regions/timeline/b/guardian.gd`

```gdscript
extends Node2D
signal player_struck(pattern: StringName)
signal bar_changed(fraction: float)
signal disarmed
enum Step { WAIT, ANTICIPATE, ACTIVE, RECOVER }
const PAST := 0
const PRESENT := 1
const FUTURE := 2
const LEFT := 688.0
const RIGHT := 1152.0
const FLOOR := 248.0
const LANE := 116.0 # Four debris lanes fill the arena.
@export_group("Ticks: anticipate, active, recover")
@export var lunge_ticks := Vector3i(45, 20, 60)
@export var hammer_ticks := Vector3i(50, 8, 120)
@export var shockwave_ticks := Vector3i(45, 90, 60)
@export var debris_ticks := Vector3i(60, 30, 60)
@export var gap_ticks := 40
@export_group("Progress")
@export_range(1, 20) var armor_hits := 6
@export_range(0, 2) var correct_feed := 1
@export_range(0.0, 1.0) var armor_share := 0.75 # Bar left after the feed is cut.
@onready var actor: PlayerView = $View
@onready var zones: Array[ColorRect] = [$Warning1, $Warning2, $Warning3]
@onready var prompt: Label = $Prompt
var era := PRESENT
var engaged := false
var identified := false
var feed_off := -1
var cut := false
var armor := 0
var peaceful := false
var step := Step.WAIT
var left := 0
var pattern: StringName
var turn := 0
var x := 1000.0
var from_x := 1000.0
var target := 1000.0
var safe_lane := 0
var hit := false
var opening := false
func _ready() -> void:
func set_era(value: int) -> void:
func cancel() -> void:
func make_peaceful() -> void:
func fraction() -> float:
func tick(body: Rect2) -> void:
func _ticks() -> Vector3i:
func _advance(body: Rect2) -> void:
func _begin(body: Rect2) -> void:
func _progress() -> float:
func _on_floor(center: float, width: float, height: float) -> Rect2:
func hazards() -> Array[Rect2]:
func _warnings() -> Array[Rect2]:
func identify(body: Rect2) -> bool:
func use_feed(index: int) -> String:
func is_near(body: Rect2) -> bool:
func strike(_kind: StringName) -> bool:
func _clear_indicators() -> void:
func show_state(body: Rect2) -> void:
```

#### `res://regions/timeline/b/timeline_b_controller.gd`

```gdscript
extends "res://regions/timeline/a/era_controller.gd"
signal guardian_disarmed
const LIFT_LOW := 248.0
const LIFT_HIGH := 96.0
const LIFT_SIZE := Vector2(48, 8)
@export var lift_speed := 1.0 # Pixels per tick.
@export var hit_means_retry := true # Stand-in until the host has health.
@export var interact_strikes := true # Stand-in until the player has attacks.
@onready var section: Node2D = $"../SectionB"
@onready var door: SolidGroup = $"../SectionB/Door"
@onready var lift: SolidGroup = $"../SectionB/Lift"
@onready var debris: SolidGroup = $"../SectionB/Debris"
@onready var shortcut: SolidGroup = $"../SectionB/Shortcut"
@onready var exit_stairs: SolidGroup = $"../SectionB/ExitStairs"
@onready var door_switch: FixtureZone = $"../SectionB/DoorSwitch"
@onready var call_low: FixtureZone = $"../SectionB/CallLow"
@onready var call_high: FixtureZone = $"../SectionB/CallHigh"
@onready var summit_zone: FixtureZone = $"../SectionB/Summit"
@onready var feeds: Array[FixtureZone] = [
	$"../SectionB/Feed1", $"../SectionB/Feed2", $"../SectionB/Feed3"]
@onready var guardian = $"../SectionB/Guardian"
@onready var exit_gate: FixtureZone = $"../Gates/Exit"
var door_open := false
var summit := false
var lift_goal := LIFT_LOW
var waiting: Array[SolidGroup] = [] # Added once they cannot trap the player.
func _ready() -> void:
func bind_session(session: RunState) -> void:
func _all_eras() -> Array[Era]:
func _apply() -> void:
func _open_door() -> void:
func _add_waiting() -> void:
func _moving() -> bool:
func _riding() -> bool:
func _move_lift() -> void:
func before_move(frame: Dictionary) -> void:
func _use_section() -> void:
func after_move() -> void:
func _local(body: Rect2) -> Rect2:
func _on_struck(_pattern: StringName) -> void:
func _on_disarmed() -> void:
func status() -> String:
```

### `ui/`

#### `res://ui/hud.gd`

```gdscript
extends Label
func refresh(area: PlayArea, count: int, timeline_crystal := false, sound_crystal := false) -> void:
```

#### `res://ui/pause_menu.gd`

```gdscript
extends PanelContainer
signal resume_requested
signal return_requested
signal restart_confirmed
func _ready() -> void:
func confirm(value: bool) -> void:
func escape() -> void:
```

### `dev/`

#### `res://dev/debug_overlay.gd`

```gdscript
extends Label
var saved_run: RunState
var saved_tuning: MovementConfig
var saved_title := ""
func _ready() -> void:
func _toggle_preview(game, destination := &"core") -> void:
func handle(event: InputEvent, game) -> void:
func refresh(level: PlayArea, checkpoint: StringName) -> void:
```

### `tests/`

#### `res://tests/clockwork/a/sandbox.gd`

```gdscript
extends Node2D
@onready var controls: GameInput = $GameInput
@onready var player: Runner = $Player
@onready var mechanic: RegionMechanic = $Mechanic
@onready var spawn: Vector2 = $Player.position
var paused := false
func _input(event: InputEvent) -> void:
func _physics_process(dt: float) -> void:
func tick(frame: Dictionary, dt: float) -> void:
```

#### `res://tests/clockwork/a/test_rates.gd`

```gdscript
extends SceneTree
const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
func _initialize() -> void:
func check(ok: bool, text: String) -> void:
func ticks(n: int, frame := {}) -> void:
func fresh() -> void:
func ride(lift: Node2D) -> void:
func run() -> void:
```

#### `res://tests/clockwork/b/sandbox.gd`

```gdscript
extends Node2D
@onready var controls: GameInput = $GameInput
@onready var player: Runner = $Player
@onready var mechanic: RegionMechanic = $Mechanic
@onready var spawn: Vector2 = $Player.position
var paused := false
func _input(event: InputEvent) -> void:
func _physics_process(dt: float) -> void:
func tick(frame: Dictionary, dt: float) -> void:
func retry() -> void:
```

#### `res://tests/clockwork/b/test_gears.gd`

```gdscript
extends SceneTree
const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var clock: Node
var emitted := 0
func _initialize() -> void:
func check(ok: bool, text: String) -> void:
func tick(frame := {}) -> void:
func fresh() -> void:
func place(at: Vector2) -> void:
func gear(i: int) -> Node2D:
func hop(x: float, hold: int) -> void:
func wait_aligned(i: int) -> void:
func cross(i: int, try: Array) -> void:
func arrived(x: float) -> bool:
func find_route() -> Array:
func run() -> void:
```

#### `res://tests/core/a/test_core.gd`

```gdscript
extends SceneTree
const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var core: Node
var player: Runner
var counts := {}
func _initialize() -> void:
func check(ok: bool, text: String) -> void:
func tick(frame := {}) -> void:
func fresh() -> void:
func place(x: float, y := 199.9) -> void:
func hop(x: float, hold := 14) -> void:
func walk(x: float) -> void:
func run() -> void:
func platform_reset() -> bool:
```

#### `res://tests/core/a/test_double.gd`

```gdscript
extends Node2D
const RATES: Array[float] = [1.0, 0.25, 0.0]
@onready var controls: GameInput = $GameInput
@onready var core: Node2D = $Core
@onready var player: Runner = $Core/Player
@onready var mechanic: RegionMechanic = $Core/Mechanic
var keys: Array = [&"sound", &"speed", &"timeline"] ## Debug run only.
var rate_index := 0
var paused := false
var note := ""
func _ready() -> void:
func _input(event: InputEvent) -> void:
func _physics_process(dt: float) -> void:
func tick(frame: Dictionary, dt: float) -> void:
func retry() -> void:
```

#### `res://tests/core/b/test_double.gd`

```gdscript
extends Node2D
@export var b_scene: PackedScene
@onready var controls: GameInput = $GameInput
@onready var player: Runner = $Core/Player
@onready var mechanic: RegionMechanic = $Core/Mechanic
var b: Node2D
var frozen := false
var paused := false
var transfers := 0
var cues := ""
func _ready() -> void:
func _input(event: InputEvent) -> void:
func _physics_process(dt: float) -> void:
func tick(frame: Dictionary, dt: float) -> void:
func retry() -> void:
```

#### `res://tests/core/b/test_finale.gd`

```gdscript
extends SceneTree
const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var b: Node2D
var doors := 0
func _initialize() -> void:
func check(ok: bool, text: String) -> void:
func tick(frame := {}) -> void:
func wait(n: int) -> void:
func walk(local_x: float) -> void:
func press() -> void:
func fresh() -> void:
func open_door() -> void:
func run() -> void:
```

#### `res://tests/core/test_host.gd`

```gdscript
extends RefCounted
func test(t) -> void:
```

#### `res://tests/depths_route.gd`

```gdscript
extends "world_route.gd"
func require(ok: bool, message: String) -> void:
func play() -> void:
func drain() -> void:
func crossing() -> void:
func chase() -> void:
func bells() -> void:
func until_step(step: int, limit := 320) -> void:
func avoid_strike() -> void:
func break_bell() -> void:
func fight() -> void:
```

#### `res://tests/playthrough.gd`

```gdscript
extends SceneTree
var game
var tick := 0
var order := [&"forest", &"dunes", &"mirror"]
func _initialize() -> void:
func fail(message: String) -> void:
func wait_ticks(count: int) -> void:
func key(code: Key, down: bool) -> void:
func tap(code: Key) -> void:
func right_to(x: float) -> void:
func walk_to(x: float) -> void:
func gate(name: String, destination: StringName) -> void:
func jump_at(x: int, double_x := 0) -> void:
func play() -> void:
func collect_regions() -> void:
```

#### `res://tests/run.gd`

```gdscript
extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:
func check(ok: bool, description: String) -> void:
func run() -> void:
```

#### `res://tests/test_crossing.gd`

```gdscript
extends RefCounted
func test(t) -> void:
```

#### `res://tests/test_delay.gd`

```gdscript
extends RefCounted
func test(t) -> void:
```

#### `res://tests/test_depths.gd`

```gdscript
extends RefCounted
const DT := 1.0 / 60
var echoes: Array = []
func _press(app, code: Key) -> void:
func test(t) -> void:
```

#### `res://tests/test_movement.gd`

```gdscript
extends RefCounted
var p: Runner
var tree: SceneTree
func step(frame := {}) -> void:
func test(t) -> void:
```

#### `res://tests/test_progress.gd`

```gdscript
extends RefCounted
func key(code: Key, down := true) -> InputEventKey:
func test(t) -> void:
func _test_core_preview(t, app) -> void:
```

#### `res://tests/test_reality.gd`

```gdscript
extends RefCounted
func test(t) -> void:
```

#### `res://tests/test_replay.gd`

```gdscript
extends RefCounted
func test(t) -> void:
```

#### `res://tests/test_scenes.gd`

```gdscript
extends RefCounted
func test(t) -> void:
func _scan(path: String, result: Array[String]) -> void:
```

#### `res://tests/test_timeline.gd`

```gdscript
extends RefCounted
var hits: Array[StringName] = []
func _press(app, code: Key) -> void:
func test(t) -> void:
func _test_guardian(t) -> void:
```

#### `res://tests/timeline_route.gd`

```gdscript
extends "world_route.gd"
func require(ok: bool, note: String) -> void:
func change_era() -> void:
func play() -> void:
func workshop() -> void:
func crane() -> void:
func tower() -> void:
func wait_attack(boss, phase: int, remaining := -1) -> void:
func fight() -> void:
```

#### `res://tests/world_route.gd`

```gdscript
extends "playthrough.gd"
var failed := false
func fail(message: String) -> void:
func check_world(id: StringName) -> void:
func play() -> void:
func reach_clock() -> void:
func hop(x: float, hold: int) -> void:
func cross_gears() -> void:
func rescue_route() -> void:
```
