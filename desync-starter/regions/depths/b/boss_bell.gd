extends Area2D
# Hit target for one of the guardian's three bells. Solid to attacks only while exposed.
# Shared melee and ranged code calls take_hit(amount, source) on the area it touches.

signal struck(index: int)

var index := 0
var exposed := false
var _shape: CollisionShape2D


func setup(new_index: int, hit_layer: int, radius: float) -> void:
	index = new_index
	collision_layer = hit_layer
	collision_mask = 0
	monitoring = false
	var rect := RectangleShape2D.new()
	rect.size = Vector2.ONE * radius * 2.0
	_shape = CollisionShape2D.new()
	_shape.shape = rect
	_shape.disabled = true
	add_child(_shape)


func set_exposed(value: bool) -> void:
	exposed = value
	_shape.disabled = not value


func take_hit(_amount: int, _source: Node) -> bool:
	if not exposed:
		return false
	set_exposed(false)  # One hit per opening, even before the shape is disabled.
	struck.emit(index)
	return true
