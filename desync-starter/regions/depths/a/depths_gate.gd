extends Node2D
# A barrier the region opens: drain, lure route and the Section 3 threshold.

@export var size := Vector2(16, 320)
@onready var art: TileMapLayer = $Tiles
@export_flags_2d_physics var solid_layer := 1

var _shape: CollisionShape2D
var _open := false


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var body := StaticBody2D.new()
	body.collision_layer = solid_layer
	body.collision_mask = 0
	_shape = CollisionShape2D.new()
	_shape.shape = rect
	_shape.disabled = _open
	body.add_child(_shape)
	add_child(body)


func set_open(open: bool) -> void:
	_open = open
	if _shape != null:
		_shape.disabled = open
	if art != null:
		art.visible = not open
