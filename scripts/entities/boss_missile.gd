class_name BossMissile
extends Destructible
## Large homing missile launched by the WARDEN. Can be shot down (4 hits).

const SPEED := 10.0
const TURN_RATE := 1.2
const LIFETIME := 6.0

var _velocity := Vector3(0.0, 0.0, SPEED)
var _age := 0.0


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 4
	points = 200
	explosion_size = 2.0
	var mi := add_mesh("missile")
	mi.scale = Vector3.ONE * 2.2
	mi.add_child(Fx.exhaust(Vector3(0.0, 0.0, 0.68), 0.12, 1.4, Palette.FIRE))
	add_child(Fx.smoke_trail(0.8, 1.2))
	add_child(Fx.light(Palette.FIRE, 2.5, 7.0))
	Hitbox.box(self, Vector3(0.9, 0.9, 2.6), Vector3.ZERO, Layers.ENEMY, 0)


## Steers toward the ship and expires harmlessly after LIFETIME.
func _physics_process(delta: float) -> void:
	if world == null or is_dead(): return
	_age += delta
	if _age >= LIFETIME:
		die(false)
		return
	var to_ship := world.ship.global_position - global_position
	if to_ship.z > 1.0:
		var desired := to_ship.normalized() * SPEED
		_velocity = _velocity.lerp(desired, clampf(TURN_RATE * delta, 0.0, 1.0))
		_velocity = _velocity.normalized() * SPEED
	position += _velocity * delta
	if _velocity.length() > 0.1: look_at(global_position + _velocity, Vector3.UP)
