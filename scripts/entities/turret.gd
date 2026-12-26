class_name Turret
extends Destructible
## Ground gun emplacement: tracks the ship laterally and fires along the corridor.

const RANGE_MAX := 42.0
const RANGE_MIN := 6.0
const BASE_INTERVAL := 1.7
const SHOT_SPEED := 15.0
const BARREL_HEIGHT := 1.1
const MAX_AIM_ALT := 3.2

var _head: Node3D
var _cooldown := 1.0


## Optional spec: "delay" before the first shot.
func configure(spec: Dictionary) -> void:
	_cooldown = spec.get("delay", randf_range(0.3, 1.2))


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 2
	points = 200
	add_mesh("turret_base")
	_head = Node3D.new()
	_head.position.y = 0.75
	add_child(_head)
	add_mesh("turret_head", Vector3.ZERO, _head)
	Hitbox.box(self, Vector3(1.8, 1.6, 1.8), Vector3(0.0, 0.8, 0.0), Layers.ENEMY, 0)


## Aims and fires when the ship is in range.
func _process(delta: float) -> void:
	super._process(delta)
	if world == null or is_dead(): return
	var target := world.ship.global_position
	var to_ship := target - global_position
	_head.rotation.y = atan2(-to_ship.x, -to_ship.z)
	var ahead := ahead_of_ship()
	_cooldown -= delta
	if ahead < RANGE_MIN or ahead > RANGE_MAX or _cooldown > 0.0: return
	if not world.ship.can_control: return
	_cooldown = BASE_INTERVAL / Difficulty.fire_rate_mult(GameState.loop_index)
	var muzzle := global_position + Vector3(0.0, BARREL_HEIGHT, 1.5)
	var aim := Vector3(target.x, minf(target.y, MAX_AIM_ALT), target.z) - muzzle
	aim.z = absf(aim.z)
	Fx.flash(world.effects, muzzle, Palette.ENEMY_ENERGY, 1.1, 0.12)
	EnemyShot.spawn(world.entities, muzzle, aim.normalized() * SHOT_SPEED)
