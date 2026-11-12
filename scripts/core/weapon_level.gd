class_name WeaponLevel
extends RefCounted
## Power-up ladder for the player's laser. Each power capsule raises the level by
## one; losing a life resets it to BASE.
##   BASE: 2 parallel bolts | DOUBLE_RATE: 2 bolts, double fire rate
##   TRIPLE: 3 bolts | QUAD: 4 bolts | FAN: 5 bolts spread horizontally

const BASE := 0
const DOUBLE_RATE := 1
const TRIPLE := 2
const QUAD := 3
const FAN := 4
const BASE_INTERVAL := 0.13
const FAN_STEP := 0.16
const NAMES := ["TWIN", "RAPID", "TRIPLE", "QUAD", "FAN"]


## Next level (capped at FAN).
static func upgrade(level: int) -> int:
	return mini(level + 1, FAN)


## True at the top of the ladder.
static func is_max(level: int) -> bool:
	return level >= FAN


## Seconds between volleys.
static func fire_interval(level: int) -> float:
	return BASE_INTERVAL if level <= BASE else BASE_INTERVAL * 0.5


## Bolts per volley as [{"x": lateral offset, "yaw": horizontal angle (rad)}].
static func pattern(level: int) -> Array:
	match level:
		TRIPLE: return _parallel([-0.8, 0.0, 0.8])
		QUAD: return _parallel([-1.2, -0.4, 0.4, 1.2])
		FAN:
			var out: Array = []
			for i in 5:
				out.append({"x": (i - 2) * 0.3, "yaw": (i - 2) * FAN_STEP})
			return out
	return _parallel([-0.8, 0.8])


## Display name for the HUD.
static func display_name(level: int) -> String:
	return NAMES[clampi(level, BASE, FAN)]


## Parallel bolts at the given lateral offsets.
static func _parallel(xs: Array) -> Array:
	var out: Array = []
	for x in xs:
		out.append({"x": x, "yaw": 0.0})
	return out
