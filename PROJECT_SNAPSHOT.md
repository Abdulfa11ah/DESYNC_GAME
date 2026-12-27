# DESYNC project snapshot · four-world build

**27 December 2026.** Use this with the current source tree. `res://` is `desync-starter/`. Open `project.godot` there and run F5. The earlier eight-area build is archived in Git at `b54d493`. Older progress entries and the original starter text are historical. The game now ends in Camp.

## Ownership

| Developer | Owned paths under the project root |
|---|---|
| A | `app/`, `player/`, `dev/`, `world/camp.*`, `world/components/`, shared `world/*.gd`, `mechanics/region_mechanic.gd`, shared tests and configuration. Also repository docs, manifests, packaging and integration. |
| B | `world/clockwork_ruins.tscn`, `regions/clockwork/`, `tests/clockwork/` and `tests/clockwork_route.gd` |
| C | `regions/depths/`, `regions/timeline/`, their `test_*.gd` and `*_route.gd` files, `art/`, `visuals/` and repository script `prepare-bosses.py` |
| D | `world/echoing_dunes.tscn`, `mechanics/replay/`, `ui/`, `tests/test_menu.gd`, `tests/test_replay.gd` and `tests/dunes_route.gd` |

Shared integration points have a single writer. Coordinate the drain between B and C. A owns `app/main.tscn` even when D updates the pause panel. See [the guide](INTEGRATION_GUIDE.md) for workflow and targeted test commands.

## Build identity

- Godot `4.7.2.stable.official.ed1daf0bf`, Linux x86-64, standard GDScript. Project format 5, features 4.7 and GL Compatibility. Main scene `res://app/main.tscn`. Boot image disabled. No autoloads, plugins, C#, extensions, network services, disk saves or audio players.
- 480 × 270 logical pixels with a 960 × 540 window override, viewport stretch, keep aspect, integer scaling. Smaller frames use fractional scaling. For the Web build the visible frame dimensions determine the threshold, including high-density displays. GL Compatibility for desktop and mobile, nearest filtering, pixel-snapped transforms. Default clear color is `Color(0.08, 0.12, 0.16, 1)`.
- Fixed 60 Hz physics. Pixels increase right and down. Movement units are pixels per second. Replay counts and some display conversions depend on 60 physics ticks. Do not change this to adjust difficulty.
- `export_presets.cfg` contains Web and Web Internal. Both use all resources, no threads or extensions, no PWA, canvas resize policy 2 and initial canvas focus. Web excludes tests and dev. Web Internal excludes tests and is for local diagnostics only. Use the root `export-web.sh` to validate assets and the packed game.
- The fully prepared tree has 74 GDScripts and 74 UID files, 31 scenes including fixtures and diagnostics, 10 external resources, 22 PNGs with 22 import sidecars and two configuration files. Nine local files for the licensed views are excluded from Git. Use the [checkout instructions](README.md) to restore them.

## Runtime

`Main` is an always-processing Node. `GameInput` buffers keyboard state. `WorldSlot` is a pausable Node2D with exactly one active `PlayArea`. `Interface` is a CanvasLayer containing `HUD`, `Menu`, `Fade` and `Pause`. The debug overlay loads only if the build and resource allow it. Main holds a duplicate of `player/movement_default.tres`, one `RunState` and the active area. There is no global player, global combat API, event bus or second simulation loop.

1. `Main._input` handles pause and diagnostics before `GameInput.capture`. Key echo is ignored. `consume` returns a Dictionary of pressed edges with `axis` and `jump_held`. Held keys are tracked by keycode, so releasing one alias keeps the other active. Input clears on pause, travel and restart.
2. `Main._physics_process` skips paused or pending states. Otherwise it consumes one frame, calls `area.step` and refreshes the HUD. Ordinary areas call `RegionMechanic.before_move`, simulate the Runner, advance its view, check pits and falls, call `after_move`, then process checkpoint, crystal and gate contact. Depths extends the area step directly. No separate timer owns the run.
3. The area emits `retry_requested`, `travel_requested`, `checkpoint_reached` and `crystal_collected`. Only Main swaps scenes. `queue_area` sets `pending` and `area.leaving` before deferring a physics tween. A normal fade lasts 0.15 seconds out and 0.18 seconds in. Retry uses 0.045 and 0.054 seconds. It validates the marker, removes the previous area, queues it for deletion and instantiates the next under WorldSlot. Missing markers log an error and recover at the current entry if available.
4. `Pause` emits `resume_requested`, `return_requested` and `restart_confirmed`. The menu opens on Map, reads progress and input mappings, and offers per-location help. Esc cancels confirmation, backs out of help or resumes. Focus loss stops physics and a pending fade. Browser events use JavaScriptBridge for blur and visibility. Only explicit resume restarts movement.
5. The boss calls the shared completion path. `RunState.mark_boss_defeated` is idempotent. `PlayArea.complete_boss` shows the crystal, remembers existing overlap and makes Reward the recovery point. Only fresh contact with the real player calls `RunState.award`. The exit becomes visible once collected. The HUD reports the named pickup for two seconds. The Camp `finished` signal pauses on victory. Confirmed restart replaces the session and tuning and loads Camp at Entry.

## Travel and persistence

`RunState.region` and `checkpoint` hold the current location. `flags` stores completed facts and `crystals` stores collected world IDs. Both are typed dictionaries of StringName to bool, with membership meaning true. `game_complete` prevents a second victory. All are session-only.

| Area ID and packed scene | Markers under Spawns | Persistent facts |
|---|---|---|
| `camp` · `world/camp.tscn` | Entry, depths, timeline, clockwork, dunes | Four pit returns, final gate uses all four IDs |
| `depths` · `regions/depths/depths_greybox.tscn` | Entry, from_clockwork, section_2, section_3_door, depths_arena, Reward | `depths.lure`, `depths.bells`, `depths.choir`, `drain_open` |
| `timeline` · `regions/timeline/b/timeline_full.tscn` | Entry, from_camp, from_clockwork, NearSide, FarSide, Crossed, TowerStart, Summit, Reward | `timeline.seed`, `timeline.crossed`, `timeline.door`, `timeline.summit`, `timeline.guardian` |
| `clockwork` · `world/clockwork_ruins.tscn` | Entry, from_depths, Volley, Retry, Arena, Reward | `clockwork.volley`, `clockwork.gears`, `clockwork.golem`, `drain_open` |
| `dunes` · `world/echoing_dunes.tscn` | Entry, Retry, Arena, Reward | `dunes.door`, `dunes.echo` |

Some marker names are inherited from the handoffs. `RunState.arrival` is authoritative. Camp uses the departed region ID. Waiting rewards take priority over the open drain. Next come drain travel, then Timeline Summit or Crossed, and uncollected-world recovery at the Depths arena, Clockwork Arena or Retry, or Dunes Arena. Other entries start at Entry. Retry uses the current checkpoint unless a reward is waiting. Solved facts persist through reloads and puzzle hazards reset. Exits use E. The pause menu always offers retreat from a region once travel finishes.

Camp starts at (104, 192). The four gaps have centers x = 296, 520, 744 and 968 and width 48. The descending feet must cross y = 216 with horizontal overlap. Pit labels identify waiting or collected crystals. Safe returns are 72 px past the center. The right gate at x = 1392 shows missing worlds and has four gem indicators. Only a grounded E press with every physical pickup opens it. No destination loads after victory.

## Player and inputs

`Runner` is a CharacterBody2D with a 12 × 24 rectangle centered at (0, −12). Its origin is at its feet. Floor snap is zero and floor blocking on walls is off. The initial mask is Common and `use_terrain` rechecks cached floor and wall contacts when the mask changes. Checkpoint reloads create a fresh body. `PlayerView` advances animation independently from collisions. Movement tuning lives in `player/movement_config.gd` and can be overridden in `player/movement_default.tres`.

- Default run speed is 145. Ground acceleration, braking and reversal are 1500, 2000 and 2400. Air acceleration and braking are 1100 and 900. Gravity is 1000 with terminal speed 480. Both jumps start at 310 upward. Early release multiplies rising velocity by 0.45. Coyote time is 0.10 seconds and the jump buffer is 0.12 seconds.
- An active dash controls movement first. Otherwise a buffered jump tries floor or coyote, then a fresh wall side, then available air jump. A successful jump preempts a new dash. Wall slide needs downward motion toward contact and caps speed at 70. The push is 175 horizontal and 290 up with 0.10 seconds of steering lock. Dash speed 300 for 0.11 seconds gives 33 px in open space. A wall stops it. Landing refills air jump and, outside the active dash, dash. The state order after motion is DASH, GROUNDED, WALL_SLIDE, then RISING or FALLING.
- Project actions are `move_left` A / Left, `move_right` D / Right, `jump` Space, `dash` Shift, `interact` E, `ability` Q, `retry` R, `pulse` F, `melee` J, `ranged` K, `pause` Esc and `debug_toggle` F3. Menu navigation also uses Godot's default UI actions. Debug shortcuts are listed in the README.

## Collision and combat

The 1-based physics layers are 1 Common, 2 Player, 3 Bridge, 4 Door, 5 TimelineWall, 6 TimelineBridge, 7 Interaction, 8 Plate, 9 Echo, 10 Collectible, 11 FallZone, 12 TimelineDoor, 13 TimelineLift, 14 TimelineDebris, 15 TimelineShortcut, 16 TimelineExit and 17 ChoirBell. A mask uses `1 << (layer - 1)`. Visual TileMapLayers have collision disabled. FixtureZone samples a child named Shape. SolidGroup tests enabled rectangular colliders. Use axis-aligned unscaled shapes. ShapeBounds also resolves moving rectangle intersections over the physics interval.

Damage and openings belong to each encounter. A lethal contact requests a retry. There is no universal health, inventory, projectile or hitbox system.

- **Depths** mounts `regions/depths/b/depths_b.tscn` beneath Layout/MountB. The pulse orders responses by distance. The image trails the actual pursuer by a second. Lure it onto the cracked tile, then copy the bell sequence. Silent Choir shuffles slots. Pulse during recovery to expose a bell. Only the open target accepts a strike. J uses a forward 40 × 48 query with 0.35 seconds cooldown. K uses a 12 × 12 shot at speed 520 with 420 px range and 0.45 seconds cooldown. Only layer 17 areas are queried. Defeat requires all three targets.
- **Timeline** inherits the A fixture and mounts SectionB. Q cycles Past, Present and Future with a 12-tick debounce. Reject overlap with target solids and switching while riding a moving lift. Accepted changes update the mask without resetting velocity. The same Guardian owns all eras. Inspect the Future hammer mark in recovery, cut the indicated Past feed, then use J within 48 px in Present recovery. Three armor hits, at most one per opening. Era changes clear incompatible attack zones.
- **Clockwork** resolves 0, 0.25, 1, 2 and 4 times local tick speed. Frozen fields win, then rank and node name. ClockBody only becomes solid when clear and re-arms after clearance. The lever launches and freezes three lanes. The gear hub targets the nearest gear ahead. Master repair starts Golem access. Use Q while its shot marker reads LOCK, then move close, face it and press J. Three openings are required. Repair and victory have separate doors.
- **Dunes** records up to 360 position, facing, clip and frame samples in EchoBuffer. Q copies chronological history without replaying physics. Only the player and friendly replay on distinct plates latch the door. The hostile copy separately records 180 ticks, warns for 60, replays for 180 and opens for 120. Moving contact uses a swept test. Missing the opening starts another recording. Face it within 48 px horizontally and 42 vertically and press J on three openings.

## Visual resources and pending work

`visuals/player_visual.tres` maps dash to run. The PlayerView offset defaults to (0, −16). The player and both echo types share frames. `visuals/crystal_frames.tres` maps turquoise, purple, red and gold to depths, timeline, clockwork and dunes. Old PNG basenames forest and mirror are still referenced by those clips. The Camp sky and clouds reuse approved pack layers. `visuals/boss_view.gd` loads the locally prepared sheets via `visuals/bosses/`. It uses a diagnostic label in development when a resource is missing. Never ship diagnostics. See [asset credits](ASSET_CREDITS.md) and `runtime-assets.sha256`.

The four-world loop is implemented. No new shared system is pending for this scope. The human team still owns creative approval, second-device and private itch.io testing, credits and submission. See [test evidence and limitations](TEST_REPORT.md).

## Inventory and source declarations

The following inventory is extracted from the prepared project. Paths are relative to `res://`. The declaration blocks include top-level variables, signals, constants, enums and function signatures from runtime and debug scripts. Local variables and method bodies are omitted. Tests are listed separately.

### Scene, resource and art paths

#### TSCN (31)

- `app/main.tscn` — Main
- `dev/debug_overlay.tscn` — Diagnostics
- `mechanics/replay/door.tscn` — Door
- `mechanics/replay/echo.tscn` — Echo
- `mechanics/replay/plate.tscn` — Plate
- `player/player.tscn` — Player
- `player/player_view.tscn` — View
- `regions/clockwork/a/clock_field.tscn` — ClockField
- `regions/clockwork/a/clocked_mover.tscn` — ClockedMover
- `regions/clockwork/b/gear.tscn` — Gear
- `regions/clockwork/b/giant_clock.tscn` — Clock
- `regions/clockwork/golem.tscn` — Golem
- `regions/depths/b/depths_b.tscn` — DepthsB
- `regions/depths/depths_greybox.tscn` — DepthsRegion
- `regions/timeline/a/timeline_a_fixture.tscn` — Timeline
- `regions/timeline/b/section_b.tscn` — SectionB
- `regions/timeline/b/timeline_full.tscn` — Timeline
- `tests/clockwork/a/sandbox.tscn` — Sandbox
- `tests/clockwork/a/volley_sandbox.tscn` — VolleySandbox
- `tests/clockwork/b/sandbox.tscn` — Sandbox
- `tests/fixtures/movement_fixture.tscn` — Fixture
- `ui/hud.tscn` — HUD
- `ui/pause_menu.tscn` — Pause
- `world/camp.tscn` — Camp
- `world/clockwork_ruins.tscn` — Clockwork
- `world/components/camp_pit.tscn` — CampPit
- `world/components/checkpoint.tscn` — Checkpoint
- `world/components/crystal.tscn` — Crystal
- `world/components/fall_zone.tscn` — FallZone
- `world/components/gate.tscn` — Gate
- `world/echoing_dunes.tscn` — Dunes

#### TRES (10)

- `player/movement_default.tres`
- `visuals/bosses/clockwork.tres` — idle, guard, attack, hurt, death
- `visuals/bosses/depths.tres` — idle, attack, hurt, death
- `visuals/bosses/timeline.tres` — idle, run, attack, hurt, death
- `visuals/campfire_frames.tres` — fire
- `visuals/cave_desert_tileset.tres`
- `visuals/crystal_frames.tres` — clockwork, depths, dunes, timeline
- `visuals/flower_woods_tileset.tres`
- `visuals/player_frames.tres` — idle, run, jump, fall, wall_slide, double_jump
- `visuals/player_visual.tres`

#### PNG (22)

- `art/bosses/clockwork.png`
- `art/bosses/depths.png`
- `art/bosses/timeline.png`
- `art/campfire/campfires.png`
- `art/cave_desert/desert1.png`
- `art/cave_desert/desert2.png`
- `art/cave_desert/desert4.png`
- `art/cave_desert/desert5.png`
- `art/cave_desert/terrain.png`
- `art/cave_desert/underground3.png`
- `art/cave_desert/underground5.png`
- `art/crystals/clockwork.png`
- `art/crystals/dunes.png`
- `art/crystals/forest.png`
- `art/crystals/mirror.png`
- `art/flower_woods/background.png`
- `art/flower_woods/terrain.png`
- `art/player/double_jump.png`
- `art/player/idle.png`
- `art/player/jump.png`
- `art/player/run.png`
- `art/player/wall_slide.png`

#### Test scripts (23)

- `tests/clockwork/a/sandbox.gd`
- `tests/clockwork/a/test_hammer.gd`
- `tests/clockwork/a/test_rates.gd`
- `tests/clockwork/a/test_volley.gd`
- `tests/clockwork/a/volley_sandbox.gd`
- `tests/clockwork/b/sandbox.gd`
- `tests/clockwork/b/test_gears.gd`
- `tests/clockwork/test_golem.gd`
- `tests/clockwork_route.gd`
- `tests/depths_route.gd`
- `tests/dunes_route.gd`
- `tests/playthrough.gd`
- `tests/run.gd`
- `tests/test_camp.gd`
- `tests/test_depths.gd`
- `tests/test_menu.gd`
- `tests/test_movement.gd`
- `tests/test_progress.gd`
- `tests/test_replay.gd`
- `tests/test_scenes.gd`
- `tests/test_timeline.gd`
- `tests/timeline_route.gd`
- `tests/world_route.gd`

### Script declarations by file

#### `app/game_input.gd`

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

#### `app/main.gd`

```gdscript
extends Node
const AREAS := {
	&"camp": preload("res://world/camp.tscn"),
	&"dunes": preload("res://world/echoing_dunes.tscn"),
	&"clockwork": preload("res://world/clockwork_ruins.tscn"),
	&"depths": preload("res://regions/depths/depths_greybox.tscn"),
	&"timeline": preload("res://regions/timeline/b/timeline_full.tscn")
}
const DEFAULT_CONFIG := preload("res://player/movement_default.tres")
@export_range(0, 0.5) var fade_seconds := 0.15
var tuning: MovementConfig = DEFAULT_CONFIG.duplicate()
var session := RunState.new()
var area: PlayArea
var pending := false
var debug_panel
var web_focus_callback: JavaScriptObject
var _last_window_size := Vector2i.ZERO
@onready var controls: GameInput = $GameInput
@onready var menu := $Interface/Pause
@onready var fade: ColorRect = $Interface/Fade
@onready var toggle: Button = $Interface/Menu
@onready var hud := $Interface/HUD
func _ready() -> void:
func _load_area(id: StringName, marker: StringName) -> void:
func _checkpoint(id: StringName) -> void:
func queue_area(id: StringName, marker: StringName, quick := false) -> void:
func _transition(id: StringName, marker: StringName, quick: bool) -> void:
func _fade_to(alpha: float, duration: float) -> void:
func travel(id: StringName) -> void:
func retry() -> void:
func _input(event: InputEvent) -> void:
func _notification(what: int) -> void:
func pause(value: bool) -> void:
func _finish() -> void:
func return_to_camp() -> void:
func restart() -> void:
func _physics_process(dt: float) -> void:
func refresh() -> void:
func _bind_browser_focus() -> void:
func _browser_blur(args: Array) -> void:
func _process(_delta: float) -> void:
func _fit_window() -> void:
```

#### `app/run_state.gd`

```gdscript
class_name RunState
extends RefCounted
const REGIONS := [&"depths", &"timeline", &"clockwork", &"dunes"]
const TITLES := {&"depths": "Echoing Depths", &"timeline": "Fractured Timeline",
	&"clockwork": "Clockwork Ruins", &"dunes": "Echoing Dunes"}
const BOSSES := {&"depths": &"depths.choir", &"timeline": &"timeline.guardian",
	&"clockwork": &"clockwork.golem", &"dunes": &"dunes.echo"}
var region: StringName = &"camp"
var checkpoint: StringName = &"Entry"
var crystals: Dictionary[StringName, bool] = {}
var flags: Dictionary[StringName, bool] = {}
var game_complete := false
func has_flag(key: StringName) -> bool:
func set_flag(key: StringName) -> void:
func boss_defeated(id: StringName) -> bool:
func mark_boss_defeated(id: StringName) -> bool:
func award(id: StringName) -> bool:
func has_crystal(id: StringName) -> bool:
func waiting(id: StringName) -> bool:
func can_finish() -> bool:
func arrival(id: StringName) -> StringName:
```

#### `dev/debug_overlay.gd`

```gdscript
extends Label
var saved_run: RunState
var saved_tuning: MovementConfig
var saved_title := ""
func _ready() -> void:
func _toggle_preview(game, destination: StringName) -> void:
func handle(event: InputEvent, game) -> void:
func refresh(level: PlayArea, checkpoint: StringName) -> void:
```

#### `mechanics/region_mechanic.gd`

```gdscript
class_name RegionMechanic
extends Node
func before_move(_frame: Dictionary) -> void:
func after_move() -> void:
func status() -> String:
```

#### `mechanics/replay/corrupted_echo.gd`

```gdscript
extends Node2D
enum Phase { DORMANT, RECORD, WARNING, REPLAY, OPENING, DEFEATED }
@export_range(30, 360) var record_ticks := 180
@export var warning_ticks := 60
@export var opening_ticks := 120
@export var hits := 3
@onready var area: PlayArea = get_parent()
var phase := Phase.DORMANT
var samples := EchoBuffer.new()
var remaining := 0
var cursor := 0
var left := 0
var previous := Vector2.ZERO
func begin() -> void:
func _record() -> void:
func _display(i: int) -> void:
func tick(strike: bool, previous_body: Rect2) -> void:
func status() -> String:
```

#### `mechanics/replay/echo.gd`

```gdscript
extends Node2D
func display(history: EchoBuffer, index: int) -> void:
func feet() -> Rect2:
```

#### `mechanics/replay/echo_buffer.gd`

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

#### `mechanics/replay/replay_controller.gd`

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
@onready var area: PlayArea = get_parent()
@onready var boss = $"../Corrupted"
var previous_body: Rect2
var strike := false
var history := EchoBuffer.new()
var replay: EchoBuffer
var cursor := 0
var latched := false
var occupants_a := 0
var occupants_b := 0
func _ready() -> void:
func before_move(frame: Dictionary) -> void:
func restore(run: RunState) -> void:
func after_move() -> void:
func _read(plate: FixtureZone) -> int:
func _labels() -> void:
func status() -> String:
```

#### `player/movement_config.gd`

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

#### `player/player.gd`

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

#### `player/player_view.gd`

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

#### `regions/clockwork/a/clock_body.gd`

```gdscript
extends StaticBody2D
const ARM_CLEARANCE := 4.0
var art := Sprite2D.new()
var size: Vector2
var stopped := false
var solid := false
var armed := false
var warning := false:
func _init(box_size := Vector2(32, 8)) -> void:
func box() -> Rect2:
func clear() -> void:
func settle(now_stopped: bool, hero: Rect2) -> void:
func sweep(target: Vector2, from: Rect2, to: Rect2) -> bool:
func _sync_view() -> void:
```

#### `regions/clockwork/a/clock_field.gd`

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

#### `regions/clockwork/a/clock_hammer.gd`

```gdscript
extends Node2D
signal player_struck
signal cue(id: StringName)
const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const MAX_RATE := 4.0
const MAX_STEP := 2.0
@export var player: Runner
@export var head_size := Vector2(64, 16)
@export var drop := 56.0
@export var floor_distance := 72.0
@export var up_seconds := 0.1
@export var fall_seconds := 0.15
@export var down_seconds := 0.6
@export var rise_seconds := 0.2
var rate_of := Callable()
var time := 0.0
var struck := false
var head: ClockBody
var _before := Rect2()
func _ready() -> void:
func reset() -> void:
func cycle() -> float:
func depth(at: float) -> float:
func open_seconds(player_height := 24.0) -> float:
func rate() -> float:
func before_move(_frame: Dictionary) -> void:
func after_move() -> void:
```

#### `regions/clockwork/a/clocked_mover.gd`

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

#### `regions/clockwork/a/clockwork_mechanic.gd`

```gdscript
extends RegionMechanic
@export var player: Runner
@export var fields_root: Node
@export var movers_root: Node
func before_move(_frame: Dictionary) -> void:
func reset() -> void:
func status() -> String:
```

#### `regions/clockwork/a/frozen_volley.gd`

```gdscript
extends RegionMechanic
signal player_struck
signal completed
signal cue(id: StringName)
const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const Lane := preload("res://regions/clockwork/a/volley_lane.gd")
const COUNT := 3
const MAX_RATE := 4.0
const MAX_STEP := 2.0
enum Phase { SPENT, QUEUED, WARNING, FLYING }
class Shot extends RefCounted:
@export var player: Runner
@export var lanes_root: Node2D
@export var lever: FixtureZone
@export var landing: FixtureZone
@export var bypass: SolidGroup
@export var round_size := Vector2(32, 8)
@export var speed := 80.0
@export var auto_timing := true
@export var launch_ticks := PackedInt32Array([0, 30, 60])
@export var warning_ticks := 30
@export var snap_pixels := 8.0
var rate_of := Callable()
var frozen := false
var done := false
var struck := false
var shots: Array[Shot] = []
var _delays := PackedInt32Array()
var _bypass_layer := 1
var _before := Rect2()
var _aligned := 0
func _ready() -> void:
func _valid() -> bool:
func _plan() -> PackedInt32Array:
func reset() -> void:
func _retire(shot: Shot) -> void:
func busy() -> bool:
func stalled() -> bool:
func fire() -> void:
func _schedule(shot: Shot) -> void:
func set_frozen(value: bool) -> void:
func restore(was_done: bool) -> void:
func rate_at(rect: Rect2) -> float:
func aligned_count() -> int:
func before_move(frame: Dictionary) -> void:
func after_move() -> void:
func _advance(shot: Shot, dt: float, from: Rect2, to: Rect2) -> void:
func _settle(hero: Rect2) -> void:
func _mark() -> void:
func _open_bypass() -> void:
func status() -> String:
```

#### `regions/clockwork/a/volley_lane.gd`

```gdscript
@tool
extends Node2D
var box_size := Vector2(32, 8)
var lit := false:
func valid() -> bool:
func start() -> Vector2:
func finish() -> Vector2:
func align() -> Vector2:
func align_distance() -> float:
func _process(_delta: float) -> void:
func _draw() -> void:
```

#### `regions/clockwork/b/gear.gd`

```gdscript
extends Node2D
const ClockField := preload("res://regions/clockwork/a/clock_field.gd")
const MAX_STEP := 2.0
@export_enum("Grey 0x:0", "Blue 0.25x:1", "White 1x:2", "Orange 2x:3", "Red 4x:4") var kind := 2
@export var base_speed := 0.8
@export var radius := 48.0
@export_range(0, 360) var start_degrees := 0.0
var angle := 0.0
var frozen := false
@onready var teeth: Array = $Teeth.get_children()
func _ready() -> void:
func reset() -> void:
func aligned(landing: float, tolerance: float) -> bool:
func step(dt: float, player: Runner) -> void:
func _offset(at: float, index: int) -> Vector2:
func _turn(next: float, player: Runner) -> bool:
```

#### `regions/clockwork/b/giant_clock.gd`

```gdscript
extends RegionMechanic
signal gears_repaired
@export var player: Runner
@export var gears_root: Node
@export var hubs: SolidGroup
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

#### `regions/clockwork/clockwork_area.gd`

```gdscript
extends PlayArea
const REPAIR := &"clockwork.gears"
const VOLLEY := &"clockwork.volley"
func enter(run: RunState, tuning: MovementConfig) -> void:
func _crossed() -> void:
func _repair() -> void:
func _show_repair() -> void:
func _won() -> void:
func _show_victory() -> void:
func follow() -> void:
func status() -> String:
```

#### `regions/clockwork/clockwork_controller.gd`

```gdscript
extends "res://regions/clockwork/a/clockwork_mechanic.gd"
const ClockField := preload("res://regions/clockwork/a/clock_field.gd")
@onready var area: PlayArea = get_parent()
@onready var freeze: FixtureZone = $"../Fields/Freeze"
@onready var lever: FixtureZone = $"../LiftLever"
@onready var hammer = $"../Hammer"
@onready var volley = $"../Volley"
@onready var shutter: SolidGroup = $"../Shutter"
@onready var clock = $"../Clock"
@onready var golem = $"../Golem"
func _ready() -> void:
func before_move(frame: Dictionary) -> void:
func after_move() -> void:
func update_shutter() -> void:
func status() -> String:
```

#### `regions/clockwork/golem.gd`

```gdscript
extends Node2D
signal defeated
signal player_struck
const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const Lane := preload("res://regions/clockwork/a/volley_lane.gd")
const BossView := preload("res://visuals/boss_view.gd")
enum Phase { WAITING, WARN, FIRING, EXPOSED, RECOVER, DEFEATED }
@export var hits := 3
@export var speed := 108.0
@export var window := 34.0
@export var strike_reach := 56.0
@export var warn_seconds := 1.25
@export var open_seconds := 3.4
@export var recover_seconds := 0.85
@onready var lane: Lane = $Lane
var shot: ClockBody
var phase := Phase.WAITING
var left := 0.0
var remaining := 0
var actor: Node2D
var _runner: Runner
var _before := Rect2()
var _strike := false
func _ready() -> void:
func restore(won: bool) -> void:
func _set_phase(next: Phase) -> void:
func before_move(runner: Runner, frame: Dictionary) -> void:
func after_move() -> void:
func in_reach() -> bool:
func status() -> String:
```

#### `regions/depths/a/cracked_tile.gd`

```gdscript
extends "res://regions/depths/a/echo_surface.gd"
@export var restore_after := 4.0
var pursuer: CharacterBody2D
var _used := false
func _shows_cracks() -> bool:
func tick(delta: float) -> void:
```

#### `regions/depths/a/depths_cues.gd`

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

#### `regions/depths/a/depths_gate.gd`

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

#### `regions/depths/a/depths_pulse.gd`

```gdscript
extends Node
signal pulsed(origin: Vector2)
signal responded(target: Node2D, cue_id: StringName, order: int)
const Cues := preload("res://regions/depths/a/depths_cues.gd")
@export var near_threshold := 160.0
@export var max_range := 640.0
@export var cooldown := 1.5
@export var response_delay := 0.35
@export var response_gap := 0.15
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

#### `regions/depths/a/echo_pursuer.gd`

```gdscript
extends CharacterBody2D
signal fell
signal contact_hit(damage: int)
enum State { IDLE, CHASING, FALLING, GONE }
const Cues := preload("res://regions/depths/a/depths_cues.gd")
@export var body_size := Vector2(24, 40)
@export var speed := 90.0
@export var leash := Vector2(-80, 560)
@export var start_delay := 0.6
@export var image_delay := 1.0
@export var step_interval := 0.4
@export var fall_seconds := 0.8
@export var contact_damage := 1
@export var contact_repeat := 1.0
@export var reset_depth := 400.0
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

#### `regions/depths/a/echo_surface.gd`

```gdscript
extends Node2D
signal collapse_started(surface: Node2D)
enum State { SOLID, WARNING, COLLAPSED, RESTORING }
@export var surface_id: StringName = &""
@export var size := Vector2(96, 16)
@export var fragile := false
@export var always_visible := false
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

#### `regions/depths/b/boss_bell.gd`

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

#### `regions/depths/b/choir_bell.gd`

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

#### `regions/depths/b/choir_combat.gd`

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

#### `regions/depths/b/depths_b.gd`

```gdscript
extends Node2D
signal cleared
signal puzzle_state_changed(state: int)
signal clue_revealed(text_id: StringName, text: String)
const Cues := preload("res://regions/depths/a/depths_cues.gd")
enum State { LISTEN, PRACTICE, INPUT, SOLVED }
const FLAG_BELLS := &"depths.bells"
const CLUE_ID := &"depths.sister_clue"
@export_group("Four bells")
@export var bells_root: Node2D
@export var listen_post: Marker2D
@export var answer_post: Marker2D
@export var reference_sequence: Array[StringName] = []
@export var light_sequence: Array[StringName] = []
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

#### `regions/depths/b/silent_choir.gd`

```gdscript
extends Node2D
signal defeated
signal health_changed(intact: int, total: int)
signal fight_changed(active: bool)
const BossView := preload("res://visuals/boss_view.gd")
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
@export var image_delay := 1.0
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
var _actors: Array[BossView] = []
var _hurt_left := 0.0
var _death_left := 0.0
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
func _pose(real: bool) -> StringName:
func _show_state(dt: float) -> void:
```

#### `regions/depths/depths_region.gd`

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
var _caught := false
func enter(state: RunState, tuning: MovementConfig) -> void:
func _refresh_gates() -> void:
func step(frame: Dictionary, dt: float) -> void:
func _near(marker: Marker2D, reach: float) -> bool:
func _on_contact(_damage: int) -> void:
func _on_warning(surface: Node2D) -> void:
func _on_lured() -> void:
func _frame_arena(active: bool) -> void:
func follow() -> void:
func status() -> String:
```

#### `regions/timeline/a/era_controller.gd`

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

#### `regions/timeline/a/timeline_area.gd`

```gdscript
extends PlayArea
@onready var eras = $Mechanic
func _ready() -> void:
func enter(state: RunState, tuning: MovementConfig) -> void:
func follow() -> void:
```

#### `regions/timeline/b/guardian.gd`

```gdscript
extends Node2D
signal player_struck(pattern: StringName)
signal bar_changed(fraction: float)
signal disarmed
enum Step { WAIT, ANTICIPATE, ACTIVE, RECOVER }
const PAST := 0
const PRESENT := 1
const FUTURE := 2
const BossView := preload("res://visuals/boss_view.gd")
const FORM_SCALE := [0.75, 1.0, 1.4]
const FORM_LABEL := ["Past", "Guardian", "Future"]
const HEIGHT := 48.0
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
@export_range(1, 20) var armor_hits := 3
@export_range(0, 2) var correct_feed := 1
@export_range(0.0, 1.0) var armor_share := 0.75 # Bar left after the feed is cut.
var actor := BossView.new()
var hurt_left := 0
var death_left := 0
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
func strike(body: Rect2, facing: int) -> bool:
func _pose() -> StringName:
func _clear_indicators() -> void:
func show_state(body: Rect2) -> void:
```

#### `regions/timeline/b/timeline_b_controller.gd`

```gdscript
extends "res://regions/timeline/a/era_controller.gd"
signal guardian_disarmed
const LIFT_LOW := 248.0
const LIFT_HIGH := 96.0
const LIFT_SIZE := Vector2(48, 8)
@export var lift_speed := 1.0 # Pixels per tick.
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
var strike_requested := false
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

#### `ui/hud.gd`

```gdscript
extends Label
var message := ""
var remaining := 0.0
func collected(id: StringName) -> void:
func refresh(area: PlayArea, count: int) -> void:
```

#### `ui/pause_menu.gd`

```gdscript
extends Panel
signal resume_requested
signal return_requested
signal restart_confirmed
const HELP := {
	&"camp": "Walk into a pit to enter its world. Jump across to skip it. Each pit has a safe landing on the far side.\n\nDefeat each boss and touch its crystal. At 4/4, go right to the gate and press E.",
	&"dunes": "Stand on plate A, then press Q and run to B. Your friendly echo holds the first plate.\n\nThe corrupted echo records three seconds. Step away from its start, dodge the replay and press J up close when it stops.",
	&"timeline": "Q cycles through Past, Present and Future. Plant in Past. Move the crane and ride the lift in Present.\n\nDodge the Future hammer and inspect its mark with E. Cut that feed in Past. Dodge and strike with J in Present.",
	&"depths": "Pulse to reveal stones. Jump off fragile stones quickly. Lure the pursuer onto the cracked tile. Copy the numbered bell sequence, ignoring the lamps.\n\nDodge, then press F in recovery. Face the open bell and press J or K. Jump for the high bell.",
	&"clockwork": "Pass the hammer as it rises. Press E at the lever, then E when all shots align. Climb them. Face a gear on a hub and press Q at OK. Use E to repair.\n\nFreeze the Golem’s shot with Q at LOCK. Face it up close and press J."
}
const MINT := "[color=#92f5d4]"
const GOLD := "[color=#ffd17c]"
const END := "[/color]"
var region: PlayArea
var page := "Map"
func _ready() -> void:
func open_menu(level: PlayArea, busy: bool) -> void:
func confirm(value: bool) -> void:
func escape() -> void:
func show_victory() -> void:
func select(tab: String) -> void:
func _binding(action: StringName) -> String:
```

#### `visuals/boss_view.gd`

```gdscript
extends Node2D
const GEOMETRY := {
	&"clockwork": Vector2(46, 70),
	&"timeline": Vector2(30, 63),
	&"depths": Vector2(48, 63),
}
var sprite: AnimatedSprite2D
var anchor := Vector2.ZERO
func configure(id: StringName, height: float) -> void:
func show_pose(pose: StringName, facing: int) -> void:
```

#### `visuals/player_visual_config.gd`

```gdscript
class_name PlayerVisualConfig
extends Resource
@export var frames: SpriteFrames
@export var offset := Vector2(0, -16)
@export var faces_right := true
@export var aliases: Dictionary[StringName, StringName] = {&"dash": &"run"}
```

#### `world/area.gd`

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
var session: RunState
var reached := false
var prompt := ""
var leaving := false
var _touching := false
func enter(state: RunState, tuning: MovementConfig) -> void:
func complete_boss() -> void:
func follow() -> void:
func step(frame: Dictionary, dt: float) -> void:
func crossed_pit(_previous: Rect2, _current: Rect2) -> bool:
func use_gate(destination: StringName) -> void:
func status() -> String:
```

#### `world/camp.gd`

```gdscript
extends PlayArea
signal finished
func enter(state: RunState, tuning: MovementConfig) -> void:
func crossed_pit(previous: Rect2, current: Rect2) -> bool:
func use_gate(_destination: StringName) -> void:
func status() -> String:
```

#### `world/components/camp_pit.gd`

```gdscript
extends FixtureZone
@export var destination: StringName
@onready var label: Label = $Label
func crossed(previous: Rect2, current: Rect2) -> bool:
func _process(_delta: float) -> void:
```

#### `world/components/gate.gd`

```gdscript
extends FixtureZone
@export var destination: StringName = &"camp"
@export var title := "Camp"
func _ready() -> void:
```

#### `world/components/zone.gd`

```gdscript
class_name FixtureZone
extends Area2D
func contains(rect: Rect2) -> bool:
```

#### `world/shape_bounds.gd`

```gdscript
class_name ShapeBounds
extends RefCounted
static func of(node: CollisionShape2D) -> Rect2:
static func swept_overlap(a: Rect2, a_move: Vector2, b: Rect2, b_move: Vector2) -> bool:
```

#### `world/solid_group.gd`

```gdscript
class_name SolidGroup
extends StaticBody2D
func intersects(rect: Rect2) -> bool:
func display(active: bool, faint := false) -> void:
```
