extends "playthrough.gd"
## Exercise the actual Camp route with key events, independent of debug travel.

var failed := false

func fail(message: String) -> void:
	failed = true
	super.fail(message)

func check_world(id: StringName) -> void:
	var slot: Node = game.get_node("WorldSlot")
	if game.area.id != id or game.pending or slot.get_child_count() != 1:
		fail("wrong area or more than one area")
	var bodies: Array = game.find_children("*", "CharacterBody2D", true, false)
	if id == &"depths":
		bodies.erase(game.area.get_node("Layout/Pursuer"))
	if bodies != [game.area.player] or not game.area.player is Runner:
		fail("expected one player")
	if game.find_children("*", "Camera2D", true, false).size() != 1 or root.get_camera_2d() != game.area.camera:
		fail("expected one active camera")
	if game.find_children("HUD", "Label", true, false).size() != 1:
		fail("expected one HUD")
	if game.area.player.config != game.tuning or Engine.time_scale != 1.0:
		fail("movement settings escaped the region")
	for trigger in game.area.get_node("Gates").get_children():
		if trigger.contains(game.area.player.bounds()):
			fail("arrival inside gate")

func play() -> void:
	game = preload("res://app/main.tscn").instantiate()
	root.add_child(game)
	await wait_ticks(4)
	await gate("clockwork", &"clockwork")
	check_world(&"clockwork")
	# Assert the scene overrides that can disappear during binary conversion.
	for field in ["Fast", "Freeze", "Slow", "Double"]:
		var expected := {"Fast": Vector2(80,86), "Freeze": Vector2(80,30)}.get(field, Vector2(90,40)) as Vector2
		if game.area.get_node("Fields/" + field + "/Shape").shape.size != expected:
			fail("wrong clock field bounds " + field)
	for gear in game.area.get_node("Clock/Gears").get_children():
		for tooth in gear.teeth:
			if tooth.bounds().size != Vector2(32,8) or tooth.get_node("Platform").region_rect.size != Vector2(32,8):
				fail("lost tooth override")
	await tap(KEY_E)
	await wait_ticks(50)
	var lift: Node = game.area.get_node("Movers/Lift")
	var shuttle: Node = game.area.get_node("Movers/Shuttle")
	if lift.rate != 0 or lift.position == lift.start or shuttle.distance <= 0:
		fail("freeze is not local")
	var at: Vector2 = shuttle.position
	var fast: Node = game.area.get_node("Clock/Gears/Fast")
	var angle: float = fast.angle
	await tap(KEY_ESCAPE)
	await wait_ticks(10)
	if not paused or shuttle.position != at or fast.angle != angle:
		fail("paused shuttle moved")
	await tap(KEY_ESCAPE)
	await tap(KEY_E)
	await wait_ticks(5)
	if lift.rate != 4 or shuttle.position == at:
		fail("failed to resume")
	await tap(KEY_R)
	await wait_ticks(4)
	check_world(&"clockwork")
	if game.area.get_node("Fields/Freeze").enabled:
		fail("stale freeze on retry")
	await gate("Back", &"camp")
	check_world(&"camp")
	if game.session.checkpoint != &"clockwork" or game.session.crystals.size():
		fail("bad Camp return or stray award")
	await gate("clockwork", &"clockwork")
	await reach_clock()
	var old_id: int = game.area.get_instance_id()
	key(KEY_D, true)
	for i in 300:
		await wait_ticks(1)
		if game.area.get_instance_id() != old_id:
			break
	key(KEY_D, false)
	if game.area.get_instance_id() == old_id or game.session.checkpoint != &"Retry":
		fail("expected a fall and checkpoint respawn")
	if game.area.player.position.distance_to(Vector2(582, 170)) > 1 or game.area.get_node("Clock").held != 2:
		fail("bad respawn or stale held gear")
	check_world(&"clockwork")
	await tap(KEY_R)
	await wait_ticks(1)
	await cross_gears()
	await tap(KEY_E)
	if not game.session.has_flag(&"clockwork.gears") or game.session.crystals.size():
		fail("missing repair or stray crystal")
	await gate("Exit", &"camp")
	check_world(&"camp")
	# Solve all three original maps without restarting the repaired run.
	await collect_regions()
	check_world(&"camp")
	await gate("clockwork", &"clockwork")
	if game.session.crystals.size() != 3 or "3/3" not in game.get_node("Interface/HUD").text:
		fail("Clockwork changed starter crystal progress")
	if not game.area.get_node("Clock").repaired or not game.area.get_node("Gates/Exit").visible:
		fail("repair lost on revisit")
	await tap(KEY_R)
	await wait_ticks(4)
	if not game.area.get_node("Clock").repaired:
		fail("repair lost on retry")
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_ticks(7)
	check_world(&"camp")
	await rescue_route()
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_ticks(3)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_ticks(7)
	check_world(&"camp")
	if game.session.game_complete or game.session.rescue_pending or not game.session.crystals.is_empty() or not game.session.flags.is_empty() or game.session.checkpoint != &"Entry" or paused:
		fail("restart did not clear Clockwork progress")
	if failed:
		return
	print("WORLD PASS   ticks=", tick)
	quit()

func reach_clock() -> void:
	await tap(KEY_E)
	key(KEY_D, true)
	await jump_at(130)
	await jump_at(265)
	await jump_at(455, 509)
	await right_to(576)
	key(KEY_D, false)
	await wait_ticks(35)
	if game.session.checkpoint != &"Retry" or not game.area.get_node("Clock").on_hub():
		fail("did not land at clock checkpoint")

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

func cross_gears() -> void:
	var clock: Node = game.area.get_node("Clock")
	for i in 3:
		var hub: float = clock.get_node("Gears").get_child(i).global_position.x
		await tap(KEY_D)
		for wait in 600:
			if clock.is_aligned(i):
				break
			await wait_ticks(1)
		await tap(KEY_Q)
		if clock.held != i:
			fail("freeze missed gear %d" % i)
		# Same holds and delays as the successful search in the gear fixture.
		await wait_ticks([0, 30, 280][i])
		await hop(hub - 48, [3, 14, 30][i])
		await hop(hub, 3)
		if not clock.on_hub() or absf(game.area.player.position.x - hub) >= 14:
			fail("missed hub %d" % i)
	await tap(KEY_D)
	await hop(982, 3)
	await hop(1008, 3)
	if game.area.get_node("Gates/Exit").visible or game.session.has_flag(&"clockwork.gears"):
		fail("exit unlocked before repair")
	await tap(KEY_E)
	if not clock.repaired:
		fail("master lever")

func rescue_route() -> void:
	await gate("core", &"core")
	check_world(&"core")
	await gate("Back", &"camp")
	check_world(&"camp")
	await gate("core", &"core")
	print("CORE entry ",tick)
	await tap(KEY_E)
	await tap(KEY_Q)
	if not game.area.core.future or not game.area.core.stones.visible:
		fail("future stones")
	for x in [115, 175, 235]:
		await hop(x, 14)
	if not game.session.has_flag(&"core.crossing") or game.session.checkpoint != &"mid":
		fail("missing mid checkpoint")
	await tap(KEY_R)
	await wait_ticks(5)
	if game.area.core.future or absf(game.area.player.position.x - 245) > 1:
		fail("mid respawn")
	await tap(KEY_E)
	for i in 600:
		if game.area.core.marker_left:
			break
		await wait_ticks(1)
	await tap(KEY_E)
	if not game.area.core.armed:
		fail("missed pin alignment")
	print("CORE pin ",tick)
	key(KEY_D, true)
	await right_to(268)
	key(KEY_D, false)
	await hop(355, 30)
	key(KEY_D, true)
	await right_to(372)
	key(KEY_D, false)
	await hop(455, 30)
	if not game.session.has_flag(&"core.pin") or game.session.checkpoint != &"pre_door":
		fail("pin not solved")
	print("CORE pre_door ",tick)
	await walk_to(510)
	await tap(KEY_Q)
	await tap(KEY_E)
	await walk_to(570)
	await tap(KEY_E)
	if not game.area.section.pin_removed or game.area.section.opened:
		fail("pin removal")
	await tap(KEY_Q)
	if not game.session.has_flag(&"core.door") or game.session.checkpoint != &"after_door":
		fail("door did not open")
	print("CORE door ",tick)
	await tap(KEY_R)
	await wait_ticks(6)
	if not game.area.section.opened or absf(game.area.player.position.x - 665) > 1:
		fail("door restore")
	await walk_to(770)
	await tap(KEY_E)
	await wait_ticks(20)
	await tap(KEY_E)
	if game.area.knocks != {-1: 2, 1: 3}:
		fail("knock clues")
	await walk_to(680)
	await tap(KEY_E)
	if game.area.section.rescue.found:
		fail("wrong side")
	await walk_to(870)
	await tap(KEY_E)
	if not game.area.section.rescue.found:
		fail("missing survivors")
	print("CORE rescued ",tick)
	key(KEY_LEFT, true)
	for i in 180:
		if game.session.region == &"camp":
			break
		await wait_ticks(1)
	key(KEY_LEFT, false)
	await wait_ticks(6)
	check_world(&"camp")
	if not game.session.rescue_pending or not game.session.rescue_arrived or game.session.game_complete:
		fail("rescue handoff")
	await gate("core", &"camp")
	await tap(KEY_E)
	await wait_ticks(5)
	if not game.session.game_complete or game.session.rescue_pending or game.session.region != &"camp":
		fail("portal closure")
	print("CORE closed ",tick)
