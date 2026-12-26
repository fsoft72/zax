class_name EnemyShot
extends Node3D
## Enemy energy bolt with a fixed world velocity. Casts a shadow so its altitude reads.

const LIFETIME := 4.0

static var _mesh: Mesh

var velocity := Vector3.ZERO
var _age := 0.0


## Builds visuals and hitbox.
func _ready() -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _shared_mesh()
	add_child(mi)
	if velocity.length() > 0.1:
		mi.basis = Basis.looking_at(velocity, Vector3.UP if absf(velocity.normalized().y) < 0.9 else Vector3.RIGHT)
	add_child(Fx.light(Palette.ENEMY_ENERGY, 1.0, 3.0))
	var area := Hitbox.box(self, Vector3(0.45, 0.45, 0.45), Vector3.ZERO, Layers.ENEMY_SHOT, Layers.SOLID)
	area.area_entered.connect(func(_a): queue_free())


## Moves and expires.
func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	position += velocity * delta


## Shared glowing bolt mesh.
static func _shared_mesh() -> Mesh:
	if _mesh != null: return _mesh
	var mat := Palette.bolt_material(Palette.ENEMY_ENERGY, 2.8, 30.0)
	mat.set_shader_parameter("contour", 1.0)
	_mesh = Fx.bolt_mesh(0.3, 0.2, 1.0, mat)
	return _mesh


## Spawns a shot under `parent` at `pos` with `vel`.
static func spawn(parent: Node3D, pos: Vector3, vel: Vector3) -> EnemyShot:
	var s := EnemyShot.new()
	s.velocity = vel
	parent.add_child(s)
	s.global_position = pos
	return s
