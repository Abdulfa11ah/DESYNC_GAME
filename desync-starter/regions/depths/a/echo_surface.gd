extends Node2D
# A platform that stays solid while hidden. Set `size`; do not scale or rotate.

signal collapse_started(surface: Node2D)

enum State { SOLID, WARNING, COLLAPSED, RESTORING }

@export var surface_id: StringName = &""
@export var size := Vector2(96, 16)
@export var fragile := false
@export var always_visible := false  ## Stable retry ledges.
@export var responds_to_pulse := true
@onready var art: TileMapLayer = $Tiles
@export var warning_seconds := 0.7
@export var restore_seconds := 3.0
@export_flags_2d_physics var solid_layer := 1

var player: Runner
var _body: StaticBody2D
var _shape: CollisionShape2D
var _rect := RectangleShape2D.new()
var _state := State.SOLID
var _state_left := 0.0
var _reveal_left := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rect.size = size
	_body = StaticBody2D.new()
	_body.collision_layer = solid_layer
	_body.collision_mask = 0
	_shape = CollisionShape2D.new()
	_shape.shape = _rect
	_body.add_child(_shape)
	add_child(_body)
	_refresh()


func can_echo() -> bool:
	return responds_to_pulse and _is_present()


func is_fragile() -> bool:
	return fragile


func echo_distance(from: Vector2) -> float:
	var half := size * 0.5
	return from.distance_to(to_global(to_local(from).clamp(-half, half)))


func on_echo(seconds: float) -> void:
	_reveal_left = seconds  # Refresh, never stack.
	_refresh()


func collapse(seconds_until_restore: float) -> void:
	_state = State.COLLAPSED
	_state_left = seconds_until_restore
	_shape.disabled = true
	_refresh()


func tick(delta: float) -> void:
	_reveal_left = maxf(0.0, _reveal_left - delta)
	_state_left -= delta
	match _state:
		State.SOLID:
			if fragile and _player_stands_here():
				_state = State.WARNING
				_state_left = warning_seconds
				collapse_started.emit(self)
		State.WARNING:
			if _state_left <= 0.00001:
				collapse(restore_seconds)
		State.COLLAPSED:
			if _state_left <= 0.00001:
				_state = State.RESTORING
	if _state == State.RESTORING and _is_clear():
		_state = State.SOLID
		_shape.disabled = false
	_refresh()


# True only for a real landing or walking on from above, never for a side touch.
func _player_stands_here() -> bool:
	return player != null and player.grounded and player.feet().intersects(Rect2(global_position - size * 0.5, size).grow(0.5))


func _is_clear() -> bool:
	return player == null or not player.bounds().intersects(Rect2(global_position - size * 0.5, size))


func _is_present() -> bool:
	return _state == State.SOLID or _state == State.WARNING


func _shown() -> bool:
	return always_visible or _reveal_left > 0.00001 or _state == State.WARNING


func _shows_cracks() -> bool:
	return fragile


func _refresh() -> void:
	art.visible = _shown() and _is_present()
	if _shows_cracks():
		art.modulate = Color(1.7, 0.4, 0.4) if _state == State.WARNING else Color(1.5, 0.85, 0.55)
	elif not always_visible:
		art.modulate = Color(0.7, 1.5, 1.6)
