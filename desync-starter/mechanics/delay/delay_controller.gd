extends RegionMechanic

enum Phase { IDLE, PENDING, WAITING_CLEAR, ACTIVE }
@export var delay_ticks := 180
@export var active_ticks := 240
@onready var player: Runner = $"../Player"
@onready var bridge: SolidGroup = $"../Bridge"
@onready var switch_zone: FixtureZone = $"../Switch"
var phase := Phase.IDLE
var left := 0

func _ready() -> void:
	_set_phase(Phase.IDLE, 0)

func _set_phase(next: Phase, ticks: int) -> void:
	phase = next
	left = ticks
	var active := phase == Phase.ACTIVE
	player.use_terrain(1 | bridge.collision_layer if active else 1)
	bridge.display(active)

func before_move(frame: Dictionary) -> void:
	match phase:
		Phase.IDLE:
			if frame.get("interact", false) and switch_zone.contains(player.bounds()):
				_set_phase(Phase.PENDING, delay_ticks)
		Phase.PENDING, Phase.WAITING_CLEAR:
			left = maxi(0, left - 1)
			if not left:
				if bridge.intersects(player.bounds()):
					_set_phase(Phase.WAITING_CLEAR, 0)
				else:
					_set_phase(Phase.ACTIVE, active_ticks)
		Phase.ACTIVE:
			left -= 1
			if not left:
				_set_phase(Phase.IDLE, 0)

func status() -> String:
	match phase:
		Phase.ACTIVE: return "Cross now   %.1f s" % (ceilf(left / 6.0) / 10)
		Phase.PENDING: return "Bridge in   %.1f s" % (ceilf(left / 6.0) / 10)
		Phase.WAITING_CLEAR: return "Clear the bridge"
		_: return "E  Activate bridge" if switch_zone.contains(player.bounds()) else "Delay"
