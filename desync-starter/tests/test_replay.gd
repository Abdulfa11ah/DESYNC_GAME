extends RefCounted

func test(t) -> void:
	var h := EchoBuffer.new()
	t.check(h.snapshot().count == 0, "empty history")
	for i in 1100:
		h.record(Vector2(i,0), -1, &"idle", i)
	var frozen := h.snapshot()
	for i in 360: h.record(Vector2.ZERO, 1, &"run", 0)
	t.check(frozen.count == 360 and frozen.positions[0].x == 740 and frozen.frames[359] == 1099, "wrap and immutable sample")
	var app = preload("res://app/main.tscn").instantiate()
	app.fade_seconds = 0
	t.root.add_child(app)
	app.travel(&"dunes")
	await t.process_frame
	await t.physics_frame
	var m = app.area.mechanic
	var p = app.area.player
	p.global_position = m.a.global_position
	m.history = EchoBuffer.new()
	m.before_move({"ability":true})
	t.check(not m.replay, "empty Q")
	for i in 3: m.after_move()
	m.before_move({"ability":true})
	m.after_move()
	t.check(m.replay.count == 3 and m.occupants_a == 3 and not m.latched, "same plate and partial history")
	p.global_position = m.b.global_position
	m.before_move({"ability":true})
	m.after_move()
	t.check(m.cursor == 2 and m.latched and not m.door.visible and p.collision_mask == 1, "distinct plates, ignored Q")
	m.before_move({})
	m.after_move()
	m.before_move({})
	t.check(not m.replay and m.occupants_a == 0 and m.latched and not m.echo.visible, "end clears echo but latch remains")
	app.retry()
	await t.process_frame
	t.check(app.area.mechanic.latched and not app.area.mechanic.replay, "open door and empty replay on retry")
	m = app.area.mechanic
	p = app.area.player
	p.global_position = m.b.global_position
	m.after_move()
	p.global_position = m.a.global_position
	m.before_move({"ability":true})
	m.after_move()
	t.check(m.latched, "reverse order")
	app.free()
	var level = preload("res://world/echoing_dunes.tscn").instantiate()
	t.root.add_child(level)
	level.enter(RunState.new(), preload("res://player/movement_default.tres"))
	m = level.mechanic
	level.player.position = m.a.position
	for i in 360:
		await t.physics_frame
		level.step({},1.0/60)
	for i in 361:
		await t.physics_frame
		level.step({"axis":1,"ability":i==0},1.0/60)
	t.check(m.latched and not level.crystal.visible and not m.echo.visible, "six-second replay and open door traversal")
	level.free()
	_test_hostile(t)

func _test_hostile(t) -> void:
	var level = preload("res://world/echoing_dunes.tscn").instantiate()
	t.root.add_child(level)
	level.enter(RunState.new(), preload("res://player/movement_default.tres"))
	var m = level.mechanic
	var boss = m.boss
	var p = level.player
	boss.record_ticks = 30
	boss.warning_ticks = 3
	boss.opening_ticks = 5
	p.position = m.a.position
	boss.begin()
	for i in 30:
		boss.tick(true, p.bounds())
	p.position = m.b.position
	t.check(boss.visible and m._read(m.a) == 0, "hostile copy cannot hold a plate")
	for i in 33:
		boss.tick(false, p.bounds())
	t.check(boss.phase == boss.Phase.OPENING and boss.remaining == 3, "standing path is replayed")
	for i in 5: boss.tick(false, p.bounds())
	t.check(boss.phase == boss.Phase.RECORD and boss.samples.count == 0, "miss starts a fresh recording")
	var deaths := []
	level.retry_requested.connect(func(): deaths.append(true))
	for i in 33: boss.tick(false, p.bounds())
	boss.tick(false, p.bounds())
	t.check(deaths.size() == 1, "stationary overlap triggers retry")
	boss.begin()
	for i in 29: boss.tick(false, p.bounds())
	p.position.y -= 75
	boss.tick(false, p.bounds())
	p.position.x += 80
	for i in 33: boss.tick(false, p.bounds())
	t.check(boss.phase == boss.Phase.OPENING and boss.position.y == level.get_node("Spawns/Arena").position.y, "airborne ending returns to reachable floor")
	t.check(ShapeBounds.swept_overlap(Rect2(0, 0, 10, 20), Vector2(33, 0), Rect2(36, 0, 10, 20), Vector2(-33, 0)), "crossed paths cannot tunnel")
	level.free()
