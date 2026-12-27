extends Node2D
## One Guardian across three eras. Presentation is independent of combat bounds.
## Coordinates are local to SectionB.

signal player_struck(pattern: StringName)
signal bar_changed(fraction: float)
signal disarmed

enum Step { WAIT, ANTICIPATE, ACTIVE, RECOVER }

const PAST := 0
const PRESENT := 1
const FUTURE := 2
const BossView := preload("res://visuals/boss_view.gd")
const FORM_SCALE := [0.75, 1.0, 1.4]
const FORM_LABEL := ["Past", "Guardian", "Future"]
const HEIGHT := 48.0
const LEFT := 688.0
const RIGHT := 1152.0
const FLOOR := 248.0
const LANE := 116.0 # Four debris lanes fill the arena.

@export_group("Ticks: anticipate, active, recover")
@export var lunge_ticks := Vector3i(45, 20, 60)
@export var hammer_ticks := Vector3i(50, 8, 120)
@export var shockwave_ticks := Vector3i(45, 90, 60)
@export var debris_ticks := Vector3i(60, 30, 60)
@export var gap_ticks := 40
@export_group("Progress")
@export_range(1, 20) var armor_hits := 3
@export_range(0, 2) var correct_feed := 1
@export_range(0.0, 1.0) var armor_share := 0.75 # Bar left after the feed is cut.

var actor := BossView.new()
var hurt_left := 0
var death_left := 0
@onready var zones: Array[ColorRect] = [$Warning1, $Warning2, $Warning3]
@onready var prompt: Label = $Prompt

var era := PRESENT
var engaged := false
var identified := false
var feed_off := -1
var cut := false
var armor := 0
var peaceful := false
var step := Step.WAIT
var left := 0
var pattern: StringName
var turn := 0
var x := 1000.0
var from_x := 1000.0
var target := 1000.0
var safe_lane := 0
var hit := false
var opening := false


func _ready() -> void:
	add_child(actor)
	move_child(actor, 0) # Telegraphs and interaction prompts must stay in front.
	actor.configure(&"timeline", HEIGHT)
	armor = armor_hits
	left = gap_ticks


func set_era(value: int) -> void:
	era = value
	cancel()


func cancel() -> void:
	step = Step.WAIT
	left = gap_ticks
	opening = false
	_clear_indicators()


func make_peaceful() -> void:
	peaceful = true
	armor = 0
	prompt.hide()
	actor.visible = death_left > 0
	cancel()


func fraction() -> float:
	if peaceful:
		return 0.0
	if cut:
		return armor_share * armor / armor_hits
	return (1.0 + armor_share) / 2.0 if identified else 1.0


func tick(body: Rect2) -> void:
	hurt_left = maxi(hurt_left - 1, 0)
	death_left = maxi(death_left - 1, 0)
	var inside := body.end.x > LEFT and (engaged or body.end.y > 150.0)
	if inside != engaged:
		engaged = inside
		cancel()
	if not engaged or peaceful or era == PAST:
		return
	if step == Step.ACTIVE and not hit: # At most one hit per attack.
		for box in hazards():
			if box.intersects(body):
				hit = true
				player_struck.emit(pattern)
				break
	left -= 1
	if left <= 0:
		_advance(body)


func _ticks() -> Vector3i:
	match pattern:
		&"lunge":
			return lunge_ticks
		&"hammer":
			return hammer_ticks
		&"shockwave":
			return shockwave_ticks
	return debris_ticks


func _advance(body: Rect2) -> void:
	match step:
		Step.WAIT:
			_begin(body)
		Step.ANTICIPATE:
			step = Step.ACTIVE
			left = _ticks().y
		Step.ACTIVE:
			step = Step.RECOVER
			left = _ticks().z
			if pattern == &"lunge":
				x = target
			var inspectable := era == FUTURE and pattern == &"hammer" and not identified
			opening = not hit and (inspectable or (era == PRESENT and cut))
		Step.RECOVER:
			cancel()


func _begin(body: Rect2) -> void:
	var options: Array[StringName] = [&"hammer"]
	if era == PRESENT:
		options = [&"lunge"]
	if cut:
		options.append(&"shockwave" if era == PRESENT else &"debris")
	pattern = options[turn % options.size()]
	turn += 1
	var center := body.get_center().x
	from_x = x
	target = clampf(center, LEFT + 24.0, RIGHT - 24.0)
	var lane := clampi(int((center - LEFT) / LANE), 0, 3)
	safe_lane = lane + 1 if lane < 3 else lane - 1 # Always next to the player.
	hit = false
	step = Step.ANTICIPATE
	left = _ticks().x


func _progress() -> float:
	return 1.0 - float(left - 1) / _ticks().y


func _on_floor(center: float, width: float, height: float) -> Rect2:
	return Rect2(center - width / 2.0, FLOOR - height, width, height)


func hazards() -> Array[Rect2]:
	var boxes: Array[Rect2] = []
	if step != Step.ACTIVE:
		return boxes
	var t := _progress()
	match pattern:
		&"lunge":
			boxes.append(_on_floor(lerpf(from_x, target, t), 40, 28))
		&"hammer":
			boxes.append(_on_floor(target, 64, 64))
		&"shockwave":
			for side: float in [-1.0, 1.0]:
				var at := from_x + side * t * (RIGHT - LEFT)
				if at >= LEFT and at <= RIGHT:
					boxes.append(_on_floor(at, 16, 14))
		&"debris":
			for lane in 4:
				if lane != safe_lane:
					var top := lerpf(0.0, FLOOR - 24.0, t)
					boxes.append(Rect2(LEFT + lane * LANE, top, LANE, 24))
	return boxes


func _warnings() -> Array[Rect2]:
	match pattern:
		&"lunge":
			var start := minf(from_x, target) - 20.0
			return [Rect2(start, FLOOR - 28.0, absf(target - from_x) + 40.0, 28)]
		&"hammer":
			return [_on_floor(target, 64, 64)]
		&"shockwave":
			return [Rect2(LEFT, FLOOR - 14.0, RIGHT - LEFT, 14)]
	var lanes: Array[Rect2] = []
	for lane in 4:
		if lane != safe_lane:
			lanes.append(Rect2(LEFT + lane * LANE + 1.0, 0, LANE - 2.0, FLOOR))
	return lanes


func identify(body: Rect2) -> bool:
	if (peaceful or cut or identified or not opening or era != FUTURE or pattern != &"hammer"
			or absf(body.get_center().x - target) > 32.0):
		return false
	identified = true
	opening = false
	bar_changed.emit(fraction())
	return true


func use_feed(index: int) -> String:
	if peaceful or era != PAST:
		return ""
	if cut:
		return "The feed is already cut."
	if not identified:
		return "No connection identified yet."
	if feed_off == index:
		feed_off = -1
		return "Feed restored."
	feed_off = index # Only one feed is ever off.
	if index != correct_feed:
		return "Wrong feed. Armor unchanged."
	cut = true
	turn = 0
	cancel()
	bar_changed.emit(fraction())
	return "Feed cut. Armor weakened."


func strike(body: Rect2, facing: int) -> bool:
	if peaceful or not engaged or era != PRESENT or not cut or not opening or step != Step.RECOVER:
		return false
	var distance := x - body.get_center().x
	# A lunge can finish directly under a jump. Either facing works at overlap.
	if absf(distance) > 48.0 or distance * facing < -body.size.x * 0.5 or body.end.y < FLOOR - 48.0:
		return false
	opening = false
	hurt_left = 15
	armor -= 1
	bar_changed.emit(fraction())
	if armor <= 0:
		death_left = 60
		make_peaceful()
		disarmed.emit()
	return true


func _pose() -> StringName:
	if peaceful:
		return &"death"
	if hurt_left > 0:
		return &"hurt"
	if step == Step.ACTIVE:
		return &"attack"
	if step == Step.ANTICIPATE:
		return &"guard"
	return &"idle"


func _clear_indicators() -> void:
	for zone in zones:
		zone.hide()


func show_state(body: Rect2) -> void:
	_clear_indicators()
	var at := x
	if step == Step.ACTIVE and pattern == &"lunge":
		at = lerpf(from_x, target, _progress())
	var factor: float = FORM_SCALE[era]
	actor.scale = Vector2.ONE * factor
	actor.position = Vector2(at, FLOOR)
	actor.visible = not peaceful or death_left > 0
	if actor.visible:
		actor.modulate = Color(1.24, 1.24, 1.34)
		actor.show_pose(_pose(), -1 if body.get_center().x < at else 1)
	prompt.position = Vector2(clampf(at - 54, LEFT, RIGHT - 108), FLOOR - factor * HEIGHT - 20)
	prompt.text = FORM_LABEL[era]
	prompt.visible = not peaceful and era != PAST
	if peaceful or not engaged or era == PAST:
		return
	if step == Step.ANTICIPATE or step == Step.ACTIVE:
		var active := step == Step.ACTIVE
		var boxes := hazards() if active else _warnings()
		for i in boxes.size():
			var zone := zones[i]
			zone.position = boxes[i].position
			zone.size = boxes[i].size
			zone.color = Color(1, 0.15, 0.1, 0.68) if active else Color(1, 0.8, 0.1, 0.38)
			zone.show()
		prompt.text = String(pattern).capitalize()
	elif opening and cut:
		actor.modulate = Color(1.6, 1.6, 1.6)
		prompt.text = "J  Strike"
	elif opening and not identified:
		prompt.text = "E  Inspect"
		prompt.position = Vector2(clampf(target - 54, LEFT, RIGHT - 108), FLOOR - 38)
		zones[0].position = Vector2(target - 12, FLOOR - 8)
		zones[0].size = Vector2(24, 8)
		zones[0].color = Color(1, 0.9, 0.2)
		zones[0].show()
