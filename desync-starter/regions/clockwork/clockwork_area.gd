extends PlayArea

const REPAIR := &"clockwork.gears"
const VOLLEY := &"clockwork.volley"

func enter(run: RunState, tuning: MovementConfig) -> void:
	super.enter(run, tuning)
	$Gates/Drain.visible = run.has_flag(&"drain_open")
	$Clock.repaired = run.has_flag(REPAIR)
	$Volley.restore(run.has_flag(VOLLEY))
	$Golem.restore(run.boss_defeated(id))
	$Clock.gears_repaired.connect(_repair, CONNECT_ONE_SHOT)
	$Volley.completed.connect(_crossed, CONNECT_ONE_SHOT)
	$Golem.defeated.connect(_won, CONNECT_ONE_SHOT)
	$Hammer.player_struck.connect(retry_requested.emit)
	$Volley.player_struck.connect(retry_requested.emit)
	$Golem.player_struck.connect(retry_requested.emit)
	# Do not let a retreat overwrite the arena or reward checkpoint.
	reached = reached or $Clock.repaired
	_show_repair()
	_show_victory()
	mechanic.update_shutter()

func _crossed() -> void:
	session.set_flag(VOLLEY)
	checkpoint_reached.emit(&"Retry")
	reached = true
	$Checkpoint/Label.text = "Checkpoint saved"

func _repair() -> void:
	session.set_flag(REPAIR)
	checkpoint_reached.emit(&"Arena")
	_show_repair()

func _show_repair() -> void:
	$ArenaDoor.visible = not $Clock.repaired
	$ArenaDoor.collision_layer = 0 if $Clock.repaired else 1
	$Clock/ResetLever/Label.visible = not $Clock.repaired
	$Clock/MasterLever/Label.text = "Repaired" if $Clock.repaired else "E  Repair"

func _won() -> void:
	complete_boss()
	_show_victory()

func _show_victory() -> void:
	var cleared := session.boss_defeated(id)
	$RewardDoor.visible = not cleared
	$RewardDoor.collision_layer = 0 if cleared else 1

func follow() -> void:
	super.follow()
	# Hold the target, windup and shot within the same 480 px viewport.
	if player.position.x >= $Golem/Trigger.global_position.x:
		camera.position.x = width - 240.0

func status() -> String:
	if session and session.boss_defeated(id) and player.position.x >= $ArenaDoor.position.x and prompt.is_empty():
		return "Clockwork crystal collected. Exit right to Camp." if session.has_crystal(id) \
			else "Golem defeated. Collect the Clockwork crystal on the right."
	return super.status()
