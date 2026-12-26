extends Node2D
## TEMPORARY stand-in for the lead's pulse, era and rate devices. Remove it and
## test_double.tscn when the real devices exist. Placeholder geometry only.
## Q pulse. E changes era (or, right of the mid ledge's middle, cycles the rate).
## R retries. Escape pauses.

const RATES: Array[float] = [1.0, 0.25, 0.0]

@onready var controls: GameInput = $GameInput
@onready var core: Node2D = $Core
@onready var player: Runner = $Core/Player
@onready var mechanic: RegionMechanic = $Core/Mechanic
var keys: Array = [&"sound", &"speed", &"timeline"] ## Debug run only.
var rate_index := 0
var paused := false
var note := ""

func _ready() -> void:
	mechanic.activate(func(key): return key in keys)
	mechanic.distant_cue.connect(func(): note = "Distant cue")
	mechanic.scarf_clue.connect(func(): note = "[scarf clue ID]")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		paused = not paused
		controls.clear()
	elif not paused:
		controls.capture(event)

func _physics_process(dt: float) -> void:
	if not paused:
		tick(controls.consume(), dt)

func tick(frame: Dictionary, dt: float) -> void:
	if frame.get("retry", false) or player.position.y > 270:
		retry()
		return
	if frame.get("ability", false):
		mechanic.pulse()
	if frame.get("interact", false):
		if player.position.x < 245:
			mechanic.set_era(not mechanic.future)
		else:
			rate_index = (rate_index + 1) % RATES.size()
			mechanic.set_rate(RATES[rate_index])
	mechanic.before_move(frame)
	player.simulate(frame, dt)
	$Core/Player/View.advance(player.facing, player.pose(), dt)
	mechanic.after_move()
	$Info.text = "Q pulse   E era/rate   R retry\n%s   %s" % [mechanic.status(), note]

func retry() -> void:
	rate_index = 0
	mechanic.reset()
	player.position = core.get_node("Spawns").get_node(NodePath(mechanic.spawn_id())).position
	player.velocity = Vector2.ZERO
	player.first_step = true
	player.force_update_transform()
