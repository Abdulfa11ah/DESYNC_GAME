class_name RunState
extends RefCounted

const REGIONS = [&"forest", &"dunes", &"mirror"]
var region: StringName = &"camp"
var checkpoint: StringName = &"Entry"
var crystals: Dictionary[StringName, bool] = {}

func award(id: StringName) -> bool:
	if id not in REGIONS or crystals.has(id):
		return false
	crystals[id] = true
	return true
