class_name PlayerView
extends Node2D

@export var appearance: PlayerVisualConfig
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var elapsed := 0.0

func _ready() -> void:
	sprite.sprite_frames = appearance.frames
	sprite.position = appearance.offset
	sprite.pause()

func show_sample(direction: int, animation: StringName, index: int) -> void:
	sprite.flip_h = (direction > 0) != appearance.faces_right
	sprite.animation = animation
	sprite.frame = index

func advance(direction: int, pose: StringName, dt: float) -> void:
	var clip: StringName = appearance.aliases.get(pose, pose)
	var frames := appearance.frames
	if not frames.has_animation(clip):
		clip = &"idle"
	if sprite.animation != clip:
		elapsed = 0
		show_sample(direction, clip, 0)
	var index := sprite.frame
	elapsed += dt * frames.get_animation_speed(clip)
	while elapsed >= frames.get_frame_duration(clip, index):
		elapsed -= frames.get_frame_duration(clip, index)
		if index + 1 < frames.get_frame_count(clip):
			index += 1
		elif frames.get_animation_loop(clip):
			index = 0
		else:
			elapsed = 0
	show_sample(direction, clip, index)
