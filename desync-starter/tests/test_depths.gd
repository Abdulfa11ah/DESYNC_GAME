extends RefCounted

const DT := 1.0 / 60
var echoes: Array = []

func _press(app, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	app._input(event)
	event.pressed = false
	app._input(event)

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	t.root.add_child(app)
	await t.physics_frame
	var run: RunState = app.session
	t.check(not run.award(&"sound") and not run.award(&"depths"), "no early award")
	_press(app, KEY_F3)
	_press(app, KEY_B)
	await t.process_frame
	await t.physics_frame
	var level = app.area
	t.check(level.id == &"depths" and level.section._bound, "bound both sections")
	t.check(not level.section.door._open and not level.get_node("Gates/Exit").visible, "locked Depths")
	for spawn in level.get_node("Spawns").get_children():
		var body := Rect2(spawn.position - Vector2(6, 24), Vector2(12, 24))
		for gate in level.get_node("Gates").get_children():
			t.check(not gate.contains(body), "Depths checkpoint clear of " + gate.name)
	level.pulse.responded.connect(func(target, cue, order): echoes.append([target.name, cue, order]))
	_press(app, KEY_F)
	await t.physics_frame
	t.check(not level.pulse.try_pulse(), "no pulse stacking")
	app.pause(true)
	var left: float = level.pulse.cooldown_left
	for i in 25:
		await t.physics_frame
	t.check(level.pulse.cooldown_left == left and echoes.is_empty(), "paused echo")
	app.pause(false)
	for i in 20:
		await t.physics_frame
	t.check(echoes.is_empty(), "no immediate echo")
	for i in 29:
		await t.physics_frame
	t.check(echoes == [[&"StartLedge", &"depths.echo.near", 1], [&"StoneA", &"depths.echo.far", 2],
			[&"FragileB", &"depths.echo.fragile", 3], [&"LedgeC", &"depths.echo.far", 4]], "pulse order and distance")
	var fragile = level.get_node("Layout/Surfaces/FragileB")
	t.check(fragile.art.visible and fragile._state == fragile.State.SOLID, "pulse never breaks stones")
	for i in 121:
		await t.physics_frame
	t.check(not fragile.art.visible and not fragile._shape.disabled, "solid in the dark")
	level.player.position = Vector2(816, 208)
	await t.physics_frame
	await t.physics_frame
	t.check(fragile._state == fragile.State.WARNING, "real landing starts warning")
	for i in 42:
		await t.physics_frame
	t.check(fragile._shape.disabled and not fragile.art.visible, "fragile drops")
	# Hold the runner inside the old stone for the entire restoration delay.
	app.set_physics_process(false)
	level.player.position = Vector2(816, 220)
	for i in 180:
		fragile.tick(DT)
	t.check(fragile._shape.disabled, "no materializing through player")
	level.player.position = Vector2(976, 208)
	fragile.tick(DT)
	t.check(not fragile._shape.disabled, "restores when clear")
	app.set_physics_process(true)
	level.player.position = Vector2(1340, 208)
	for i in 50:
		await t.physics_frame
	var pursuer = level.pursuer
	var past: float = pursuer.position.x
	t.check(past > 804 and is_equal_approx(pursuer._image.global_position.x, 1188), "pursuer delay")
	for i in 60:
		await t.physics_frame
	t.check(is_equal_approx(pursuer._image.position.x, 384 + past), "one second history")
	level.player.position = Vector2(1128, 208)
	_press(app, KEY_E)
	await t.physics_frame
	t.check(not pursuer.is_chasing() and is_equal_approx(pursuer._image.position.x, 1188), "reset reseeds history")
	app.pause(true)
	app.menu.get_node("Options/Camp").pressed.emit()
	await t.process_frame
	t.check(run.checkpoint == &"depths" and not run.has_flag(&"depths.lure"), "early pause retreat")
	_press(app, KEY_F3)
	_press(app, KEY_C)
	await t.process_frame
	level = app.area
	t.check(app.session != run and app.session.checkpoint == &"depths_arena", "isolated Choir preview")
	var boss = level.section.boss
	level.player.position = Vector2(2580, 208)
	await t.physics_frame
	await t.physics_frame
	t.check(boss.is_fighting() and not level.section.arena_gate._open, "boss gate closes")
	_press(app, KEY_F)
	for i in 25:
		await t.physics_frame
	t.check(boss._ripple_left > 0 and boss._exposed == -1, "early pulse reveals only")
	boss._images.append({"rect": Rect2(650,-50,70,50), "speed": 0.0, "delay": 0.0, "life": 0.25})
	await t.physics_frame
	t.check(app.area == level and not app.pending, "late images harmless")
	boss._enter(boss.Step.RECOVERY, 2.5)
	boss._shuffle_origins()
	boss._expose()
	var bell = boss._bells[boss._exposed]
	t.check(not boss._bells[1].take_hit(1, level.player), "sealed bell rejects hit")
	var copy_x: float = boss.slot_x[(boss._slot + 1) % 3]
	var false_target: Vector2 = level.section.to_global(Vector2(copy_x, 0) + bell.position)
	t.check(not boss._combat._strike(false_target, Vector2(24, 24), level.player), "no hit on copy")
	t.check(bell.take_hit(1, level.player) and not bell.take_hit(1, level.player) and boss._intact_count() == 2, "one per opening")
	app.retry()
	await t.process_frame
	t.check(app.area.section.boss._intact_count() == 3 and app.area.section.arena_gate._open, "boss resets on retry")
	t.check(app.area.section.boss._images.is_empty() and app.area.camera.zoom == Vector2.ONE, "camera and hazards reset")
	_press(app, KEY_F3)
	_press(app, KEY_C)
	await t.process_frame
	t.check(app.session == run and not run.has_flag(&"depths.bells"), "preview leaves run intact")
	run.set_flag(&"timeline.guardian")
	run.set_flag(&"depths.choir")
	t.check(run.award(&"timeline") and run.award(&"sound") and not run.award(&"sound"), "two unique bonuses")
	run.award(&"forest")
	app.refresh()
	t.check(not run.can_enter_core() and "1/3" in app.get_node("Interface/HUD").text, "bonuses are not Core keys")
	run.award(&"mirror")
	run.award(&"dunes")
	app.refresh()
	t.check(run.can_enter_core() and "3/3" in app.get_node("Interface/HUD").text, "five crystals total")
	app.free()
