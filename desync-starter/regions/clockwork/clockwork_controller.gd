extends "res://regions/clockwork/a/clockwork_mechanic.gd"

@onready var freeze: FixtureZone = $"../Fields/Freeze"
@onready var back: FixtureZone = $"../Gates/Back"
@onready var drain: FixtureZone = $"../Gates/Drain"
@onready var clock = $"../Clock"

func _ready() -> void:
	clock.player = player

func before_move(frame: Dictionary) -> void:
	# The lift and lever share E. Never activate both, or the entrance gate.
	if frame.get("interact", false) and player.global_position.x < clock.global_position.x \
			and not (drain.visible and drain.contains(player.bounds())) \
			and not back.contains(player.bounds()) and not clock.on_hub():
		freeze.set_enabled(not freeze.enabled)
	super.before_move(frame)
	clock.before_move(frame)

func status() -> String:
	if player.global_position.x < clock.global_position.x:
		var action := "Thaw" if freeze.enabled else "Freeze"
		return "E  " + action + " lift    " + super.status()
	if clock.repaired:
		return "Gears repaired    Return to Camp"
	if clock.master_lever.contains(player.bounds()):
		return "E  Repair the clock"
	if clock.target >= 0:
		return "Q  Freeze the marked gear when it shows OK"
	return "Stand on a hub and face the next gear"
