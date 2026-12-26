extends Node
## Rescue rules, outside combat. No geometry: the caller reports what happened.
## Sides are -1 (left) and 1 (right).

signal knock_cue(side: int, knocks: int) ## Play and show both, even when muted.
signal located
signal transfer_failed_notice

const ARRIVAL := &"from_core"
const EVACUEES: Array[StringName] = [&"sister", &"injured_villager"]
const MIN_GAP := 10 ## Ticks between the two deliberate knocks.
const MAX_GAP := 90

@export_enum("Left:-1", "Right:1") var true_side := 1

var started := false
var heard := false
var found := false
var pending := false
var arrived := false
var others_clear := false ## Phase 1 evacuation sets this.
var crossed := {}
var since_knock := -1
var begin_return := Callable() ## host.begin_rescue_return() -> bool

func tick() -> void:
	if since_knock >= 0:
		since_knock += 1
		if since_knock > MAX_GAP:
			since_knock = -1

func start() -> void:
	started = true

func knock() -> void:
	if not started or found:
		return
	if since_knock < MIN_GAP:
		since_knock = 0 # First knock, or mashing: start over.
		return
	since_knock = -1
	heard = true
	for side in [-1, 1]:
		knock_cue.emit(side, 3 if side == true_side else 2)

## A wrong side costs nothing: knock again to replay.
func choose(side: int) -> bool:
	if found or not heard or side != true_side:
		return false
	found = true
	located.emit()
	return true

func evacuee_crossed(id: StringName) -> void:
	if found and id in EVACUEES:
		crossed[id] = true

## Safe to call every tick: at most one request is ever outstanding.
func request_return() -> bool:
	if pending or arrived or not others_clear or crossed.size() < EVACUEES.size() \
			or not begin_return.is_valid():
		return false
	pending = true # Set first, so a re-entrant call cannot request twice.
	if not begin_return.call():
		pending = false
		transfer_failed_notice.emit()
		return false
	return true

## The host calls one of these two.
func acknowledge_arrival() -> void:
	if pending:
		pending = false
		arrived = true

func transfer_failed() -> void:
	if pending:
		pending = false
		transfer_failed_notice.emit()

## Death or retreat before a transfer. Does nothing once one is under way.
func reset() -> void:
	if pending or arrived:
		return
	started = false
	heard = false
	found = false
	others_clear = false
	crossed.clear()
	since_knock = -1
