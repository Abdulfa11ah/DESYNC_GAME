extends Node2D
## Developer fixture only (run with F6). Placeholder geometry, not level design.
## E toggles the freeze field, R resets, Escape pauses.

@onready var controls: GameInput = $GameInput
@onready var player: Runner = $Player
@onready var mechanic: RegionMechanic = $Mechanic
@onready var spawn: Vector2 = $Player.position
var paused := false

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
	if frame.get("retry", false):
		mechanic.reset()
		$Fields/Freeze.set_enabled(false)
		player.position = spawn
		player.velocity = Vector2.ZERO
		return
	if frame.get("interact", false):
		$Fields/Freeze.set_enabled(not $Fields/Freeze.enabled)
	mechanic.before_move(frame)
	player.simulate(frame, dt)
	$Player/View.advance(player.facing, player.pose(), dt)
	$Info.text = "E freeze   R reset   Esc pause\n" + mechanic.status()
