extends SceneTree
## Brute force: every start moment in the cycle, several dash points.

const Sandbox := preload("res://tests/clockwork/a/volley_sandbox.tscn")
const DT := 1.0 / 60
const DASH_AT := [-1, 160, 176, 188, 196, 204, 216, 232]
var failures := 0
var checks := 0
var box: Node2D


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", text)


func tick(frame := {}) -> void:
	box.tick(frame, DT)
	await physics_frame


## Run right from x=150 and report whether the far side is reached unhit.
func cross(offset: float, slowed: bool, dash_at: int) -> bool:
	box.retry()
	box.slowed = slowed
	box.hammer.time = offset
	box.hammer.head.position.y = box.hammer.depth(offset)
	box.hammer.head.force_update_transform()
	box.player.position = Vector2(150, 192)
	var before: int = box.hits
	var dashed := false
	for i in 90:
		var frame := {"axis": 1}
		if dash_at >= 0 and not dashed and box.player.position.x >= dash_at:
			frame.dash = true
			dashed = true
		await tick(frame)
		if box.hits > before:
			return false
		if box.player.position.x > 280:
			return true
	return false


func run() -> void:
	box = Sandbox.instantiate()
	box.manual = false
	root.add_child(box)
	await physics_frame
	var hammer: Node = box.hammer
	var need: float = (hammer.head_size.x + 12.0) / box.player.config.speed
	check(hammer.open_seconds() < need, "1x opening shorter than a run")
	check(hammer.open_seconds() * 4.0 > need + 0.5, "0.25x opening is generous")

	var fast := 0
	var slow := 0
	var tries := 0
	var at := 0.0
	while at < hammer.cycle():
		for dash_at in DASH_AT:
			fast += int(await cross(at, false, dash_at))
		slow += int(await cross(at, true, -1))
		tries += 1
		at += 4 * DT
	check(fast == 0, "1x cannot be crossed, even with dash (%d got through)" % fast)
	check(slow >= tries / 5, "0.25x walkable from many moments (%d of %d)" % [slow, tries])

	# Frozen lowered hammer: safe and solid, and the cycle position is kept.
	box.retry()
	box.player.position = Vector2(150, 192)
	hammer.time = hammer.up_seconds + hammer.fall_seconds + 0.1
	hammer.head.position.y = hammer.drop
	hammer.head.force_update_transform()
	hammer.rate_of = func(_r: Rect2) -> float: return 0.0
	var kept: float = hammer.time
	var hits: int = box.hits
	for i in 60:
		await tick({"axis": 1})
	check(box.hits == hits and box.player.position.x <= 202.1, "frozen hammer blocks, no damage")
	check(hammer.time == kept, "cycle position kept")

	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))
