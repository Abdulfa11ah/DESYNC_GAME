extends Label

var message := ""
var remaining := 0.0

func collected(id: StringName) -> void:
	message = RunState.TITLES[id] + " crystal collected"
	remaining = 2.0

func refresh(area: PlayArea, count: int) -> void:
	var action := area.status()
	if remaining > 0:
		action = message
	elif area.session.waiting(area.id):
		action = "Collect the crystal"
	var caption := "%s     Crystals  %d/4\n%s" % [area.title, count, action]
	if text != caption: text = caption
