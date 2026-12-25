extends RefCounted

func test(t) -> void:
	# Same real collision bodies as the game. Begin with a full running start.
	var level = preload("res://world/timeworn_forest.tscn").instantiate()
	t.root.add_child(level)
	var p: Runner = level.player
	var bridge: SolidGroup = level.mechanic.bridge
	var lip := bridge.position.x
	var far := lip + ShapeBounds.of(bridge.get_node("Block1")).size.x
	var best := 0.0
	var attempts := 0
	var escaped := false
	for first in [1, 5, 8]:
		for second in [16, 28, 36, 42, 48, 55]:
			for dash in [0, 18, 31, 42, 50, 58, 68, 74, 84, 95]:
				attempts += 1
				p.position = Vector2(lip - 28, bridge.position.y)
				p.velocity = Vector2(p.config.speed, 0)
				p.dash_left = 0
				p.buffered = 0
				for i in range(-10, 136):
					await t.physics_frame
					p.simulate({"axis":1,"jump":i==first or i==second,"jump_held":true,"dash":i==dash}, 1.0/60)
					best = maxf(best, p.position.x - lip)
					if p.bounds().end.x >= far: escaped = true
					if level.get_node("FallZone").contains(p.bounds()): break
	t.check(not escaped, "closed bridge bypass sweep")
	print("Forest ", attempts, " approaches, longest reach before fall ", best, " / ", far-lip)
	p.position = level.mechanic.switch_zone.position
	p.velocity = Vector2.ZERO
	for i in 400:
		await t.physics_frame
		level.step({"axis":int(i>=180),"interact":i==0},1.0/60)
	t.check(p.position.x > far and p.grounded and not level.crystal.visible, "cross active bridge and collect")
	level.free()
