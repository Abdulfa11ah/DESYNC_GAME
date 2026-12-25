extends Label

func handle(event: InputEvent, game) -> void:
	if event.is_action_pressed("debug_toggle"):
		visible = not visible
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var c: MovementConfig = game.tuning
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			game.queue_area([&"camp", &"forest", &"dunes", &"mirror"][event.keycode-KEY_1], &"Entry")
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
	text += "1-4 travel    7 air %s   8 wall %s   9 dash %s\n" % [c.enable_air_jump,c.enable_wall,c.enable_dash]
	text += "[ ] speed %d    - = jump %d    0 defaults" % [c.speed,c.jump_speed]
