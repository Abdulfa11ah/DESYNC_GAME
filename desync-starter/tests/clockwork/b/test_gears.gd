extends SceneTree
## godot --headless --path desync-starter --fixed-fps 60 --script res://tests/clockwork/b/test_gears.gd

const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var clock: Node
var emitted := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", text)

func tick(frame := {}) -> void:
	box.tick(frame.duplicate(), DT)
	await physics_frame

func fresh() -> void:
	if box:
		box.free()
	box = load("res://tests/clockwork/b/sandbox.tscn").instantiate()
	root.add_child(box)
	box.set_physics_process(false)
	clock = box.get_node("Mechanic")
	clock.gears_repaired.connect(func(): emitted += 1)
	await physics_frame

func place(at: Vector2) -> void:
	box.player.position = at
	box.player.velocity = Vector2.ZERO
	box.player.first_step = true
	box.player.force_update_transform()

func gear(i: int) -> Node2D:
	return box.get_node("Gears").get_child(i)

## Jump, hold the button for `hold` ticks, steer to x until standing again.
func hop(x: float, hold: int) -> void:
	for i in 90:
		var away: float = x - box.player.position.x
		await tick({"axis": signi(roundi(away / 6.0)), "jump": i == 0, "jump_held": i < hold})
		if i > 3 and box.player.grounded:
			return

func wait_aligned(i: int) -> void:
	for n in 600:
		if clock.is_aligned(i):
			return
		await tick()

## One gear: wait, freeze it, jump to its left tooth, then to its hub.
func cross(i: int, try: Array) -> void:
	var hub: float = 130.0 + 130.0 * i
	await tick({"axis": 1}) # face the next gear
	await wait_aligned(i)
	await tick({"ability": true})
	for n in try[0]: # let the released gear's teeth move out of the way
		await tick()
	if try[3] > 0: # step out onto the released gear's right tooth first
		await hop(hub - 82.0, try[3])
	await hop(hub - 48.0, try[1])
	await hop(hub, try[2])

func arrived(x: float) -> bool:
	return clock.on_hub() and absf(box.player.position.x - x) < 14

## Replays from a fresh scene (deterministic) until a jump timing works.
func find_route() -> Array:
	var route := []
	for i in 3:
		var steps := [0] if i == 0 else [0, 3, 9]
		var found := false
		var tries := []
		for step in steps:
			for wait in [0, 15, 30, 45, 60, 80, 100, 120, 140, 160, 190, 230, 280, 340]:
				for first in [3, 6, 9, 14, 30]:
					for second in [3, 6, 9, 14, 30]:
						tries.append([wait, first, second, step])
		for attempt in tries:
			await fresh()
			await tick()
			for j in route.size():
				await cross(j, route[j])
			await cross(i, attempt)
			if arrived(130.0 + 130.0 * i):
				route.append(attempt)
				found = true
				break
		if not found:
			return route
	return route

func run() -> void:
	await fresh()
	check(clock.held == 2, "held gear starts third")
	var held_angle: float = gear(2).angle
	var fast_angle: float = gear(0).angle
	await tick()
	check(gear(2).angle == held_angle and gear(0).angle > fast_angle and gear(1).angle > deg_to_rad(50), "fast, slow, held")

	# Tolerance across the 0/360 seam.
	gear(0).angle = TAU - 0.05
	check(gear(0).aligned(0.05, 0.17) and not gear(0).aligned(0.5, 0.17), "wrap")

	# Transfer releases the previous gear with no jump, and only one is held.
	await fresh()
	await tick()
	var before: float = gear(2).angle
	await tick({"ability": true})
	check(clock.held == 0 and gear(0).frozen and not gear(2).frozen, "transfer")
	check(absf(gear(2).angle - before - 0.8 * DT) < 0.0001, "released without a jump %f" % (gear(2).angle - before))
	for i in 20:
		await tick({"ability": true})
	check(box.get_node("Gears").get_children().filter(func(g): return g.frozen).size() == 1, "rapid transfer")

	# No transfer in the air.
	await fresh()
	await tick()
	await tick({"jump": true, "jump_held": true})
	await tick({"jump_held": true, "ability": true})
	check(clock.held == 2, "midair transfer refused")

	# Ride a tooth, freeze under the rider, resume without dropping through.
	await fresh()
	gear(0).start_degrees = 180.0
	gear(0).reset()
	var tooth: Node2D = gear(0).teeth[0]
	place(tooth.global_position + Vector2(0, -0.1))
	var lost := 0
	for i in 40:
		await tick()
		if absf(box.player.position.y - tooth.global_position.y) > 1.0 or not box.player.grounded:
			lost += 1
	check(lost == 0, "rider lost %d" % lost)
	clock._hold(0)
	var held_at := tooth.global_position
	for i in 30:
		await tick()
	check(tooth.global_position == held_at and box.player.grounded, "frozen underfoot")
	clock._hold(2)
	for i in 20:
		await tick()
	check(tooth.global_position != held_at and box.player.grounded and absf(box.player.position.y - tooth.global_position.y) <= 1.0, "resume underfoot")

	# Full route with the real controller, then the master lever.
	# Cache the route measured on the original fixture. --search repeats its full search.
	var route: Array = [[0, 3, 3, 0], [30, 14, 3, 0], [280, 30, 3, 0]]
	if "--search" in OS.get_cmdline_user_args():
		route = await find_route()
	check(route.size() == 3, "route stops after %d gears" % route.size())
	print("route [delay, hold1, hold2, step] ", route)
	var done := false
	for first in [3, 6, 9, 14, 30]:
		for second in [3, 6, 9, 14, 30]:
			if done:
				continue
			await fresh()
			await tick()
			emitted = 0
			for j in route.size():
				await cross(j, route[j])
			await tick({"axis": 1})
			await hop(438.0, first) # the frozen right tooth of the last gear
			await hop(464.0, second)
			done = clock.on_hub() and box.player.position.x > 450
	check(done, "end ledge %s" % box.player.position)
	await tick({"interact": true})
	await tick({"interact": true})
	check(clock.repaired and emitted == 1, "master lever once")

	# Falling resets angles and the held gear.
	await fresh()
	for i in 30:
		await tick()
	clock._hold(1)
	place(Vector2(195, 300))
	await tick()
	check(box.player.position == box.spawn and clock.held == 2 and is_equal_approx(gear(0).angle, deg_to_rad(20)), "fall resets")

	# Reset lever.
	for i in 30:
		await tick()
	place(Vector2(12, 170))
	await tick()
	clock._hold(1)
	await tick({"interact": true})
	check(clock.held == 2 and absf(gear(0).angle - deg_to_rad(20) - 1.6 * DT) < 0.001, "reset lever")
	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))
