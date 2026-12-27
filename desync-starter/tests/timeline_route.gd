extends "world_route.gd"
## Keyboard-only route. The driver sees the room and never sets player or puzzle state.

func require(ok: bool, note: String) -> void:
	if not ok:
		fail(note + " " + str(game.session.checkpoint) + " " + game.area.status())

func change_era() -> void:
	await tap(KEY_Q)
	await wait_ticks(12)

func complete() -> void:
	await workshop()
	await crane()
	await tower()
	await fight()
	await recover_reward()

func workshop() -> void:
	await walk_to(220)
	await change_era()
	await change_era()
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_R)
	await wait_ticks(4)
	require(game.area.mechanic.seeded and game.area.mechanic.era == 1, "seed on retry")
	await walk_to(266)
	await change_era()
	for x in [316, 360, 404, 448]:
		await hop(x, 24)
		require(absf(game.area.player.position.x - x) < 11, "climb " + str(x))
	print("TIMELINE workshop ", tick, " ", game.area.player.position)
	key(KEY_RIGHT, true)
	await right_to(607)
	key(KEY_RIGHT, false)
	await wait_ticks(26)
	await walk_to(624)

func crane() -> void:
	await change_era()
	await tap(KEY_E)
	await change_era()
	await walk_to(800)
	require(not game.area.mechanic.power and game.session.checkpoint == &"FarSide", "far marker")
	key(KEY_RIGHT, true)
	await wait_ticks(48)
	key(KEY_RIGHT, false)
	await wait_ticks(6)
	require(not game.area.mechanic.power and game.area.player.position.x < 800, "fall while off")
	await walk_to(800)
	await change_era()
	await change_era()
	await tap(KEY_E)
	await change_era()
	await walk_to(1240)
	require(game.area.mechanic.crossed and game.session.checkpoint == &"Crossed", "bridge")
	print("TIMELINE crossed ", tick)
	await gate("Return", &"camp")
	await gate("timeline", &"timeline")
	require(game.area.mechanic.crossed and game.area.player.position.x == 1232, "bridge restored")

func tower() -> void:
	await walk_to(1480)
	await wait_ticks(20)
	await change_era()
	await change_era()
	await tap(KEY_E)
	require(game.area.mechanic.door_open, "door switch")
	await change_era()
	await walk_to(1544)
	await tap(KEY_E)
	await wait_ticks(10)
	await change_era()
	require(game.area.mechanic.era == 1 and game.area.mechanic._moving(), "no shift on moving lift")
	await wait_ticks(140)
	require(absf(game.area.player.position.y - 96) < 1, "ascend")
	await walk_to(1650)
	await change_era()
	for x in [1740, 1848, 1948, 2048]:
		await hop(x, 22)
		print("TIMELINE landing ", tick, " ",game.area.player.position)
		require(absf(game.area.player.position.x - x) < 32 and game.area.player.position.y < 100, "tower crossing")
		await walk_to(x + 20 if x == 1948 else x)
	await walk_to(2080)
	require(game.session.checkpoint == &"Summit", "summit")
	await tap(KEY_R)
	await wait_ticks(6)
	require(game.area.mechanic.door_open and game.area.mechanic.summit, "summit retry")
	print("TIMELINE summit ",tick)

func wait_attack(boss, phase: int, remaining := -1) -> void:
	for i in 260:
		if not is_instance_valid(boss):
			fail("unexpected Guardian hit")
			return
		if boss.step == phase and (remaining < 0 or boss.left == remaining):
			return
		await wait_ticks(1)
	fail("Guardian timeout")

func fight() -> void:
	var first: int = game.area.get_instance_id()
	await walk_to(2260)
	await wait_ticks(125)
	require(first != game.area.get_instance_id() and game.session.checkpoint == &"Summit", "lunge retry")
	await change_era()
	await walk_to(2330)
	var boss = game.area.mechanic.guardian
	await wait_attack(boss, boss.Step.ANTICIPATE)
	require(boss.pattern == &"hammer", "Future hammer")
	var target: float = 1440 + boss.target
	await walk_to(target + 82)
	await wait_attack(boss, boss.Step.RECOVER)
	await walk_to(target)
	await tap(KEY_E)
	require(boss.identified, "identify")
	await change_era()
	await walk_to(2300)
	await tap(KEY_E)
	require(not boss.cut, "wrong feed")
	await walk_to(2380)
	await tap(KEY_E)
	require(boss.cut and boss.armor == 3, "cut feed")
	await change_era()
	for i in 3:
		await wait_attack(boss, boss.Step.ANTICIPATE, 9)
		print("TIMELINE dodge ", tick, " ", boss.pattern)
		key(KEY_SPACE, true)
		await wait_ticks(22)
		key(KEY_SPACE, false)
		await wait_attack(boss, boss.Step.RECOVER)
		await tap(KEY_J)
		require(boss.armor == 2 - i, "armor hit")
		await tap(KEY_J)
		require(boss.armor == 2 - i, "one hit only")
	require(boss.peaceful and not game.area.get_node("Gates/Exit").visible, "disarm")
	require(game.session.has_flag(&"timeline.guardian") and game.session.waiting(&"timeline"), "reward")
	print("TIMELINE victory ", tick)
