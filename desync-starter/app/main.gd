extends Node

const AREAS = {
	&"camp": preload("res://world/camp.tscn"),
	&"forest": preload("res://world/timeworn_forest.tscn"),
	&"dunes": preload("res://world/echoing_dunes.tscn"),
	&"mirror": preload("res://world/mirror_fracture.tscn")
}
const DEFAULT_CONFIG := preload("res://player/movement_default.tres")
var tuning: MovementConfig = DEFAULT_CONFIG.duplicate()
var session := RunState.new()
var area: PlayArea
var pending := false
@onready var controls: GameInput = $GameInput

func _ready() -> void:
	_load_area(&"camp", &"Entry")

func _load_area(id: StringName, marker: StringName) -> void:
	var incoming: PlayArea = AREAS[id].instantiate()
	if not incoming.get_node("Spawns").has_node(NodePath(marker)):
		push_error("Missing marker %s in %s" % [marker, id])
		marker = &"Entry"
	controls.clear()
	if area:
		$WorldSlot.remove_child(area)
		area.queue_free()
	session.region = id
	session.checkpoint = marker
	area = incoming
	$WorldSlot.add_child(area)
	area.enter(session, tuning)
	area.retry_requested.connect(retry)
	area.travel_requested.connect(travel)
	area.checkpoint_reached.connect(_checkpoint)
	area.crystal_collected.connect(_collect)
	pending = false
	refresh()

func _checkpoint(id: StringName) -> void:
	session.checkpoint = id

func _collect(id: StringName) -> void:
	session.award(id)

func queue_area(id: StringName, marker: StringName) -> void:
	if pending:
		return
	pending = true
	_load_area.call_deferred(id, marker)

func travel(id: StringName) -> void:
	var marker := &"Entry"
	if id == &"camp" and session.region != &"camp":
		marker = session.region
	queue_area(id, marker)

func retry() -> void:
	queue_area(session.region, session.checkpoint)

func _input(event: InputEvent) -> void:
	if pending:
		return
	if event.is_action_pressed(&"pause"):
		pause(not get_tree().paused)
		get_viewport().set_input_as_handled()
	elif not get_tree().paused:
		controls.capture(event)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		pause(true)

func pause(value: bool) -> void:
	controls.clear()
	area.player.buffered = 0
	get_tree().paused = value
	$Interface/Pause.visible = value

func _physics_process(dt: float) -> void:
	if pending or get_tree().paused:
		return
	area.step(controls.consume(), dt)
	refresh()

func refresh() -> void:
	$Interface/HUD.text = "%s     Crystals %d/3     %s" % [area.title, session.crystals.size(), area.status()]
