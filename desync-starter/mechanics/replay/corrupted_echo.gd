extends Node2D
## A separate snapshot. The hostile actor never enters plate or pickup queries.
enum Phase { DORMANT, RECORD, WARNING, REPLAY, OPENING, DEFEATED }

@export_range(30, 360) var record_ticks := 180
@export var warning_ticks := 60
@export var opening_ticks := 120
@export var hits := 3
@onready var area: PlayArea = get_parent()
var phase := Phase.DORMANT
var samples := EchoBuffer.new()
var remaining := 0
var cursor := 0
var left := 0
var previous := Vector2.ZERO

func begin() -> void:
	remaining = hits
	_record()

func _record() -> void:
	hide()
	samples = EchoBuffer.new()
	phase = Phase.RECORD
	left = record_ticks

func _display(i: int) -> void:
	global_position = samples.positions[i]
	$View.show_sample(samples.facing[i], samples.clips[i], samples.frames[i])

func tick(strike: bool, previous_body: Rect2) -> void:
	var player := area.player
	match phase:
		Phase.RECORD:
			samples.record(player.global_position, player.facing, area.view.sprite.animation, area.view.sprite.frame)
			left -= 1
			if left <= 0:
				phase = Phase.WARNING
				left = warning_ticks
				_display(0)
				modulate.a = 0.72
				$Name.text = "Move away!"
				show()
		Phase.WARNING:
			left -= 1
			if left <= 0:
				phase = Phase.REPLAY
				cursor = 0
				previous = global_position
				modulate.a = 1.0
				$Name.text = "Corrupted echo"
		Phase.REPLAY:
			_display(cursor)
			var bounds := player.bounds()
			var enemy := Rect2(previous + bounds.position - player.global_position, bounds.size)
			if ShapeBounds.swept_overlap(previous_body, bounds.position - previous_body.position, enemy, global_position - previous):
				area.retry_requested.emit()
				return
			cursor += 1
			previous = global_position
			if cursor == samples.count:
				phase = Phase.OPENING
				left = opening_ticks
				global_position.y = area.get_node("Spawns/Arena").global_position.y
				$Name.text = "J   Strike"
		Phase.OPENING:
			$View.advance(-player.facing, &"idle", 1.0 / Engine.physics_ticks_per_second)
			var offset := global_position - player.global_position
			if strike and absf(offset.x) <= 48 and absf(offset.y) <= 42 and offset.x * player.facing >= -6:
				remaining -= 1
				if remaining == 0:
					phase = Phase.DEFEATED
					hide()
					area.complete_boss()
				else:
					_record()
				return
			left -= 1
			if left <= 0:
				_record()

func status() -> String:
	var hp := "Corrupted echo   %d/%d     " % [remaining, hits]
	match phase:
		Phase.RECORD: return hp + "Recording your path   %.1fs" % (left / 60.0)
		Phase.WARNING: return hp + "Step away from the copy!"
		Phase.REPLAY: return hp + "Dodge your replay"
		Phase.OPENING: return hp + "Face it up close   J   %.1fs" % (left / 60.0)
	return ""
