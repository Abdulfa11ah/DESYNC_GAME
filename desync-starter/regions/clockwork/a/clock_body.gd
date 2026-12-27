extends StaticBody2D
## A moving hazard that becomes a step when its clock stops.
## The safety rule lives only here, so rounds and hammers behave the same:
##   moving  -> no collision, hurts once it has been clear of the player
##   stopped -> never hurts, turns solid once it is clear of the player

const ARM_CLEARANCE := 4.0 ## Gap needed after launch or thaw before it can hurt.

var art := Sprite2D.new()
var size: Vector2
var stopped := false
var solid := false
var armed := false
var warning := false: ## Telegraph before launch: visible and harmless.
	set(value):
		warning = value
		_sync_view()


func _init(box_size := Vector2(32, 8)) -> void:
	size = box_size
	collision_layer = 0
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	art.texture = preload("res://art/cave_desert/terrain.png")
	art.region_enabled = true
	art.region_rect = Rect2(384, 0, 32, 16)
	art.scale = size / art.region_rect.size
	add_child(art)
	_sync_view()


func box() -> Rect2:
	return Rect2(global_position - size * 0.5, size)


func clear() -> void:
	stopped = false
	solid = false
	armed = false
	warning = false
	collision_layer = 0


## Call whenever the local rate may have changed. `hero` is the player's box now.
func settle(now_stopped: bool, hero: Rect2) -> void:
	if now_stopped != stopped:
		stopped = now_stopped
		armed = false
		_sync_view()
	var value := stopped and (solid or not hero.intersects(box()))
	if value != solid:
		solid = value
		collision_layer = 1 if solid else 0
		_sync_view()


## Moves to `target` while the player moves from `from` to `to`. True on contact.
func sweep(target: Vector2, from: Rect2, to: Rect2) -> bool:
	var start := box()
	var delta := target - position
	position = target
	force_update_transform() # The physics server must see it this tick.
	if stopped:
		return false
	if not armed and not from.intersects(start.grow(ARM_CLEARANCE)):
		armed = true
		_sync_view()
	return armed and ShapeBounds.swept_overlap(from, to.position - from.position, start, delta)


func _sync_view() -> void:
	# Same approved stone tile as the giant clock. Labels carry timing cues.
	if warning:
		art.modulate = Color(1, 0.92, 0.42, 0.65)
	elif stopped:
		art.modulate = Color(0.55, 1, 1, 1.0 if solid else 0.45)
	else:
		art.modulate = Color(1, 0.52, 0.27)
