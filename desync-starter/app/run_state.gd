class_name RunState
extends RefCounted

# Ordered from the campfire to the final gate.
const REGIONS := [&"depths", &"timeline", &"clockwork", &"dunes"]
const TITLES := {&"depths": "Echoing Depths", &"timeline": "Fractured Timeline",
	&"clockwork": "Clockwork Ruins", &"dunes": "Echoing Dunes"}
const BOSSES := {&"depths": &"depths.choir", &"timeline": &"timeline.guardian",
	&"clockwork": &"clockwork.golem", &"dunes": &"dunes.echo"}

var region: StringName = &"camp"
var checkpoint: StringName = &"Entry"
var crystals: Dictionary[StringName, bool] = {}
var flags: Dictionary[StringName, bool] = {}
var game_complete := false

func has_flag(key: StringName) -> bool:
	return flags.has(key)

func set_flag(key: StringName) -> void:
	flags[key] = true

func boss_defeated(id: StringName) -> bool:
	return BOSSES.has(id) and has_flag(BOSSES[id])

func mark_boss_defeated(id: StringName) -> bool:
	if not BOSSES.has(id) or boss_defeated(id):
		return false
	set_flag(BOSSES[id])
	return true

func award(id: StringName) -> bool:
	if not boss_defeated(id) or has_crystal(id):
		return false
	crystals[id] = true
	return true

func has_crystal(id: StringName) -> bool:
	return crystals.has(id)

func waiting(id: StringName) -> bool:
	return boss_defeated(id) and not has_crystal(id)

func can_finish() -> bool:
	return not game_complete and REGIONS.all(has_crystal)

func arrival(id: StringName) -> StringName:
	if id == &"camp":
		return region if region in REGIONS else &"Entry"
	if waiting(id):
		return &"Reward"
	if has_flag(&"drain_open"):
		if region == &"depths" and id == &"clockwork":
			return &"from_depths"
		if region == &"clockwork" and id == &"depths":
			return &"from_clockwork"
	if id == &"timeline":
		if has_flag(&"timeline.summit"): return &"Summit"
		if has_flag(&"timeline.crossed"): return &"Crossed"
	if not has_crystal(id):
		if id == &"depths" and has_flag(&"depths.bells"): return &"depths_arena"
		if id == &"clockwork":
			if has_flag(&"clockwork.gears"): return &"Arena"
			if has_flag(&"clockwork.volley"): return &"Retry"
		if id == &"dunes" and has_flag(&"dunes.door"): return &"Arena"
	return &"Entry"
