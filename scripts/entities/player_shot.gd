class_name PlayerShot
extends Node3D
## Player laser bolt: flies straight along -Z at the altitude it was fired from.

const SPEED := 46.0
const LIFETIME := 1.1
const DAMAGE := 1

static var _mesh: Mesh

var _age := 0.0
var _scroll_speed := 0.0
var _spent := false
var _yaw := 0.0


## Configures the bolt: scroll speed (added to its own) and horizontal angle (fan shots).
func setup(scroll_speed: float, yaw := 0.0) -> void:
	_scroll_speed = scroll_speed
	_yaw = yaw
	rotation.y = -yaw


## Builds visuals and hitbox.
func _ready() -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _shared_mesh()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	add_child(Fx.light(Palette.PLAYER_ENERGY, 0.6, 3.2))
	var area := Hitbox.box(self, Vector3(0.35, 0.5, 1.2), Vector3.ZERO, Layers.PLAYER_SHOT, Layers.SOLID | Layers.ENEMY)
	area.area_entered.connect(_on_area_entered)


## Moves the bolt and expires it.
func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	position.z -= (SPEED * cos(_yaw) + _scroll_speed) * delta
	position.x += SPEED * sin(_yaw) * delta


## Damages what it hits (solids just absorb the bolt).
func _on_area_entered(area: Area3D) -> void:
	if _spent: return
	if area.collision_layer & (Layers.SOLID | Layers.ENEMY) == 0: return
	var target := Hitbox.entity_of(area)
	if target != null and target.has_method("take_hit") and area.collision_layer & Layers.ENEMY:
		target.take_hit(DAMAGE)
	_spent = true
	Fx.impact(get_parent(), global_position + Vector3(0.0, 0.0, -0.6), Palette.PLAYER_ENERGY)
	queue_free()


## Shared glowing bolt mesh.
static func _shared_mesh() -> Mesh:
	if _mesh != null: return _mesh
	_mesh = Fx.bolt_mesh(0.085, 0.95, 0.55, Palette.bolt_material(Palette.PLAYER_ENERGY, 2.4))
	return _mesh
