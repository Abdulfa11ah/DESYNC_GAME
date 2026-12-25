class_name Runner
extends CharacterBody2D

enum State { GROUNDED, RISING, FALLING, WALL_SLIDE, DASH }

@export var config: MovementConfig
var state := State.FALLING
var facing := 1
var grounded := false
var first_step := true
var wall_side := 0
var last_push_side := 0
var air_ready := true
var dash_ready := true
var dash_left := 0.0
var grace := 0.0
var buffered := 0.0
var steer_left := 0.0
var jump_cuttable := false
var air_pose := false

func bounds() -> Rect2:
	return ShapeBounds.of($BodyShape)

func feet() -> Rect2:
	var body := bounds()
	return Rect2(body.position.x + 1, body.end.y - 2, body.size.x - 2, 2)

func _supported() -> bool:
	return test_move(global_transform, Vector2.DOWN * 0.2)

# A terrain change may invalidate move_and_slide's cached contacts.
func use_terrain(mask: int) -> void:
	if collision_mask == mask:
		return
	collision_mask = mask
	if grounded and not _supported():
		grounded = false
		grace = config.coyote_seconds
	if wall_side and not test_move(global_transform, Vector2(wall_side * 0.2, 0)):
		wall_side = 0

func _jump() -> bool:
	if buffered <= 0:
		return false
	if grounded or grace > 0.00001:
		velocity.y = -config.jump_speed
	elif config.enable_wall and wall_side and wall_side != last_push_side:
		facing = -wall_side
		last_push_side = wall_side
		velocity = Vector2(facing * config.wall_push, -config.wall_lift)
		steer_left = config.steer_lock
	elif config.enable_air_jump and air_ready:
		velocity.y = -config.air_jump_speed
		air_ready = false
		air_pose = true
	else:
		return false
	buffered = 0
	grace = 0
	grounded = false
	jump_cuttable = true
	return true

func _walk(axis: int, dt: float) -> void:
	if steer_left > 0.00001:
		return
	var rate := config.acceleration if grounded else config.air_acceleration
	if not axis:
		rate = config.brake if grounded else config.air_brake
	elif axis * velocity.x < 0:
		rate = config.reverse
	velocity.x = move_toward(velocity.x, axis * config.speed, rate * dt)

func simulate(frame: Dictionary, dt: float) -> void:
	if first_step:
		grounded = _supported()
		first_step = false
	var axis: int = frame.get("axis", 0)
	if frame.get("jump", false):
		buffered = config.buffer_seconds
	if dash_left <= 0:
		if axis and steer_left <= 0.00001:
			facing = axis
		var launched := _jump()
		if not launched and frame.get("dash", false) and config.enable_dash and dash_ready:
			dash_ready = false
			dash_left = config.dash_seconds
			jump_cuttable = false
			steer_left = 0
		else:
			_walk(axis, dt)
			if not launched:
				velocity.y = minf(config.terminal_speed, velocity.y + config.gravity * dt)
			if jump_cuttable and not frame.get("jump_held", false):
				if velocity.y < 0:
					velocity.y *= config.jump_cut
				jump_cuttable = false
			if _sliding(axis):
				velocity.y = minf(velocity.y, config.slide_speed)

	var dashing := dash_left > 0
	if dashing:
		# Preserve 33 px even though 110 ms spans a fractional last tick.
		velocity = Vector2(facing * config.dash_speed * minf(1, dash_left / dt), 0)
		dash_left = maxf(0, dash_left - dt)
	var supported_before := grounded
	move_and_slide()
	grounded = is_on_floor() or (dashing and supported_before and _supported())
	wall_side = -signi(roundi(get_wall_normal().x)) if is_on_wall() else 0
	if is_on_ceiling():
		velocity.y = maxf(0, velocity.y)
		jump_cuttable = false
	if wall_side and wall_side * velocity.x > 0:
		velocity.x = 0
	if dashing and wall_side == facing:
		dash_left = 0
		velocity.x = 0
	if dashing and dash_left <= 0:
		velocity.x = clampf(velocity.x, -config.speed, config.speed)
	grace = maxf(0, grace - dt)
	buffered = maxf(0, buffered - dt)
	steer_left = maxf(0, steer_left - dt)
	if grounded:
		grace = 0
		air_ready = true
		air_pose = false
		last_push_side = 0
		if not dashing:
			dash_ready = true
	elif supported_before:
		grace = config.coyote_seconds
	if dash_left > 0:
		state = State.DASH
	elif grounded:
		state = State.GROUNDED
	elif _sliding(axis):
		state = State.WALL_SLIDE
	else:
		state = State.RISING if velocity.y < 0 else State.FALLING

func _sliding(axis: int) -> bool:
	return config.enable_wall and not grounded and wall_side != 0 and wall_side == axis and velocity.y > 0

func pose() -> StringName:
	match state:
		State.GROUNDED: return &"run" if absf(velocity.x) > 1 else &"idle"
		State.RISING: return &"double_jump" if air_pose else &"jump"
		State.WALL_SLIDE: return &"wall_slide"
		State.DASH: return &"dash"
		_: return &"fall"
