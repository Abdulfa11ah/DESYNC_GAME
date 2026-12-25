class_name ShapeBounds
extends RefCounted

# All fixture shapes use positive-sized axis-aligned rectangles.
static func of(node: CollisionShape2D) -> Rect2:
	var rect := node.shape as RectangleShape2D
	assert(rect and node.global_transform.x.is_equal_approx(Vector2.RIGHT) and node.global_transform.y.is_equal_approx(Vector2.DOWN))
	return Rect2(node.global_position - rect.size * 0.5, rect.size)
