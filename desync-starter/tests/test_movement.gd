extends RefCounted

var p: Runner
var tree: SceneTree

func step(frame := {}) -> void:
	await tree.physics_frame
	p.simulate(frame, 1.0 / 60)

func test(t) -> void:
	tree = t
	var fixture := preload("res://tests/fixtures/movement_fixture.tscn").instantiate()
	tree.root.add_child(fixture)
	p = fixture.get_node("Player")
	p.config = p.config.duplicate()
	await step()
	t.check(p.grounded, "floor")
	for i in 10: await step({"axis":1})
	t.check(p.velocity.x == 145, "speed")
	await step({"axis":-1})
	t.check(p.velocity.x < 145, "reverse")
	for i in 6: await step()
	t.check(p.velocity.x == 0, "stop")
	var x := p.position.x
	await step({"dash":true,"axis":1})
	for i in 6: await step()
	t.check(is_equal_approx(p.position.x - x, 33), "dash travel")
	await step({"jump":true,"jump_held":true})
	var apex := 0.0
	for i in 39:
		apex = minf(apex, p.position.y)
		await step({"jump_held":true})
	t.check(p.grounded and apex < -46 and apex > -53, "full jump + landing")
	await step({"jump":true})
	t.check(p.velocity.y > -160 and p.velocity.y < 0, "jump release")
	await step({"jump":true,"jump_held":true})
	t.check(not p.air_ready and p.velocity.y == -310, "air jump")
	await step({"jump":true,"jump_held":true})
	t.check(p.velocity.y > -310, "no third jump")
	for i in 45: await step()
	t.check(p.grounded and p.air_ready, "landing refill")
	p.position.x = 132
	await step({"axis":1,"dash":true})
	for i in 7: await step({"axis":1})
	t.check(p.position.x <= 144 and p.velocity.x == 0, "dash hits wall")
	p.position = Vector2(143.9,-90)
	p.grounded = false
	p.grace = 0
	p.dash_ready = false
	for i in 8:
		await step({"axis":1})
	t.check(p.state == Runner.State.WALL_SLIDE and p.velocity.y <= 70 and not p.dash_ready, "slide no refill")
	await step({"axis":1,"jump":true,"jump_held":true})
	t.check(p.velocity.x < 0 and p.velocity.y < 0, "wall jump")
	p.position = Vector2(-199,0)
	p.velocity = Vector2.ZERO
	for i in 10: await step()
	for i in 20:
		await step({"axis":-1})
		if not p.grounded: break
	for i in 5: await step()
	await step({"jump":true,"jump_held":true})
	t.check(p.air_ready and p.velocity.y == -310, "last coyote tick uses ground jump")
	p.position = Vector2(0,-5)
	p.velocity = Vector2(0,100)
	p.config.enable_air_jump = false
	await step({"jump":true,"jump_held":true})
	for i in 4: await step({"jump_held":true})
	t.check(p.velocity.y < 0 and p.buffered == 0, "buffer fires once on landing")
	print("Movement apex=", apex, " dash=33 (checked)")
	fixture.free()
	fixture = preload("res://tests/fixtures/movement_fixture.tscn").instantiate()
	tree.root.add_child(fixture)
	p = fixture.get_node("Player")
	p.config = p.config.duplicate()
	await step({"jump":true,"jump_held":true})
	t.check(p.air_ready and p.velocity.y < 0, "spawn-frame jump from supported feet")
	p.config.enable_dash = false
	p.config.enable_air_jump = false
	p.config.enable_wall = false
	await step({"dash":true,"jump":true,"jump_held":true})
	t.check(p.dash_left == 0 and p.air_ready, "independent capability switches")
	for i in 45: await step()
	t.check(p.buffered == 0 and p.grounded, "expired jump press cannot relaunch")
	p.position = Vector2(-199,0)
	for i in 16: await step({"axis":-1})
	await step({"jump":true,"jump_held":true})
	t.check(p.velocity.y > 0, "outside coyote window")
	fixture.free()
