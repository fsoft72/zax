class_name Fighter
extends Destructible
## Enemy fighter flying toward the player at a set altitude and firing forward.
## Patterns: "straight", "weave", "dive" (drifts to the player's altitude), "cross".

const SPEED := 7.0
const SHOT_SPEED := 18.0
const FIRE_RANGE := 40.0
const BURST_INTERVAL := 2.2
const DIVE_RATE := 1.6

var pattern := "straight"
var altitude := 3.0
var _t := 0.0
var _base_x := 0.0
var _cooldown := 1.0
var _burst := 0
var _cross_dir := 1.0


## Reads "alt", "pattern", "delay" from the spawn spec.
func configure(spec: Dictionary) -> void:
	altitude = spec.get("alt", altitude)
	pattern = spec.get("pattern", pattern)
	_cooldown = spec.get("delay", randf_range(0.5, 1.5))


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 1
	points = 100
	explosion_color = Color(1.0, 0.25, 0.16)
	var mi := add_mesh("fighter")
	mi.rotation.y = PI
	for side in [-1.0, 1.0]:
		mi.add_child(Fx.exhaust(Vector3(0.17 * side, 0.0, 1.0), 0.09, 0.8, Palette.ENEMY_ENERGY))
	position.y = altitude
	_base_x = position.x
	_cross_dir = -signf(_base_x) if _base_x != 0.0 else 1.0
	Hitbox.box(self, Vector3(2.4, 0.6, 1.8), Vector3.ZERO, Layers.ENEMY, 0)


## Flies the pattern and fires bursts.
func _physics_process(delta: float) -> void:
	if world == null or is_dead(): return
	_t += delta
	position.z += SPEED * delta
	match pattern:
		"weave": position.x = _base_x + sin(_t * 1.6) * 3.0
		"cross": position.x = clampf(position.x + _cross_dir * 3.0 * delta, -ShipMotion.HALF_WIDTH, ShipMotion.HALF_WIDTH)
		"dive":
			var ahead := ahead_of_ship()
			if ahead < 45.0 and ahead > 5.0:
				position.y = move_toward(position.y, world.ship.global_position.y, DIVE_RATE * delta)
	rotation.z = sin(_t * 1.6) * 0.3 if pattern == "weave" else 0.0
	if ahead_of_ship() < -12.0:
		queue_free()
		return
	_fire(delta)


## Fires short forward bursts while in range.
func _fire(delta: float) -> void:
	var ahead := ahead_of_ship()
	if ahead < 6.0 or ahead > FIRE_RANGE or not world.ship.can_control: return
	_cooldown -= delta
	if _cooldown > 0.0: return
	if _burst <= 0: _burst = 3
	_burst -= 1
	_cooldown = 0.18 if _burst > 0 else BURST_INTERVAL / Difficulty.fire_rate_mult(GameState.loop_index)
	EnemyShot.spawn(world.entities, global_position + Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, SHOT_SPEED + SPEED))
