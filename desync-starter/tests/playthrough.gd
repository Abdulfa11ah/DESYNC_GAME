extends SceneTree
# This suite may read game state, but can only affect the game via keyboard events.
var game
var tick := 0
var order := [&"forest", &"dunes", &"mirror"]

func _initialize() -> void:
	play.call_deferred()

func fail(message: String) -> void:
	printerr("FAIL tick %d %s %s %s: %s" % [tick, game.session.region, game.area.player.position, game.area.player.velocity, message])
	quit(1)

func wait_ticks(count: int) -> void:
	for i in count:
		await physics_frame
		tick += 1

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code, true)
	await wait_ticks(1)
	key(code, false)

func right_to(x: float) -> void:
	for i in 300:
		if game.area.player.position.x >= x:
			return
		await wait_ticks(1)
	fail("failed to reach %d" % x)

func walk_to(x: float) -> void:
	var dir: int = 1 if x > game.area.player.position.x else -1
	var code := KEY_D if dir > 0 else KEY_LEFT
	key(code, true)
	for i in 300:
		if dir * (x-game.area.player.position.x) <= 5:
			break
		await wait_ticks(1)
	key(code, false)
	await wait_ticks(7)
	if absf(x-game.area.player.position.x) > 8:
		fail("could not stop at %d" % x)

func gate(name: String, destination: StringName) -> void:
	var target = game.area.get_node("Gates/" + name)
	await walk_to(target.position.x)
	await tap(KEY_E)
	await wait_ticks(5)
	if game.session.region != destination:
		fail("gate to " + destination)

func jump_at(x: int, double_x := 0) -> void:
	await right_to(x)
	key(KEY_SPACE, true)
	if double_x:
		await right_to(double_x - 4)
		key(KEY_SPACE, false)
		await wait_ticks(1)
		key(KEY_SPACE, true)
	await wait_ticks(22)
	key(KEY_SPACE, false)

func play() -> void:
	game = preload("res://app/main.tscn").instantiate()
	root.add_child(game)
	if "--reverse" in OS.get_cmdline_user_args():
		order.reverse()
	await wait_ticks(4)
	# Dash from rest on the Camp sprint lane.
	await tap(KEY_SHIFT)
	await wait_ticks(6)
	if absf(game.area.player.position.x - 137) > 0.1:
		fail("Camp dash")
	await tap(KEY_R)
	await wait_ticks(4)
	await collect_regions()
	print("PLAYTHROUGH PASS   ticks=", tick)
	quit()

func collect_regions() -> void:
	for id in order:
		await gate(id, id)
		key(KEY_RIGHT, true)
		if id == &"forest":
			await jump_at(212)
			await jump_at(420)
			await right_to(700)
			key(KEY_RIGHT, false)
			await walk_to(720)
			await tap(KEY_E)
			await wait_ticks(110)
			await tap(KEY_ESCAPE)
			var remain = game.area.mechanic.left
			await wait_ticks(20)
			if game.area.mechanic.left != remain or not paused:
				fail("paused delay advanced")
			await tap(KEY_ESCAPE)
			await wait_ticks(76)
			key(KEY_RIGHT, true)
		elif id == &"dunes":
			await jump_at(210,273)
			await right_to(490)
			key(KEY_RIGHT, false)
			await walk_to(512)
			await wait_ticks(362)
			await tap(KEY_Q)
			key(KEY_RIGHT, true)
		else:
			# First fall, then R, then solve without touching any test-only state.
			await wait_ticks(105)
			key(KEY_RIGHT, false)
			if game.area.player.position.x > 150:
				fail("initial fall did not respawn")
			await tap(KEY_R)
			await wait_ticks(4)
			key(KEY_RIGHT, true)
			await jump_at(195)
			await jump_at(391,450)
			await right_to(789)
			key(KEY_SPACE, true)
			await right_to(842)
			if game.area.player.grounded:
				fail("expected airborne switch")
			await tap(KEY_Q)
			key(KEY_SPACE, false)
			await wait_ticks(2)
			key(KEY_SPACE, true)
			await wait_ticks(24)
			key(KEY_SPACE, false)
		await right_to(game.area.get_node("Gates/Exit").position.x - 34)
		key(KEY_RIGHT, false)
		if not game.session.crystals.has(id) or game.session.checkpoint != &"Retry":
			fail("missing crystal or checkpoint")
		await gate("Exit", &"camp")
		print("INPUT ", id, " desktop FPS=", Engine.get_frames_per_second() if DisplayServer.get_name() != "headless" else "n/a", " tick=", tick, " count=", game.session.crystals.size(), " return=", game.area.player.position)
	if "3/3" not in game.get_node("Interface/HUD").text:
		fail("missing 3/3")
