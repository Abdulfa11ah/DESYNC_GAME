extends SceneTree
# Each strategy receives the same running game. Movement and actions are keyboard only.
const DRIVERS = {
	&"dunes": preload("dunes_route.gd"),
	&"timeline": preload("timeline_route.gd"),
	&"depths": preload("depths_route.gd"),
	&"clockwork": preload("clockwork_route.gd")
}

func _initialize() -> void:
	play.call_deferred()

func play() -> void:
	var game = preload("res://app/main.tscn").instantiate()
	root.add_child(game)
	var route := preload("world_route.gd").new(game)
	await route.wait_ticks(4)
	var args := OS.get_cmdline_user_args()
	var order: Array = game.session.REGIONS.duplicate()
	if "--reverse" in args: order.reverse()
	var single := false
	for id in order:
		if "--only=" + str(id) in args:
			order = [id]
			single = true
			break
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await route.wait_ticks(4)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	if not paused: route.fail("auto-resumed after focus returned")
	await route.tap(KEY_ESCAPE)
	await route.camp_walk(game.area.get_node("Gates/Final").position.x)
	if not game.area.get_node("Gates/Final").contains(game.area.player.bounds()):
		route.fail("out of reach of locked gate")
	await route.tap(KEY_E)
	if game.session.game_complete: route.fail("early final gate")
	for id in order:
		print("ROUTE ",id)
		var current = DRIVERS[id].new(game)
		var initial: int = game.session.crystals.size()
		await current.gate(id, id)
		await current.complete()
		current.check_world(&"camp")
		if game.session.crystals.size() != initial + 1 or game.session.checkpoint != id:
			route.fail("incorrect pickup count or return point")
		print("COLLECTED ",id," ", current.tick)
		if not single and game.session.crystals.size() < 4:
			await route.camp_walk(game.area.get_node("Gates/Final").position.x)
			await route.tap(KEY_E)
			if game.session.game_complete or paused: route.fail("premature victory")
			await route.gate(id, id)
			if game.area.crystal.visible or not game.area.get_node("Gates/Exit").visible:
				route.fail("revisit after pickup")
			await route.back()
	if not single:
		await route.camp_walk(game.area.get_node("Gates/Final").position.x)
		await route.tap(KEY_E)
		if not game.session.game_complete or not paused or game.area.id != &"camp":
			route.fail("victory")
			return
		await route.tap(KEY_ENTER)
		await route.wait_travel()
		if not game.session.flags.is_empty() or not game.session.crystals.is_empty() or paused:
			route.fail("restart")
			return
	print("PLAYTHROUGH PASS ", order)
	quit()
