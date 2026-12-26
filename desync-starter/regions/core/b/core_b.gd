extends Node2D
## Core B: welded door and rescue. Mounted by Core A at MountB; the local
## origin is the safe entry floor. The boss is not built.

signal door_opened ## Once. The host records core.door.
signal checkpoint_requested(marker_id: StringName)

const Rescue := preload("res://regions/core/b/rescue.gd")

@export var press_seconds := 3.0 ## From rest to contact at 1x.
@export var hold_seconds := 1.0 ## Stays in contact, then starts over.

@onready var floors: SolidGroup = $Floor
@onready var door: StaticBody2D = $Door
@onready var rescue: Rescue = $Rescue

var core: Node ## Core A mechanic.
var player: Runner
var progress := 0.0 ## 1.0 is contact.
var held := 0.0
var rate := 1.0
var pin_removed := false
var opened := false
var retry_door := false
var requested := false ## Re-arm only after leaving the threshold on failure.

func bind_region(region: Node, who: Runner) -> void:
	if core:
		return
	core = region
	player = who
	core.extra_ledges.append(floors)
	core.stepped.connect(_step)
	core.era_changed.connect(_on_era)
	core.rate_changed.connect(func(value: float): rate = value)

## Host callback for the finale.
func setup(begin_return: Callable) -> void:
	rescue.begin_return = begin_return

func restore(door_was_opened: bool) -> void:
	if door_was_opened:
		pin_removed = true
		_open(false)

## Death or retreat. Call together with core.reset(), which restores powers.
func reset() -> void:
	rescue.reset()
	retry_door = false
	requested = false
	progress = 0.0
	held = 0.0
	rate = 1.0
	if not opened:
		pin_removed = false
	_place()

func _on_era() -> void:
	if pin_removed and not core.past and not core.future and not opened:
		_open(true)

func _open(announce: bool) -> void:
	opened = true
	door.collision_layer = 0
	door.hide()
	if announce:
		door_opened.emit()
		checkpoint_requested.emit(&"after_door")

func _step(frame: Dictionary) -> void:
	var dt := 1.0 / Engine.physics_ticks_per_second
	rescue.tick()
	if core.past and not pin_removed:
		if progress < 1.0:
			progress = minf(1.0, progress + dt * rate / press_seconds)
		else:
			held += dt * rate
			if held >= hold_seconds:
				progress = 0.0
				held = 0.0
		_place()
	if frame.get("interact", false) and player.grounded:
		_interact()
	if not _in($Threshold):
		requested = false
	elif rescue.found:
		for id in Rescue.EVACUEES: # Placeholder: both travel with the player.
			rescue.evacuee_crossed(id)
		if not requested:
			requested = true
			rescue.request_return()

func _interact() -> void:
	if _in($PinZone) and core.past and not pin_removed:
		if rate == 0.0 and progress < 1.0:
			pin_removed = true
		else:
			retry_door = true # Late or still moving: wait for the next cycle.
	elif rescue.started and not rescue.found:
		if _in($LeftSide):
			rescue.choose(-1)
		elif _in($RightSide):
			rescue.choose(1)
		else:
			rescue.knock()

func _in(zone: FixtureZone) -> bool:
	return zone.contains(player.bounds())

func _place() -> void:
	$Press.position.y = lerpf(-110.0, -52.0, progress)

func status() -> String:
	if rescue.started:
		return "Found" if rescue.found else "Knock twice, then choose a side"
	if opened:
		return "Door open"
	if pin_removed:
		return "Pin out. Return to the present"
	return "Press %d%%" % roundi(progress * 100) if core and core.past else "Welded"
