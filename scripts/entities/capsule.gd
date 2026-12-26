class_name Capsule
extends Node3D
## Indestructible rotating capsule. Collected by flying into it (shots pass through).

const SPIN_SPEED := 2.2
const BOB_HEIGHT := 0.18

var kind := "fuel"
var altitude := 3.0
var _shell: MeshInstance3D
var _t := 0.0
var _collected := false


## Reads "kind" and "alt" from the spawn spec.
func configure(spec: Dictionary) -> void:
	kind = spec.get("kind", kind)
	altitude = spec.get("alt", altitude)
	assert(CapsuleKind.letter(kind) != "", "Unknown capsule kind '%s'" % kind)


## Builds shell, glowing band, letter and pickup hitbox.
func _ready() -> void:
	position.y = altitude
	_shell = MeshInstance3D.new()
	_shell.mesh = MeshCatalog.get_mesh("capsule")
	add_child(_shell)
	var band := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.33
	cyl.bottom_radius = 0.33
	cyl.height = 0.46
	cyl.radial_segments = 24
	cyl.rings = 1
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/glass_core.gdshader")
	mat.set_shader_parameter("color", CapsuleKind.color(kind))
	cyl.material = mat
	band.mesh = cyl
	band.rotation.z = PI * 0.5
	_shell.add_child(band)
	var label := Label3D.new()
	label.text = CapsuleKind.letter(kind)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font = UiStyle.font()
	label.font_size = 64
	label.pixel_size = 0.012
	label.outline_size = 14
	label.modulate = CapsuleKind.color(kind) * 1.2
	label.position.y = 0.95
	label.no_depth_test = false
	add_child(label)
	var light := OmniLight3D.new()
	light.light_color = CapsuleKind.color(kind)
	light.light_energy = 2.0
	light.omni_range = 4.0
	add_child(light)
	Hitbox.box(self, Vector3(1.8, 1.2, 1.4), Vector3.ZERO, Layers.PICKUP, 0)


## Spins and bobs.
func _process(delta: float) -> void:
	_t += delta
	_shell.rotation.y += SPIN_SPEED * delta
	_shell.rotation.x = sin(_t * 1.3) * 0.35
	_shell.position.y = sin(_t * 2.0) * BOB_HEIGHT


## Removes the capsule once; returns false when it was already collected.
func collect() -> bool:
	if _collected: return false
	_collected = true
	queue_free()
	return true
