class_name GameInput
extends Node

const ACTIONS = [&"move_left", &"move_right", &"jump", &"dash", &"interact", &"ability", &"retry", &"pulse", &"melee", &"ranged"]
var held := {}
var edges := {}

func capture(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	for action in ACTIONS:
		if event.is_action_pressed(action):
			held[event.keycode] = action
			edges[action] = true
		elif event.is_action_released(action):
			held.erase(event.keycode)

func consume() -> Dictionary:
	var frame := edges
	edges = {}
	var down := held.values()
	frame.axis = int(&"move_right" in down) - int(&"move_left" in down)
	frame.jump_held = &"jump" in down
	return frame

func clear() -> void:
	held.clear()
	edges.clear()
	for action in ACTIONS:
		Input.action_release(action)
