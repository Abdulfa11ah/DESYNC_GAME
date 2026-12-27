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
	clock.player = player
	var resolver := ClockField.resolve.bind(fields_root.get_children())
	volley.rate_of = resolver
	hammer.rate_of = resolver

func before_move(frame: Dictionary) -> void:
	# Lift, volley and clock have separate, non-overlapping interaction zones.
	if frame.get("interact", false) and lever.contains(player.bounds()):
		freeze.set_enabled(not freeze.enabled)
	super.before_move(frame)
	clock.before_move(frame)
	hammer.before_move(frame)
	if not volley.done:
		volley.before_move(frame)
	if clock.repaired:
		golem.before_move(player, frame)

func after_move() -> void:
	hammer.after_move()
	if hammer.struck:
		return
	if not volley.done:
		volley.after_move()
		update_shutter()
		if volley.done:
			volley.reset()
	if player.grounded and volley.lever.contains(player.bounds()) and not volley.done \
			and area.session.checkpoint != &"Volley":
		area.checkpoint_reached.emit(&"Volley")
	if clock.repaired:
		golem.after_move()

func update_shutter() -> void:
	# The ceiling-height lock prevents a dash or a wall jump bypass.
	var open: bool = volley.done or (volley.frozen and volley.aligned_count() == volley.COUNT)
	shutter.visible = not open
	shutter.collision_layer = 0 if open else 1
	volley.lever.get_node("Label").visible = not volley.done
	volley.lanes_root.visible = not volley.done

func status() -> String:
	var x := player.position.x
	if lever.contains(player.bounds()):
		return "E  %s lift    %s" % ["Thaw" if freeze.enabled else "Freeze", super.status()]
	if x < hammer.position.x - 154:
		return "Jump the movers    " + super.status()
	if x < hammer.position.x + 48:
		var local: float = hammer.time
		if local >= hammer.up_seconds + hammer.fall_seconds + hammer.down_seconds + 0.08:
			return "Hammer rising. Run right now!"
		if local < hammer.up_seconds:
			return "Hammer raised. Run right now!"
		return "Hammer dropping! Wait for the next rise." if local < hammer.up_seconds + hammer.fall_seconds else "Wait outside the hammer."
	if x < clock.position.x - 40:
		if volley.done:
			return "Bridge open. Climb to the clock."
		if volley.frozen and volley.aligned_count() == volley.COUNT:
			return "Locked! Jump up the three frozen steps."
		if not volley.busy():
			return "E  Fire at the lever. E again when all show LOCK."
		if volley.aligned_count() == volley.COUNT:
			return "E  Freeze now!"
		return "E  Thaw and try again" if volley.frozen else "Wait for all three LOCK markers"
	if clock.repaired:
		return golem.status()
	if clock.master_lever.contains(player.bounds()):
		return "E  Repair the clock"
	if clock.target >= 0:
		return "Q  Freeze the marked gear when it shows OK"
	return "Stand on a hub and face the next gear"
