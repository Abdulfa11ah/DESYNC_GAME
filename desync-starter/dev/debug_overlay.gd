extends Label

var saved_run: RunState
var saved_tuning: MovementConfig
var saved_title := ""

func _ready() -> void:
	# Wait for Main to finish its normal Camp startup.
	if "--core-preview" in OS.get_cmdline_user_args():
		_toggle_preview.call_deferred(get_node("../.."))
	elif "--depths" in OS.get_cmdline_user_args():
		get_node("../..").travel.call_deferred(&"depths")
	elif "--timeline" in OS.get_cmdline_user_args():
		get_node("../..").travel.call_deferred(&"timeline")

func _toggle_preview(game, destination := &"core") -> void:
	if game.pending:
		return
	visible = false
	if saved_run:
		game.session = saved_run
		game.tuning = saved_tuning
		get_window().title = saved_title
		saved_run = null
		saved_tuning = null
		game.retry()
		return

	# Use the same access checks as real travel, but isolate all test progress.
	saved_run = game.session
	saved_tuning = game.tuning
	saved_title = get_window().title
	game.session = RunState.new()
	game.tuning = game.DEFAULT_CONFIG.duplicate()
	if destination == &"depths":
		game.session.set_flag(&"depths.lure")
		game.session.set_flag(&"depths.bells")
		get_window().title = "DESYNC | Silent Choir preview | F3 then C to return"
		game.queue_area(&"depths", &"depths_arena")
		return
	if destination == &"timeline":
		for fact in [&"timeline.seed", &"timeline.crossed", &"timeline.door", &"timeline.summit"]:
			game.session.set_flag(fact)
		get_window().title = "DESYNC | Guardian preview | F3 then G to return"
		game.travel(&"timeline")
		return
	for id in RunState.REGIONS:
		game.session.award(id)
	get_window().title = "DESYNC | Core preview | F3 then 6 to return"
	game.travel(&"core")

func handle(event: InputEvent, game) -> void:
	if event.is_action_pressed("debug_toggle"):
		visible = not visible
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var c: MovementConfig = game.tuning
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			game.queue_area([&"camp", &"forest", &"dunes", &"mirror", &"clockwork"][event.keycode-KEY_1], &"Entry")
		KEY_6:
			_toggle_preview(game)
		KEY_T:
			visible = false
			game.travel(&"timeline")
		KEY_G:
			_toggle_preview(game, &"timeline")
		KEY_B:
			visible = false
			game.travel(&"depths")
		KEY_C:
			_toggle_preview(game, &"depths")
		KEY_7: c.enable_air_jump = not c.enable_air_jump
		KEY_8: c.enable_wall = not c.enable_wall
		KEY_9: c.enable_dash = not c.enable_dash
		KEY_BRACKETLEFT: c.speed = maxf(40, c.speed - 5)
		KEY_BRACKETRIGHT: c.speed = minf(350, c.speed + 5)
		KEY_MINUS: c.jump_speed = maxf(100, c.jump_speed - 10)
		KEY_EQUAL: c.jump_speed = minf(600, c.jump_speed + 10)
		KEY_0:
			game.tuning = game.DEFAULT_CONFIG.duplicate()
			game.area.player.config = game.tuning

func refresh(level: PlayArea, checkpoint: StringName) -> void:
	var p := level.player
	var c := p.config
	var extra := level.mechanic.status() if level.mechanic else ""
	if level.id == &"dunes":
		extra += "  %d samples" % level.mechanic.get("history").count
	text = "%s / %s    %d FPS     %s\n" % [level.id, checkpoint, Engine.get_frames_per_second(), extra]
	text += "XY %s   V %s   %s   floor %s  wall %d\n" % [p.position.round(), p.velocity.round(), Runner.State.keys()[p.state], p.grounded, p.wall_side]
	text += "Air %s  Dash %s  grace %.2f  buffer %.2f  dash %.2f\n" % [p.air_ready and c.enable_air_jump,p.dash_ready and c.enable_dash,p.grace,p.buffered,p.dash_left]
	text += "1-5 travel   T Timeline   B Depths   %s\n7 air %s   8 wall %s   9 dash %s\n" % ["6/G/C Exit preview" if saved_run else "6 Core   G Guardian   C Choir",c.enable_air_jump,c.enable_wall,c.enable_dash]
	text += "[ ] speed %d    - = jump %d    0 defaults" % [c.speed,c.jump_speed]
