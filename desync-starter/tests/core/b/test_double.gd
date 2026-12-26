extends Node2D
## TEMPORARY stand-in for the lead's devices, the boss and the host callback.
## Starts after Core A's pin. Q: present/past. E: interact (at "freeze" it
## toggles the freeze). Walking past "right of the door" starts the rescue in
## place of the boss. R retries. Escape pauses.

@export var b_scene: PackedScene

@onready var controls: GameInput = $GameInput
@onready var player: Runner = $Core/Player
@onready var mechanic: RegionMechanic = $Core/Mechanic
var b: Node2D
var frozen := false
var paused := false
var transfers := 0
var cues := ""

func _ready() -> void:
	mechanic.b_scene = b_scene
	mechanic.activate(func(_key): return true)
	mechanic.restore(true, true)
	b = mechanic.mounted
	b.setup(func() -> bool:
		transfers += 1
		return true)
	b.rescue.knock_cue.connect(func(side: int, knocks: int):
		cues += "  %s x%d" % ["<" if side < 0 else ">", knocks])
	retry()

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
		mechanic.set_past(not mechanic.past)
	if frame.get("interact", false) and b.get_node("FreezeStation").contains(player.bounds()):
		frozen = not frozen
		mechanic.set_rate(0.0 if frozen else 1.0)
	if b.opened and not b.rescue.started and player.position.x > b.global_position.x + 180:
		b.rescue.others_clear = true
		b.rescue.start()
	mechanic.before_move(frame)
	player.simulate(frame, dt)
	$Core/Player/View.advance(player.facing, player.pose(), dt)
	mechanic.after_move()
	$Core/Camera2D.position.x = maxf(240, player.position.x)
	$Hud/Info.text = "Q era   E interact   R retry\n%s%s%s" % [b.status(), cues, "   Transfer requested" if transfers else ""]

func retry() -> void:
	frozen = false
	cues = ""
	mechanic.reset()
	b.reset()
	player.position = $Core.get_node("Spawns/pre_door").position
	player.velocity = Vector2.ZERO
	player.first_step = true
	player.force_update_transform()
