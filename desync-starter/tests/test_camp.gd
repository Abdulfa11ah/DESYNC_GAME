extends RefCounted

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	t.root.add_child(app)
	await t.physics_frame
	var camp = app.area
	t.check(camp.get_node("Pits").get_child_count() == 4 and app.AREAS.size() == 5, "Camp + four worlds")
	var tiles: TileMapLayer = camp.get_node("Terrain/Tiles")
	for key in RunState.REGIONS:
		var pit = camp.get_node("Pits/" + key)
		var p: Vector2 = pit.position
		var spawn: Vector2 = camp.get_node("Spawns/" + key).position
		t.check(pit.destination == key and spawn.x > p.x + 30, "safe return " + key)
		t.check(tiles.get_cell_source_id(tiles.local_to_map(p)) == -1, "actual gap")
		var drop := Rect2(p + Vector2(-5, 20), Vector2(10, 2))
		var below := Rect2(drop.position + Vector2(0,8), drop.size)
		t.check(pit.crossed(drop, below) and not pit.crossed(below, drop), "downward crossing only")
		for side in [-1, 1]:
			var wall := Rect2(drop.position + Vector2(side * 18, 0), drop.size)
			t.check(pit.crossed(wall, Rect2(wall.position + Vector2(0, 4), wall.size)), "wall slide")
		t.check(not pit.crossed(drop, Rect2(p + Vector2(0, -12), drop.size)), "late jump")
		t.check(not pit.crossed(drop, Rect2(drop.position + Vector2(5, 0), drop.size)), "dash above line")
	var gate = camp.get_node("Gates/Final")
	t.check(gate.get_node("Label").get_global_rect().end.y < gate.position.y - 64, "gate caption above door")
	t.check(camp.get_node("GateCrystals").get_child_count() == 4, "four gate indicators")
	app.travel(&"dunes")
	app.travel(&"clockwork")
	for i in 4: await t.physics_frame
	app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var alpha: float = app.fade.modulate.a
	for i in 24: await t.physics_frame
	t.check(app.pending and t.paused and is_equal_approx(app.fade.modulate.a, alpha), "blur suspends fade")
	app.menu.escape()
	for i in 32: await t.physics_frame
	t.check(not app.pending and app.area.id == &"dunes", "only the first transfer completes")
	# Simultaneous defeat and contact must not auto-collect.
	var area = app.area
	area.player.position = area.crystal.position
	area.complete_boss()
	await t.physics_frame
	await t.physics_frame
	t.check(area.crystal.visible and app.session.waiting(&"dunes"), "reward requires fresh contact")
	area.player.position.x -= 42
	await t.physics_frame
	area.player.position = area.crystal.position
	await t.physics_frame
	await t.physics_frame
	t.check(not area.crystal.visible and app.session.crystals.size() == 1, "pickup confirms exactly once")
	app.fade_seconds = 0
	var warm_nodes := 0
	var warm_bytes := 0
	for i in 20:
		app.travel(&"camp")
		await t.process_frame
		app.travel(RunState.REGIONS[i % 4])
		await t.process_frame
		t.check(app.get_node("WorldSlot").get_child_count() == 1, "single active world")
		if i == 7 or i == 19:
			# Compare the same area after queued frees have completed.
			await t.process_frame
			if i == 7:
				warm_nodes = t.get_node_count()
				warm_bytes = OS.get_static_memory_usage()
			else:
				var growth := OS.get_static_memory_usage() - warm_bytes
				print("Swaps 8 to 20, nodes ", warm_nodes, " -> ", t.get_node_count(), ", static byte delta ", growth)
				t.check(t.get_node_count() == warm_nodes, "stable node count after repeated travel")
				t.check(growth < 1024 * 1024, "bounded memory after warmup")
	app.free()
