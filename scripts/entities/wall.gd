class_name Wall
extends Node3D
## Indestructible corridor-wide wall with one gap. Crashing into it is fatal.

const HEIGHT := 8.2
const HALF_WIDTH := FloorStrip.PARAPET_X + 0.7

const FADED_ALPHA := 0.22

static var _material: ShaderMaterial
static var _faded_material: StandardMaterial3D

var world: GameWorld
var _blocks: Array[MeshInstance3D] = []
var _faded := false

## Gap in (x, altitude) space: Rect2(x_min, alt_min, width, height).
var gap := Rect2(-3.0, 2.0, 6.0, 2.5)


## Reads `gap` = [x_min, alt_min, width, height] from the spawn spec.
func configure(spec: Dictionary) -> void:
	var g: Array = spec.get("gap", [gap.position.x, gap.position.y, gap.size.x, gap.size.y])
	gap = Rect2(g[0], g[1], g[2], g[3])


## Builds blocks, hitboxes and the glowing gap outline.
func _ready() -> void:
	for b in WallLayout.blocks(HALF_WIDTH, HEIGHT, gap):
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = b.size
		mi.mesh = box
		mi.material_override = _shared_material()
		mi.position = b.get_center()
		add_child(mi)
		_blocks.append(mi)
		Hitbox.box(self, b.size, b.get_center(), Layers.SOLID, 0)
	_outline()


## Fades the wall once the ship has passed it so it never hides the ship.
func _process(_delta: float) -> void:
	if _faded or world == null: return
	if global_position.z < world.ship.global_position.z + 0.8: return
	_faded = true
	for mi in _blocks:
		mi.material_override = _shared_faded_material()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Translucent material for walls behind the ship.
static func _shared_faded_material() -> StandardMaterial3D:
	if _faded_material != null: return _faded_material
	_faded_material = StandardMaterial3D.new()
	_faded_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_faded_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_faded_material.albedo_color = Color(0.4, 0.6, 0.9, FADED_ALPHA)
	return _faded_material


## Glowing trim around the gap so its altitude band reads at a glance.
func _outline() -> void:
	var x0 := gap.position.x
	var x1 := gap.end.x
	var y0 := gap.position.y
	var y1 := minf(gap.end.y, HEIGHT)
	var z := WallLayout.WALL_THICKNESS * 0.5 + 0.05
	_trim(Vector3((x0 + x1) * 0.5, y0, z), Vector3(x1 - x0, 1, 1), 0.0)
	if y1 < HEIGHT: _trim(Vector3((x0 + x1) * 0.5, y1, z), Vector3(x1 - x0, 1, 1), 0.0)
	_trim(Vector3(x0, (y0 + y1) * 0.5, z), Vector3(y1 - y0, 1, 1), PI * 0.5)
	_trim(Vector3(x1, (y0 + y1) * 0.5, z), Vector3(y1 - y0, 1, 1), PI * 0.5)


## Adds one trim bar.
func _trim(pos: Vector3, scale_v: Vector3, roll: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshCatalog.get_mesh("wall_trim")
	mi.position = pos
	mi.rotation.z = roll
	mi.scale = scale_v
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Shared wall shader material.
static func _shared_material() -> ShaderMaterial:
	if _material != null: return _material
	_material = ShaderMaterial.new()
	_material.shader = load("res://scripts/game/wall_panels.gdshader")
	_material.set_shader_parameter("wall_top", HEIGHT)
	return _material
