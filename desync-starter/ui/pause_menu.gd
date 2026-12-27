extends PanelContainer

signal resume_requested
signal return_requested
signal restart_confirmed

func _ready() -> void:
	$Options/Resume.pressed.connect(resume_requested.emit)
	$Options/Camp.pressed.connect(return_requested.emit)
	$Options/Restart.pressed.connect(confirm.bind(true))
	$Confirm/Cancel.pressed.connect(confirm.bind(false))
	$Confirm/Restart.pressed.connect(restart_confirmed.emit)

func confirm(value: bool) -> void:
	$Options.visible = not value
	$Confirm.visible = value
	if value:
		$Confirm/Cancel.grab_focus()
	else:
		$Options/Resume.grab_focus()

func escape() -> void:
	if $Confirm.visible:
		confirm(false)
	else:
		resume_requested.emit()

func open_menu(_area: PlayArea, _pending: bool) -> void:
	confirm(false)

func show_victory() -> void:
	show()
	confirm(false)
