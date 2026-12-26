extends StaticBody2D
## Level platform circling a pin. It never rotates, so its rectangle stays
## axis-aligned. Origin of this node is the middle of the top surface.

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
	reset()

func reset() -> void:
	rate = 1.0
	angle = deg_to_rad(start_degrees)
	_place(centre + Vector2.from_angle(angle) * radius)

func in_window() -> bool:
	return absf(angle_difference(angle, deg_to_rad(pin_degrees))) <= deg_to_rad(window_degrees)

func step(dt: float, player: Runner) -> void:
	var turn := turn_speed * rate * dt
	if turn <= 0.0:
		return
	var count := maxi(1, ceili(turn * radius / 2.0))
	for i in count:
		var part := turn / count
		if not _move(centre + Vector2.from_angle(angle + part) * radius, player):
			return
		# Half-open interval (angle, angle + part]: one crossing, one cue.
		var to_pin := wrapf(deg_to_rad(pin_degrees) - angle, 0.0, TAU)
		angle = wrapf(angle + part, 0.0, TAU)
		if to_pin > 0.0 and to_pin <= part:
			aligned.emit()

func _move(target: Vector2, player: Runner) -> bool:
	var delta := target - position
	var body := player.bounds()
	var top := ShapeBounds.of($Shape)
	var riding := player.velocity.y >= 0.0 and absf(body.end.y - top.position.y) <= 1.0 \
		and body.end.x > top.position.x and body.position.x < top.end.x
	if not riding:
		if Rect2(top.position + delta, top.size).intersects(body):
			return false
		_place(target)
		return true
	player.add_collision_exception_with(self)
	var blocked := player.test_move(player.global_transform, delta)
	if not blocked:
		player.position += delta
		_place(target)
	player.remove_collision_exception_with(self)
	return not blocked

func _place(target: Vector2) -> void:
	position = target
	force_update_transform()
