extends SceneTree

const Sandbox := preload("res://tests/clockwork/a/volley_sandbox.tscn")
const ClockBody := preload("res://regions/clockwork/a/clock_body.gd")
const DT := 1.0 / 60
const LEVER := Vector2(548, 192)
var failures := 0
var checks := 0
var box: Node2D
var volley: Node
var player: Runner


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", text)


func tick(n := 1, frame := {}) -> void:
	for i in n:
		box.tick(frame.duplicate(), DT)
		await physics_frame


func fresh() -> void:
	if box:
		box.free()
	box = Sandbox.instantiate()
	box.manual = false
	box.spawn = Vector2(500, 192)
	root.add_child(box)
	volley = box.volley
	player = box.player
	await physics_frame
	await tick(5)


func place(at: Vector2) -> void:
	player.position = at
	player.velocity = Vector2.ZERO
	player.first_step = true


func press() -> void:
	var back := player.position
	place(LEVER)
	await tick(1, {"interact": true})
	place(back)


func at(i: int) -> Vector2:
	return volley.shots[i].body.position


func body(i: int) -> Node2D:
	return volley.shots[i].body


func until_aligned() -> bool:
	for i in 600:
		if volley.aligned_count() == 3:
			return true
		await tick()
	return false


func all_solid(value: bool) -> bool:
	return volley.shots.all(func(s): return s.body.solid == value and (s.body.collision_layer == 1) == value)


func run() -> void:
	# Exact swept test, including a corner that point samples can miss.
	var a := Rect2(0, 0, 10, 10)
	check(ShapeBounds.swept_overlap(a, Vector2(100, 0), Rect2(50, 0, 10, 10), Vector2.ZERO), "pass through")
	check(not ShapeBounds.swept_overlap(a, Vector2(100, 0), Rect2(50, 10, 10, 10), Vector2.ZERO), "flush edge safe")
	check(ShapeBounds.swept_overlap(a, Vector2(20, 20), Rect2(19, 0, 10, 10), Vector2.ZERO), "corner clip")
	check(not ShapeBounds.swept_overlap(a, Vector2(5, 0), Rect2(50, 0, 10, 10), Vector2(5, 0)), "same velocity")

	# Warning comes first and is harmless.
	await fresh()
	await press()
	check(volley.shots[0].phase == volley.Phase.WARNING and body(0).visible, "launch warning")
	check(all_solid(false), "warning is not solid")

	# All three reach their markers together without hand-tuned delays.
	check(await until_aligned(), "auto timing aligns three rounds")

	# Freeze a few ticks late: each round snaps onto its marker.
	await tick(4)
	await press()
	check(range(3).all(func(i): return at(i) == volley.shots[i].lane.align()), "snap to markers")
	check(all_solid(true) and volley.aligned_count() == 3, "frozen rounds solid")
	var held := [at(0), at(1), at(2)]
	await tick(120)
	check(held == [at(0), at(1), at(2)], "frozen rounds hold")
	await press()
	await tick(1)
	check(all_solid(false), "thawed")
	check(held[0].x - at(0).x > 1.0 and held[0].x - at(0).x <= 4.01, "velocity retained")

	# Auto timing also solves markers a designer moved.
	await fresh()
	var moved := [700.0, 660.0, 810.0]
	for i in 3:
		volley.shots[i].lane.get_node("Align").position.x = moved[i]
	volley._delays = volley._plan()
	await press()
	check(await until_aligned(), "uneven markers still align")

	# Launch timers stop with the freeze.
	await fresh()
	await press()
	await tick(40)
	await press()
	var wait: int = volley.shots[2].wait
	await tick(90)
	check(wait > 0 and volley.shots[2].wait == wait, "launch timer frozen")

	# Thaw underfoot, both before and after the player moves.
	for late in [false, true]:
		await fresh()
		await press()
		await until_aligned()
		await press()
		place(Vector2(at(0).x, 163))
		await tick(10)
		check(player.grounded and absf(player.position.y - 164) < 0.1, "stands on step")
		if late:
			volley.before_move({})
			player.simulate({}, DT)
			volley.set_frozen(false)
			volley.after_move()
		else:
			volley.set_frozen(false)
		await tick(60)
		check(box.hits == 0 and player.position.y > 185, "thaw underfoot, late=%s" % late)

	# Missed jump: steps stay, the lever thaws, the volley can be refired.
	await fresh()
	await press()
	await until_aligned()
	await press()
	place(Vector2(605, 100))
	await tick(60)
	check(player.grounded and box.hits == 0, "missed jump lands safely")
	await press()
	await tick(600)
	check(not volley.busy(), "volley spent")
	await press()
	check(volley.busy(), "refire")

	# Freezing around the player never builds a collider around them.
	await fresh()
	await press()
	await tick(140)
	place(Vector2(at(0).x, 180))
	volley.set_frozen(true)
	await tick()
	check(not body(0).solid and box.hits == 0, "no collider around hero")
	place(Vector2(500, 192))
	await tick(2)
	check(body(0).solid, "solid once clear")

	# A round stuck in a grey field must not lock the lever.
	await fresh()
	volley.rate_of = func(r: Rect2) -> float:
		return 0.0 if r.intersects(Rect2(760, 0, 4, 270)) else 1.0
	await press()
	await tick(500)
	check(volley.stalled() and body(0).solid, "rounds held by field")
	await press()
	check(not volley.stalled() and volley.shots[0].phase == volley.Phase.WARNING, "stalled lever reloads")

	# A moving round hits once, then retry clears everything.
	await fresh()
	await press()
	place(Vector2(700, 192))
	for i in 600:
		await tick()
		if box.hits:
			break
	check(box.hits == 1, "standing in a lane is hit once")
	await tick()
	check(not volley.busy() and player.position == box.spawn, "retry clears volley")

	# Very fast rounds cannot tunnel.
	await fresh()
	volley.speed = 6000.0
	volley.warning_ticks = 0
	place(Vector2(700, 192))
	volley._delays = volley._plan()
	volley.fire()
	for i in 10:
		volley.before_move({})
		volley.after_move()
	check(box.hits == 1, "swept hit at high speed")

	# Repeated retries reuse the same three bodies.
	await fresh()
	var children: int = volley.lanes_root.get_child(0).get_child_count()
	for i in 30:
		await press()
		await tick(3)
		box.retry()
	check(volley.shots.size() == 3 and not volley.busy(), "30 retries clean")
	check(volley.lanes_root.get_child(0).get_child_count() == children, "no leaked nodes")

	# Pause holds rounds and keeps the freeze.
	await fresh()
	await press()
	await tick(100)
	box.manual = true
	volley.set_frozen(true)
	await physics_frame
	paused = true
	var where := at(0)
	for i in 30:
		await physics_frame
	paused = false
	await physics_frame
	await physics_frame
	check(volley.frozen and at(0) == where, "pause while frozen")

	# Completion fires once, bypass stays, restore works before _ready.
	await fresh()
	check(box.bypass.collision_layer == 0, "bypass closed")
	place(Vector2(830, 72))
	await tick(20)
	check(box.wins == 1 and box.bypass.collision_layer != 0, "completed once")
	box.retry()
	await tick(5)
	check(volley.done and box.bypass.collision_layer != 0, "bypass permanent")
	var early: Node = volley.get_script().new()
	early.restore(true)
	check(early.done, "restore before ready is safe")
	early.free()

	# Player speed is untouched while frozen.
	await fresh()
	volley.set_frozen(true)
	await tick(10, {"axis": 1})
	check(is_equal_approx(player.velocity.x, player.config.speed), "player speed unchanged")

	await fuzz()
	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))


## Random play with random freezes: the player must never end up inside a step.
func fuzz() -> void:
	var rng := RandomNumberGenerator.new()
	var trapped := 0
	var both := 0
	var stood := 0
	for attempt in 8:
		rng.seed = 100 + attempt
		await fresh()
		volley.fire()
		var frame := {}
		for i in 1500:
			if i % 12 == 0:
				frame = {"axis": rng.randi_range(-1, 1), "jump_held": rng.randf() < 0.6}
			var input := frame.duplicate()
			input.jump = rng.randf() < 0.08
			input.dash = rng.randf() < 0.02
			if rng.randf() < 0.015:
				volley.set_frozen(not volley.frozen)
			if not volley.busy():
				volley.fire()
			if player.position.x < 560 or player.position.x > 930 or player.position.y > 200:
				var spot := Vector2(rng.randf_range(620, 800), 192)
				var room := Rect2(spot - Vector2(6, 24), Vector2(12, 24))
				# Never teleport into a step; the game cannot do that.
				if not volley.shots.any(func(s): return s.body.solid and room.intersects(s.body.box())):
					place(spot)
			await tick(1, input)
			var inner := player.bounds().grow(-0.2)
			for shot in volley.shots:
				if shot.body.solid and inner.intersects(shot.body.box()):
					trapped += 1
				if shot.body.solid and not shot.body.stopped:
					both += 1
			if volley.frozen and player.grounded and player.position.y < 180:
				stood += 1
	check(trapped == 0, "fuzz: never inside a step (%d)" % trapped)
	check(both == 0, "fuzz: never solid while moving (%d)" % both)
	check(stood > 0, "fuzz: actually stood on steps")
