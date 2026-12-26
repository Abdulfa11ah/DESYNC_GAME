extends PlayArea

const REPAIR := &"clockwork.gears"

func enter(session: RunState, tuning: MovementConfig) -> void:
	super.enter(session, tuning)
	$Gates/Drain.visible = session.has_flag(&"drain_open")
	$Clock.repaired = session.has_flag(REPAIR)
	if not $Clock.repaired and not $Clock.gears_repaired.is_connected(_repair):
		$Clock.gears_repaired.connect(_repair.bind(session), CONNECT_ONE_SHOT)
	_show_repair()

func _repair(session: RunState) -> void:
	session.set_flag(REPAIR)
	_show_repair()

func _show_repair() -> void:
	$Gates/Exit.visible = $Clock.repaired
	$Clock/ResetLever/Label.visible = not $Clock.repaired
	$Clock/MasterLever/Label.text = "Repaired" if $Clock.repaired else "E  Repair"
