extends PlayArea
## Passes the run session and recovery markers between the host and the eras.

@onready var eras = $Mechanic


func _ready() -> void:
	eras.recovery_reached.connect(
		func(marker: StringName) -> void: checkpoint_reached.emit(marker))


func enter(state: RunState, tuning: MovementConfig) -> void:
	super(state, tuning)
	eras.bind_session(state)

# Show the full arena so even the far debris lanes are readable.
func follow() -> void:
	super.follow()
	if has_node("SectionB") and eras.guardian.engaged:
		camera.position.x = width - 240.0
