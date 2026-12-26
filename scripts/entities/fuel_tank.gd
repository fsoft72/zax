class_name FuelTank
extends Destructible
## Ground fuel tank: refills fuel when destroyed. Only reachable flying low.


## Configures from spawn spec (no parameters).
func configure(_spec: Dictionary) -> void:
	pass


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 1
	points = 300
	explosion_size = 1.6
	explosion_color = Color(1.0, 0.5, 0.06)
	add_mesh("fuel_tank")
	Hitbox.cylinder(self, 0.8, 2.3, Vector3(0.0, 1.15, 0.0), Layers.ENEMY, 0)


## Refills the player's fuel.
func _on_destroyed() -> void:
	if world: world.add_fuel(Fuel.TANK_REFILL)
