extends RefCounted

func test(t) -> void:
	var level = preload("res://world/mirror_fracture.tscn").instantiate()
	t.root.add_child(level)
	await t.physics_frame
	var p = level.player
	var m = level.mechanic
	var q := {"ability":true}
	var wall := ShapeBounds.of(m.b.get_node("Block1"))
	t.check(m.in_a and p.collision_mask == 17 and m.b.modulate.a < 0.5, "initial A")
	p.velocity = Vector2(144.5, -211)
	p.air_ready = false
	p.dash_ready = false
	for x in [wall.get_center().x,wall.end.x + 5.99]:
		p.position = Vector2(x,155)
		m.before_move(q)
		t.check(m.blocked > 0 and m.in_a and p.collision_mask == 17 and m.a.modulate.a == 1, "reject overlap atomically")
	p.position.x = wall.end.x + p.bounds().size.x / 2
	var before: Vector2 = p.position
	m.before_move(q)
	t.check(not m.in_a and p.collision_mask == 33 and not m.blocked, "accept edge contact")
	t.check(before == p.position and p.velocity == Vector2(144.5,-211) and not p.air_ready and not p.dash_ready, "momentum and charges")
	p.dash_left = 0.05
	m.before_move(q)
	t.check(m.in_a and p.dash_left == 0.05, "dash preserved")
	level.free()
	for approach in [&"early",&"never",&"air"]:
		level = preload("res://world/mirror_fracture.tscn").instantiate()
		t.root.add_child(level)
		p = level.player
		p.position = level.get_node("Spawns/Retry").position
		for i in 270:
			await t.physics_frame
			var frame := {"axis":1,"jump":i==97 or i==122,"jump_held":true}
			frame.ability = (approach == &"early" and i == 5) or (approach == &"air" and i == 115)
			if approach == &"air" and i == 115:
				t.check(not p.grounded, "switch airborne")
			level.step(frame,1.0/60)
			if level.get_node("FallZone").contains(p.bounds()): break
		t.check(level.crystal.visible == (approach != &"air"), "mirror traversal "+approach)
		level.free()
