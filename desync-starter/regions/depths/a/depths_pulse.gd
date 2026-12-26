extends Node
# Device pulse service shared with Depths B. Targets implement:
# can_echo(), is_fragile(), echo_distance(from) and on_echo(seconds).

signal pulsed(origin: Vector2)
signal responded(target: Node2D, cue_id: StringName, order: int)

const Cues := preload("res://regions/depths/a/depths_cues.gd")

@export var near_threshold := 160.0
@export var max_range := 640.0  ## 0 = unlimited.
@export var cooldown := 1.5
@export var response_delay := 0.35
@export var response_gap := 0.15  ## Spacing between echoes, nearest first.
@export var reveal_seconds := 2.0

var listener: Node2D
var cues: Node2D
var _targets: Array = []
var _pending: Array[Dictionary] = []
var cooldown_left := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func register_target(target: Node2D) -> void:
	if not _targets.has(target):
		_targets.append(target)


func unregister_target(target: Node2D) -> void:
	_targets.erase(target)


func try_pulse() -> bool:
	# No stacking: wait for both the cooldown and the last echo.
	if listener == null or cues == null or cooldown_left > 0.00001 or not _pending.is_empty():
		return false
	cooldown_left = cooldown
	var origin := listener.global_position
	var found: Array[Dictionary] = []
	for target in _targets:
		if not is_instance_valid(target) or not target.can_echo():
			continue
		var distance: float = target.echo_distance(origin)
		if max_range <= 0.0 or distance <= max_range:
			found.append({"target": target, "distance": distance})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.distance < b.distance)
	for i in found.size():
		var target: Node2D = found[i].target
		var cue: StringName = Cues.ECHO_FAR
		if target.is_fragile():  # Fragile takes precedence over distance.
			cue = Cues.ECHO_FRAGILE
		elif found[i].distance <= near_threshold:
			cue = Cues.ECHO_NEAR
		_pending.append({"target": target, "cue": cue, "order": i + 1,
			"left": response_delay + response_gap * i})
	pulsed.emit(origin)
	return true


func reset() -> void:
	_pending.clear()
	cooldown_left = 0.0


func tick(delta: float) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta)
	if _pending.is_empty():
		return
	var waiting: Array[Dictionary] = []
	var due: Array[Dictionary] = []
	for echo in _pending:
		echo.left -= delta
		if echo.left <= 0.00001:
			due.append(echo)
		else:
			waiting.append(echo)
	_pending = waiting
	for echo in due:
		if not is_instance_valid(echo.target) or not echo.target.can_echo():
			continue
		echo.target.on_echo(reveal_seconds)
		cues.emit_cue(echo.cue, echo.target, echo.order, echo.target is Cues.Surface)
		responded.emit(echo.target, echo.cue, echo.order)
