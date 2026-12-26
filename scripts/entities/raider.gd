class_name Raider
extends Destructible
## Attack plane flying straight toward the ship at a fixed altitude. It never
## turns or aims: it only fires straight ahead of itself (+Z).

const SPEED := 12.0
const SHOT_SPEED := 18.0
const FIRE_RANGE := 45.0
const FIRE_INTERVAL := 0.9

var altitude := 3.0
var _cooldown := 0.4


## Reads "alt" from the spawn spec.
func configure(spec: Dictionary) -> void:
	altitude = spec.get("alt", altitude)


## Builds visuals and hitbox (walls destroy it on contact).
func _ready() -> void:
	hp = 1
	points = 150
	explosion_color = Palette.FIRE
	var mi := add_mesh("raider")
	mi.rotation.y = PI
	for side in [-1.0, 1.0]:
		mi.add_child(Fx.exhaust(Vector3(0.8 * side, 0.0, 1.15), 0.09, 1.0, Palette.FIRE))
	position.y = altitude
	var area := Hitbox.box(self, Vector3(3.0, 0.6, 2.0), Vector3.ZERO, Layers.ENEMY, Layers.SOLID)
	area.area_entered.connect(func(_a): die(false))


## Flies straight and fires straight ahead while in range.
func _physics_process(delta: float) -> void:
	if world == null or is_dead(): return
	position.z += SPEED * delta
	var ahead := ahead_of_ship()
	if ahead < -12.0:
		queue_free()
		return
	_cooldown -= delta
	if ahead < 6.0 or ahead > FIRE_RANGE or _cooldown > 0.0 or not world.ship.can_control: return
	_cooldown = FIRE_INTERVAL / Difficulty.fire_rate_mult(GameState.loop_index)
	EnemyShot.spawn(world.entities, global_position + Vector3(0.0, 0.0, 1.3), Vector3(0.0, 0.0, SHOT_SPEED + SPEED))
