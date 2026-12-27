extends Panel

signal resume_requested
signal return_requested
signal restart_confirmed

const HELP := {
	&"camp": "Walk into a pit to enter its world. Jump across to skip it. Each pit has a safe landing on the far side.\n\nDefeat each boss and touch its crystal. At 4/4, go right to the gate and press E.",
	&"dunes": "Stand on plate A, then press Q and run to B. Your friendly echo holds the first plate.\n\nThe corrupted echo records three seconds. Step away from its start, dodge the replay and press J up close when it stops.",
	&"timeline": "Q cycles through Past, Present and Future. Plant in Past. Move the crane and ride the lift in Present.\n\nDodge the Future hammer and inspect its mark with E. Cut that feed in Past. Dodge and strike with J in Present.",
	&"depths": "Pulse to reveal stones. Jump off fragile stones quickly. Lure the pursuer onto the cracked tile. Copy the numbered bell sequence, ignoring the lamps.\n\nDodge, then press F in recovery. Face the open bell and press J or K. Jump for the high bell.",
	&"clockwork": "Pass the hammer as it rises. Press E at the lever, then E when all shots align. Climb them. Face a gear on a hub and press Q at OK. Use E to repair.\n\nFreeze the Golem’s shot with Q at LOCK. Face it up close and press J."
}
const MINT := "[color=#92f5d4]"
const GOLD := "[color=#ffd17c]"
const END := "[/color]"
var region: PlayArea
var page := "Map"

func _ready() -> void:
	$Options/Resume.pressed.connect(resume_requested.emit)
	$Options/Camp.pressed.connect(return_requested.emit)
	$Options/Restart.pressed.connect(confirm.bind(true))
	$Confirm/Cancel.pressed.connect(confirm.bind(false))
	$Confirm/Restart.pressed.connect(restart_confirmed.emit)
	$Victory/Restart.pressed.connect(restart_confirmed.emit)
	for tab in ["Map", "Controls", "Help"]:
		$Options.get_node(tab).pressed.connect(select.bind(tab))

func open_menu(level: PlayArea, busy: bool) -> void:
	region = level
	$Victory.hide()
	$Options/Camp.disabled = busy or level.id == &"camp"
	$Options/Restart.disabled = busy
	confirm(false)
	select("Map")
	$Options/Resume.grab_focus()

func confirm(value: bool) -> void:
	$Options.visible = not value
	$Guide.visible = not value
	$Confirm.visible = value
	if value:
		$Confirm/Cancel.grab_focus()
	else:
		$Options/Restart.grab_focus()

func escape() -> void:
	if $Confirm.visible:
		confirm(false)
	elif page != "Map":
		select("Map")
		$Options/Resume.grab_focus()
	else:
		resume_requested.emit()

func show_victory() -> void:
	show()
	$Options.hide()
	$Guide.hide()
	$Confirm.hide()
	$Victory.show()
	$Victory/Restart.grab_focus()

func select(tab: String) -> void:
	page = tab
	var run := region.session
	for item in ["Map", "Controls", "Help"]:
		$Options.get_node(item).modulate = Color("92f5d4") if item == tab else Color.WHITE
	match tab:
		"Map":
			$Guide/Title.text = "Camp map      %d/4 crystals" % run.crystals.size()
			var text := MINT + "Here   " + region.title + END + "\n"
			text += "From the campfire, heading right\n\n[table=2]"
			for i in RunState.REGIONS.size():
				var key: StringName = RunState.REGIONS[i]
				var state := "Open pit"
				if run.has_crystal(key): state = MINT + "Collected" + END
				elif run.waiting(key): state = GOLD + "Crystal waiting" + END
				elif key == region.id: state = "In progress"
				text += "[cell]%d    %s[/cell][cell]%s[/cell]" % [i + 1, RunState.TITLES[key], state]
			text += "[cell]       Final gate[/cell][cell]" + (MINT + "Unlocked" + END if run.can_finish() else "Locked") + "[/cell][/table]"
			$Guide/Info.text = text + "\n" + (GOLD + "Checkpoint   " + str(run.checkpoint).replace("_"," ") + END if region.id != &"camp" else "Drop into a pit or jump across it.")
		"Controls":
			$Guide/Title.text = "Controls"
			var text := "[table=2]"
			for row in [[&"move_left", "Move"], [&"jump","Jump / air jump / wall jump"], [&"dash","Dash"], [&"interact","Use / exit"], [&"ability","World ability"], [&"pulse","Pulse in Depths"], [&"melee","Strike"], [&"ranged","Shoot in Depths"], [&"retry","Retry checkpoint"], [&"pause","Menu / back"]]:
				var keys := _binding(row[0])
				if row[0] == &"move_left": keys = "A D / arrows" if keys == "A / Left" else keys + "  " + _binding(&"move_right")
				text += "[cell]" + MINT + keys + END + "[/cell][cell]" + row[1] + "[/cell]"
			$Guide/Info.text = text + "[/table]"
		"Help":
			$Guide/Title.text = "How to play"
			var hint: String = HELP[region.id]
			if run.waiting(region.id): hint = "Boss defeated. Walk over the crystal. If you leave first, the same pit will take you back to it."
			$Guide/Info.text = MINT + region.title + END + "\n" + hint + "\n\n" + GOLD + "Hold toward a wall to slide. Jump to push off." + END

func _binding(action: StringName) -> String:
	var keys := PackedStringArray()
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append(OS.get_keycode_string(event.keycode))
	return " / ".join(keys)
