extends Node2D
## A wheel of level platforms orbiting a centre. Teeth never rotate, so the
## rectangle colliders stay axis-aligned and match what is drawn.

const ClockField := preload("res://regions/clockwork/a/clock_field.gd")
const MAX_STEP := 2.0

@export_enum("Grey 0x:0", "Blue 0.25x:1", "White 1x:2", "Orange 2x:3", "Red 4x:4") var kind := 2
@export var base_speed := 0.8 ## radians per second at 1x
@export var radius := 48.0
@export_range(0, 360) var start_degrees := 0.0

var angle := 0.0
var frozen := false ## Owned by the giant clock: at most one gear.

@onready var teeth: Array = $Teeth.get_children()

func _ready() -> void:
	reset()

func reset() -> void:
	angle = wrapf(deg_to_rad(start_degrees), 0.0, TAU)
	for i in teeth.size():
		teeth[i].position = _offset(angle, i)
		teeth[i].force_update_transform()

## True if any tooth is within tolerance of the landing angle, across 0/360 too.
func aligned(landing: float, tolerance: float) -> bool:
	for i in teeth.size():
		if absf(angle_difference(angle + i * TAU / teeth.size(), landing)) <= tolerance:
			return true
	return false

func step(dt: float, player: Runner) -> void:
	if frozen:
		return
	var turn: float = base_speed * ClockField.RATES[kind] * dt
	var count := maxi(1, ceili(absf(turn) * radius / MAX_STEP))
	for i in count:
		if not _turn(angle + turn / count, player):
			return # A player is in the way: wait.

func _offset(at: float, index: int) -> Vector2:
	return Vector2.from_angle(at + index * TAU / teeth.size()) * radius

## All teeth move together or none do.
func _turn(next: float, player: Runner) -> bool:
	var body := player.bounds()
	var rider := -1
	for i in teeth.size():
		var top: Rect2 = teeth[i].bounds()
		var riding := player.velocity.y >= 0.0 and absf(body.end.y - top.position.y) <= 1.0 \
			and body.end.x > top.position.x and body.position.x < top.end.x
		if riding and rider < 0:
			rider = i
		elif Rect2(top.position + _offset(next, i) - teeth[i].position, top.size).intersects(body):
			return false
	if rider >= 0 and not teeth[rider]._move(_offset(next, rider), player):
		return false
	for i in teeth.size():
		if i != rider:
			teeth[i].position = _offset(next, i)
			teeth[i].force_update_transform()
	angle = wrapf(next, 0.0, TAU)
	return true
