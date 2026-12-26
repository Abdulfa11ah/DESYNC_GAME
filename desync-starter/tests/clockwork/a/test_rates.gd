extends SceneTree
## godot --headless --path desync-starter --fixed-fps 60 --script res://tests/clockwork/a/test_rates.gd

const DT := 1.0 / 60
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

func ticks(n: int, frame := {}) -> void:
	for i in n:
		box.tick(frame.duplicate(), DT)
		await physics_frame

func fresh() -> void:
	if box:
		box.free()
	box = load("res://tests/clockwork/a/sandbox.tscn").instantiate()
	root.add_child(box)
	box.set_physics_process(false)
	await physics_frame

func ride(lift: Node2D) -> void:
	box.player.position = Vector2(lift.position.x, lift.position.y - 0.1)
	box.player.velocity = Vector2.ZERO
	box.player.first_step = true

func run() -> void:
	await fresh()
	var lift: Node2D = box.get_node("Movers/Lift")
	var fields: Array = box.get_node("Fields").get_children()
	var fast: Node = box.get_node("Fields/Fast")
	var freeze: Node = box.get_node("Fields/Freeze")

	# Each rate, measured on the lift with one field.
	for kind in 5:
		lift.reset()
		fast.kind = kind
		await ticks(30)
		var expected: float = 15.0 * fast.rate()
		check(absf(lift.distance - expected) < 0.01, "kind %d moved %f" % [kind, lift.distance])
	fast.kind = 4

	# Overlap: freeze wins, both exit orders, then priority and name ties.
	var probe: Rect2 = Rect2(110, 160, 20, 20)
	freeze.set_enabled(true)
	check(fast.resolve(probe, fields) == 0.0, "freeze wins")
	freeze.set_enabled(false)
	check(fast.resolve(probe, fields) == 4.0, "fast restored")
	freeze.set_enabled(true)
	fast.set_enabled(false)
	check(fast.resolve(probe, fields) == 0.0, "freeze remains")
	freeze.set_enabled(false)
	check(fast.resolve(probe, fields) == 1.0, "default restored")
	var wide := Rect2(300, 200, 40, 8)
	check(fast.resolve(wide, fields) == 2.0, "rank")
	box.get_node("Fields/Double").rank = 0
	check(fast.resolve(wide, fields) == 2.0, "name tie: Double before Slow")

	# Thin frozen band is caught at 4x.
	await fresh()
	lift = box.get_node("Movers/Lift")
	freeze = box.get_node("Fields/Freeze")
	freeze.get_node("Shape").shape.size = Vector2(80, 1)
	freeze.position.y = 190
	freeze.set_enabled(true)
	lift.speed = 120.0
	await ticks(60)
	check(lift.rate == 0.0 and lift.position.y > 182 and lift.position.y <= 191, "thin band %f" % lift.position.y)

	# Rider: up and down at 4x, freeze, thaw underfoot.
	await fresh()
	lift = box.get_node("Movers/Lift")
	freeze = box.get_node("Fields/Freeze")
	ride(lift)
	var off := 0
	var downs := 0
	for i in 240:
		await ticks(1)
		if absf(box.player.position.y - lift.position.y) > 1.0 or not box.player.grounded:
			off += 1
		if lift.direction < 0:
			downs += 1
	check(off == 0 and downs > 0, "rider lost on %d ticks, down ticks %d" % [off, downs])
	freeze.position.y = lift.position.y
	freeze.set_enabled(true)
	var held := lift.position
	var heading: int = lift.direction
	await ticks(60)
	check(lift.position == held and lift.direction == heading, "freeze keeps phase")
	freeze.set_enabled(false)
	await ticks(10)
	check(lift.position != held and absf(box.player.position.y - lift.position.y) <= 1.0 and box.player.grounded, "thaw underfoot")
	await ticks(1, {"jump": true, "jump_held": true})
	await ticks(8, {"jump_held": true})
	check(box.player.position.y < lift.position.y - 10, "can jump off")

	# A player in the way holds the mechanism without overlap.
	await fresh()
	var shuttle: Node2D = box.get_node("Movers/Shuttle")
	shuttle.position.y = 224
	shuttle.start.y = 224
	box.player.position = Vector2(320, 240)
	var overlapped := false
	for i in 180:
		await ticks(1)
		overlapped = overlapped or shuttle.bounds().intersects(box.player.bounds())
	check(not overlapped and shuttle.position.x < 292, "blocked at %f" % shuttle.position.x)

	# Player speed is identical inside and outside a 4x field.
	var moved: Array[float] = []
	for x: float in [30.0, 120.0]:
		await fresh()
		box.get_node("Movers").get_node("Lift").position.x = 450
		box.get_node("Movers/Lift").start.x = 450
		box.get_node("Fields/Fast/Shape").shape.size = Vector2(80, 140)
		box.player.position = Vector2(x, 240)
		await ticks(30, {"axis": 1})
		moved.append(box.player.position.x - x)
	check(absf(moved[0] - moved[1]) < 0.01 and Engine.time_scale == 1.0, "player speed %s" % [moved])

	# Reset.
	await ticks(1, {"retry": true})
	lift = box.get_node("Movers/Shuttle")
	check(lift.distance == 0.0 and lift.position == lift.start and box.player.position == box.spawn, "reset")
	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))
