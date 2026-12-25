extends FixtureZone
@export var destination: StringName = &"camp"
@export var title := "Camp"
func _ready() -> void:
	$Label.text = "E  " + title
