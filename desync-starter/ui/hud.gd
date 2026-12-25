extends Label

func refresh(area: PlayArea, count: int) -> void:
	var caption := "%s     Crystals %d/3     %s" % [area.title, count, area.status()]
	if text != caption:
		text = caption
