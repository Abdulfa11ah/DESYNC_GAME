extends RefCounted

func key(code: Key, down := true) -> InputEventKey:
	var evt := InputEventKey.new()
	evt.keycode = code
	evt.pressed = down
	return evt

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	t.root.add_child(app)
	await t.physics_frame
	app._input(key(KEY_F3))
	app._input(key(KEY_BRACKETRIGHT))
	app.refresh()
	t.check(app.debug_panel.visible and app.tuning.speed == 150, "debug tuning")
	app._input(key(KEY_0))
	app._input(key(KEY_F3))
	t.check(app.tuning.speed == 145 and not app.debug_panel.visible, "tuning reset")
	app._input(key(KEY_D))
	app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	t.check(t.paused and app.controls.held.is_empty() and app.menu.visible, "focus loss")
	app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	t.check(t.paused, "no automatic resume")
	app.menu.get_node("Options/Resume").pressed.emit()
	t.check(not t.paused and app.controls.consume().axis == 0, "resume clear")
	for order in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]:
		for n in order:
			var id = RunState.REGIONS[n]
			app.travel(id)
			await t.process_frame
			app.area.player.position = app.area.checkpoint.position
			await t.physics_frame
			await t.physics_frame
			t.check(app.session.checkpoint == &"Retry", "checkpoint %s" % id)
			app.area.player.position = app.area.crystal.position
			await t.physics_frame
			await t.physics_frame
			t.check(app.session.crystals.has(id) and not app.session.award(id), "award once")
			app.area.player.position.y = 280
			await t.physics_frame
			await t.physics_frame
			await t.process_frame
			t.check(not app.area.crystal.visible and app.area.player.position.distance_to(app.area.checkpoint.position)<1, "fall keeps progress")
			app._input(key(KEY_R))
			await t.physics_frame
			await t.process_frame
			t.check(not app.area.crystal.visible and app.area.player.velocity == Vector2.ZERO, "retry keeps progress")
			app.pause(true)
			app.menu.get_node("Options/Camp").pressed.emit()
			await t.process_frame
			t.check(app.session.region == &"camp" and app.session.checkpoint == id, "menu return")
			app.travel(id)
			await t.process_frame
			t.check(app.session.checkpoint == &"Entry" and not app.area.crystal.visible, "revisit")
			app.travel(&"camp")
			await t.process_frame
		t.check("3/3" in app.get_node("Interface/HUD").text, "3/3")
		app.pause(true)
		app.menu.get_node("Options/Restart").pressed.emit()
		app.menu.escape()
		t.check(app.session.crystals.size() == 3 and t.paused,"cancel preserves")
		app.menu.get_node("Options/Restart").pressed.emit()
		app.menu.get_node("Confirm/Restart").pressed.emit()
		await t.process_frame
		t.check(app.session.crystals.is_empty() and not t.paused and app.session.checkpoint == &"Entry", "restart")
	app.free()
