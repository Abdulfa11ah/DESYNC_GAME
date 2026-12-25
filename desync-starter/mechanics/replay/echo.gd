extends Node2D

func display(history: EchoBuffer, index: int) -> void:
	global_position = history.positions[index]
	$View.show_sample(history.facing[index], history.clips[index], history.frames[index])
	show()

func feet() -> Rect2:
	return ShapeBounds.of($FootSensor/Shape)
