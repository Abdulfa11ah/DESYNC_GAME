extends RegionMechanic
## Core A rules. The lead's devices call pulse(), set_era() and set_rate().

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
	platform.aligned.connect(_on_aligned)
	reset()

## has_crystal(key) -> bool. Returns false and asks for Camp if any key is missing.
func activate(has_crystal: Callable, required: Array = KEYS) -> bool:
	active = required.all(func(key): return has_crystal.call(key))
	if not active:
		return_requested.emit()
	return active

## Re-entry: restore host facts without repeating signals.
func restore(was_crossed: bool, was_pinned: bool) -> void:
	crossed = was_crossed
	pinned = was_pinned
	if pinned:
		_mount()
	reset()

## Drops temporary state only. The caller places the player at spawn_id().
func reset() -> void:
	reveal_left = 0
	marker_left = 0
	armed = false
	used_stones = false
	used_platform = false
	platform.reset()
	past = false
	_apply_era(false)
	rate_changed.emit(1.0)

func spawn_id() -> StringName:
	return &"pre_door" if pinned else &"mid" if crossed else &"from_camp"

func pulse() -> void:
	if not active:
		return
	if future:
		reveal_left = REVEAL_TICKS
	else:
		distant_cue.emit()
	_show()

func set_era(value: bool) -> bool:
	if not active or value == future or not _on_safe_ledge():
		return false
	if value and stones.intersects(player.bounds()):
		return false
	reveal_left = 0
	past = false
	_apply_era(value)
	return true

## The past is a third era: no future stones. Same safe-ground rule.
func set_past(value: bool) -> bool:
	if not active or value == past or not _on_safe_ledge():
		return false
	past = value
	reveal_left = 0
	_apply_era(false)
	return true

func set_rate(value: float) -> void:
	if not active:
		return
	platform.rate = value
	rate_changed.emit(value)
	armed = value == 0.0 and platform.in_window()
	if not armed:
		used_platform = false

func before_move(frame: Dictionary) -> void:
	reveal_left = maxi(0, reveal_left - 1)
	marker_left = maxi(0, marker_left - 1)
	platform.step(1.0 / Engine.physics_ticks_per_second, player)
	stepped.emit(frame)
	_show()

func after_move() -> void:
	if not active or not player.grounded:
		return
	var body := player.bounds()
	var feet := player.feet()
	feet.position.y += 1.0
	if future and stones.intersects(feet):
		used_stones = true
	if armed and ShapeBounds.of(platform.get_node("Shape")).intersects(feet):
		used_platform = true
	if not crossed and used_stones and far_zone.contains(body):
		crossed = true
		crossing_solved.emit()
		scarf_clue.emit()
		checkpoint_requested.emit(&"mid")
	if crossed and armed and used_platform and not pinned and exit_zone.contains(body):
		pinned = true
		pin_solved.emit()
		checkpoint_requested.emit(&"pre_door")
		_mount()

func _mount() -> void:
	if mounted or not b_scene:
		return
	mounted = b_scene.instantiate()
	mount_b.add_child(mounted)
	if mounted.has_method("bind_region"):
		mounted.bind_region(self, player)
	section_mounted.emit(mounted)

func _on_aligned() -> void:
	marker_left = 12
	pin_cue.emit()

func _on_safe_ledge() -> bool:
	var feet := player.feet()
	feet.position.y += 1.0
	return player.grounded and (safe_ledges.intersects(feet) \
		or extra_ledges.any(func(ledge): return ledge.intersects(feet)))

func _apply_era(value: bool) -> void:
	future = value
	stones.collision_layer = STONE_LAYER
	player.use_terrain(1 | STONE_LAYER if future else 1)
	era_changed.emit()
	_show()

## Visibility is timed. Collision depends on the era alone.
func _show() -> void:
	stones.visible = future and reveal_left > 0

func status() -> String:
	if not active:
		return "Core is locked"
	return "%s era   %s" % ["Future" if future else "Present", "ALIGNED" if marker_left else ""]
