extends SceneTree
## godot --headless --path desync-starter --fixed-fps 60 --script res://tests/core/a/test_core.gd

const DT := 1.0 / 60
var failures := 0
var checks := 0
var box: Node2D
var core: Node
var player: Runner
var counts := {}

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
	counts = {}
	box = load("res://tests/core/a/test_double.tscn").instantiate()
	root.add_child(box)
	box.set_physics_process(false)
	core = box.mechanic
	player = box.player
	for name in ["crossing_solved", "scarf_clue", "pin_solved", "pin_cue", "distant_cue", "return_requested"]:
		core.connect(name, func(): counts[name] = counts.get(name, 0) + 1)
	await physics_frame
	await tick()

func place(x: float, y := 199.9) -> void:
	player.position = Vector2(x, y)
	player.velocity = Vector2.ZERO
	player.first_step = true
	player.force_update_transform()

func hop(x: float, hold := 14) -> void:
	for i in 90:
		var away := x - player.position.x
		await tick({"axis": signi(roundi(away / 6.0)), "jump": i == 0, "jump_held": i < hold})
		if i > 3 and player.grounded:
			return

func walk(x: float) -> void:
	for i in 90:
		if player.position.x >= x:
			return
		await tick({"axis": 1})

func run() -> void:
	# Entry guard.
	await fresh()
	for keys: Array in [["sound", "speed", "sound"], [], ["sound", "speed", "timeline"]]:
		var ok: bool = core.activate(func(key): return String(key) in keys)
		check(ok == (keys.size() == 3 and keys.has("timeline")), "keys %s" % [keys])
	check(counts.get("return_requested") == 2, "asks for Camp")
	core.activate(func(_key): return false)
	core.pulse()
	check(not core.set_era(true) and not counts.has("distant_cue"), "locked Core ignores devices")

	# Eras and reveal.
	await fresh()
	var stones: StaticBody2D = box.get_node("Core/Stones")
	core.pulse()
	check(counts.get("distant_cue") == 1 and not stones.visible and player.collision_mask == 1, "present pulse")
	check(core.set_era(true) and not stones.visible and player.collision_mask == 33, "future solid but hidden")
	core.pulse()
	for i in 119:
		await tick()
	check(stones.visible, "visible for 119 ticks")
	await tick()
	check(not stones.visible and player.collision_mask == 33, "hidden at 2 s, still solid")
	core.pulse()
	core.reset()
	check(not stones.visible and core.reveal_left == 0 and not core.future, "no stale reveal")
	place(115)
	player.grounded = true
	check(not core.set_era(true), "refused off a safe ledge")

	# Alignment: large steps, wraparound, one cue per crossing.
	await fresh()
	var platform: Node2D = box.get_node("Core/Platform")
	place(30)
	counts = {}
	for i in 21: # 21 steps of 0.4 s at 3 rad/s is just over 4 turns
		platform.step(0.4, player)
	check(counts.get("pin_cue") == 4, "cues %s" % [counts.get("pin_cue")])
	platform.pin_degrees = 0.0
	platform.angle = TAU - 0.02
	counts = {}
	platform.step(0.02, player)
	check(counts.get("pin_cue") == 1 and core.marker_left == 12, "wrap, marker with cue")
	platform.step(0.02, player)
	check(counts.get("pin_cue") == 1, "no duplicate")

	# Freeze early, at alignment, then pause.
	await fresh()
	platform = box.get_node("Core/Platform")
	core.set_rate(0.0)
	check(not core.armed, "early freeze earns nothing")
	core.set_rate(0.25)
	for i in 600:
		await tick()
		if counts.has("pin_cue"):
			break
	core.set_rate(0.0)
	var held := platform.position
	for i in 60:
		await tick()
	check(core.armed and platform.position == held, "frozen at alignment")

	# Real jumps: stones, far side, platform, exit.
	await fresh()
	core.set_era(true)
	for x in [115.0, 175.0, 235.0]:
		await hop(x)
		check(player.grounded and absf(player.position.x - x) < 16, "hop %f %s" % [x, player.position])
	check(core.crossed and counts.get("scarf_clue") == 1 and counts.get("crossing_solved") == 1, "crossing once")
	await tick({"axis": 1})
	for i in 20:
		await tick()
	core.set_rate(0.25)
	counts = {}
	for i in 600:
		await tick()
		if counts.has("pin_cue"):
			break
	core.set_rate(0.0)
	await walk(268.0) # run up to the edge like a player would
	await hop(355.0, 30)
	check(player.grounded and absf(player.position.x - 355) < 24, "on platform %s" % player.position)
	await walk(372.0)
	await hop(455.0, 30)
	check(core.pinned and counts.get("pin_solved") == 1, "pin solved %s" % player.position)
	await tick()
	check(counts.get("pin_solved") == 1 and core.spawn_id() == &"pre_door", "once, checkpoint")

	# Fall keeps the crossing. Re-entry repeats no signals.
	await fresh()
	core.restore(true, false)
	place(355, 300)
	await tick()
	check(player.position == Vector2(245, 200) and core.crossed and platform_reset(), "fall resets")
	counts = {}
	for i in 5:
		await tick()
	check(counts.is_empty(), "no repeat on re-entry")
	box.free()
	print("RESULT checks=", checks, " failures=", failures)
	quit(int(failures > 0))

func platform_reset() -> bool:
	var platform: Node = box.get_node("Core/Platform")
	return platform.rate == 1.0 and is_equal_approx(platform.angle, PI / 2)
