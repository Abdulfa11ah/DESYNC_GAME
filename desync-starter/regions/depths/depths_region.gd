extends PlayArea
## The handoff's local floor is y = 0 under Layout. Spawns and gates use world coordinates.

const Cues := preload("res://regions/depths/a/depths_cues.gd")
const FLAG_DRAIN := &"drain_open"
const FLAG_LURE := &"depths.lure"

@onready var pulse := $Pulse
@onready var cues := $Cues
@onready var pursuer := $Layout/Pursuer
@onready var tile := $Layout/CrackedTile
@onready var section := get_node_or_null("Layout/MountB/DepthsB")
@onready var surfaces := $Layout/Surfaces.get_children()
var run: RunState
var _caught := false

func enter(session: RunState, tuning: MovementConfig) -> void:
	run = session
	super.enter(session, tuning)
	pulse.listener = player
	pulse.cues = cues
	for surface in surfaces:
		surface.player = player
		pulse.register_target(surface)
		surface.collapse_started.connect(_on_warning)
	tile.player = player
	tile.pursuer = pursuer
	pursuer.target = player
	pursuer.cues = cues
	pursuer.fell.connect(_on_lured)
	pursuer.contact_hit.connect(_on_contact)
	pursuer.reset(not run.has_flag(FLAG_LURE))
	_refresh_gates()
	if section:
		section.cleared.connect(_on_clear)
		section.boss.fight_changed.connect(_frame_arena)
		section.bind_region(self, player)

func _refresh_gates() -> void:
	var opened := run.has_flag(FLAG_DRAIN)
	$Layout/DrainGate.set_open(opened)
	$Gates/Drain.visible = opened
	$Layout/DrainValve/Label.text = "Drain open" if opened else "E  Open drain"
	$Layout/RouteGate.set_open(section != null and run.has_flag(FLAG_LURE))
	$Layout/ChaseReset.visible = not run.has_flag(FLAG_LURE)
	$Gates/Exit.visible = run.has_crystal(&"sound")

func step(frame: Dictionary, dt: float) -> void:
	super.step(frame, dt)
	if frame.get("retry", false) or $FallZone.contains(player.bounds()):
		return
	if frame.get("interact", false):
		if not prompt.is_empty():
			return # A shared gate already requested travel.
		if _near($Layout/DrainValve, 24):
			run.set_flag(FLAG_DRAIN)
			_refresh_gates()
		elif _near($Layout/ChaseReset, 24) and not run.has_flag(FLAG_LURE):
			pursuer.reset(true)
		elif section:
			section.interact()
	cues.tick(dt)
	pulse.tick(dt)
	if frame.get("pulse", false) or frame.get("ability", false):
		if pulse.try_pulse():
			cues.echoes.clear()
	for surface in surfaces:
		surface.tick(dt)
	for marker in [$Spawns/section_2, $Spawns/section_3_door]:
		if marker.name != run.checkpoint and _near(marker, 24):
			checkpoint_reached.emit(marker.name)
	if _near($Layout/ChaseStart, 50) and not run.has_flag(FLAG_LURE):
		pursuer.activate()
	pursuer.tick(dt)
	if _caught:
		return
	tile.tick(dt)
	if section:
		section.tick(frame, dt)

func _near(marker: Marker2D, reach: float) -> bool:
	var offset := player.global_position - marker.global_position
	return absf(offset.x) <= reach and offset.y >= -140 and offset.y <= 20

func _on_contact(_damage: int) -> void:
	_caught = true
	retry_requested.emit()

func _on_warning(surface: Node2D) -> void:
	cues.emit_cue(Cues.STONE_WARNING, surface)

func _on_lured() -> void:
	run.set_flag(FLAG_LURE)
	_refresh_gates()

func _on_clear() -> void:
	run.set_flag(&"depths.choir")
	crystal_collected.emit(&"sound")
	_refresh_gates()

func _frame_arena(active: bool) -> void:
	# Keep the entire 696 px arena in view, including attacks from distant copies.
	camera.zoom = Vector2.ONE * (2.0 / 3.0 if active else 1.0)
	camera.limit_top = -112 if active else 0
	camera.limit_bottom = 300 if active else 270
	follow()
	camera.force_update_scroll()

func follow() -> void:
	if section and section.boss.is_fighting():
		var center: float = (section.boss.arena_left + section.boss.arena_right) * 0.5
		camera.position = section.global_position + Vector2(center, -114)
	elif section and section.state != section.State.SOLVED and section._bound:
		# Pan in with the Runner and hold the entire four-bell puzzle in view.
		super.follow()
		var center: float = section.global_position.x + 268.0
		var x := player.position.x
		if x >= section.global_position.x - 140.0:
			var pan := clampf((x - section.global_position.x + 140.0) / 210.0, 0.0, 1.0)
			camera.position.x = lerpf(camera.position.x, center, pan)
	else:
		super.follow()

func status() -> String:
	if not prompt.is_empty():
		return prompt
	var x: float = $Layout.to_local(player.global_position).x
	if x < -90:
		return "Drain open. Go left for Clockwork Ruins." if run.has_flag(FLAG_DRAIN) else "E at the valve to open the Clockwork drain."
	if x < 640:
		if pulse.cooldown_left > 0.00001:
			return "Pulse  %.1fs    %s" % [pulse.cooldown_left, "   ".join(cues.echoes)]
		return "F  Reveal the path to the right. Jump off fragile stones quickly."
	if x < 1430:
		if run.has_flag(FLAG_LURE):
			return "Pursuer trapped. Continue right to the bells."
		return "The image lags 1s. Cross the cracked tile and wait beyond it."
	return section.status() if section else "Return to Camp."
