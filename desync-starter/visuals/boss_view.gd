extends Node2D
## Foot-anchored presentation only. Encounter physics never read animation frames.
const GEOMETRY := {
	&"clockwork": Vector2(46, 70),
	&"timeline": Vector2(30, 63),
	&"depths": Vector2(48, 63),
}
var sprite: AnimatedSprite2D
var anchor := Vector2.ZERO

func configure(id: StringName, height: float) -> void:
	var path := "res://visuals/bosses/%s.tres" % id
	if not ResourceLoader.exists(path):
		if OS.is_debug_build():
			var diagnostic := Label.new()
			diagnostic.text = "Missing " + str(id)
			diagnostic.position = Vector2(-36, -height)
			add_child(diagnostic)
		else:
			push_error("Missing boss resource " + path)
		return
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = load(path)
	var metrics: Vector2 = GEOMETRY[id]
	var size := sprite.sprite_frames.get_frame_texture(&"idle", 0).get_size()
	sprite.scale = Vector2.ONE * (height / metrics.x)
	anchor = Vector2(0, 0.5 * size.y - metrics.y)
	sprite.offset = anchor
	add_child(sprite)
	show_pose(&"idle", -1)

func show_pose(pose: StringName, facing: int) -> void:
	if not sprite:
		return
	sprite.flip_h = facing < 0
	var clip := pose if sprite.sprite_frames.has_animation(pose) else &"idle"
	if sprite.animation != clip:
		sprite.play(clip)
	elif clip == &"idle" and not sprite.is_playing():
		sprite.play(clip)
