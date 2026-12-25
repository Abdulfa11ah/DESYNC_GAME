extends RefCounted

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	t.root.add_child(app)
	app.travel(&"forest")
	await t.process_frame
	await t.physics_frame
	var m = app.area.mechanic
	var p = app.area.player
	p.position = m.switch_zone.position
	m.before_move({"interact":true})
	t.check(m.left == 180 and not m.bridge.visible, "180 pending")
	app.pause(true)
	for i in 3: await t.physics_frame
	t.check(m.left == 180, "pause freezes countdown")
	app.pause(false)
	for i in 179: m.before_move({"interact":true})
	t.check(m.left == 1 and not m.bridge.visible and p.collision_mask == 1, "ignore pending presses")
	m.before_move({})
	t.check(m.left == 240 and m.bridge.visible and p.collision_mask == 5, "solid at tick 180")
	for i in 239: m.before_move({"interact":true})
	t.check(m.left == 1 and m.bridge.visible, "ignore active presses")
	m.before_move({})
	t.check(not m.bridge.visible and p.collision_mask == 1, "retract at tick 420")
	m.before_move({"interact":true})
	p.position = m.bridge.position + Vector2(30,10)
	for i in 180: m.before_move({})
	t.check(m.left == 0 and not m.bridge.visible, "blocked appearance")
	p.position.y -= 10
	m.before_move({})
	t.check(m.left == 240 and m.bridge.visible, "allow mere contact")
	app.retry()
	await t.process_frame
	t.check(not app.area.mechanic.bridge.visible and app.area.mechanic.left == 0, "clean retry")
	app.free()
