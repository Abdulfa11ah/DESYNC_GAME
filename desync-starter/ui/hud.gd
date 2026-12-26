extends Label

func refresh(area: PlayArea, count: int, timeline_crystal := false, sound_crystal := false) -> void:
	var keys := count - int(timeline_crystal) - int(sound_crystal)
	var bonus := "  + Timeline" if timeline_crystal and area.id in [&"timeline", &"camp"] else ""
	if sound_crystal and area.id in [&"depths", &"camp"]:
		bonus += "  + Sound"
	var separator := "\n" if area.id in [&"timeline", &"depths"] else "     "
	var caption := "%s     Crystals %d/3%s%s%s" % [area.title, keys, bonus, separator, area.status()]
	if text != caption:
		text = caption
