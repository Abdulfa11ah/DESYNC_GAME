class_name EchoBuffer
extends RefCounted

const CAPACITY := 360
var positions := PackedVector2Array()
var facing := PackedInt32Array()
var clips: Array[StringName] = []
var frames := PackedInt32Array()
var count := 0
var write := 0

func _init() -> void:
	positions.resize(CAPACITY)
	facing.resize(CAPACITY)
	clips.resize(CAPACITY)
	frames.resize(CAPACITY)

func record(point: Vector2, direction: int, animation: StringName, frame: int) -> void:
	positions[write] = point
	facing[write] = direction
	clips[write] = animation
	frames[write] = frame
	count = mini(CAPACITY, count + 1)
	write = (write + 1) % CAPACITY

func snapshot() -> EchoBuffer:
	var result := EchoBuffer.new()
	for i in count:
		var slot := (write + CAPACITY - count + i) % CAPACITY
		result.record(positions[slot], facing[slot], clips[slot], frames[slot])
	return result
