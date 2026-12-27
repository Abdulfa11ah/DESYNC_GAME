extends Node2D
# Depths B root: the four bells, the arena and The Silent Choir.
# Local origin = safe entry floor. depths_region.gd mounts this under MountB.

signal cleared
signal puzzle_state_changed(state: int)
signal clue_revealed(text_id: StringName, text: String)

const Cues := preload("res://regions/depths/a/depths_cues.gd")

enum State { LISTEN, PRACTICE, INPUT, SOLVED }

const FLAG_BELLS := &"depths.bells"
const CLUE_ID := &"depths.sister_clue"

@export_group("Four bells")
@export var bells_root: Node2D
@export var listen_post: Marker2D
@export var answer_post: Marker2D
@export var reference_sequence: Array[StringName] = []  ## Four bell IDs, from the team.
@export var light_sequence: Array[StringName] = []  ## Empty = a mismatch is derived.
@export var beat_seconds := 1.0
@export var use_reach := Vector2(32, 96)
@export_group("Arena")
@export var door: Node2D
@export var arena_gate: Node2D
@export var arena_checkpoint: Marker2D
@export var arena_trigger_x := 680.0
@export var boss: Node2D
@export_group("Team text")
@export var sister_clue := ""

var region: Node
var player: Runner
var state := State.PRACTICE
var attempt: Array[StringName] = []
var _lights: Array[StringName] = []
var _after_listen := State.PRACTICE
var _beat := -1
var _beat_left := 0.0
var _offer_replay := false
var _wrong_left := 0.0
var _bound := false
var _won := false
var _past_door := false
var _device: Label


func _ready() -> void:
	_device = Cues.caption(self, Vector2.ZERO, "", 14)


func bind_region(new_region: Node, new_player: Runner) -> void:
	if _bound:
		return  # Never connect twice.
	region = new_region
	player = new_player
	var problem := _problem()
	if player == null or problem != "":
		push_error("[depths B] cannot start: %s" % (problem if problem != "" else "no player"))
		return
	_lights.assign(light_sequence)
	if _lights.is_empty():
		_lights = _mismatch(reference_sequence)
	boss.setup(region, player)
	boss.connect("defeated", _on_boss_defeated)
	region.pulse.register_target(boss)
	region.pulse.connect("pulsed", Callable(boss, "on_pulse"))
	_won = region.session.boss_defeated(region.id)
	if _won or region.session.has_flag(FLAG_BELLS):
		_set_state(State.SOLVED)
	door.set_open(state == State.SOLVED)
	arena_gate.set_open(true)
	if _won:
		boss.show_defeated()
	_bound = true


# The region forwards the shared interact action here.
func interact() -> void:
	if not _bound or state == State.SOLVED or state == State.LISTEN:
		return  # Nothing can be submitted during a playback.
	var bell := _bell_in_reach()
	if bell != null:
		_ring(bell)
	elif _in_reach(listen_post):
		start_listen()
	elif _in_reach(answer_post):
		_use_answer_post()


func start_listen() -> void:
	if state == State.SOLVED or state == State.LISTEN:
		return
	_after_listen = state
	_offer_replay = false
	_wrong_left = 0.0
	attempt.clear()
	_beat = -1
	_beat_left = 0.3
	_set_state(State.LISTEN)


func submit() -> void:
	if state != State.INPUT or attempt.size() != reference_sequence.size():
		return
	if attempt == reference_sequence:
		_set_state(State.SOLVED)
		region.session.set_flag(FLAG_BELLS)
		door.set_open(true)
		_register_checkpoint()
	else:
		attempt.clear()  # Only the attempt is lost.
		_offer_replay = true
		_wrong_left = 1.0
		_set_state(State.PRACTICE)


func tick(frame: Dictionary, delta: float) -> void:
	if not _bound or not is_instance_valid(player):
		return
	for bell in bells_root.get_children():
		bell.tick(delta)
	_wrong_left = maxf(0.0, _wrong_left - delta)
	if state == State.LISTEN:
		_play_beat(delta)
	if state == State.SOLVED and not _won:
		var at := to_local(player.global_position)
		var past: bool = at.x > door.position.x + 16.0
		if past and not _past_door:
			_register_checkpoint()
		_past_door = past
		if at.x >= arena_trigger_x and at.x < 1320.0 and not boss.is_fighting():
			arena_gate.set_open(false)
			boss.start_fight()
	_device.global_position = player.global_position + Vector2(-64, -112)
	_device.global_position.y = maxf(50.0, _device.global_position.y)
	_device.text = ""
	if state == State.LISTEN and _beat >= 0:
		_device.text = "Beat %d    Bell %d" % [_beat + 1, _bell_by_id(reference_sequence[_beat]).number]
	elif state == State.INPUT:
		var sequence := PackedStringArray()
		for id in attempt:
			sequence.append(str(_bell_by_id(id).number))
		_device.text = "  ".join(sequence)
	elif _wrong_left > 0:
		_device.text = "Try again"
	boss.tick(frame, delta)


func status() -> String:
	if _won:
		if region.session.has_crystal(region.id):
			return "Depths crystal collected. Exit right to Camp."
		return "Choir defeated. Touch the crystal before the exit."
	if state == State.SOLVED:
		return boss.status() if boss.is_fighting() else "Bells solved. Go right to the Silent Choir."
	if state == State.LISTEN:
		return "Read the device above you. Ignore the lamps."
	if state == State.INPUT:
		if attempt.size() == reference_sequence.size():
			return "E at Answer to submit. E at Listen to start over."
		return "E at each bell in order  (%d/4)" % attempt.size()
	if _offer_replay:
		return "Wrong order. E at Answer to replay."
	return "E at Listen for the order. E at Answer to begin."


func _play_beat(delta: float) -> void:
	_beat_left -= delta
	if _beat_left > 0.00001:
		return
	_beat += 1
	if _beat >= reference_sequence.size():
		_beat = -1
		_set_state(_after_listen)
		return
	_beat_left = beat_seconds
	# Truth: the cue and the device token. Deception: the lamp.
	var truth := _bell_by_id(reference_sequence[_beat])
	region.cues.emit_cue(truth.cue_id, _device, 0, false)
	var lamp := _bell_by_id(_lights[_beat])
	lamp.light(beat_seconds * 0.6)


func _ring(bell: Node2D) -> void:
	_offer_replay = false
	if state == State.INPUT:
		if attempt.size() >= reference_sequence.size():
			return
		attempt.append(bell.bell_id)
	bell.strike()
	region.cues.emit_cue(bell.cue_id, bell)


func _use_answer_post() -> void:
	if _offer_replay:
		start_listen()
	elif state == State.PRACTICE:
		attempt.clear()
		_set_state(State.INPUT)
	else:
		submit()  # An incomplete answer is ignored.


func _on_boss_defeated() -> void:
	if _won:
		return
	_won = true
	arena_gate.set_open(true)
	door.set_open(true)
	if not sister_clue.is_empty():
		clue_revealed.emit(CLUE_ID, sister_clue)
	cleared.emit()


func _register_checkpoint() -> void:
	region.checkpoint_reached.emit(&"depths_arena")


func _set_state(value: State) -> void:
	state = value
	puzzle_state_changed.emit(value)


func _bell_by_id(id: StringName) -> Node2D:
	for bell in bells_root.get_children():
		if bell.bell_id == id:
			return bell
	return null


func _bell_in_reach() -> Node2D:
	for bell in bells_root.get_children():
		if _in_reach(bell):
			return bell
	return null


func _in_reach(target: Node2D) -> bool:
	var offset: Vector2 = player.global_position - target.global_position
	return absf(offset.x) <= use_reach.x and absf(offset.y) <= use_reach.y


# Returns "" when the scene and the sequences are usable.
func _problem() -> String:
	for property in ["bells_root", "listen_post", "answer_post", "door", "arena_gate",
			"arena_checkpoint", "boss"]:
		if get(property) == null:
			return "unassigned export %s" % property
	var ids: Array[StringName] = []
	for bell in bells_root.get_children():
		if bell.bell_id == &"" or bell.cue_id == &"" or ids.has(bell.bell_id):
			return "every bell needs a unique bell_id and a cue_id"
		ids.append(bell.bell_id)
	if ids.size() != 4:
		return "exactly four bells are required"
	if reference_sequence.size() != 4:
		return "reference_sequence needs four IDs"
	for id in reference_sequence:
		if not ids.has(id):
			return "unknown ID %s in reference_sequence" % id
	if not light_sequence.is_empty():
		if light_sequence.size() != 4 or light_sequence == reference_sequence:
			return "light_sequence needs four IDs that differ from the reference"
		for id in light_sequence:
			if not ids.has(id):
				return "unknown ID %s in light_sequence" % id
	return ""


# Each lamp is the next bell along, so no beat ever matches the truth.
func _mismatch(sequence: Array[StringName]) -> Array[StringName]:
	var bells := bells_root.get_children()
	var result: Array[StringName] = []
	for id in sequence:
		var index := bells.find(_bell_by_id(id))
		result.append(bells[(index + 1) % bells.size()].bell_id)
	return result
