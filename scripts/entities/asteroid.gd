class_name Asteroid
extends Destructible
## Tumbling space rock: obstacle in open space, can be shot down.

var _spin := Vector3.ZERO
var _drift := 0.0
var _mesh: MeshInstance3D


## Reads "alt", "size" and "drift" from the spawn spec.
func configure(spec: Dictionary) -> void:
	position.y = spec.get("alt", 3.0)
	scale = Vector3.ONE * float(spec.get("size", 1.2))
	_drift = spec.get("drift", 0.0)


## Builds visuals and hitbox.
func _ready() -> void:
	hp = 3
	points = 50
	explosion_size = 1.3
	explosion_color = Color(0.9, 0.55, 0.3)
	_mesh = add_mesh("asteroid_%d" % (randi() % 3))
	_spin = Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	Hitbox.box(self, Vector3(1.6, 1.6, 1.6), Vector3.ZERO, Layers.ENEMY, 0)


## Tumbles and drifts.
func _physics_process(delta: float) -> void:
	_mesh.rotation += _spin * delta
	position.x += _drift * delta
