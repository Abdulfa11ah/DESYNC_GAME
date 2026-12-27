extends RegionMechanic
## Section 2 "frozen rounds". One lever: fire -> freeze <-> thaw.
## Call before_move() before the player moves and after_move() after it.

signal player_struck ## Once per attempt. The host chooses the retry.
signal completed ## Once. The host records clockwork.volley.
## Hook for team-made audio and effects: volley.warning, volley.launch,
## volley.freeze, volley.thaw, volley.aligned, volley.solved
signal cue(id: StringName)

const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const Lane := preload("res://regions/clockwork/a/volley_lane.gd")
const COUNT := 3
const MAX_RATE := 4.0
const MAX_STEP := 2.0 ## Largest pixel move between local clock samples.

enum Phase { SPENT, QUEUED, WARNING, FLYING }

class Shot extends RefCounted:
	var lane: Lane
	var body: ClockBody
	var phase := Phase.SPENT
	var wait := 0

@export var player: Runner
@export var lanes_root: Node2D ## Three volley_lane.gd nodes.
@export var lever: FixtureZone
@export var landing: FixtureZone
@export var bypass: SolidGroup ## Permanent way through, closed until completed.
@export var round_size := Vector2(32, 8)
@export var speed := 80.0 ## Pixels per second at 1x.
## Launch times are computed so all rounds reach their Align markers together.
@export var auto_timing := true
@export var launch_ticks := PackedInt32Array([0, 30, 60]) ## Used when auto_timing is off.
@export var warning_ticks := 30
@export var snap_pixels := 8.0 ## Freeze this close to a marker and the round locks onto it.

var rate_of := Callable() ## func(rect: Rect2) -> float. Unset means 1x.
var frozen := false
var done := false
var struck := false
var shots: Array[Shot] = []
var _delays := PackedInt32Array()
var _bypass_layer := 1
var _before := Rect2()
var _aligned := 0


func _ready() -> void:
	if not _valid():
		return
	_bypass_layer = bypass.collision_layer
	for lane: Lane in lanes_root.get_children():
		var shot := Shot.new()
		shot.lane = lane
		lane.box_size = round_size
		lane.queue_redraw()
		shot.body = ClockBody.new(round_size)
		lane.add_child(shot.body)
		shots.append(shot)
	_delays = _plan()
	reset()
	_open_bypass()


func _valid() -> bool:
	if not (player and lanes_root and lever and landing and bypass):
		push_error("frozen_volley: assign player, lanes_root, lever, landing and bypass")
		return false
	if lanes_root.get_child_count() != COUNT or launch_ticks.size() != COUNT or speed <= 0:
		push_error("frozen_volley: needs %d lanes, %d launch_ticks and speed > 0" % [COUNT, COUNT])
		return false
	for lane in lanes_root.get_children():
		if not (lane is Lane and lane.valid()):
			push_error("frozen_volley: %s needs volley_lane.gd with Start, End, Align" % lane.name)
			return false
		if lane.align_distance() < 0:
			push_error("frozen_volley: move %s/Align onto its Start-End line" % lane.name)
			return false
	return true


## Launch delay per lane, in ticks.
func _plan() -> PackedInt32Array:
	var flight := PackedInt32Array()
	for shot in shots:
		flight.append(roundi(shot.lane.align_distance() / speed * Engine.physics_ticks_per_second))
	var plan := PackedInt32Array()
	var longest := maxi(flight[0], maxi(flight[1], flight[2]))
	var arrivals: Array[int] = []
	for i in COUNT:
		plan.append(longest - flight[i] if auto_timing else launch_ticks[i])
		arrivals.append(plan[i] + flight[i])
	var spread: float = (arrivals.max() - arrivals.min()) * speed / Engine.physics_ticks_per_second
	if spread > snap_pixels * 2.0 + 1.0:
		push_warning("frozen_volley: no single freeze can lock all three rounds (%.0f px apart)" % spread)
	return plan


## Removes all rounds and timers. Keeps `done`.
func reset() -> void:
	frozen = false
	struck = false
	_aligned = 0
	for shot in shots:
		_retire(shot)


func _retire(shot: Shot) -> void:
	shot.phase = Phase.SPENT
	shot.wait = 0
	shot.lane.lit = false
	shot.body.clear()
	shot.body.position = shot.lane.start()
	shot.body.hide()


func busy() -> bool:
	return shots.any(func(shot): return shot.phase != Phase.SPENT)


## True when every remaining round is held by a local clock, not by the lever.
func stalled() -> bool:
	return not frozen and busy() and shots.all(func(shot): return shot.phase == Phase.SPENT \
		or (shot.phase == Phase.FLYING and is_zero_approx(rate_at(shot.body.box()))))


func fire() -> void:
	reset()
	for i in shots.size():
		shots[i].wait = _delays[i] + warning_ticks
		shots[i].phase = Phase.QUEUED
		_schedule(shots[i])


func _schedule(shot: Shot) -> void:
	if shot.phase == Phase.QUEUED and shot.wait <= warning_ticks and shot.wait > 0:
		shot.phase = Phase.WARNING
		shot.body.warning = true
		shot.body.show()
		cue.emit(&"volley.warning")
	elif shot.phase != Phase.FLYING and shot.phase != Phase.SPENT and shot.wait <= 0:
		shot.phase = Phase.FLYING
		shot.body.warning = false
		shot.body.show()
		cue.emit(&"volley.launch")


## Freeze transfer entry point, also usable by B.
func set_frozen(value: bool) -> void:
	if value == frozen:
		return
	frozen = value
	if frozen:
		# Forgiving lock. An overlapping round stays non-solid until you leave it.
		for shot in shots:
			if shot.phase == Phase.FLYING and shot.body.position.distance_to(shot.lane.align()) <= snap_pixels:
				shot.body.position = shot.lane.align()
				shot.body.force_update_transform()
	cue.emit(&"volley.freeze" if frozen else &"volley.thaw")


## Call from the area's enter() with the stored clockwork.volley flag.
func restore(was_done: bool) -> void:
	done = was_done
	if is_node_ready():
		_open_bypass()


## Local rate. B can read this.
func rate_at(rect: Rect2) -> float:
	if frozen:
		return 0.0
	return clampf(rate_of.call(rect), 0.0, MAX_RATE) if rate_of.is_valid() else 1.0


func aligned_count() -> int:
	return _aligned


func before_move(frame: Dictionary) -> void:
	if shots.is_empty():
		return
	_before = player.bounds()
	if frame.get("interact", false) and lever.contains(_before):
		if not busy() or stalled():
			fire()
		else:
			set_frozen(not frozen)
	_settle(_before)


func after_move() -> void:
	if shots.is_empty():
		return
	var dt := 1.0 / Engine.physics_ticks_per_second
	var now := player.bounds()
	for shot in shots:
		if shot.phase == Phase.FLYING:
			_advance(shot, dt, _before, now)
		elif shot.phase != Phase.SPENT and not frozen:
			shot.wait -= 1
			_schedule(shot)
	_settle(now)
	_mark()
	if not done and player.grounded and landing.contains(now):
		done = true
		cue.emit(&"volley.solved")
		completed.emit()
	_open_bypass()


func _advance(shot: Shot, dt: float, from: Rect2, to: Rect2) -> void:
	var body := shot.body
	var move := to.position - from.position
	var count := maxi(1, ceili(speed * MAX_RATE * dt / MAX_STEP))
	for step in count:
		var rate := rate_at(body.box())
		body.settle(is_zero_approx(rate), to)
		var target := body.position.move_toward(shot.lane.finish(), speed * rate * dt / count)
		var a := Rect2(from.position + move * (float(step) / count), from.size)
		var b := Rect2(from.position + move * (float(step + 1) / count), from.size)
		if body.sweep(target, a, b) and not struck:
			struck = true
			player_struck.emit()
		if body.position.is_equal_approx(shot.lane.finish()):
			_retire(shot)
			return


func _settle(hero: Rect2) -> void:
	for shot in shots:
		if shot.phase == Phase.FLYING:
			shot.body.settle(is_zero_approx(rate_at(shot.body.box())), hero)


## Lights each marker while its round is inside the lock window.
func _mark() -> void:
	var count := 0
	for shot in shots:
		var near := shot.phase == Phase.FLYING \
			and shot.body.position.distance_to(shot.lane.align()) <= maxf(snap_pixels, 1.0)
		shot.lane.lit = near
		count += int(near)
	if count == COUNT and _aligned < COUNT:
		cue.emit(&"volley.aligned")
	_aligned = count


func _open_bypass() -> void:
	var open := done and (bypass.collision_layer != 0 or not bypass.intersects(player.bounds()))
	bypass.collision_layer = _bypass_layer if open else 0
	bypass.visible = open


func status() -> String:
	var note := "Bypass open   " if done else ""
	if not busy():
		return note + "E at lever  Fire"
	if stalled():
		return note + "E at lever  Reload"
	return note + "E at lever  %s   aligned %d/%d" % ["Thaw" if frozen else "Freeze", _aligned, COUNT]
