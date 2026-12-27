extends Node

const AREAS := {
	&"camp": preload("res://world/camp.tscn"),
	&"dunes": preload("res://world/echoing_dunes.tscn"),
	&"clockwork": preload("res://world/clockwork_ruins.tscn"),
	&"depths": preload("res://regions/depths/depths_greybox.tscn"),
	&"timeline": preload("res://regions/timeline/b/timeline_full.tscn")
}
const DEFAULT_CONFIG := preload("res://player/movement_default.tres")
@export_range(0, 0.5) var fade_seconds := 0.15
var tuning: MovementConfig = DEFAULT_CONFIG.duplicate()
var session := RunState.new()
var area: PlayArea
var pending := false
var debug_panel
var web_focus_callback: JavaScriptObject
var _last_window_size := Vector2i.ZERO
@onready var controls: GameInput = $GameInput
@onready var menu := $Interface/Pause
@onready var fade: ColorRect = $Interface/Fade
@onready var toggle: Button = $Interface/Menu
@onready var hud := $Interface/HUD

func _ready() -> void:
	_fit_window()
	menu.resume_requested.connect(pause.bind(false))
	menu.return_requested.connect(return_to_camp)
	menu.restart_confirmed.connect(restart)
	toggle.pressed.connect(pause.bind(true))
	if OS.is_debug_build() and ResourceLoader.exists("res://dev/debug_overlay.tscn"):
		debug_panel = load("res://dev/debug_overlay.tscn").instantiate()
		$Interface.add_child(debug_panel)
		if "--inspection" in OS.get_cmdline_user_args():
			get_tree().debug_collisions_hint = true
	_load_area(&"camp", &"Entry")
	if OS.has_feature("web"):
		_bind_browser_focus()

func _load_area(id: StringName, marker: StringName) -> void:
	var incoming: PlayArea = AREAS[id].instantiate()
	if not incoming.get_node("Spawns").has_node(NodePath(marker)):
		incoming.free()
		push_error("Missing marker %s in %s" % [marker, id])
		if area:
			area.player.position = area.get_node("Spawns/Entry").position
			area.player.velocity = Vector2.ZERO
			area.leaving = false
		return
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
	area.crystal_collected.connect(hud.collected)
	if id == &"camp":
		area.connect("finished", _finish)
	hud.remaining = 0.0
	refresh()

func _checkpoint(id: StringName) -> void:
	if not pending and (id == &"Reward" or not session.waiting(session.region)):
		session.checkpoint = id

func queue_area(id: StringName, marker: StringName, quick := false) -> void:
	if pending or not AREAS.has(id): return
	pending = true
	area.leaving = true
	controls.clear()
	toggle.disabled = true
	_transition.call_deferred(id, marker, quick)

func _transition(id: StringName, marker: StringName, quick: bool) -> void:
	var duration := minf(fade_seconds, 0.045) if quick else fade_seconds
	if duration > 0:
		fade.show()
		await _fade_to(1.0, duration)
	_load_area(id, marker)
	if duration > 0:
		await _fade_to(0.0, duration * 1.2)
		fade.hide()
	controls.clear()
	pending = false
	toggle.disabled = false

func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(fade, "modulate:a", alpha, duration).set_trans(Tween.TRANS_SINE)
	await tween.finished

func travel(id: StringName) -> void:
	queue_area(id, session.arrival(id))

func retry() -> void:
	queue_area(session.region, &"Reward" if session.waiting(session.region) else session.checkpoint, true)

func _input(event: InputEvent) -> void:
	if session.game_complete: return
	if event.is_action_pressed(&"pause"):
		if get_tree().paused:
			menu.escape()
		elif not pending:
			pause(true)
		get_viewport().set_input_as_handled()
	elif not pending and not get_tree().paused:
		if debug_panel:
			debug_panel.handle(event, self)
		controls.capture(event)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		pause(true)

func pause(value: bool) -> void:
	if not area or session.game_complete: return
	controls.clear()
	area.player.buffered = 0
	get_tree().paused = value
	menu.visible = value
	toggle.visible = not value
	if value: menu.open_menu(area, pending)

func _finish() -> void:
	controls.clear()
	get_tree().paused = true
	toggle.hide()
	menu.show_victory()

func return_to_camp() -> void:
	if pending: return
	pause(false)
	travel(&"camp")

func restart() -> void:
	if pending: return
	session = RunState.new()
	pause(false)
	tuning = DEFAULT_CONFIG.duplicate()
	queue_area(&"camp", &"Entry")

func _physics_process(dt: float) -> void:
	if pending or get_tree().paused: return
	hud.remaining = maxf(0.0, hud.remaining - dt)
	area.step(controls.consume(), dt)
	refresh()

func refresh() -> void:
	hud.refresh(area, session.crystals.size())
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
	if available == _last_window_size:
		return
	_last_window_size = available
	# The canvas may have twice as many device pixels as the visible iframe.
	if OS.has_feature("web"):
		var frame := JavaScriptBridge.get_interface("window")
		available = Vector2i(int(frame.innerWidth), int(frame.innerHeight))
	var too_small := available.x < logical.x or available.y < logical.y
	var mode := Window.CONTENT_SCALE_STRETCH_FRACTIONAL if too_small else Window.CONTENT_SCALE_STRETCH_INTEGER
	if window.content_scale_stretch != mode:
		window.content_scale_stretch = mode
