extends "world_route.gd"

func complete() -> void:
	key(KEY_RIGHT, true)
	await jump_at(210,273)
	await right_to(490)
	key(KEY_RIGHT, false)
	await walk_to(512)
	await wait_ticks(362)
	await tap(KEY_Q)
	key(KEY_RIGHT, true)
	await right_to(994)
	key(KEY_RIGHT, false)
	await wait_ticks(8)
	if not game.session.has_flag(&"dunes.door") or game.session.checkpoint != &"Arena":
		fail("door and checkpoint")
	await tap(KEY_R)
	var enemy = game.area.get_node("Corrupted")
	for i in 3:
		await phase(enemy, enemy.Phase.WARNING)
		var start: float = game.area.player.position.x
		await walk_to(start + 64)
		await phase(enemy, enemy.Phase.REPLAY)
		await tap(KEY_ESCAPE)
		var cursor: int = enemy.cursor
		await wait_ticks(18)
		if enemy.cursor != cursor: fail("paused replay")
		await tap(KEY_ESCAPE)
		await phase(enemy, enemy.Phase.OPENING)
		await walk_to(enemy.position.x + 25)
		await tap(KEY_J)
		if enemy.remaining != 2-i: fail("corrupted echo hit")
	await recover_reward()

func phase(enemy: Node, target: int) -> void:
	for i in 245:
		if not is_instance_valid(enemy):
			fail("unexpected echo death")
			return
		if enemy.phase == target: return
		await wait_ticks(1)
	fail("echo phase timeout")
