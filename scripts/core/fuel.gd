class_name Fuel
extends RefCounted
## Fuel model: drains continuously, refilled by destroying fuel tanks.

const FUEL_MAX := 100.0
const DRAIN_PER_SEC := 2.0
const LOW_THRESHOLD := 25.0
const TANK_REFILL := 30.0

var amount := FUEL_MAX


## Consumes fuel for `delta` seconds of flight.
func drain(delta: float) -> void:
	amount = clampf(amount - DRAIN_PER_SEC * delta, 0.0, FUEL_MAX)


## Adds `value` fuel, clamped to FUEL_MAX.
func refill(value: float) -> void:
	amount = clampf(amount + value, 0.0, FUEL_MAX)


## Fills the tank completely.
func fill() -> void:
	amount = FUEL_MAX


## Returns true when no fuel is left.
func is_empty() -> bool:
	return amount <= 0.0


## Returns true when fuel is under the warning threshold.
func is_low() -> bool:
	return amount < LOW_THRESHOLD


## Returns the fill ratio in [0, 1].
func ratio() -> float:
	return amount / FUEL_MAX
