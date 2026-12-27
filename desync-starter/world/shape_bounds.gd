class_name ShapeBounds
extends RefCounted

# All fixture shapes use positive-sized axis-aligned rectangles.
static func of(node: CollisionShape2D) -> Rect2:
	var rect := node.shape as RectangleShape2D
	assert(rect and node.global_transform.x.is_equal_approx(Vector2.RIGHT) and node.global_transform.y.is_equal_approx(Vector2.DOWN))
	return Rect2(node.global_position - rect.size * 0.5, rect.size)

## Exact test for two boxes in straight-line motion. Touching edges do not count.
static func swept_overlap(a: Rect2, a_move: Vector2, b: Rect2, b_move: Vector2) -> bool:
	var start := a.get_center() - b.get_center()
	var move := a_move - b_move
	var reach := (a.size + b.size) * 0.5
	var enter := 0.0
	var leave := 1.0
	for axis in 2:
		if is_zero_approx(move[axis]):
			if absf(start[axis]) >= reach[axis]:
				return false
		else:
			var near: float = (-reach[axis] - start[axis]) / move[axis]
			var far: float = (reach[axis] - start[axis]) / move[axis]
			enter = maxf(enter, minf(near, far))
			leave = minf(leave, maxf(near, far))
	return enter < leave
