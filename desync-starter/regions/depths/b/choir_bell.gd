extends Node2D
## Stable device numbers identify the bells even when the lamps lie.

const Cues := preload("res://regions/depths/a/depths_cues.gd")

@export var bell_id: StringName
@export var cue_id: StringName
@export_range(1, 4) var number := 1

var _struck_left := 0.0
var _lit_left := 0.0
var _lamp: Label
var _gem: AnimatedSprite2D

func _ready() -> void:
	_lamp = Cues.caption(self, Vector2(0, -74), "LIT")
	_lamp.hide()
	_gem = Cues.gem(self, Vector2(0, -38), &"timeline")
	Cues.caption(self, Vector2(0, -15), str(number), 14)

func strike() -> void:
	_struck_left = 0.4

func light(seconds: float) -> void:
	_lit_left = seconds

func tick(dt: float) -> void:
	_struck_left = maxf(0.0, _struck_left - dt)
	_lit_left = maxf(0.0, _lit_left - dt)
	_lamp.visible = _lit_left > 0.0
	_gem.modulate = Color(2, 2, 2) if _lit_left > 0.0 or _struck_left > 0.0 else Color.WHITE
