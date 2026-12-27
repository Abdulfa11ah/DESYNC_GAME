extends RegionMechanic
## Timeline A: one era value and a few causes, projected onto three eras.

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
	_apply()


func bind_session(session: RunState) -> void:
	run = session
	seeded = run.has_flag(&"timeline.seed")
	crossed = run.has_flag(&"timeline.crossed")
	marker = session.checkpoint
	# The crane is transient: the recovery marker alone decides its state.
	lever_used = marker == &"FarSide"
	power = crossed or marker != &"FarSide"
	_apply()


## For section 3. Each group needs a collision layer that no other switch uses.
func register_solid(group: SolidGroup, eras: Array[Era]) -> void:
	extra.append({"group": group, "eras": eras})
	_apply()


func can_switch_to(target: Era) -> bool:
	var body := player.bounds()
	for group in _solids(target):
		if group.intersects(body):
			return false
	return true


func _solids(target: Era) -> Array[SolidGroup]:
	var active: Array[SolidGroup] = []
	if seeded and target == Era.FUTURE:
		active.append(tree)
	if crossed: # Permanent bypass in every era.
		active.append(bridge)
	elif target == Era.PAST:
		active.append(past_barrier)
	elif power:
		active.append(wall)
		active.append(bridge)
	for entry in extra:
		if target in entry.eras:
			active.append(entry.group)
	return active


func _apply() -> void:
	var active := _solids(era)
	var managed: Array[SolidGroup] = [past_barrier, tree, wall, bridge]
	for entry in extra:
		managed.append(entry.group)
	var mask := 1
	for group in managed:
		var on := group in active
		group.display(on)
		if on:
			mask |= group.collision_layer
	player.use_terrain(mask)
	sapling.visible = seeded and era == Era.PRESENT
	soil.visible = not seeded and era != Era.FUTURE
	near_lever.visible = era == Era.PAST and not crossed
	far_lever.visible = era == Era.PAST and not crossed


func before_move(frame: Dictionary) -> void:
	cooldown = maxi(cooldown - 1, 0)
	message_left = maxi(message_left - 1, 0)
	if frame.get(&"ability", false) and cooldown == 0:
		_switch(((era + 1) % 3) as Era)
	if frame.get(&"interact", false):
		_interact()


func _switch(target: Era) -> void:
	cooldown = debounce_ticks
	if not can_switch_to(target):
		_say("Blocked in the %s. Move and try again." % ERA_NAMES[target].to_lower())
		return
	era = target
	_apply()
	era_changed.emit(era)


func _interact() -> void:
	if era != Era.PAST:
		return
	var body := player.bounds()
	if soil.contains(body):
		if not seeded:
			seeded = true
			run.set_flag(&"timeline.seed")
			_say("Seed planted.")
	elif crossed:
		return
	elif near_lever.contains(body) and power:
		power = false
		lever_used = true
		_say("Crane stopped.")
	elif far_lever.contains(body) and not power:
		power = true
		_say("Crane running.")
	_apply()


func after_move() -> void:
	if not player.grounded:
		return
	var body := player.bounds()
	# A jump can land beyond the thin Goal sensor.
	if goal.contains(body) or player.position.x >= goal.position.x:
		if not crossed and lever_used and power and era != Era.PAST:
			crossed = true
			run.set_flag(&"timeline.crossed")
			_apply()
		if crossed and marker in [&"NearSide", &"FarSide", &"Entry"]:
			_remember(&"Crossed")
	elif not crossed and lever_used and far_side.contains(body):
		_remember(&"FarSide")
	elif not crossed and near_side.contains(body):
		_remember(&"NearSide")


func _remember(next: StringName) -> void:
	if marker == next or run.waiting(&"timeline"):
		return
	marker = next
	recovery_reached.emit(marker)
	_say("Checkpoint saved")


func _say(text: String) -> void:
	message = text
	message_left = message_ticks


func status() -> String:
	var action := "Q  Change time"
	if message_left > 0:
		action = message
	elif not seeded:
		action = "E  Plant at the soil" if era == Era.PAST else "Q  Find the soil in the Past"
	elif player.position.x < 460:
		action = "Jump up the branches" if era == Era.FUTURE else "Q  Grow the tree in the Future"
	elif not crossed:
		if player.position.x < wall.get_node("Block1").global_position.x:
			action = "Q  Cross in the Present" if not power else "Stop the crane in the Past"
		else:
			action = "Q  Cross the bridge in the Present" if power else "Start the crane in the Past"
	else:
		action = "Continue right to the tower"
	return "%s   |   %s" % [ERA_NAMES[era], action]
