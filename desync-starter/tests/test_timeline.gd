extends RefCounted

var hits: Array[StringName] = []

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
	t.check(not run.award(&"timeline"), "no Timeline reward before disarm")
	_press(app, KEY_F3)
	_press(app, KEY_T)
	await t.process_frame
	var level = app.area
	var eras = level.mechanic
	var player: Runner = level.player
	t.check(level.id == &"timeline" and eras.era == 1, "Timeline starts in Present")
	t.check(not level.get_node("Gates/Exit").visible and eras.door.visible, "locked end and tower")
	t.check(eras.wall.visible and eras.bridge.visible and not eras.tree.visible, "initial crane")
	for id in ["Entry", "NearSide", "FarSide", "Crossed", "TowerStart", "Summit"]:
		var pos: Vector2 = level.get_node("Spawns/" + id).position
		var body := Rect2(pos.x - 6, pos.y - 24, 12, 24)
		for gate in level.get_node("Gates").get_children():
			t.check(not gate.contains(body), "Timeline checkpoint clear of " + gate.name)
	eras.before_move({"ability":true})
	eras.before_move({"ability":true})
	t.check(eras.era == 2 and not eras.tree.visible, "debounce and no early tree")
	player.position = Vector2(696, 192)
	player.force_update_transform()
	t.check(not eras.can_switch_to(0), "reject arrival inside barrier")
	player.position = Vector2(220, 192)
	player.force_update_transform()
	eras._switch(0)
	eras._interact()
	eras._interact()
	t.check(run.has_flag(&"timeline.seed") and eras.past_barrier.visible, "plant once")
	player.position = Vector2(316, 160)
	player.force_update_transform()
	eras._switch(1)
	eras._switch(2)
	t.check(eras.era == 1 and not eras.tree.visible, "future overlap rejected")
	player.position = Vector2(624, 192)
	player.force_update_transform()
	eras._switch(0)
	eras._interact()
	eras._interact()
	t.check(not eras.power and eras.lever_used and not eras.bridge.visible, "first lever idempotent")
	eras._switch(1)
	t.check(not eras.wall.visible and not eras.bridge.visible, "crane off in Present")
	app.queue_area(&"timeline", &"NearSide")
	await t.process_frame
	t.check(app.area.mechanic.power and app.area.mechanic.seeded, "near retry restores crane")
	app.queue_area(&"timeline", &"FarSide")
	await t.process_frame
	t.check(not app.area.mechanic.power and app.area.mechanic.lever_used, "far retry keeps crane off")
	run.set_flag(&"timeline.crossed")
	app.travel(&"timeline")
	await t.process_frame
	eras = app.area.mechanic
	for era in [0, 1, 2]:
		eras._switch(era)
		t.check(eras.bridge.visible and not eras.wall.visible and not eras.past_barrier.visible, "persistent bridge")
	eras._switch(1)
	player = app.area.player
	player.position = Vector2(1544, 248)
	player.grounded = true
	eras._use_section()
	t.check(not eras._moving(), "no lift power before door")
	eras._open_door()
	eras.lift.position.y = 216
	eras.lift.force_update_transform()
	eras._move_lift()
	t.check(eras.lift.position.y == 216, "lift waits above player")
	player.position = Vector2(1600, 248)
	eras._move_lift()
	t.check(eras.lift.position.y == 217, "lift resumes after clearance")
	app.return_to_camp()
	await t.process_frame
	t.check(app.session.checkpoint == &"timeline" and app.area.player.collision_mask == 1, "Camp return resets mask")
	_press(app, KEY_F3)
	_press(app, KEY_G)
	await t.process_frame
	t.check(app.session != run and app.session.checkpoint == &"Summit" and app.area.mechanic.summit, "isolated Guardian preview")
	var boss = app.area.mechanic.guardian
	boss.identified = true
	boss.use_feed(1)
	app.retry()
	await t.process_frame
	boss = app.area.mechanic.guardian
	t.check(not boss.cut and not boss.identified and boss.armor == 6 and app.area.mechanic.door_open, "retry resets fight only")
	app.pause(true)
	var timer: int = boss.left
	await t.physics_frame
	await t.physics_frame
	t.check(timer == boss.left, "paused Guardian")
	app.pause(false)
	_press(app, KEY_F3)
	_press(app, KEY_G)
	await t.process_frame
	t.check(app.session == run and app.area.id == &"camp" and not run.has_flag(&"timeline.summit"), "exit preview")
	run.set_flag(&"timeline.guardian")
	t.check(run.award(&"timeline") and not run.award(&"timeline"), "one bonus reward")
	run.award(&"forest")
	run.award(&"dunes")
	t.check(not run.can_enter_core(), "bonus cannot substitute for a key")
	run.award(&"mirror")
	app.refresh()
	t.check(run.can_enter_core() and "3/3" in app.get_node("Interface/HUD").text, "three keys plus bonus")
	app.free()
	_test_guardian(t)

func _test_guardian(t) -> void:
	var arena = preload("res://regions/timeline/b/section_b.tscn").instantiate()
	t.root.add_child(arena)
	var boss = arena.get_node("Guardian")
	boss.player_struck.connect(func(pattern): hits.append(pattern))
	var body := Rect2(894, 224, 12, 24)
	boss.engaged = true
	boss.use_feed(1)
	t.check(not boss.cut and boss.fraction() == 1.0, "no feed before identification")
	for attack in [&"lunge", &"hammer", &"shockwave", &"debris"]:
		boss.set_era(2 if attack in [&"hammer", &"debris"] else 1)
		boss.cut = attack in [&"shockwave", &"debris"]
		boss.turn = int(boss.cut)
		boss.x = 900
		boss._begin(body)
		t.check(boss.pattern == attack and not boss._warnings().is_empty(), "warning " + attack)
		boss._advance(body)
		boss.show_state(body)
		t.check(boss.zones[0].visible, "active zone " + attack)
		hits.clear()
		for i in boss._ticks().y:
			boss.tick(body)
		t.check(hits == [attack] and not boss.opening, "single hit " + attack)
		boss.turn = int(boss.cut)
		boss._begin(body)
		boss._advance(body)
		boss.set_era(0)
		boss.tick(body)
		t.check(not boss.zones[0].visible and hits.size() == 1 and not boss.opening, "cancel " + attack)
	boss.set_era(2)
	boss.cut = true
	boss.turn = 1
	boss._begin(body)
	boss._advance(body)
	var safe := Rect2(688 + boss.safe_lane * 116 + 50, 224, 12, 24)
	hits.clear()
	for i in boss.debris_ticks.y:
		boss.tick(safe)
	t.check(hits.is_empty() and boss.opening, "debris safe lane")
	arena.free()
