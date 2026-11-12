class_name ShipMotion
extends RefCounted
## Pure ship movement on the (x, altitude) plane with acceleration and clamping.

const HALF_WIDTH := 6.0
const SPEED_X := 9.0
const SPEED_ALT := 6.0
const ACCEL := 40.0

## x = lateral, y = altitude.
var position := Vector2(0.0, 3.0)
var velocity := Vector2.ZERO


## Integrates one step. `input.y > 0` means climb. Input components in [-1, 1].
func step(input: Vector2, delta: float) -> void:
	var target := Vector2(input.x * SPEED_X, input.y * SPEED_ALT)
	velocity = velocity.move_toward(target, ACCEL * delta)
	position += velocity * delta
	if absf(position.x) >= HALF_WIDTH:
		position.x = clampf(position.x, -HALF_WIDTH, HALF_WIDTH)
		velocity.x = 0.0
	if position.y <= AltitudeMath.ALT_MIN or position.y >= AltitudeMath.ALT_MAX:
		position.y = clampf(position.y, AltitudeMath.ALT_MIN, AltitudeMath.ALT_MAX)
		velocity.y = 0.0
