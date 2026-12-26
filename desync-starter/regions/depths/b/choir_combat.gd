extends Node2D
## Only the Silent Choir lends these attacks. The shared Runner keeps movement control.
const Cues := preload("res://regions/depths/a/depths_cues.gd")
const HIT_LAYER := 1 << 16
const RANGE := 420.0
const SHOT_SPEED := 520.0

var _melee_wait := 0.0
var _ranged_wait := 0.0
var _shots: Array[Dictionary] = []
var _slash: Label

func _ready() -> void:
	# A slot shuffle must never teleport a projectile already in flight.
	top_level = true
	global_transform = Transform2D.IDENTITY
	_slash = Cues.caption(self, Vector2.ZERO, "Hit", 14)
	_slash.hide()

func tick(player: Runner, frame: Dictionary, dt: float) -> void:
	_melee_wait = maxf(0.0, _melee_wait - dt)
	_ranged_wait = maxf(0.0, _ranged_wait - dt)
	var facing := player.facing
	if frame.get("melee", false) and _melee_wait <= 0.00001:
		_melee_wait = 0.35
		var at := player.global_position + Vector2(facing * 30, -20)
		_slash.global_position = at - Vector2(64, 9)
		_strike(at, Vector2(40, 48), player)
	_slash.visible = _melee_wait > 0.23
	if frame.get("ranged", false) and _ranged_wait <= 0.00001:
		_ranged_wait = 0.45
		var gem := Cues.gem(self, to_local(player.global_position) + Vector2(facing * 12, -20), &"dunes")
		gem.scale = Vector2.ONE * 0.45
		gem.z_index = 8
		_shots.append({"view": gem, "direction": facing, "left": RANGE})
	for i in range(_shots.size() - 1, -1, -1):
		var shot := _shots[i]
		var distance := minf(shot.left, SHOT_SPEED * dt)
		shot.view.position.x += shot.direction * distance
		shot.left -= distance
		if _strike(shot.view.global_position, Vector2(12, 12), player) or shot.left <= 0.0:
			shot.view.queue_free()
			_shots.remove_at(i)

func _strike(at: Vector2, size: Vector2, player: Runner) -> bool:
	var rect := RectangleShape2D.new()
	rect.size = size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = rect
	query.transform = Transform2D(0.0, at)
	query.collision_mask = HIT_LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		if result.collider.take_hit(1, player):
			return true
	return false

func clear() -> void:
	_slash.hide()
	for shot in _shots:
		shot.view.queue_free()
	_shots.clear()
