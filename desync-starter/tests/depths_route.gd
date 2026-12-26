extends "world_route.gd"
## Uses normal keyboard events. No warps, debug controls or writes to game state.

func require(ok: bool, message: String) -> void:
	if not ok:
		fail(message + " " + str(game.session.checkpoint) + " " + game.area.status())

func play() -> void:
	game = preload("res://app/main.tscn").instantiate()
	root.add_child(game)
	await wait_ticks(4)
	await gate("depths", &"depths")
	check_world(&"depths")
	await gate("Back", &"camp")
	check_world(&"camp")
	require(game.session.checkpoint == &"depths", "Camp return")
	await gate("depths", &"depths")
	await drain()
	await crossing()
	await chase()
	await bells()
	await fight()
	await gate("Exit", &"camp")
	check_world(&"camp")
	require(not game.session.can_enter_core() and game.session.has_crystal(&"sound"), "sound bonus")
	require("0/3" in game.get_node("Interface/HUD").text, "Core progress")
	await gate("depths", &"depths")
	require(game.area.section._won and game.area.get_node("Gates/Exit").visible, "peaceful revisit")
	require(game.session.crystals.size() == 1, "only one crystal")
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_ticks(3)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait_ticks(7)
	check_world(&"camp")
	require(game.session.flags.is_empty() and game.session.crystals.is_empty(), "new run")
	if not failed:
		print("DEPTHS PASS   ticks=", tick)
		quit()

func drain() -> void:
	require(not game.area.get_node("Gates/Drain").visible, "locked drain")
	await walk_to(224)
	await tap(KEY_E)
	await gate("Drain", &"clockwork")
	check_world(&"clockwork")
	require(game.session.checkpoint == &"from_depths" and game.area.get_node("Gates/Drain").visible, "Clockwork drain")
	key(KEY_D, true)
	await jump_at(125)
	key(KEY_D, false)
	await wait_ticks(20)
	await gate("Drain", &"depths")
	check_world(&"depths")
	require(game.session.checkpoint == &"from_clockwork", "Depths drain")
	await gate("Back", &"camp")
	await gate("depths", &"depths")
	print("DEPTHS path ", tick)

func crossing() -> void:
	key(KEY_D, true)
	await right_to(591)
	key(KEY_D, false)
	await wait_ticks(42)
	require(game.area.player.position.distance_to(Vector2(444, 208)) < 1, "pit return")
	await walk_to(562)
	await tap(KEY_F)
	await wait_ticks(49)
	require(game.area.get_node("Layout/Surfaces/StoneA/Tiles").visible, "reveal")
	await hop(650, 32)
	await walk_to(705)
	await hop(786, 32)
	require(game.area.get_node("Layout/Surfaces/FragileB")._state == 1, "fragile warning")
	await walk_to(852)
	await hop(938, 32)
	await walk_to(976)
	require(game.session.checkpoint == &"section_2", "first checkpoint")
	print("DEPTHS chase ", tick)

func chase() -> void:
	await walk_to(1340)
	await wait_ticks(165)
	require(game.area.player.position.distance_to(Vector2(976,208)) < 1, "caught by real body")
	await walk_to(1584)
	await wait_ticks(140)
	require(game.session.has_flag(&"depths.lure") and not game.area.tile._is_present(), "lure")
	await wait_ticks(245)
	require(game.area.tile._is_present(), "tile restored")
	await walk_to(1778)
	await tap(KEY_R)
	await wait_ticks(4)
	check_world(&"depths")
	require(game.session.checkpoint == &"section_3_door" and game.area.get_node("Layout/RouteGate")._open, "lure saved")
	print("DEPTHS bells ", tick)

func bells() -> void:
	await walk_to(1978)
	await tap(KEY_E)
	await wait_ticks(28)
	require("Bell 3" in game.area.section._device.text, "truth token")
	await tap(KEY_E)
	await wait_ticks(240)
	await walk_to(2338)
	await tap(KEY_E)
	await walk_to(2268)
	for i in 4:
		await tap(KEY_E)
	await walk_to(2338)
	await tap(KEY_E)
	require(game.area.section._offer_replay and not game.area.section.door._open, "wrong answer")
	await tap(KEY_E)
	await wait_ticks(266)
	await tap(KEY_E)
	for x in [2198, 2058, 2268, 2128, 2338]:
		await walk_to(x)
		await tap(KEY_E)
	require(game.session.has_flag(&"depths.bells") and game.area.section.door._open, "solve bells")
	await tap(KEY_R)
	await wait_ticks(4)
	require(game.session.checkpoint == &"depths_arena", "arena marker")
	print("DEPTHS arena ", tick)

func until_step(step: int, limit := 320) -> void:
	for i in limit:
		if game.area.section.boss._step == step:
			return
		await wait_ticks(1)
	fail("Choir phase " + str(step) + " " + game.area.status())

func avoid_strike() -> void:
	var boss = game.area.section.boss
	await until_step(boss.Step.WARNING)
	var x: float = game.area.player.position.x
	await walk_to(x + (85 if x < 2836 else -85))
	await until_step(boss.Step.ACTIVE)
	while boss._step == boss.Step.ACTIVE:
		await wait_ticks(1)

func break_bell() -> void:
	var boss = game.area.section.boss
	var hp: int = boss._intact_count()
	await until_step(boss.Step.RECOVERY)
	await tap(KEY_F)
	await until_step(boss.Step.OPENING)
	var bell: Node2D = boss._bells[boss._exposed]
	var x := bell.global_position.x
	var side := 1 if x > game.area.player.position.x else -1
	var face := KEY_D if side > 0 else KEY_A
	if hp == 2:
		await walk_to(x - side * 32)
		await tap(face)
		await tap(KEY_J)
	else:
		if absf(x - game.area.player.position.x) > 385:
			await walk_to(x - side * 360)
		elif absf(x - game.area.player.position.x) < 35:
			await walk_to(x - side * 40)
		await tap(face)
		if boss._exposed == 1:
			key(KEY_SPACE, true)
			await wait_ticks(17)
			key(KEY_SPACE, false)
		await tap(KEY_K)
		for i in 54:
			if boss._intact_count() < hp:
				break
			await wait_ticks(1)
	require(boss._intact_count() == hp - 1, "bell hit target " + str(x))
	print("DEPTHS remaining ", hp - 1, " at ", tick)

func fight() -> void:
	await walk_to(2580)
	var boss = game.area.section.boss
	await until_step(boss.Step.WARNING)
	await tap(KEY_ESCAPE)
	var left: float = boss._left
	await wait_ticks(25)
	require(paused and boss._left == left, "boss paused")
	await tap(KEY_ESCAPE)
	await wait_ticks(70)
	require(game.area.player.position.distance_to(Vector2(2428, 208)) < 1, "strike death")
	await walk_to(2580)
	boss = game.area.section.boss
	await avoid_strike()
	await until_step(boss.Step.ACTIVE, 330)
	require(boss._attack == boss.Attack.WAVE, "wave")
	await wait_ticks(162)
	require(game.area.player.position.distance_to(Vector2(2428, 208)) < 1, "wave death")
	await walk_to(2580)
	boss = game.area.section.boss
	await avoid_strike()
	await break_bell()
	await avoid_strike()
	await avoid_strike()
	await break_bell()
	await until_step(boss.Step.WARNING)
	require(boss._attack == boss.Attack.SWEEP, "sweep")
	var lane: Rect2 = boss._safe
	var local_x: float = game.area.section.to_local(game.area.player.global_position).x
	await walk_to(game.area.section.global_position.x + clampf(local_x, lane.position.x + 22, lane.end.x - 22))
	await break_bell()
	require(game.session.has_crystal(&"sound") and game.area.section._won, "victory")
	await tap(KEY_R)
	await wait_ticks(5)
	require(game.area.section._won and game.area.section.boss._intact_count() == 0, "won retry")
	await walk_to(2850)
