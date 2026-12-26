class_name RunState
extends RefCounted

# Required Core keys. Bonus crystals are separate from the keys. Main.AREAS owns the travel destinations.
const REGIONS = [&"forest", &"dunes", &"mirror"]
const BONUS_FLAGS = {&"timeline": &"timeline.guardian", &"sound": &"depths.choir"}
var region: StringName = &"camp"
var checkpoint: StringName = &"Entry"
var crystals: Dictionary[StringName, bool] = {}
var flags: Dictionary[StringName, bool] = {}

var rescue_pending := false
var rescue_arrived := false
var game_complete := false

func has_flag(key: StringName) -> bool:
	return flags.has(key)

func set_flag(key: StringName) -> void:
	flags[key] = true

func award(id: StringName) -> bool:
	if id not in REGIONS and not (id in BONUS_FLAGS and has_flag(BONUS_FLAGS[id])):
		return false
	if crystals.has(id):
		return false
	crystals[id] = true
	return true

func has_crystal(id: StringName) -> bool:
	return crystals.has(id)

func can_enter_core() -> bool:
	return not game_complete and not rescue_pending and REGIONS.all(has_crystal)

func core_entry() -> StringName:
	if has_flag(&"core.door"):
		return &"after_door"
	if has_flag(&"core.pin"):
		return &"pre_door"
	return &"mid" if has_flag(&"core.crossing") else &"from_camp"
