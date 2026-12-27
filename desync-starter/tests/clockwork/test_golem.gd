extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var boss = preload("res://regions/clockwork/golem.tscn").instantiate()
	var player = preload("res://player/player.tscn").instantiate()
	root.add_child(player)
	root.add_child(boss)
	player.position = Vector2(-210,0)
	boss.before_move(player, {"melee":true})
	boss.after_move()
	check(boss.phase == boss.Phase.WARN and boss.remaining == 3,"warning")
	for i in 230:
		boss.before_move(player, {"ability":i < 80})
		boss.after_move()
		if boss.lane.lit: break
	check(boss.lane.get_node("Align/Prompt").text == "LOCK", "guard cue matches the input window")
	check(boss.lane.lit and boss.phase == boss.Phase.FIRING, "early Q has no effect")
	boss.before_move(player, {"ability":true, "melee":true})
	boss.after_move()
	check(boss.remaining == 3 and boss.phase == boss.Phase.EXPOSED, "separate strike")
	player.position = Vector2(-28,0)
	player.facing = -1
	boss.before_move(player, {"melee":true})
	boss.after_move()
	check(boss.remaining == 3, "must face Golem")
	player.facing = 1
	for i in 2:
		boss.before_move(player, {"melee":true})
		boss.after_move()
	check(boss.remaining == 2 and not boss.shot.visible, "one hit, no stray shot")
	boss.restore(true)
	check(not boss.actor.visible and not boss.shot.visible and boss.remaining == 0, "won revisit")
	boss.free()
	player.free()
	print("RESULT checks=",checks," failures=",failures)
	quit(int(failures > 0))
