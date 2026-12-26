extends Node2D
## Visual equivalents for the supplied cue IDs. No audio assets are bundled.

signal cue_emitted(cue_id: StringName, source_id: StringName, source_position: Vector2, order: int)

const Surface := preload("res://regions/depths/a/echo_surface.gd")
const ECHO_NEAR := &"depths.echo.near"
const ECHO_FAR := &"depths.echo.far"
const ECHO_FRAGILE := &"depths.echo.fragile"
const STEP_LEFT := &"depths.step.left"
const STEP_RIGHT := &"depths.step.right"
const STONE_WARNING := &"depths.stone.warning"
const CAPTIONS := {
	ECHO_NEAR: "Near", ECHO_FAR: "Far", ECHO_FRAGILE: "Fragile",
	STEP_LEFT: "< Step", STEP_RIGHT: "Step >", STONE_WARNING: "Jump!",
}

var echoes := PackedStringArray()
var _markers: Array[Dictionary] = []

static func caption(parent: Node, at: Vector2, message: String, font_size := 11) -> Label:
	var label := Label.new()
	label.text = message
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(128, 18)
	label.position = at - Vector2(64, 9)
	label.z_index = 10
	parent.add_child(label)
	return label

static func gem(parent: Node, at: Vector2, clip: StringName) -> AnimatedSprite2D:
	var icon := AnimatedSprite2D.new()
	icon.sprite_frames = preload("res://visuals/crystal_frames.tres")
	icon.position = at
	parent.add_child(icon)
	icon.play(clip)
	return icon

func emit_cue(cue_id: StringName, source: CanvasItem, order: int = 0, show_marker: bool = true) -> void:
	var at := source.get_global_transform().origin
	var source_id: StringName = source.surface_id if source is Surface else source.name
	cue_emitted.emit(cue_id, source_id, at, order)
	if not show_marker or not CAPTIONS.has(cue_id):
		return
	if order:
		echoes.append(CAPTIONS[cue_id])
	var is_step := cue_id == STEP_LEFT or cue_id == STEP_RIGHT
	var message := str(order) + " " if order else ""
	var offset := -32 if is_step else (8 if order else -58)
	var marker := caption(self, to_local(at) + Vector2(0, offset), message + CAPTIONS[cue_id])
	_markers.append({"label": marker, "left": 0.4 if is_step else (1.5 if order else 0.7)})

func tick(dt: float) -> void:
	for i in range(_markers.size() - 1, -1, -1):
		_markers[i].left -= dt
		if _markers[i].left <= 0.00001:
			_markers[i].label.queue_free()
			_markers.remove_at(i)
