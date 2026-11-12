class_name Radar
extends Destructible
## High-value radar dish. Each one destroyed thins the next fighter wave.

var _dish: MeshInstance3D


## Configures from spawn spec (no parameters).
func configure(_spec: Dictionary) -> void:
	pass


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 3
	points = 1000
	explosion_size = 1.8
	explosion_color = Palette.ENEMY_GLOW
	add_mesh("radar_base")
	_dish = add_mesh("radar_dish", Vector3(0.0, 1.85, 0.0))
	Hitbox.box(self, Vector3(2.0, 2.6, 2.0), Vector3(0.0, 1.3, 0.0), Layers.ENEMY, 0)


## Spins the dish.
func _process(delta: float) -> void:
	super._process(delta)
	_dish.rotation.y += delta * 1.6


## Counts the radar for the fighter reduction mechanic.
func _on_destroyed() -> void:
	if not has_meta(&"spawn_key"):
		push_error("Radar destroyed without spawn_key")
		return
	GameState.progress.register_radar(str(get_meta(&"spawn_key")))
