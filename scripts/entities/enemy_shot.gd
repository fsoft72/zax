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
	var st := MeshKit.new_tool()
	MeshKit.box(st, Transform3D(Basis.from_euler(Vector3(0.6, 0.6, 0.0)), Vector3.ZERO), Vector3(0.32, 0.32, 0.32), Palette.LASER)
	var arr := ArrayMesh.new()
	st.generate_normals()
	st.commit(arr)
	arr.surface_set_material(0, Palette.glow_material())
	_mesh = arr
	return _mesh


## Spawns a shot under `parent` at `pos` with `vel`.
static func spawn(parent: Node3D, pos: Vector3, vel: Vector3) -> EnemyShot:
	var s := EnemyShot.new()
	s.velocity = vel
	parent.add_child(s)
	s.global_position = pos
	return s
