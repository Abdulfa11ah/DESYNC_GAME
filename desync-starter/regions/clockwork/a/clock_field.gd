extends FixtureZone
## Local clock field. Only mechanisms stepped by the Clockwork mechanic read it.
## The player, camera, HUD and Engine.time_scale are never touched.

@export_enum("Grey 0x:0", "Blue 0.25x:1", "White 1x:2", "Orange 2x:3", "Red 4x:4") var kind := 2
## Higher wins between non-frozen fields. A frozen field always wins.
@export var rank := 0
@export var enabled := true
@export var label_offset := Vector2(2, 0)

const RATES: Array[float] = [0.0, 0.25, 1.0, 2.0, 4.0]
const NAMES: Array[String] = ["0x", "0.25x", "1x", "2x", "4x"]
const TINTS: Array[Color] = [Color(0.6, 0.6, 0.6, 0.3), Color(0.2, 0.4, 1, 0.3),
	Color(1, 1, 1, 0.2), Color(1, 0.55, 0.1, 0.3), Color(1, 0.15, 0.15, 0.3)]

func _ready() -> void:
	var area := ShapeBounds.of($Shape)
	$Tint.global_position = area.position
	$Tint.size = area.size
	$Tint.color = TINTS[kind]
	$Label.global_position = area.position + label_offset
	$Label.text = NAMES[kind]
	set_enabled(enabled)

func rate() -> float:
	return RATES[kind]

## Freeze transfer: B enables, disables or moves fields.
func set_enabled(value: bool) -> void:
	enabled = value
	$Tint.visible = value
	$Label.visible = value

## Stateless, so leaving one field restores whatever still overlaps.
static func resolve(rect: Rect2, fields: Array) -> float:
	var best: FixtureZone = null
	for field in fields:
		if not field.enabled or not field.contains(rect):
			continue
		if best == null or _beats(field, best):
			best = field
	return best.rate() if best else 1.0

static func _beats(a: FixtureZone, b: FixtureZone) -> bool:
	var a_frozen: bool = a.rate() == 0.0
	var b_frozen: bool = b.rate() == 0.0
	if a_frozen != b_frozen:
		return a_frozen
	if a.rank != b.rank:
		return a.rank > b.rank
	return String(a.name) < String(b.name)
