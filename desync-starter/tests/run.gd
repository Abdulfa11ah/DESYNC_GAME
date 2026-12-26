extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", description)

func run() -> void:
	check(Engine.physics_ticks_per_second == 60, "60 Hz")
	var expected := [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT, KEY_SPACE, KEY_SHIFT, KEY_E, KEY_Q, KEY_R, KEY_F, KEY_J, KEY_K, KEY_ESCAPE, KEY_F3]
	var actual := []
	for action in GameInput.ACTIONS + [&"pause", &"debug_toggle"]:
		for event in InputMap.action_get_events(action):
			actual.append(event.keycode)
	check(actual == expected, "InputMap %s expected %s" % [actual, expected])
	preload("res://tests/test_scenes.gd").new().test(self)
	var app := preload("res://app/main.tscn").instantiate()
	root.add_child(app)
	await physics_frame
	for id in RunState.REGIONS:
		app.travel(id)
		await process_frame
		check(app.area.id == id and app.area.get_node("Terrain/Tiles").get_used_cells().size() > 0, "enter " + id)
		app.travel(&"camp")
		await process_frame
		check(app.area.id == &"camp" and app.session.checkpoint == id, "return to " + id)
		check(not app.area.get_node("Gates").get_node(NodePath(id)).contains(app.area.player.bounds()), "outside gate")
	app.free()
	for asset in ["flower_woods_tileset","cave_desert_tileset","campfire_frames","crystal_frames"]:
		check(load("res://visuals/" + asset + ".tres") != null, asset)
	var view := preload("res://player/player_view.tscn").instantiate()
	root.add_child(view)
	for pose in [&"run", &"idle", &"jump", &"double_jump", &"fall", &"wall_slide", &"dash"]:
		for i in 60: view.advance(-1, pose, 1.0/60)
		check(view.sprite.animation == (&"run" if pose == &"dash" else pose) and view.sprite.flip_h, pose)
	view.free()
	if "--sweep" in OS.get_cmdline_user_args():
		await preload("res://tests/test_crossing.gd").new().test(self)
	await preload("res://tests/test_delay.gd").new().test(self)
	await preload("res://tests/test_replay.gd").new().test(self)
	await preload("res://tests/test_reality.gd").new().test(self)
	await preload("res://tests/test_progress.gd").new().test(self)
	await preload("res://tests/core/test_host.gd").new().test(self)
	await preload("res://tests/test_timeline.gd").new().test(self)
	await preload("res://tests/test_depths.gd").new().test(self)
	await preload("res://tests/test_movement.gd").new().test(self)
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))
