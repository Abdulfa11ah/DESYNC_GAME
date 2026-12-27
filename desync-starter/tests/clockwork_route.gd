extends "world_route.gd"

func complete() -> void:
	await tap(KEY_E)
	await wait_ticks(50)
	if game.area.get_node("Movers/Lift").rate != 0: fail("local freeze")
	await tap(KEY_R)
	key(KEY_D, true)
	await jump_at(130)
	await jump_at(265)
	await right_to(536)
	key(KEY_D, false)
	await wait_ticks(10)
	var hammer = game.area.get_node("Hammer")
	for i in 400:
		if hammer.time >= 0.90 and hammer.time < 0.94: break
		await wait_ticks(1)
	await walk_to(744)
	print("CLOCK lever ", tick)
	await tap(KEY_E)
	var volley = game.area.get_node("Volley")
	for i in 300:
		if volley.aligned_count() == 3: break
		await wait_ticks(1)
	await tap(KEY_E)
	if not volley.frozen or volley.aligned_count() != 3: fail("alignment")
	for x in [832,896,960,1056]:
		await hop(x, 31)
		print("CLOCK landing ", game.area.player.position)
	if not game.session.has_flag(&"clockwork.volley"): fail("volley passage")
	await tap(KEY_R)
	await cross_gears()
	await tap(KEY_R)
	await walk_to(1840)
	var boss = game.area.get_node("Golem")
	for i in 3:
		for j in 300:
			if boss.lane.lit: break
			await wait_ticks(1)
		await tap(KEY_Q)
		if boss.phase != boss.Phase.EXPOSED: fail("guard break")
		await wait_ticks(38)
		await walk_to(2040)
		await tap(KEY_J)
		if boss.remaining != 2-i: fail("golem hit")
		if i < 2: await walk_to(1840)
	await recover_reward()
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
	await hop(1590, 3)
	await hop(1616, 3)
	if game.area.get_node("Gates/Exit").visible or game.session.has_flag(&"clockwork.gears"):
		fail("exit unlocked before repair")
	await tap(KEY_E)
	if not clock.repaired:
		fail("master lever")
