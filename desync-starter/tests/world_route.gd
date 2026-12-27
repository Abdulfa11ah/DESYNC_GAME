extends RefCounted
## Control the current game by keyboard only. All route waits are bounded.
var game
var tree: SceneTree
var tick := 0
var recent: Array[String] = []
var paused: bool:
	get: return tree.paused

func _init(instance: Node) -> void:
	game = instance
	tree = game.get_tree()

func fail(message: String) -> void:
	printerr("FAIL %s / %s @%d pos=%s v=%s flags=%s %s" % [game.session.region, game.session.checkpoint,
		tick, game.area.player.position, game.area.player.velocity, game.session.flags, message])
	printerr("pending=", game.pending, " recent keys=", recent)
	if game.session.region == &"depths": printerr("Choir seed=", game.area.section.boss._rng.seed)
	tree.quit(1)

func wait_travel() -> void:
	for i in 90:
		if not game.pending:
			return
		await wait_ticks(1)
	fail("stalled transition")

func wait_ticks(count: int) -> void:
	for i in count:
		await tree.physics_frame
		tick += 1

func key(code: Key, down: bool) -> void:
	recent.append("%d %s %s" % [tick, OS.get_keycode_string(code), "down" if down else "up"])
	if recent.size() > 12: recent.pop_front()
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code, true)
	await wait_ticks(1)
	key(code, false)
	if game.pending: await wait_travel()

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

func check_world(id: StringName) -> void:
	var slot: Node = game.get_node("WorldSlot")
	if game.area.id != id or game.pending or slot.get_child_count() != 1:
		fail("wrong area or more than one area")
	var bodies: Array = game.find_children("*", "CharacterBody2D", true, false)
	if id == &"depths":
		bodies.erase(game.area.get_node("Layout/Pursuer"))
	if bodies != [game.area.player] or not game.area.player is Runner:
		fail("expected one player")
	if game.find_children("*", "Camera2D", true, false).size() != 1 or tree.root.get_camera_2d() != game.area.camera:
		fail("expected one active camera")
	if game.find_children("HUD", "Label", true, false).size() != 1:
		fail("expected one HUD")
	if game.area.player.config != game.tuning or Engine.time_scale != 1.0:
		fail("movement settings escaped the region")
	for trigger in game.area.get_node("Gates").get_children():
		if trigger.contains(game.area.player.bounds()):
			fail("arrival inside gate")

func hop(x: float, hold: int) -> void:
	var last := 0
	key(KEY_SPACE, true)
	for i in 90:
		var away: float = x - game.area.player.position.x
		var axis := signi(roundi(away / 6.0))
		if axis != last:
			if last != 0: key(KEY_D if last == 1 else KEY_A, false)
			if axis != 0: key(KEY_D if axis == 1 else KEY_A, true)
			last = axis
		if i == hold:
			key(KEY_SPACE, false)
		await wait_ticks(1)
		if i > 3 and game.area.player.grounded:
			break
	if last != 0: key(KEY_D if last == 1 else KEY_A, false)
	key(KEY_SPACE, false)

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

func camp_walk(target: float) -> void:
	var side := 1 if target > game.area.player.position.x else -1
	var code := KEY_D if side == 1 else KEY_A
	var pits: Array = game.area.get_node("Pits").get_children()
	if side < 0: pits.reverse()
	key(code, true)
	for pit in pits:
		var x: float = pit.position.x
		if side * (target - x) <= 0 or side * (x - game.area.player.position.x) <= 0:
			continue
		for i in 240:
			if side * (x - game.area.player.position.x) <= 46: break
			await wait_ticks(1)
		key(KEY_SPACE, true)
		await wait_ticks(32)
		key(KEY_SPACE, false)
		await wait_ticks(8)
		if game.pending or game.area.id != &"camp":
			fail("pit skip")
			return
	for i in 300:
		if side * (target - game.area.player.position.x) <= 5 or game.pending: break
		await wait_ticks(1)
	key(code, false)
	await wait_ticks(8)

func gate(name: String, destination: StringName) -> void:
	if game.area.id == &"camp":
		await camp_walk(game.area.get_node("Pits/" + name).position.x)
		await wait_ticks(15)
	else:
		var target = game.area.get_node("Gates/" + name)
		await walk_to(target.position.x)
		await tap(KEY_E)
	await wait_travel()
	await wait_ticks(3)
	if game.session.region != destination: fail("travel to " + destination)
	check_world(destination)

func back() -> void:
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_travel()
	check_world(&"camp")

func recover_reward() -> void:
	var id: StringName = game.area.id
	if not game.session.waiting(id) or not game.area.crystal.visible:
		fail("missing physical reward")
	await back()
	await gate(id, id)
	if game.session.checkpoint != &"Reward" or not game.area.crystal.visible:
		fail("lost reward on arrival")
	await walk_to(game.area.crystal.position.x)
	if not game.session.has_crystal(id) or not game.area.get_node("Gates/Exit").visible:
		fail("pickup")
	await gate("Exit", &"camp")
