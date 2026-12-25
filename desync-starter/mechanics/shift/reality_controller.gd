extends RegionMechanic

@onready var player: Runner = $"../Player"
@onready var a: SolidGroup = $"../RealityA"
@onready var b: SolidGroup = $"../RealityB"
var in_a := true
var blocked := 0

func _ready() -> void:
	_apply()

func _apply() -> void:
	var solid := a if in_a else b
	player.use_terrain(1 | solid.collision_layer)
	a.display(in_a, true)
	b.display(not in_a, true)

func before_move(frame: Dictionary) -> void:
	blocked = maxi(0, blocked - 1)
	if not frame.get("ability", false):
		return
	var destination := b if in_a else a
	# Reject any positive penetration, but allow flush contact.
	if destination.intersects(player.bounds()):
		blocked = 45
		return
	blocked = 0
	in_a = not in_a
	_apply()

func status() -> String:
	return "Layer %s    %s" % ["A" if in_a else "B", "Blocked - move clear" if blocked else "Q  Shift"]
