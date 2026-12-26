extends "res://regions/depths/a/echo_surface.gd"
# Holds the player; breaks once under the pursuer's real body.

@export var restore_after := 4.0  ## Reopens the way back after a lure.

var pursuer: CharacterBody2D
var _used := false


func _shows_cracks() -> bool:
	return true


func tick(delta: float) -> void:
	super(delta)
	if _used or pursuer == null:
		return
	if not pursuer.is_chasing() or not pursuer.is_on_floor():
		return
	var feet: Vector2 = to_local(pursuer.global_position + Vector2(0, pursuer.body_size.y * 0.5))
	if absf(feet.x) <= size.x * 0.5 and absf(feet.y + size.y * 0.5) <= 6.0:
		_used = true
		collapse(restore_after)
		pursuer.fall()
