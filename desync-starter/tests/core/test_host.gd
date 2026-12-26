extends RefCounted

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	t.root.add_child(app)
	await t.physics_frame
	var run: RunState = app.session
	for i in 3:
		app.area.use_gate(&"core")
		app.travel(&"core")
		app.queue_area(&"core", &"after_door")
		t.check(not app.pending and app.area.id == &"camp", "locked at %d crystals" % i)
		var id: StringName = RunState.REGIONS[i]
		t.check(run.award(id) and not run.award(id), "distinct reward %s" % id)
	t.check(not run.award(&"clockwork") and run.can_enter_core(), "only starter keys")
	app.travel(&"core")
	app.travel(&"mirror")
	await t.process_frame
	t.check(app.area.id == &"core" and run.checkpoint == &"from_camp", "one outstanding route")
	t.check(not app.begin_rescue_return(), "no rescue in section A")
	var core = app.area.mechanic
	core.used_stones = false
	app.area.player.position = Vector2(245, 200)
	app.area.player.grounded = true
	core.after_move()
	t.check(not core.crossed and not core.mounted, "no stone bypass")
	run.set_flag(&"core.crossing")
	app.return_to_camp()
	await t.process_frame
	app.travel(&"core")
	await t.process_frame
	t.check(run.checkpoint == &"mid" and app.area.mechanic.crossed, "crossing retained")
	run.set_flag(&"core.pin")
	app.return_to_camp()
	await t.process_frame
	app.travel(&"core")
	await t.process_frame
	t.check(run.checkpoint == &"pre_door" and not app.area.section.opened, "pin retained")
	run.set_flag(&"core.door")
	app.return_to_camp()
	await t.process_frame
	app.travel(&"core")
	await t.process_frame
	t.check(app.area.section.opened and run.checkpoint == &"after_door", "door retained")
	t.check(app.area.get_node("MountB").get_child_count() == 1, "one section B")
	var rescue = app.area.section.rescue
	rescue.start()
	rescue.found = true
	rescue.pending = true
	rescue.others_clear = true
	rescue.evacuee_crossed(&"sister")
	t.check(not app.begin_rescue_return(), "host rejects missing survivor")
	rescue.evacuee_crossed(&"injured_villager")
	rescue.others_clear = false
	t.check(not app.begin_rescue_return(), "host rejects incomplete evacuation")
	rescue.others_clear = true
	rescue.pending = false
	t.check(rescue.request_return() and not rescue.request_return(), "return accepted once")
	t.check(run.rescue_pending and not run.rescue_arrived and not run.game_complete, "arrival is separate")
	app.restart()
	await t.process_frame
	t.check(app.session == run and run.rescue_arrived and run.checkpoint == &"from_core", "arrival acknowledged")
	app.travel(&"core")
	t.check(not app.pending and not run.game_complete, "cannot re-enter before closing")
	app.area.use_gate(&"core")
	app.area.use_gate(&"core")
	t.check(not app.pending and run.game_complete and not run.rescue_pending, "seal once")
	app.free()
