extends StaticBody2D
## Ping-pong platform on a local clock. Call step() once per physics tick,
## before the player moves. Origin is the middle of the top surface.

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
	return ShapeBounds.of($Shape)

func reset() -> void:
	distance = 0.0
	direction = 1
	rate = 1.0
	position = start
	force_update_transform()

func step(dt: float, fields: Array, player: Runner) -> void:
	var length := travel.length()
	if length <= 0.0:
		return
	var count := maxi(1, ceili(speed * MAX_RATE * dt / MAX_STEP))
	for i in count:
		rate = ClockField.resolve(bounds(), fields)
		if rate == 0.0:
			return # Phase and direction are kept for the thaw.
		var next := distance + direction * speed * rate * dt / count
		var turn := direction
		if next >= length:
			next = length
			turn = -1
		elif next <= 0.0:
			next = 0.0
			turn = 1
		if not _move(start + travel / length * next, player):
			return # Blocked by the player: wait, never crush or embed.
		distance = next
		direction = turn

func _move(target: Vector2, player: Runner) -> bool:
	var delta := target - position
	var body := player.bounds()
	var top := bounds()
	var riding := player.velocity.y >= 0.0 and absf(body.end.y - top.position.y) <= 1.0 \
		and body.end.x > top.position.x and body.position.x < top.end.x
	if not riding:
		if Rect2(top.position + delta, top.size).intersects(body):
			return false
		position = target
		force_update_transform() # So the player collides with it this tick.
		return true
	player.add_collision_exception_with(self)
	var blocked := player.test_move(player.global_transform, delta)
	if not blocked:
		player.position += delta
		position = target
		force_update_transform()
	player.remove_collision_exception_with(self)
	return not blocked
