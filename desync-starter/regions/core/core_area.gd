extends PlayArea
## Real host adapter. The supplied doubles stay in tests/core.
const SECTION := preload("res://regions/core/b/core_b.tscn")
const RATES := [1.0, 0.25, 0.0]
var begin_return: Callable
var run: RunState
var section
var rate_index := 0
var cue := ""
var cue_ticks := 0
var knocks := {}
@onready var core = $Mechanic

func enter(session: RunState, tuning: MovementConfig) -> void:
	run = session
	super.enter(session, tuning)
	core.b_scene = SECTION
	core.section_mounted.connect(_attach)
	core.checkpoint_requested.connect(checkpoint_reached.emit)
	core.crossing_solved.connect(run.set_flag.bind(&"core.crossing"))
	core.pin_solved.connect(run.set_flag.bind(&"core.pin"))
	core.distant_cue.connect(_notice.bind("Distant pulse. Change to Future with E."))
	core.scarf_clue.connect(_notice.bind("Scarf found. Checkpoint saved."))
	core.return_requested.connect(travel_requested.emit.bind(&"camp"))
	if core.activate(run.has_crystal, RunState.REGIONS):
		core.restore(run.has_flag(&"core.crossing"), run.has_flag(&"core.pin"))

func _attach(room: Node) -> void:
	section = room
	section.setup(begin_return)
	section.door_opened.connect(_door_open)
	section.checkpoint_requested.connect(checkpoint_reached.emit)
	section.rescue.knock_cue.connect(_knock)
	section.rescue.located.connect(_notice.bind("Sister and villager found. Return left."))
	section.rescue.transfer_failed_notice.connect(_notice.bind("Transfer failed. Leave and re-enter the exit."))
	section.restore(run.has_flag(&"core.door"))
	core.set_rate(1.0)
	rate_index = 0
	if core.future:
		core.set_era(false)
	if section.opened:
		_door_open()
	else:
		_notice("Checkpoint saved. Q switches to Past.")

func _door_open() -> void:
	run.set_flag(&"core.door")
	section.get_node("FreezeStation/Label").hide()
	section.get_node("PinZone/Label").hide()
	section.get_node("Press").hide()
	section.get_node("Threshold/Label").show()
	_notice("Door open. Cross to the rescue room.")

func _knock(side: int, count: int) -> void:
	knocks[side] = count
	cue_ticks = 0

func _notice(message: String) -> void:
	cue = message
	cue_ticks = 75

func step(frame: Dictionary, dt: float) -> void:
	if not frame.get("retry", false):
		cue_ticks = maxi(0, cue_ticks - 1)
		if section:
			_room_controls(frame)
		elif not $Gates/Back.contains(player.bounds()):
			if frame.get("interact", false):
				cue_ticks = 0
				if core.crossed:
					rate_index = (rate_index + 1) % RATES.size()
					core.set_rate(RATES[rate_index])
				else:
					core.set_era(not core.future)
			if frame.get("ability", false):
				core.pulse()
	super.step(frame, dt)

func _room_controls(frame: Dictionary) -> void:
	if section.opened:
		var rescue = section.rescue
		if not rescue.started and player.global_position.x > section.get_node("Threshold").global_position.x + 20:
			# The delivered room has no phase-one crowd. Only the two named
			# survivors remain. Replace this condition when the encounter arrives.
			rescue.others_clear = true
			rescue.start()
			cue_ticks = 0
		return
	if frame.get("ability", false):
		cue_ticks = 0
		core.set_past(not core.past)
	if frame.get("interact", false) and player.grounded and section.get_node("FreezeStation").contains(player.bounds()):
		core.set_rate(1.0 if section.rate == 0.0 else 0.0)
		section.retry_door = false

func status() -> String:
	if not prompt.is_empty():
		return prompt
	if cue_ticks > 0:
		return cue
	if section:
		var rescue = section.rescue
		if rescue.found:
			return "Bring both survivors left to the exit"
		if rescue.heard:
			return "Left x%d   Right x%d   E at the side with three" % [knocks[-1], knocks[1]]
		if rescue.started:
			return "E twice in the middle, then choose a side"
		if section.opened:
			return "Walk right to find the survivors"
		if section.pin_removed:
			return "Pin out. Q to return to Present"
		if not core.past:
			return "Q  Past   Freeze the press before contact"
		if section.retry_door or (section.rate == 0 and section.progress >= 1):
			return "Missed. Thaw at the station, then retry"
		return "Past   %s   %s" % [section.status(), "E at pin" if section.rate == 0 else "E at station to freeze"]
	if core.crossed:
		if core.exit_zone.contains(player.bounds()):
			return "R to retry. Land on the aligned platform first."
		if core.armed:
			return "Aligned! Jump onto the platform, then across"
		if core.platform.rate == 0:
			return "Missed alignment. E to resume"
		return "E  Cycle speed   %sx   %s" % [str(core.platform.rate), "ALIGNED" if core.marker_left else "Freeze at the top"]
	if core.far_zone.contains(player.bounds()):
		return "Land on a Future stone first. R to retry."
	return "Future    Q  Reveal stones for 2 s" if core.future else "E  Future    Q  Pulse    Land on the stones"
