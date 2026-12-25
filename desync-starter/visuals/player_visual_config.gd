class_name PlayerVisualConfig
extends Resource

@export var frames: SpriteFrames
@export var offset := Vector2(0, -16)
@export var faces_right := true
@export var aliases: Dictionary[StringName, StringName] = {&"dash": &"run"}
