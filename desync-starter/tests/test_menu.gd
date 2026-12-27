extends RefCounted

func test(t) -> void:
	var app = preload("res://app/main.tscn").instantiate()
	app.fade_seconds = 0
	t.root.add_child(app)
	var font: Font = app.toggle.get_theme_font("font")
	for char in app.toggle.text:
		t.check(font.has_char(char.unicode_at(0)), "menu icon and caption supported by the default font")
	for id in [&"camp"] + RunState.REGIONS:
		app.travel(id)
		await t.process_frame
		var before: Vector2 = app.area.player.position
		app.toggle.pressed.emit()
		var menu = app.menu
		t.check(t.paused and menu.visible and menu.page == "Map", "open map")
		for tab in ["Help", "Controls", "Map"]:
			menu.get_node("Options/" + tab).pressed.emit()
			await t.process_frame
			await t.process_frame
			var info = menu.get_node("Guide/Info")
			t.check(menu.page == tab and info.get_content_height() <= info.size.y, "readable %s %s height %d" % [id,tab,info.get_content_height()])
			t.check(menu.size.x <= 466 and menu.size.y <= 256, "fits logical viewport")
		menu.get_node("Options/Restart").pressed.emit()
		menu.escape()
		t.check(t.paused and menu.get_node("Options").visible and app.area.player.position == before, "cancel safe")
		menu.escape()
		t.check(not t.paused and not menu.visible, "resume")
	app.free()
