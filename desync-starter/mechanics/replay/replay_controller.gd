extends RegionMechanic

const PLAYER := 1
const ECHO := 2
@onready var player: Runner = $"../Player"
@onready var view: PlayerView = $"../Player/View"
@onready var echo = $"../Echo"
@onready var a: FixtureZone = $"../PlateA"
@onready var b: FixtureZone = $"../PlateB"
@onready var door: SolidGroup = $"../Door"

@onready var area: PlayArea = get_parent()
@onready var boss = $"../Corrupted"
var previous_body: Rect2
var strike := false
var history := EchoBuffer.new()
var replay: EchoBuffer
var cursor := 0
var latched := false
var occupants_a := 0
var occupants_b := 0

func _ready() -> void:
	player.use_terrain(1 | door.collision_layer)
	_labels()

func before_move(frame: Dictionary) -> void:
	previous_body = player.bounds()
	strike = frame.get("melee", false)
	if replay and cursor == replay.count:
		# The last sample was visible for exactly one physics interval.
		echo.hide()
		replay = null
		cursor = 0
		occupants_a &= PLAYER
		occupants_b &= PLAYER
	if frame.get("ability", false) and not replay and history.count:
		replay = history.snapshot()
	if replay:
		echo.display(replay, cursor)

func restore(run: RunState) -> void:
	latched = run.has_flag(&"dunes.door") or run.boss_defeated(area.id)
	if latched:
		player.use_terrain(1)
		door.display(false)
	if run.boss_defeated(area.id):
		boss.phase = boss.Phase.DEFEATED

func after_move() -> void:
	history.record(player.global_position, player.facing, view.sprite.animation, view.sprite.frame)
	occupants_a = _read(a)
	occupants_b = _read(b)
	var matched := ((occupants_a & PLAYER and occupants_b & ECHO)
		or (occupants_b & PLAYER and occupants_a & ECHO))
	if matched and not latched:
		latched = true
		area.session.set_flag(&"dunes.door")
		player.use_terrain(1)
		door.display(false)
	if replay:
		cursor += 1
	_labels()
	if latched and boss.phase == boss.Phase.DORMANT and player.position.x >= $"../Spawns/Arena".position.x:
		area.checkpoint_reached.emit(&"Arena")
		boss.begin()
	if boss.phase not in [boss.Phase.DORMANT, boss.Phase.DEFEATED]:
		var safe_x := clampf(player.position.x, $"../Spawns/Arena".position.x - 24, $"../Spawns/Reward".position.x + 16)
		if player.position.x != safe_x:
			player.position.x = safe_x
			player.velocity.x = 0
		boss.tick(strike, previous_body)

func _read(plate: FixtureZone) -> int:
	var result := PLAYER if plate.contains(player.feet()) else 0
	if replay and plate.contains(echo.feet()):
		result |= ECHO
	return result

func _labels() -> void:
	var who := ["", "  Player", "  Echo", "  Both"]
	a.get_node("Label").text = "A" + who[occupants_a]
	b.get_node("Label").text = "B" + who[occupants_b]

func status() -> String:
	if boss.phase == boss.Phase.DEFEATED:
		return "Echo defeated   •   Exit right to Camp"
	if boss.phase != boss.Phase.DORMANT:
		return boss.status()
	var seconds := (replay.count - cursor) / 60.0 if replay else 0.0
	return "History %.1f s    Echo %.1f s    %s" % [history.count / 60.0, seconds, "Open" if latched else "Q  Replay"]
