class_name CapsuleKind
extends RefCounted
## Collectible capsule kinds: "life", "fuel", "invuln", "power".

const FUEL_AMOUNT := 25.0
const INVULN_TIME := 5.0
const MAX_POWER_POINTS := 500

const _LETTERS := {"life": "1UP", "fuel": "F", "invuln": "I", "power": "P"}
const _COLORS := {
	"life": Color(0.3, 1.0, 0.4),
	"fuel": Color(1.0, 0.6, 0.1),
	"invuln": Color(0.3, 0.9, 1.0),
	"power": Color(1.0, 0.92, 0.2),
}


## Label shown on the capsule.
static func letter(kind: String) -> String:
	return _LETTERS.get(kind, "")


## Glow color of the capsule (transparent for unknown kinds).
static func color(kind: String) -> Color:
	return _COLORS.get(kind, Color(0, 0, 0, 0))
