extends Node2D
## Developer fixture only (run with F6). Placeholder geometry, not level design.
## Q moves the freeze, E pulls a lever, R retries, Escape pauses.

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
	if frame.get("retry", false) or player.position.y > 280:
		retry()
		return
	mechanic.before_move(frame)
	player.simulate(frame, dt)
	$Player/View.advance(player.facing, player.pose(), dt)
	$Info.text = "Q move freeze   E lever   R retry\n" + mechanic.status()

func retry() -> void:
	mechanic.reset()
	player.position = spawn
	player.velocity = Vector2.ZERO
	player.facing = 1
	player.first_step = true
	player.force_update_transform()
