extends Node

const AREAS = {
	&"camp": preload("res://world/camp.tscn"),
	&"forest": preload("res://world/timeworn_forest.tscn"),
	&"dunes": preload("res://world/echoing_dunes.tscn"),
	&"mirror": preload("res://world/mirror_fracture.tscn"),
	&"clockwork": preload("res://world/clockwork_ruins.tscn"),
	&"depths": preload("res://regions/depths/depths_greybox.tscn"),
	&"timeline": preload("res://regions/timeline/b/timeline_full.tscn"),
	&"core": preload("res://regions/core/a/core_a.tscn")
}
const DEFAULT_CONFIG := preload("res://player/movement_default.tres")
var tuning: MovementConfig = DEFAULT_CONFIG.duplicate()
var session := RunState.new()
var area: PlayArea
var pending := false
var transfer: Node
@onready var controls: GameInput = $GameInput

@onready var menu := $Interface/Pause
var debug_panel
var inspecting := false
var web_focus_callback: JavaScriptObject

func _ready() -> void:
	_fit_window()
	menu.resume_requested.connect(pause.bind(false))
	menu.return_requested.connect(return_to_camp)
	menu.restart_confirmed.connect(restart)
	if OS.is_debug_build() and ResourceLoader.exists("res://dev/debug_overlay.tscn"):
		debug_panel = load("res://dev/debug_overlay.tscn").instantiate()
		$Interface.add_child(debug_panel)
		inspecting = "--inspection" in OS.get_cmdline_user_args()
		if inspecting:
			get_tree().debug_collisions_hint = true
			var warning := Label.new()
			warning.text = "DEVELOPMENT   Collision inspection"
			warning.position = Vector2(8, 24)
			warning.add_theme_font_size_override("font_size", 11)
			$Interface.add_child(warning)
	_load_area(&"camp", &"Entry")
	if OS.has_feature("web"):
		_bind_browser_focus()

func _load_area(id: StringName, marker: StringName) -> void:
	var incoming: PlayArea = AREAS[id].instantiate()
	if not incoming.get_node("Spawns").has_node(NodePath(marker)):
		if transfer:
			incoming.free()
			transfer.transfer_failed()
			transfer = null
			session.rescue_pending = false
			pending = false
			push_warning("Rescue interrupted. Restore Camp/Spawns/from_core.")
			return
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
	if id == &"core":
		area.set("begin_return", begin_rescue_return)
	area.enter(session, tuning)
	if transfer:
		# The outgoing rescue node remains alive until the deferred free.
		transfer.acknowledge_arrival()
		session.rescue_arrived = true
		transfer = null
	if inspecting:
		for item in ["Player", "Crystal", "Echo", "Campfire", "Bridge", "Door", "RealityA", "RealityB"]:
			var target := area.get_node_or_null(NodePath(item))
			if target:
				var label := Label.new()
				label.text = item
				label.position.y = -32
				label.add_theme_font_size_override("font_size", 10)
				target.add_child(label)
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
	if id == &"core" and not session.can_enter_core():
		return
	if not AREAS.has(id):
		push_warning("Unknown area: %s" % id)
		return
	pending = true
	_load_area.call_deferred(id, marker)

func travel(id: StringName) -> void:
	var marker := &"Entry"
	if id == &"camp" and session.region != &"camp":
		marker = &"from_core" if session.region == &"core" else session.region
	elif id == &"clockwork" and session.region == &"depths" and session.has_flag(&"drain_open"):
		marker = &"from_depths"
	elif id == &"depths" and session.region == &"clockwork" and session.has_flag(&"drain_open"):
		marker = &"from_clockwork"
	elif id == &"timeline":
		if session.has_flag(&"timeline.summit"):
			marker = &"Summit"
		elif session.has_flag(&"timeline.crossed"):
			marker = &"Crossed"
	elif id == &"core":
		marker = session.core_entry()
	queue_area(id, marker)

func begin_rescue_return() -> bool:
	if pending or session.region != &"core" or not session.can_enter_core():
		return false
	var section = area.mechanic.get("mounted")
	if not section or not section.opened or not session.has_flag(&"core.door"):
		return false
	var rescue = section.rescue
	if not rescue.pending or not rescue.found or not rescue.others_clear:
		return false
	if not rescue.EVACUEES.all(func(id): return rescue.crossed.has(id)):
		return false
	transfer = rescue
	session.rescue_pending = true
	queue_area(&"camp", &"from_core")
	return true

func retry() -> void:
	queue_area(session.region, session.checkpoint)

func _input(event: InputEvent) -> void:
	if pending:
		return
	if event.is_action_pressed(&"pause"):
		if get_tree().paused:
			menu.escape()
		else:
			pause(true)
		get_viewport().set_input_as_handled()
	elif not get_tree().paused:
		if debug_panel:
			debug_panel.handle(event, self)
		controls.capture(event)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		pause(true)

func pause(value: bool) -> void:
	controls.clear()
	area.player.buffered = 0
	get_tree().paused = value
	menu.visible = value
	if value:
		menu.confirm(false)

func return_to_camp() -> void:
	pause(false)
	travel(&"camp")

func restart() -> void:
	if pending:
		return
	pause(false)
	session = RunState.new()
	tuning = DEFAULT_CONFIG.duplicate()
	queue_area(&"camp", &"Entry")

func _physics_process(dt: float) -> void:
	if pending or get_tree().paused:
		return
	area.step(controls.consume(), dt)
	refresh()

func refresh() -> void:
	$Interface/HUD.refresh(area, session.crystals.size(), session.has_crystal(&"timeline"), session.has_crystal(&"sound"))
	if debug_panel and debug_panel.visible:
		debug_panel.refresh(area, session.checkpoint)

# Some browsers suspend animation frames before the engine sees focus loss.
# Listen to tab and canvas events directly, and never resume from a focus event.
func _bind_browser_focus() -> void:
	web_focus_callback = JavaScriptBridge.create_callback(_browser_blur)
	var window := JavaScriptBridge.get_interface("window")
	window.addEventListener("blur", web_focus_callback)
	window.document.addEventListener("visibilitychange", web_focus_callback)
	window.document.getElementById("canvas").addEventListener("blur", web_focus_callback)

func _browser_blur(args: Array) -> void:
	if args[0].type == "visibilitychange" and not JavaScriptBridge.get_interface("document").hidden:
		return
	pause(true)

func _process(_delta: float) -> void:
	# The root viewport stays 480x270 during Web resizes, so size_changed can be silent.
	_fit_window()

func _fit_window() -> void:
	var window := get_window()
	var logical := window.content_scale_size
	var available := DisplayServer.window_get_size()
	var too_small := available.x < logical.x or available.y < logical.y
	var mode := Window.CONTENT_SCALE_STRETCH_FRACTIONAL if too_small else Window.CONTENT_SCALE_STRETCH_INTEGER
	if window.content_scale_stretch != mode:
		window.content_scale_stretch = mode
