extends RefCounted

func key(code: Key, down := true) -> InputEventKey:
	var evt := InputEventKey.new()
	evt.keycode = code
	evt.pressed = down
	return evt

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	app.fade_seconds = 0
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
	app.free()
	_orders(t, [], RunState.REGIONS.duplicate())

func _orders(t, order: Array, rest: Array) -> void:
	if not rest.is_empty():
		for id in rest:
			var next := rest.duplicate()
			next.erase(id)
			_orders(t, order + [id], next)
		return
	var run := RunState.new()
	t.check(not run.award(&"invalid") and not run.mark_boss_defeated(&"invalid"), "unknown world")
	for id in order:
		t.check(not run.award(id) and run.mark_boss_defeated(id), "must defeat boss first")
		t.check(run.waiting(id) and run.arrival(id) == &"Reward" and not run.can_finish(), "waiting pickup still locks gate")
		t.check(run.award(id) and not run.award(id) and not run.waiting(id), "one pickup")
	t.check(run.can_finish(), "all four crystals")
	run.game_complete = true
	t.check(not run.can_finish(), "one finale")
