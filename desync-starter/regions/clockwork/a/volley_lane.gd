@tool
extends Node2D
## One human-authored lane. Drag Start, End and Align; the preview follows.

var box_size := Vector2(32, 8)
var lit := false:
	set(value):
		if lit != value:
			lit = value
			if Engine.is_editor_hint():
				queue_redraw()
			elif has_node("Align/Prompt"):
				$Align/Prompt.text = "LOCK" if lit else "Wait"
				$Align/Prompt.modulate = Color("92f5d4") if lit else Color.WHITE


func valid() -> bool:
	return has_node("Start") and has_node("End") and has_node("Align")


func start() -> Vector2:
	return $Start.position


func finish() -> Vector2:
	return $End.position


func align() -> Vector2:
	return $Align.position


## Pixels from Start to Align, or -1 when Align is not on the lane.
func align_distance() -> float:
	var on_lane := Geometry2D.get_closest_point_to_segment(align(), start(), finish())
	return start().distance_to(on_lane) if on_lane.distance_to(align()) < 0.5 else -1.0


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint() or not valid():
		return
	draw_line(start(), finish(), Color(1, 1, 1, 0.15), 1.0)
	var rect := Rect2(align() - box_size * 0.5, box_size).grow(1)
	draw_rect(rect, Color(1, 0.95, 0.3) if lit else Color(1, 1, 1, 0.35), false, 2.0 if lit else 1.0)
