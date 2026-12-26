class_name PlayArea
extends Node2D

signal travel_requested(destination: StringName)
signal checkpoint_reached(marker: StringName)
signal crystal_collected(region: StringName)
signal retry_requested

@export var id: StringName
@export var title: String
@export var width := 1440
@onready var player: Runner = $Player
@onready var view: PlayerView = $Player/View
@onready var camera: Camera2D = $Camera2D
@onready var mechanic: RegionMechanic = get_node_or_null("Mechanic")
@onready var checkpoint: FixtureZone = get_node_or_null("Checkpoint")
@onready var crystal: FixtureZone = get_node_or_null("Crystal")
var reached := false
var prompt := ""

func enter(session: RunState, tuning: MovementConfig) -> void:
	player.config = tuning
	player.position = $Spawns.get_node(NodePath(session.checkpoint)).position
	player.velocity = Vector2.ZERO
	reached = session.checkpoint == &"Retry"
	if crystal:
		crystal.get_node("Gem").play(id)
		crystal.visible = not session.crystals.has(id)
	if checkpoint and reached:
		checkpoint.get_node("Label").text = "Checkpoint saved"
	camera.limit_left = 0
	camera.limit_right = width
	camera.limit_top = 0
	camera.limit_bottom = 270
	follow()
	camera.reset_smoothing()
	camera.force_update_scroll()

func follow() -> void:
	camera.position = Vector2(clampf(roundf(player.position.x) + 40, 240, width - 240), 135)

func step(frame: Dictionary, dt: float) -> void:
	prompt = ""
	if frame.get("retry", false):
		retry_requested.emit()
		return
	if mechanic:
		mechanic.before_move(frame)
	player.simulate(frame, dt)
	view.advance(player.facing, player.pose(), dt)
	var body := player.bounds()
	if $FallZone.contains(body):
		retry_requested.emit()
		return
	if mechanic:
		mechanic.after_move()
	if checkpoint and not reached and checkpoint.contains(body):
		reached = true
		checkpoint.get_node("Label").text = "Checkpoint saved"
		checkpoint_reached.emit(&"Retry")
	if crystal and crystal.visible and crystal.contains(body):
		crystal.hide()
		crystal_collected.emit(id)
	for gate in $Gates.get_children():
		if gate.visible and gate.contains(body):
			prompt = "E  Enter " + gate.title
			if frame.get("interact", false):
				use_gate(gate.destination)
				return
	follow()

func use_gate(destination: StringName) -> void:
	travel_requested.emit(destination)

func status() -> String:
	if not prompt.is_empty():
		return prompt
	return mechanic.status() if mechanic else ""
