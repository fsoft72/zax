class_name AltitudeMath
extends RefCounted
## Altitude constants and helpers shared by gameplay, HUD and audio.

const ALT_MIN := 0.6
const ALT_MAX := 7.0
const ALIGN_TOLERANCE := 0.9
const LOW_MARGIN := 0.35


## Maps an altitude to [0, 1] (0 = ALT_MIN, 1 = ALT_MAX).
static func normalized(alt: float) -> float:
	return clampf((alt - ALT_MIN) / (ALT_MAX - ALT_MIN), 0.0, 1.0)


## Returns 1.0 when altitudes match, fading linearly to 0.0 at `tol` distance.
static func alignment_strength(ship_alt: float, other_alt: float, tol: float) -> float:
	if tol <= 0.0: return 0.0
	return clampf(1.0 - absf(ship_alt - other_alt) / tol, 0.0, 1.0)


## Returns true when the altitude is in the low danger band.
static func is_low(alt: float) -> bool:
	return alt <= ALT_MIN + LOW_MARGIN
