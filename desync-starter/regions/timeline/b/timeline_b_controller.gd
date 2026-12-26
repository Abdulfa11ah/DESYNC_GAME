extends "res://regions/timeline/a/era_controller.gd"
## Section 3 causes and the guardian, layered on the Timeline A eras.

signal guardian_disarmed

const LIFT_LOW := 248.0
const LIFT_HIGH := 96.0
const LIFT_SIZE := Vector2(48, 8)

@export var lift_speed := 1.0 # Pixels per tick.
@export var hit_means_retry := true # Stand-in until the host has health.
@export var interact_strikes := true # Stand-in until the player has attacks.

@onready var section: Node2D = $"../SectionB"
@onready var door: SolidGroup = $"../SectionB/Door"
@onready var lift: SolidGroup = $"../SectionB/Lift"
@onready var debris: SolidGroup = $"../SectionB/Debris"
@onready var shortcut: SolidGroup = $"../SectionB/Shortcut"
@onready var exit_stairs: SolidGroup = $"../SectionB/ExitStairs"
@onready var door_switch: FixtureZone = $"../SectionB/DoorSwitch"
@onready var call_low: FixtureZone = $"../SectionB/CallLow"
@onready var call_high: FixtureZone = $"../SectionB/CallHigh"
@onready var summit_zone: FixtureZone = $"../SectionB/Summit"
@onready var feeds: Array[FixtureZone] = [
	$"../SectionB/Feed1", $"../SectionB/Feed2", $"../SectionB/Feed3"]
@onready var guardian = $"../SectionB/Guardian"

@onready var exit_gate: FixtureZone = $"../Gates/Exit"

var door_open := false
var summit := false
var lift_goal := LIFT_LOW
var waiting: Array[SolidGroup] = [] # Added once they cannot trap the player.


func _ready() -> void:
	super()
	register_solid(door, _all_eras())
	var present: Array[Era] = [Era.PRESENT]
	register_solid(lift, present)
	var future: Array[Era] = [Era.FUTURE]
	register_solid(debris, future)
	shortcut.hide()
	exit_stairs.hide()
	# Emitted before this tick's hit test, so old hitboxes never carry over.
	era_changed.connect(guardian.set_era)
	guardian.player_struck.connect(_on_struck)
	guardian.disarmed.connect(_on_disarmed)


func bind_session(session: RunState) -> void:
	super(session)
	if run.has_flag(&"timeline.door"):
		_open_door()
	if run.has_flag(&"timeline.summit"):
		summit = true
		waiting.append(shortcut)
	if run.has_flag(&"timeline.guardian"):
		guardian.make_peaceful()
		exit_gate.show()
		waiting.append(exit_stairs)
	_add_waiting()


func _all_eras() -> Array[Era]:
	var all: Array[Era] = [Era.PAST, Era.PRESENT, Era.FUTURE]
	return all


func _apply() -> void:
	super()
	door_switch.visible = era == Era.PAST and not door_open
	call_low.visible = era == Era.PRESENT
	call_high.visible = era == Era.PRESENT
	for feed in feeds:
		feed.visible = era == Era.PAST and not guardian.peaceful


func _open_door() -> void:
	door_open = true
	for i in range(extra.size() - 1, -1, -1):
		if extra[i].group == door:
			extra.remove_at(i)
	door.hide()
	_apply()


func _add_waiting() -> void:
	for i in range(waiting.size() - 1, -1, -1):
		var group := waiting[i]
		if not group.intersects(player.bounds()):
			waiting.remove_at(i)
			register_solid(group, _all_eras())


func _moving() -> bool:
	return not is_equal_approx(lift.position.y, lift_goal)


func _riding() -> bool:
	var offset := player.global_position - lift.global_position
	return (era == Era.PRESENT and player.grounded and absf(offset.y) <= 1.5
		and offset.x >= 6.0 and offset.x <= LIFT_SIZE.x - 6.0)


func _move_lift() -> void:
	if era != Era.PRESENT or not _moving():
		return
	var next := move_toward(lift.position.y, lift_goal, lift_speed)
	var change := next - lift.position.y
	if _riding():
		# Stop instead of squeezing a rider under the tower wall or landing.
		player.add_collision_exception_with(lift)
		var blocked := player.test_move(player.global_transform, Vector2(0, change))
		player.remove_collision_exception_with(lift)
		if blocked:
			return
		player.position.y += change
	else:
		var corner := lift.global_position + Vector2(0, change)
		if Rect2(corner, LIFT_SIZE).intersects(player.bounds()):
			return # Wait instead of pushing into the player.
	lift.position.y = next
	lift.force_update_transform() # Collide at the new height this tick.


func before_move(frame: Dictionary) -> void:
	if frame.get(&"ability", false) and _moving() and _riding():
		frame = frame.duplicate()
		frame.erase(&"ability")
		_say("Wait for the lift to stop.")
	super(frame)
	_move_lift()
	if frame.get(&"interact", false):
		_use_section()


func _use_section() -> void:
	var body := player.bounds()
	if era == Era.PAST:
		if not door_open and door_switch.contains(body):
			run.set_flag(&"timeline.door")
			_open_door()
			_say("Tower door opened.")
		for i in feeds.size():
			if not guardian.peaceful and feeds[i].contains(body):
				_say(guardian.use_feed(i))
		return
	var riding := _riding()
	if era == Era.PRESENT and (riding or call_low.contains(body) or call_high.contains(body)):
		if not door_open:
			_say("Lift has no power. Open the door in the past.")
		elif not _moving():
			if riding:
				var at_bottom := is_equal_approx(lift.position.y, LIFT_LOW)
				lift_goal = LIFT_HIGH if at_bottom else LIFT_LOW
			else:
				lift_goal = LIFT_LOW if call_low.contains(body) else LIFT_HIGH
		return
	var local := _local(body)
	if guardian.identify(local):
		_say("Conduit identified: feed %d." % (guardian.correct_feed + 1))
	elif interact_strikes and guardian.is_near(local) and guardian.strike(&"melee"):
		if not guardian.peaceful: # Keep the victory message.
			_say("Armor hit.")


func after_move() -> void:
	super()
	var body := player.bounds()
	if player.grounded and crossed and not summit and player.position.x >= section.position.x and marker == &"Crossed":
		_remember(&"TowerStart")
	# A long double jump may clear the last few pixels of the summit.
	var cleared_tower: bool = body.position.x >= section.position.x + guardian.LEFT
	if player.grounded and (summit_zone.contains(body) or (not summit and cleared_tower)):
		if not summit:
			summit = true
			run.set_flag(&"timeline.summit")
			waiting.append(shortcut)
		_remember(&"Summit")
	_add_waiting()
	guardian.tick(_local(body))
	guardian.show_state(_local(body))


func _local(body: Rect2) -> Rect2:
	return Rect2(body.position - section.global_position, body.size)


func _on_struck(_pattern: StringName) -> void:
	if hit_means_retry:
		(get_parent() as PlayArea).retry_requested.emit()


func _on_disarmed() -> void:
	if run.has_flag(&"timeline.guardian"):
		return
	run.set_flag(&"timeline.guardian")
	waiting.append(exit_stairs)
	(get_parent() as PlayArea).crystal_collected.emit(&"timeline")
	guardian_disarmed.emit()
	exit_gate.show()
	_say("Guardian disarmed. Timeline crystal collected.")


func status() -> String:
	if player.global_position.x < section.global_position.x:
		return super()
	var action := "Q  Change time"
	if guardian.engaged and not guardian.peaceful:
		if message_left > 0 and message != "Checkpoint saved":
			action = message
		elif guardian.era == Era.PAST:
			action = "E  Feed %d" % (guardian.correct_feed + 1) if guardian.identified and not guardian.cut else "Q  Change time"
		elif guardian.cut:
			action = "E  Strike up close" if guardian.opening else "Dodge, then strike"
		elif guardian.identified:
			action = "Q  Find the feed in the Past"
		elif guardian.era == Era.FUTURE:
			action = "E  Inspect the mark" if guardian.opening else "Dodge the hammer"
		else:
			action = "Q  Switch to Future"
		return "%s   Guardian %s%%   %s" % [ERA_NAMES[era], String.num(guardian.fraction() * 100.0, 1), action]
	if message_left > 0:
		action = message
	elif guardian.peaceful:
		action = "Guardian disarmed. Exit right to Camp"
	elif summit:
		action = "Drop right to the Guardian"
	elif not door_open:
		action = "E  Open the door" if era == Era.PAST else "Q  Open the door in the Past"
	elif player.position.y <= LIFT_HIGH + 1:
		action = "Jump across the debris" if era == Era.FUTURE else "Q  Find the debris in the Future"
	elif _moving() and era == Era.PRESENT:
		action = "Lift moving"
	else:
		action = "E  Ride or call the lift" if era == Era.PRESENT else "Use the lift in the Present"
	return "%s   |   %s" % [ERA_NAMES[era], action]
