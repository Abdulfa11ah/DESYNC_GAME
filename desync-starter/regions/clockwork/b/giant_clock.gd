extends RegionMechanic
## Section 3: one transferable freeze across the gears. Uses the existing
## "ability" action to move the freeze and "interact" for the two levers.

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
	reset()

## Death, retreat and reset lever. A repair is not undone.
func reset() -> void:
	for gear in gears_root.get_children():
		gear.reset()
	_hold(initial_held)
	target = -1
	_show()

func on_hub() -> bool:
	var feet := player.feet()
	feet.position.y += 1.0
	return player.grounded and hubs.intersects(feet)

func is_aligned(index: int) -> bool:
	return gears_root.get_child(index).aligned(deg_to_rad(landing_degrees), deg_to_rad(tolerance_degrees))

func before_move(frame: Dictionary) -> void:
	target = _find_target()
	if frame.get("ability", false) and target >= 0:
		_hold(target)
	if frame.get("interact", false) and player.grounded:
		var body := player.bounds()
		if reset_lever.contains(body) and not repaired:
			reset()
		elif master_lever.contains(body) and not repaired:
			repaired = true
			gears_repaired.emit()
	var dt := 1.0 / Engine.physics_ticks_per_second
	for gear in gears_root.get_children():
		gear.step(dt, player)
	_show()

## Nearest gear ahead of the player's facing.
func _find_target() -> int:
	if not on_hub():
		return -1
	var best := -1
	var nearest := INF
	for i in gears_root.get_child_count():
		var ahead: float = (gears_root.get_child(i).global_position.x - player.global_position.x) * player.facing
		if ahead > 24.0 and ahead < nearest:
			best = i
			nearest = ahead
	return best

func _hold(index: int) -> void:
	held = index
	for i in gears_root.get_child_count():
		gears_root.get_child(i).frozen = i == held

func _show() -> void:
	for i in gears_root.get_child_count():
		var words := PackedStringArray()
		if i == held:
			words.append("HELD")
		if i == target:
			words.append("AIM")
		if is_aligned(i):
			words.append("OK")
		gears_root.get_child(i).get_node("Label").text = " ".join(words)

func status() -> String:
	return "Gears repaired" if repaired else "Q  Move freeze" if target >= 0 else ""
