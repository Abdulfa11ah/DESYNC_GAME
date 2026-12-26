extends CharacterBody2D
# The unseen real body moves, hurts, splashes and triggers the trap.
# The image replays it `image_delay` seconds later and has no collision.

signal fell
signal contact_hit(damage: int)

enum State { IDLE, CHASING, FALLING, GONE }

const Cues := preload("res://regions/depths/a/depths_cues.gd")

@export var body_size := Vector2(24, 40)
@export var speed := 90.0
@export var leash := Vector2(-80, 560)  ## Min and max X offset from spawn.
@export var start_delay := 0.6
@export var image_delay := 1.0
@export var step_interval := 0.4
@export var fall_seconds := 0.8
@export var contact_damage := 1
@export var contact_repeat := 1.0
@export var reset_depth := 400.0  ## Reset if it drops this far below spawn.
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
	process_mode = Node.PROCESS_MODE_PAUSABLE
	collision_layer = 0  # The unseen body never blocks the player.
	collision_mask = floor_mask
	var rect := RectangleShape2D.new()
	rect.size = body_size
	var shape := CollisionShape2D.new()
	shape.shape = rect
	add_child(shape)
	_image = preload("res://player/player_view.tscn").instantiate()
	_image.top_level = true
	_image.modulate = Color(1.5, 0.48, 0.75, 0.8)
	_image.scale = Vector2.ONE * 1.5
	add_child(_image)
	_spawn = global_transform
	reset(true)


# The only teleport. Always reseeds the history.
func reset(available: bool) -> void:
	global_transform = _spawn
	velocity = Vector2.ZERO
	collision_mask = floor_mask
	_state = State.IDLE if available else State.GONE
	_face = 1
	_wait = 0.0
	_step_left = 0.0
	_contact_left = 0.2  # Ignore stale overlaps right after a teleport.
	_history.clear()
	var samples := int(round(image_delay * Engine.physics_ticks_per_second)) + 1
	for i in samples:
		_history.append({"xf": _spawn, "face": 1})
	_show_image(_history[0], 0.0)
	_image.visible = available


func activate() -> void:
	if _state == State.IDLE:
		_state = State.CHASING
		_wait = start_delay


func is_chasing() -> bool:
	return _state == State.CHASING


func fall() -> void:
	if _state != State.CHASING:
		return  # Resolve once.
	_state = State.FALLING
	_fall_left = fall_seconds
	collision_mask = 0
	velocity.x = 0.0
	fell.emit()


func tick(delta: float) -> void:
	if _state == State.GONE:
		return
	if _state == State.FALLING:
		_fall_left -= delta
		if _fall_left > 0.0:
			velocity.y += _gravity * delta
			move_and_slide()
		elif _fall_left <= -image_delay:
			_state = State.GONE  # The image has finished the fall.
			_image.visible = false
			return
	else:
		_move(delta)
	_history.append({"xf": global_transform, "face": _face, "moving": absf(velocity.x) > 0.0})
	_history.pop_front()
	_show_image(_history[0], delta)


func _move(delta: float) -> void:
	var direction := 0.0
	if _state == State.CHASING and is_instance_valid(target):
		_wait = maxf(0.0, _wait - delta)
		var goal := clampf(target.global_position.x, _spawn.origin.x + leash.x, _spawn.origin.x + leash.y)
		if _wait <= 0.0 and absf(goal - global_position.x) > 2.0:
			direction = signf(goal - global_position.x)
	velocity.x = direction * speed
	if not is_on_floor():
		velocity.y += _gravity * delta
	move_and_slide()
	if direction != 0.0:
		_face = int(direction)
	if _state != State.CHASING:
		return
	_footsteps(delta)
	_contact(delta)
	if global_position.y > _spawn.origin.y + reset_depth:
		reset(true)


func _footsteps(delta: float) -> void:
	_step_left = maxf(0.0, _step_left - delta)
	if _step_left > 0.0 or absf(velocity.x) < 1.0 or not is_on_floor() or cues == null:
		return
	_step_left = step_interval
	var cue: StringName = Cues.STEP_LEFT  # Which side of the player it is on.
	if global_position.x > target.global_position.x:
		cue = Cues.STEP_RIGHT
	cues.emit_cue(cue, self)


func _contact(delta: float) -> void:
	_contact_left = maxf(0.0, _contact_left - delta)
	if _contact_left <= 0.0 and Rect2(global_position - body_size * 0.5, body_size).intersects(target.bounds()):
		_contact_left = contact_repeat
		contact_hit.emit(contact_damage)


func _show_image(sample: Dictionary, dt: float) -> void:
	_image.global_position = sample.xf.origin + Vector2(0, body_size.y * 0.5)
	_image.advance(sample.face, &"run" if sample.get("moving", false) else &"idle", dt)
