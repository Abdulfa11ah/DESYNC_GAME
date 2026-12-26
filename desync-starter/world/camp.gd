extends PlayArea

var run: RunState

func enter(session: RunState, tuning: MovementConfig) -> void:
	run = session
	super.enter(session, tuning)
	_update_portal()

func _update_portal() -> void:
	var text := "E  The Core"
	if run.game_complete:
		text = "Portal closed"
	elif run.rescue_pending:
		text = "E  Close portal"
	elif not run.can_enter_core():
		text = "Core needs 3 crystals"
	$Gates/core/Label.text = text

func use_gate(destination: StringName) -> void:
	if destination != &"core" or run.can_enter_core():
		super.use_gate(destination)
	elif run.rescue_pending and run.rescue_arrived:
		run.game_complete = true
		run.rescue_pending = false
		_update_portal()

func status() -> String:
	if run == null:
		return ""
	if run.game_complete:
		return "Rescue complete. Portal closed."
	if run.rescue_pending:
		return "Rescued! Press E at the Core to close the portal."
	if $Gates/core.contains(player.bounds()) and not run.can_enter_core():
		return "Collect all three crystals to open the Core."
	return super.status()
