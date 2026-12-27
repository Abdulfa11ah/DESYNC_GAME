extends FixtureZone

@export var destination: StringName
@onready var label: Label = $Label

func crossed(previous: Rect2, current: Rect2) -> bool:
	var zone := ShapeBounds.of($Shape)
	var line := zone.position.y
	if previous.end.y >= line or current.end.y < line:
		return false
	var at := inverse_lerp(previous.end.y, current.end.y, line)
	var x := lerpf(previous.position.x, current.position.x, at)
	return x < zone.end.x and x + current.size.x > zone.position.x

func _process(_delta: float) -> void:
	# A clipped destination name at the edge of the camera is hard to read.
	var x := get_global_transform_with_canvas().origin.x
	var margin := minf(x, get_viewport_rect().size.x - x)
	label.modulate.a = smoothstep(58.0, 86.0, margin)
