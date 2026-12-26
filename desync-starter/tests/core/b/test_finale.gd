extends SceneTree
## godot --headless --path desync-starter --fixed-fps 60 --script res://tests/core/b/test_finale.gd

const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var b: Node2D
var doors := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", text)

func tick(frame := {}) -> void:
	box.tick(frame.duplicate(), DT)
	await physics_frame

func wait(n: int) -> void:
	for i in n:
		await tick()

func walk(local_x: float) -> void:
	var x: float = b.global_position.x + local_x
	for i in 240:
		if absf(box.player.position.x - x) < 5:
			break
		await tick({"axis": signi(roundi(x - box.player.position.x))})
	await wait(12)

func press() -> void:
	await tick({"interact": true})

func fresh() -> void:
	if box:
		box.free()
	box = load("res://tests/core/b/test_double.tscn").instantiate()
	root.add_child(box)
	box.set_physics_process(false)
	b = box.b
	doors = 0
	b.door_opened.connect(func(): doors += 1)
	await physics_frame
	await wait(5)

func open_door() -> void:
	await walk(40)
	await tick({"ability": true})
	await press() # freeze
	await walk(100)
	await press()
	await tick({"ability": true})

func run() -> void:
	await fresh()
	check(b.core == box.mechanic and box.mechanic.mounted == b, "A mounts and binds B")
	await walk(170)
	check(box.player.position.x < b.global_position.x + 135, "welded door blocks")

	# Late freeze, then retry on the next cycle.
	await walk(40)
	await tick({"ability": true})
	check(box.mechanic.past, "era change on B floor")
	await wait(200)
	await press()
	await walk(100)
	await press()
	check(not b.pin_removed and b.retry_door, "late freeze refused")
	await walk(40)
	await press() # thaw
	for i in 300:
		if b.progress < 0.3:
			break
		await tick()
	await press()
	await walk(100)
	await press()
	check(b.pin_removed and not b.opened, "pin out, door still shut in the past")
	await tick({"ability": true})
	check(b.opened and doors == 1, "opens in present")
	await tick({"ability": true})
	await tick({"ability": true})
	check(doors == 1, "once")

	# Death before transfer keeps the door, restores powers.
	await fresh()
	await open_door()
	await walk(300)
	check(b.rescue.started, "walked through")
	await tick({"retry": true})
	check(b.opened and not b.rescue.started and not box.mechanic.past and b.rate == 1.0, "retry")

	# Echoes, mashing, wrong side, right side, one transfer.
	await walk(300)
	var cues := {}
	b.rescue.knock_cue.connect(func(side, knocks): cues[side] = knocks)
	await press()
	await press()
	check(cues.is_empty(), "mashing is not two knocks")
	await wait(20)
	await press()
	check(cues == {-1: 2, 1: 3}, "echoes %s" % cues)
	await walk(210)
	await press()
	check(not b.rescue.found, "wrong side")
	await walk(400)
	await press()
	check(b.rescue.found and box.transfers == 0, "found")
	await walk(160)
	await wait(30)
	check(box.transfers == 1 and b.rescue.pending, "one request %d" % box.transfers)
	b.rescue.reset()
	check(b.rescue.pending, "pending survives reset")
	b.rescue.transfer_failed()
	check(not b.rescue.pending and b.rescue.request_return() and box.transfers == 2, "retry after interruption")
	b.rescue.acknowledge_arrival()
	b.rescue.acknowledge_arrival()
	check(b.rescue.arrived and not b.rescue.request_return() and box.transfers == 2, "arrived once")

	# Missing evacuee or uncleared villagers block the transfer; refusal retries.
	await fresh()
	var r: Node = b.rescue
	r.start()
	r.found = true
	r.others_clear = true
	r.evacuee_crossed(&"sister")
	r.evacuee_crossed(&"sister")
	check(not r.request_return(), "missing villager")
	r.evacuee_crossed(&"injured_villager")
	r.others_clear = false
	check(not r.request_return(), "others not clear")
	r.others_clear = true
	r.begin_return = func() -> bool: return false
	check(not r.request_return() and not r.pending, "refused request")

	# Completed revisit.
	await fresh()
	b.restore(true)
	check(b.opened and doors == 0, "revisit is silent")
	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))
