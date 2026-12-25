class_name FixtureZone
extends Area2D

# Static triggers are sampled after the player step to avoid deferred overlap lists.
func contains(rect: Rect2) -> bool:
	return ShapeBounds.of($Shape).intersects(rect)
