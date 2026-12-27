extends Node2D
## One local shot. Aimed to cross the guard marker before it reaches the Runner.
## The boss's sprite is presentation only, never an input to the simulation.

signal defeated
signal player_struck

const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const Lane := preload("res://regions/clockwork/a/volley_lane.gd")
const BossView := preload("res://visuals/boss_view.gd")

enum Phase { WAITING, WARN, FIRING, EXPOSED, RECOVER, DEFEATED }

@export var hits := 3
@export var speed := 108.0
@export var window := 34.0
@export var strike_reach := 56.0
@export var warn_seconds := 1.25
@export var open_seconds := 3.4
@export var recover_seconds := 0.85
@onready var lane: Lane = $Lane
var shot: ClockBody
var phase := Phase.WAITING
var left := 0.0
var remaining := 0
var actor: Node2D
var _runner: Runner
var _before := Rect2()
var _strike := false

func _ready() -> void:
	actor = BossView.new()
	add_child(actor)
	actor.configure(&"clockwork", 80.0)
	shot = ClockBody.new(Vector2(24, 12))
	lane.add_child(shot)
	restore(false)

func restore(won: bool) -> void:
	actor.visible = not won
	remaining = 0 if won else hits
	_set_phase(Phase.DEFEATED if won else Phase.WAITING)

func _set_phase(next: Phase) -> void:
	phase = next
	lane.lit = false
	$Lane/Align/Prompt.visible = next in [Phase.WARN, Phase.FIRING]
	if next != Phase.EXPOSED:
		shot.clear()
		shot.hide()
	match phase:
		Phase.WAITING:
			actor.show_pose(&"idle", -1)
		Phase.WARN:
			left = warn_seconds
			actor.show_pose(&"guard", -1)
			shot.position = lane.start()
			shot.warning = true
			shot.show()
		Phase.FIRING:
			actor.show_pose(&"attack", -1)
			shot.show()
		Phase.EXPOSED:
			left = open_seconds
			actor.show_pose(&"hurt", -1)
		Phase.RECOVER:
			left = recover_seconds
			actor.show_pose(&"guard", -1)
		Phase.DEFEATED:
			actor.show_pose(&"death", -1)

func before_move(runner: Runner, frame: Dictionary) -> void:
	_runner = runner
	_before = runner.bounds()
	_strike = frame.get("melee", false) and phase == Phase.EXPOSED
	if phase == Phase.FIRING and lane.lit and frame.get("ability", false):
		shot.position = lane.align()
		shot.force_update_transform()
		shot.settle(true, _before)
		_set_phase(Phase.EXPOSED)

func after_move() -> void:
	var dt := 1.0 / Engine.physics_ticks_per_second
	match phase:
		Phase.WAITING:
			if _runner.global_position.x >= $Trigger.global_position.x:
				_set_phase(Phase.WARN)
		Phase.WARN, Phase.RECOVER:
			left -= dt
			if left <= 0:
				_set_phase(Phase.FIRING if phase == Phase.WARN else Phase.WARN)
		Phase.FIRING:
			var next := shot.position.move_toward(lane.finish(), speed * dt)
			if shot.sweep(next, _before, _runner.bounds()):
				_set_phase(Phase.RECOVER)
				player_struck.emit()
			elif next == lane.finish():
				_set_phase(Phase.RECOVER)
			else:
				lane.lit = next.distance_to(lane.align()) <= window
		Phase.EXPOSED:
			left -= dt
			# Only the first part is solid. Never block a late approach.
			if left < open_seconds - 0.6:
				shot.clear()
				shot.hide()
			else:
				shot.settle(true, _runner.bounds())
			if _strike and in_reach():
				remaining -= 1
				if remaining == 0:
					_set_phase(Phase.DEFEATED)
					defeated.emit()
				else:
					_set_phase(Phase.RECOVER)
			elif left <= 0:
				_set_phase(Phase.RECOVER)

func in_reach() -> bool:
	var offset := global_position - _runner.global_position
	return absf(offset.x) <= strike_reach and absf(offset.y) <= 64.0 \
		and offset.x * _runner.facing >= 0.0

func status() -> String:
	var progress := "Golem %d/%d    " % [remaining, hits]
	match phase:
		Phase.WAITING:
			return "Approach the Golem. Freeze its shot at LOCK."
		Phase.WARN:
			return progress + "Watch the shot. Press Q at LOCK."
		Phase.FIRING:
			return progress + ("Q  Freeze now!" if lane.lit else "Wait for LOCK or jump the shot")
		Phase.EXPOSED:
			var hint := "J  Strike now!" if in_reach() else "Move close and face the Golem"
			return progress + "%s   %.1fs" % [hint, left]
		Phase.RECOVER:
			return progress + "Guard restored. Watch the next shot."
	return "Golem defeated. Collect the crystal on the right."
