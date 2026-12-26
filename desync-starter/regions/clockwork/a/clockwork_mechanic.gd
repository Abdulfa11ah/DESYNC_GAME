extends RegionMechanic
## Uses the existing before_move hook, so the host's pause also pauses it.

@export var player: Runner
@export var fields_root: Node
@export var movers_root: Node

func before_move(_frame: Dictionary) -> void:
	var dt := 1.0 / Engine.physics_ticks_per_second
	var fields := fields_root.get_children()
	for mover in movers_root.get_children():
		mover.step(dt, fields, player)

func reset() -> void:
	for mover in movers_root.get_children():
		mover.reset()

func status() -> String:
	var parts := PackedStringArray()
	for mover in movers_root.get_children():
		parts.append("%s %sx" % [mover.name, String.num(mover.rate)])
	return "   ".join(parts)
