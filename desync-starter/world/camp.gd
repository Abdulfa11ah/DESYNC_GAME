extends PlayArea

signal finished

func enter(state: RunState, tuning: MovementConfig) -> void:
	super.enter(state, tuning)
	for pit in $Pits.get_children():
		var key: StringName = pit.destination
		var hint := "Drop in"
		if session.has_crystal(key):
			hint = "Collected"
			pit.label.modulate = Color("89ffd3")
		elif session.waiting(key):
			hint = "Crystal waiting"
			pit.label.modulate = Color("ffdb83")
		pit.label.text = RunState.TITLES[key] + "\n" + hint
		var gem: AnimatedSprite2D = $GateCrystals.get_node(NodePath(key))
		if session.has_crystal(key):
			gem.play(key)
		else:
			gem.modulate.a = 0.32
	$Gates/Final/Label.position.y = -91
	$Gates/Final/Label.text = "E   Open gate" if session.can_finish() else "Gate locked  %d/4" % session.crystals.size()

func crossed_pit(previous: Rect2, current: Rect2) -> bool:
	for pit in $Pits.get_children():
		if pit.crossed(previous, current):
			travel_requested.emit(pit.destination)
			return true
	return false

func use_gate(_destination: StringName) -> void:
	if player.grounded and session.can_finish():
		session.game_complete = true
		$Gates/Final/Label.text = "Gate open"
		$GateDoor.hide()
		finished.emit()

func status() -> String:
	if not session: return ""
	if session.game_complete: return "Gate open"
	if $Gates/Final.contains(player.bounds()):
		if session.can_finish(): return "E   Open the gate"
		var missing := PackedStringArray()
		for key in RunState.REGIONS:
			if not session.has_crystal(key): missing.append(RunState.TITLES[key])
		return "Missing  " + "  /  ".join(missing)
	return "Drop in to enter     •     Jump across to skip"
