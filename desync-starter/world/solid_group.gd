class_name SolidGroup
extends StaticBody2D

func intersects(rect: Rect2) -> bool:
	for item in get_children():
		if item is CollisionShape2D and not item.disabled and ShapeBounds.of(item).intersects(rect):
			return true
	return false

func display(active: bool, faint := false) -> void:
	visible = active or faint
	modulate.a = 1.0 if active else 0.25
