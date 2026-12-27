extends Node2D
## Test rooms only (hammer, then volley). Coordinates are not a level design.
const Volley := preload("res://regions/clockwork/a/frozen_volley.gd")
const Hammer := preload("res://regions/clockwork/a/clock_hammer.gd")
const Lane := preload("res://regions/clockwork/a/volley_lane.gd")
const Zone := preload("res://world/components/zone.gd")
const SLOW := 0.25

var controls := GameInput.new()
var player: Runner
var volley: Volley
var hammer: Hammer
var bypass: SolidGroup
var slow_lever: FixtureZone
var checkpoint: FixtureZone
var camera := Camera2D.new()
var label := Label.new()
var spawn := Vector2(40, 192)
var slowed := false ## Stand-in for the blue clock field.
var hits := 0
var wins := 0
var manual := true ## Tests set this false and call tick() themselves.
var paused := false


func _ready() -> void:
	_solid(self, StaticBody2D.new(), Rect2(0, 192, 960, 32))
	_solid(self, StaticBody2D.new(), Rect2(176, 0, 128, 104)) # No jumping over.
	player = preload("res://player/player.tscn").instantiate()
	player.position = spawn
	add_child(player)
	_build_hammer()
	_build_volley()
	add_child(camera)
	var hud := CanvasLayer.new()
	label.position = Vector2(8, 4)
	label.add_theme_font_size_override("font_size", 10)
	hud.add_child(label)
	add_child(hud)
	add_child(controls)
	_follow()


func _build_hammer() -> void:
	hammer = Hammer.new()
	hammer.player = player
	hammer.position = Vector2(240, 120)
	hammer.rate_of = func(_rect: Rect2) -> float: return SLOW if slowed else 1.0
	hammer.player_struck.connect(func(): hits += 1)
	add_child(hammer)
	slow_lever = _zone(Rect2(88, 160, 24, 32), "Slow")
	checkpoint = _zone(Rect2(320, 40, 24, 152), "Save")


func _build_volley() -> void:
	var lanes := Node2D.new()
	for i in Volley.COUNT:
		var lane: Lane = Lane.new()
		lane.name = "Lane%d" % (i + 1)
		var y := 168.0 - i * 40.0
		for pair in [["Start", Vector2(940, y)], ["End", Vector2(576, y)], ["Align", Vector2(630.0 + i * 50.0, y)]]:
			var marker := Marker2D.new()
			marker.name = pair[0]
			marker.position = pair[1]
			lane.add_child(marker)
		lanes.add_child(lane)
	add_child(lanes)
	volley = Volley.new()
	volley.player = player
	volley.lanes_root = lanes
	volley.lever = _zone(Rect2(536, 160, 24, 32), "Fire")
	volley.landing = _zone(Rect2(790, 40, 80, 32), "Landing")
	_solid(self, StaticBody2D.new(), Rect2(790, 72, 80, 8))
	bypass = SolidGroup.new()
	_solid(self, bypass, Rect2(570, 140, 48, 8))
	volley.bypass = bypass
	volley.player_struck.connect(func(): hits += 1)
	volley.completed.connect(func(): wins += 1)
	add_child(volley)


func _solid(parent: Node, body: StaticBody2D, rect: Rect2) -> void:
	var collider := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	collider.shape = box
	collider.position = rect.get_center()
	body.add_child(collider)
	var look := ColorRect.new()
	look.color = Color(0.45, 0.45, 0.5)
	look.position = rect.position
	look.size = rect.size
	body.add_child(look)
	parent.add_child(body)


func _zone(rect: Rect2, text: String) -> FixtureZone:
	var zone: FixtureZone = Zone.new()
	zone.monitoring = false
	var collider := CollisionShape2D.new()
	collider.name = "Shape"
	var box := RectangleShape2D.new()
	box.size = rect.size
	collider.shape = box
	collider.position = rect.get_center()
	zone.add_child(collider)
	var tag := Label.new()
	tag.text = text
	tag.position = rect.position
	tag.add_theme_font_size_override("font_size", 8)
	zone.add_child(tag)
	add_child(zone)
	return zone


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		paused = not paused
		controls.clear()
	elif not paused:
		controls.capture(event)


func _physics_process(dt: float) -> void:
	if manual and not paused:
		tick(controls.consume(), dt)


func tick(frame: Dictionary, dt: float) -> void:
	if frame.get("retry", false) or hammer.struck or volley.struck:
		retry()
		return
	if frame.get("interact", false) and slow_lever.contains(player.bounds()):
		slowed = not slowed
	hammer.before_move(frame)
	volley.before_move(frame)
	player.simulate(frame, dt)
	player.get_node("View").advance(player.facing, player.pose(), dt)
	hammer.after_move()
	volley.after_move()
	if checkpoint.contains(player.bounds()):
		spawn = Vector2(332, 192)
	_follow()
	var room := volley.status() if player.position.x >= 480 \
		else "E at lever  hammer %s" % ("0.25x" if slowed else "1x")
	label.text = "%s   hits %d   run %.0f" % [room, hits, absf(player.velocity.x)]


func retry() -> void:
	player.position = spawn
	player.velocity = Vector2.ZERO
	player.first_step = true
	player.dash_left = 0.0
	player.buffered = 0.0
	slowed = false
	hammer.reset()
	volley.reset()
	_follow()


func _follow() -> void:
	camera.position = Vector2(240 if player.position.x < 480 else 720, 135)
