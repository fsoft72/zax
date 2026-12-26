class_name Silo
extends Destructible
## Missile silo: launches missiles straight up when the ship approaches.

const TRIGGER_AHEAD := 30.0
const TRIGGER_LATERAL := 8.0
const RELOAD := 2.6
const MAX_LAUNCHES := 2

var _launches := 0
var _cooldown := 0.0


## Configures from spawn spec (no parameters).
func configure(_spec: Dictionary) -> void:
	pass


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 2
	points = 150
	add_mesh("silo")
	Hitbox.box(self, Vector3(2.0, 1.0, 2.0), Vector3(0.0, 0.5, 0.0), Layers.ENEMY, 0)


## Launches when the ship is close enough.
func _process(delta: float) -> void:
	super._process(delta)
	if world == null or is_dead() or _launches >= MAX_LAUNCHES: return
	_cooldown -= delta
	if _cooldown > 0.0: return
	var ahead := ahead_of_ship()
	if ahead < 4.0 or ahead > TRIGGER_AHEAD: return
	if absf(world.ship.global_position.x - global_position.x) > TRIGGER_LATERAL: return
	_launches += 1
	_cooldown = RELOAD / Difficulty.fire_rate_mult(GameState.loop_index)
	var m := EnemyMissile.new()
	m.world = world
	m.destroyed.connect(world.on_entity_destroyed)
	world.entities.add_child(m)
	m.global_position = global_position + Vector3(0.0, 0.8, 0.0)
	Sfx.play(&"missile_launch", 1.2, -6.0)
	world.effects.launch_blast(global_position + Vector3(0.0, 0.8, 0.0))
