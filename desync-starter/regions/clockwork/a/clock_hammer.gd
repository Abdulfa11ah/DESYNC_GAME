extends Node2D
## Section 1 hammer. Place this node at the raised head position.
## At 1x the opening is too short to cross. A slow local clock makes it passable.
## A stopped hammer follows the same rule as a round: safe, then solid.

signal player_struck
signal cue(id: StringName) ## hammer.fall, hammer.impact

const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const MAX_RATE := 4.0
const MAX_STEP := 2.0

@export var player: Runner
@export var head_size := Vector2(64, 16)
@export var drop := 56.0 ## Head travel in pixels.
@export var floor_distance := 72.0 ## Raised head centre down to the floor.
## Clock seconds, so a 0.25x field stretches all four by four.
@export var up_seconds := 0.1
@export var fall_seconds := 0.15
@export var down_seconds := 0.6
@export var rise_seconds := 0.2

var rate_of := Callable() ## func(rect: Rect2) -> float. Unset means 1x.
var time := 0.0 ## Position in the cycle. Kept while frozen.
var struck := false
var head: ClockBody
var _before := Rect2()


func _ready() -> void:
	if not player or drop <= 0 or minf(fall_seconds, rise_seconds) <= 0:
		push_error("clock_hammer: assign player and use positive drop, fall and rise")
		return
	head = ClockBody.new(head_size)
	add_child(head)
	reset()


func reset() -> void:
	time = 0.0
	struck = false
	head.clear()
	head.position = Vector2.ZERO
	head.force_update_transform()


func cycle() -> float:
	return up_seconds + fall_seconds + down_seconds + rise_seconds


## Head travel below the raised position at a point in the cycle.
func depth(at: float) -> float:
	var t := fposmod(at, cycle()) - up_seconds
	if t <= 0:
		return 0.0
	if t < fall_seconds:
		return drop * t / fall_seconds
	t -= fall_seconds
	if t < down_seconds:
		return drop
	return drop * (1.0 - (t - down_seconds) / rise_seconds)


## Seconds per cycle, at 1x, that a standing player fits under the head.
func open_seconds(player_height := 24.0) -> float:
	var safe := clampf((floor_distance - head_size.y * 0.5 - player_height) / drop, 0.0, 1.0)
	return up_seconds + (fall_seconds + rise_seconds) * safe


func rate() -> float:
	return clampf(rate_of.call(head.box()), 0.0, MAX_RATE) if rate_of.is_valid() else 1.0


func before_move(_frame: Dictionary) -> void:
	if head:
		_before = player.bounds()
		head.settle(is_zero_approx(rate()), _before)


func after_move() -> void:
	if not head:
		return
	var dt := 1.0 / Engine.physics_ticks_per_second
	var now := player.bounds()
	var move := now.position - _before.position
	var fastest := drop / minf(fall_seconds, rise_seconds) * MAX_RATE
	var count := maxi(1, ceili(fastest * dt / MAX_STEP))
	for step in count:
		var local := rate()
		head.settle(is_zero_approx(local), now)
		var was := depth(time)
		time = fposmod(time + dt * local / count, cycle())
		var next := depth(time)
		var a := Rect2(_before.position + move * (float(step) / count), now.size)
		var b := Rect2(_before.position + move * (float(step + 1) / count), now.size)
		if head.sweep(Vector2(0, next), a, b) and not struck:
			struck = true
			player_struck.emit()
		if was <= 0 and next > 0:
			cue.emit(&"hammer.fall")
		elif was < drop and next >= drop:
			cue.emit(&"hammer.impact")
