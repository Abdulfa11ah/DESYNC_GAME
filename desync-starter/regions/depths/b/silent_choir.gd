extends Node2D
# The Silent Choir. This node IS the real machine; it moves between slots.
# All arena coordinates are in the parent's (Depths B) space, floor at y = 0.

signal defeated
signal health_changed(intact: int, total: int)
signal fight_changed(active: bool)

const BossView := preload("res://visuals/boss_view.gd")
const BossBell := preload("res://regions/depths/b/boss_bell.gd")

enum Step { DORMANT, GAP, WARNING, ACTIVE, RECOVERY, OPENING, DEFEATED }
enum Attack { STRIKE, WAVE, DOUBLE, SWEEP }

const Combat := preload("res://regions/depths/b/choir_combat.gd")
const Cues := preload("res://regions/depths/a/depths_cues.gd")
const TOTAL := 3
const BELL_OFFSETS: Array[Vector2] = [Vector2(-44, -36), Vector2(0, -84), Vector2(44, -36)]
const BELL_RADIUS := 15.0
const RIPPLE_SECONDS := 1.2
const CUE_STRIKE := &"depths.choir.strike"
const CUE_WAVE := &"depths.choir.wave"
const CUE_SWEEP := &"depths.choir.sweep"
const CUE_OPEN := &"depths.choir.open"

@export_group("Arena")
@export var arena_left := 600.0
@export var arena_right := 1296.0
@export var slot_x := PackedFloat32Array([780.0, 970.0, 1160.0])
@export var home_slot := 2
@export_group("Timing (seconds)")
@export var intro_seconds := 1.2
@export var warn_seconds := 0.9
@export var second_warn_seconds := 0.7
@export var sweep_warn_seconds := 1.9  # A full lane at the shared Runner speed plus braking margin.
@export var hit_seconds := 0.25
@export var recovery_seconds := 2.5
@export var opening_seconds := 3.0
@export var gap_seconds := 0.8
@export var image_delay := 1.0  ## Harmless late copy of each attack.
@export_group("Attacks")
@export var strike_size := Vector2(96, 140)
@export var wave_size := Vector2(36, 24)
@export var wave_speed := 260.0
@export var sweep_height := 64.0

var region: Node
var player: Runner
var _step := Step.DORMANT
var _attack := Attack.STRIKE
var _attack_count := 0
var _volleys_left := 0
var _left := 0.0
var _active_seconds := 0.0
var _intact: Array[bool] = [true, true, true]
var _bells: Array = []
var _hazards: Array[Dictionary] = []
var _images: Array[Dictionary] = []
var _safe := Rect2()
var _slot := 2
var _copies := false
var _was_hit := false
var _armed := false
var _exposed := -1
var _ripple_left := 0.0
var _marker: Node2D
var _rng := RandomNumberGenerator.new()
var _combat := Combat.new()
var _actors: Array[BossView] = []
var _hurt_left := 0.0
var _death_left := 0.0
var _gems: Array[AnimatedSprite2D] = []
var _zones: Array[ColorRect] = []
var _labels: Array[Label] = []
var _hint: Label


func _ready() -> void:
	_rng.randomize()
	_marker = Node2D.new()
	_marker.name = "ChoirWarning"
	_marker.top_level = true
	add_child(_marker)
	for i in TOTAL:
		var bell := BossBell.new()
		bell.name = "Bell%d" % (i + 1)
		bell.position = BELL_OFFSETS[i]
		add_child(bell)
		bell.setup(i, Combat.HIT_LAYER, BELL_RADIUS)
		bell.struck.connect(_on_bell_struck)
		_bells.append(bell)
	_go_home()
	_build_indicators()


func setup(new_region: Node, new_player: Runner) -> void:
	region = new_region
	player = new_player


func is_fighting() -> bool:
	return _step != Step.DORMANT and _step != Step.DEFEATED


func start_fight() -> void:
	if _step != Step.DORMANT:
		return
	_attack_count = 0
	_enter(Step.GAP, intro_seconds)
	fight_changed.emit(true)
	health_changed.emit(_intact_count(), TOTAL)


func show_defeated() -> void:
	_step = Step.DEFEATED
	_intact = [false, false, false]
	_clear_hazards()
	_hide_opening()
	_go_home()


# Connected to the shared pulse. Only a pulse sent during recovery counts.
func on_pulse(_origin: Vector2) -> void:
	if _step == Step.RECOVERY and not _was_hit:
		_armed = true


# Pulse target interface (see depths_pulse.gd).
func can_echo() -> bool:
	return is_fighting()


func is_fragile() -> bool:
	return false


func echo_distance(from: Vector2) -> float:
	return from.distance_to(to_global(Vector2(0, -48)))


func on_echo(_seconds: float) -> void:
	_ripple_left = RIPPLE_SECONDS
	if _armed and _step == Step.RECOVERY:
		_expose()


func tick(frame: Dictionary, delta: float) -> void:
	_advance(delta)
	if is_fighting() and not _was_hit:
		_combat.tick(player, frame, delta)
		if not is_fighting():
			_combat.clear()
	_show_state(delta)


func _advance(delta: float) -> void:
	_ripple_left = maxf(0.0, _ripple_left - delta)
	_update_images(delta)
	if not is_fighting():
		return
	_left -= delta
	match _step:
		Step.GAP:
			if _left <= 0.0:
				_next_attack()
		Step.WARNING:
			if _left <= 0.0:
				_go_live()
		Step.ACTIVE:
			_run_hazards(delta)
			# A hit can reset the fight in the same frame.
			if _step == Step.ACTIVE and _left <= 0.0:
				_after_volley()
		Step.RECOVERY:
			# Wait a little for an echo that is still travelling.
			if _left <= 0.0 and (not _armed or _left <= -1.5):
				_enter(Step.GAP, gap_seconds)
		Step.OPENING:
			if _left <= 0.0:
				_hide_opening()
				_enter(Step.GAP, gap_seconds)


func _enter(step: Step, seconds: float) -> void:
	_step = step
	_left = seconds


func _next_attack() -> void:
	var second_phase := _intact_count() < TOTAL
	var cycle: Array = [Attack.STRIKE, Attack.WAVE]
	if second_phase:
		cycle = [Attack.DOUBLE, Attack.SWEEP, Attack.STRIKE, Attack.WAVE]
		_shuffle_origins()  # Only ever between attacks.
	_attack = cycle[_attack_count % cycle.size()]
	_attack_count += 1
	_was_hit = false
	_armed = false
	_volleys_left = 2 if _attack == Attack.DOUBLE else 1
	_warn(warn_seconds)


# Every hit is announced here first: a shape on screen plus the matching cue.
func _warn(seconds: float) -> void:
	_hazards.clear()
	_safe = Rect2()
	var target: Vector2 = _arena_position(player.global_position)
	var cue := CUE_STRIKE
	var cue_x := target.x
	var wait := seconds
	_active_seconds = hit_seconds
	match _attack:
		Attack.STRIKE, Attack.DOUBLE:
			var half := strike_size.x * 0.5
			cue_x = clampf(target.x, arena_left + half, arena_right - half)
			_add_hazard(Rect2(cue_x - half, -strike_size.y, strike_size.x, strike_size.y), 0.0)
		Attack.WAVE:
			cue = CUE_WAVE
			var origin: float = slot_x[_slot]
			var direction := 1.0 if target.x > origin else -1.0
			var travel := arena_right - origin if direction > 0.0 else origin - arena_left
			_active_seconds = travel / wave_speed
			cue_x = origin
			_add_hazard(Rect2(origin - wave_size.x * 0.5, -wave_size.y, wave_size.x, wave_size.y),
				wave_speed * direction)
		Attack.SWEEP:
			cue = CUE_SWEEP
			wait = sweep_warn_seconds
			var lane := (arena_right - arena_left) / 3.0
			var here := clampi(int((target.x - arena_left) / lane), 0, 2)
			# The safe lane is always next to the player, so it can be reached in time.
			var safe_lane := 1
			if here == 1:
				safe_lane = 0 if _rng.randi_range(0, 1) == 0 else 2
			for i in 3:
				var rect := Rect2(arena_left + lane * i, -sweep_height, lane, sweep_height)
				if i == safe_lane:
					_safe = rect
				else:
					_add_hazard(rect, 0.0)
			cue_x = _safe.get_center().x
	_marker.global_position = _parent_2d().to_global(Vector2(cue_x, -48))
	region.cues.emit_cue(cue, _marker)
	_enter(Step.WARNING, wait)


func _add_hazard(rect: Rect2, speed: float) -> void:
	_hazards.append({"rect": rect, "speed": speed})


func _go_live() -> void:
	for hazard in _hazards:
		_images.append({"rect": hazard.rect, "speed": hazard.speed,
			"delay": image_delay, "life": _active_seconds})
	_enter(Step.ACTIVE, _active_seconds)


func _run_hazards(delta: float) -> void:
	for hazard in _hazards:
		var rect: Rect2 = hazard.rect
		rect.position.x += hazard.speed * delta
		hazard.rect = rect
		if _was_hit or not _touches_player(rect):
			continue
		_was_hit = true
		_combat.clear()
		region.retry_requested.emit()
		return


func _after_volley() -> void:
	_volleys_left -= 1
	_hazards.clear()
	_safe = Rect2()
	if _volleys_left > 0:
		_warn(second_warn_seconds)  # Aims again at where the player is now.
	else:
		_enter(Step.RECOVERY, recovery_seconds)


func _touches_player(rect: Rect2) -> bool:
	var world_rect := Rect2(_parent_2d().to_global(rect.position), rect.size)
	return world_rect.intersects(player.bounds())


func _expose() -> void:
	var choices: Array[int] = []
	for i in TOTAL:
		if _intact[i]:
			choices.append(i)
	_exposed = choices[_attack_count % choices.size()]
	_armed = false
	_bells[_exposed].set_exposed(true)
	region.cues.emit_cue(CUE_OPEN, _bells[_exposed])
	_enter(Step.OPENING, opening_seconds)


func _hide_opening() -> void:
	_exposed = -1
	for bell in _bells:
		bell.set_exposed(false)


func _on_bell_struck(bell_index: int) -> void:
	if _step != Step.OPENING or bell_index != _exposed:
		return
	_intact[bell_index] = false
	_exposed = -1
	var remaining := _intact_count()
	health_changed.emit(remaining, TOTAL)
	if remaining == 0:
		_step = Step.DEFEATED
		_clear_hazards()
		_copies = false
		_death_left = 1.0
		fight_changed.emit(false)
		defeated.emit()
		return
	_hurt_left = 0.3
	if remaining == TOTAL - 1:
		_attack_count = 0  # Phase 2 opens with the double strike.
	_enter(Step.GAP, gap_seconds)


func _shuffle_origins() -> void:
	_slot = _rng.randi_range(0, slot_x.size() - 1)
	_copies = true
	position = Vector2(slot_x[_slot], 0)


func _go_home() -> void:
	_slot = home_slot
	_copies = false
	position = Vector2(slot_x[_slot], 0)


func _clear_hazards() -> void:
	_hazards.clear()
	_images.clear()
	_safe = Rect2()


func _intact_count() -> int:
	return _intact.count(true)


func _update_images(delta: float) -> void:
	for i in range(_images.size() - 1, -1, -1):
		var image: Dictionary = _images[i]
		if image.delay > 0.0:
			image.delay -= delta
			continue
		image.life -= delta
		var rect: Rect2 = image.rect
		rect.position.x += image.speed * delta
		image.rect = rect
		if image.life <= 0.0:
			_images.remove_at(i)


func _parent_2d() -> Node2D:
	return get_parent() as Node2D


func _arena_position(at: Vector2) -> Vector2:
	return _parent_2d().to_local(at)


func _local_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position - position, rect.size)


func status() -> String:
	var prefix := "Silent Choir   %d/3 left    " % _intact_count()
	match _step:
		Step.WARNING, Step.ACTIVE:
			match _attack:
				Attack.SWEEP: return prefix + "Move to SAFE"
				Attack.WAVE: return prefix + "Jump over the wave"
				Attack.DOUBLE: return prefix + "Dodge both strikes"
			return prefix + "Move out of the strike"
		Step.RECOVERY:
			if _armed:
				return prefix + "Echo incoming"
			if region.pulse.cooldown_left > 0.00001:
				return prefix + "Pulse charging   %.1fs" % region.pulse.cooldown_left
			return prefix + "F / Q  Pulse now!  %.1fs" % maxf(_left, 0.0)
		Step.OPENING:
			var hint := "Jump!  " if _exposed == 1 else ""
			return prefix + hint + "Face OPEN    J hit / K shoot   %.1fs" % _left
	return prefix + "Dodge, then pulse with F / Q"


func _build_indicators() -> void:
	add_child(_combat)
	for x in slot_x:
		var actor := BossView.new()
		add_child(actor)
		actor.configure(&"depths", 68.0)
		_actors.append(actor)
		for offset in BELL_OFFSETS:
			_gems.append(Cues.gem(self, offset, &"timeline"))
	_hint = Cues.caption(self, Vector2(0, -128), "", 16)
	# Two live lanes, a safe lane and up to two delayed images.
	for i in 5:
		var zone := ColorRect.new()
		zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(zone)
		_zones.append(zone)
		_labels.append(Cues.caption(self, Vector2.ZERO, "", 15))
	_show_state(0.0)


func _mark(index: int, rect: Rect2, color: Color, text: String) -> void:
	var local := _local_rect(rect)
	var zone := _zones[index]
	zone.position = local.position
	zone.size = local.size
	zone.color = color
	zone.show()
	var label := _labels[index]
	label.position = Vector2(local.get_center().x - 64, local.position.y - 24)
	label.text = text
	label.show()


func _pose(real: bool) -> StringName:
	if _step == Step.DEFEATED:
		return &"death"
	if not real:
		# A copy reenacts the delayed cue. It never owns a hitbox or a bell.
		for image in _images:
			if image.delay <= 0.0:
				return &"attack"
		return &"idle"
	if _hurt_left > 0.0:
		return &"hurt"
	if _step == Step.WARNING:
		return &"guard"
	if _step == Step.ACTIVE:
		return &"attack"
	return &"idle"


func _show_state(dt: float) -> void:
	_hurt_left = maxf(0.0, _hurt_left - dt)
	_death_left = maxf(0.0, _death_left - dt)
	var won := _step == Step.DEFEATED
	for i in slot_x.size():
		var actor := _actors[i]
		var real := i == _slot
		actor.visible = (real or _copies) and (not won or _death_left > 0.0)
		actor.position = Vector2(slot_x[i] - position.x, 0)
		if actor.visible:
			var facing := 1 if player and player.global_position.x > actor.global_position.x else -1
			actor.show_pose(_pose(real), facing)
		for j in TOTAL:
			var gem := _gems[i * TOTAL + j]
			gem.visible = actor.visible and _intact[j]
			gem.position = actor.position + BELL_OFFSETS[j]
			var exposed := real and _exposed == j
			gem.modulate = Color(2.0, 2.0, 1.5) if exposed else Color(0.8, 0.8, 1)
			gem.scale = Vector2.ONE * (1.5 if exposed else 1.0)
	_hint.text = ""
	if _exposed >= 0:
		_hint.position = BELL_OFFSETS[_exposed] - Vector2(64, 48)
		_hint.text = "OPEN"
	elif _ripple_left > 0.0 and not won:
		_hint.position = Vector2(-64, -136)
		_hint.text = "Real"
	for i in _zones.size():
		_zones[i].hide()
		_labels[i].hide()
	var n := 0
	for image in _images:
		if image.delay <= 0.0:
			_mark(n, image.rect, Color(0.5, 0.8, 1, 0.16), "Echo")
			n += 1
	if _step == Step.WARNING or _step == Step.ACTIVE:
		var live := _step == Step.ACTIVE
		for hazard in _hazards:
			var color := Color(1, 0.15, 0.1, 0.7) if live else Color(1, 0.8, 0.1, 0.4)
			var text := "Danger" if live else "Move!"
			if _attack == Attack.WAVE:
				text = "Wave >" if hazard.speed > 0 else "< Wave"
			_mark(n, hazard.rect, color, text)
			n += 1
		if _safe.has_area():
			_mark(n, _safe, Color(0.2, 0.9, 0.6, 0.25), "SAFE")
