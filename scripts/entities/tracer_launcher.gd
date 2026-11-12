class_name TracerLauncher
extends Destructible
## Floor launcher firing fast tracers straight up in a column (Fortress B).

const RANGE_MAX := 36.0
const INTERVAL := 0.55
const BURST := 4
const PAUSE := 1.4
const SPEED := 20.0

var _cooldown := 0.0
var _burst_left := BURST


## Optional "delay" before the first burst.
func configure(spec: Dictionary) -> void:
	_cooldown = spec.get("delay", 0.0)


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 2
	points = 150
	add_mesh("tracer_launcher")
	Hitbox.box(self, Vector3(1.4, 1.0, 1.4), Vector3(0.0, 0.5, 0.0), Layers.ENEMY, 0)


## Fires bursts of vertical tracers while the ship approaches.
func _process(delta: float) -> void:
	super._process(delta)
	if world == null or is_dead(): return
	var ahead := ahead_of_ship()
	if ahead < 0.0 or ahead > RANGE_MAX: return
	_cooldown -= delta
	if _cooldown > 0.0: return
	_burst_left -= 1
	_cooldown = INTERVAL / Difficulty.fire_rate_mult(GameState.loop_index)
	if _burst_left <= 0:
		_burst_left = BURST
		_cooldown = PAUSE
	EnemyShot.spawn(world.entities, global_position + Vector3(0.0, 1.1, 0.0), Vector3(0.0, SPEED, 0.0))
