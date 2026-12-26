class_name EnemyMissile
extends Destructible
## Missile fired vertically from a silo.

const SPEED := 8.5
const MAX_ALT := 16.0


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 1
	points = 50
	explosion_size = 0.8
	var mi := add_mesh("missile")
	mi.rotation.x = PI * 0.5
	mi.add_child(Fx.exhaust(Vector3(0.0, 0.0, 0.68), 0.1, 1.2, Palette.FIRE))
	add_child(Fx.smoke_trail(0.35, 0.8))
	add_child(Fx.light(Palette.FIRE, 1.4, 4.0))
	Hitbox.box(self, Vector3(0.5, 1.5, 0.5), Vector3.ZERO, Layers.ENEMY, 0)


## Climbs until out of play.
func _physics_process(delta: float) -> void:
	position.y += SPEED * delta
	if position.y > MAX_ALT: queue_free()
