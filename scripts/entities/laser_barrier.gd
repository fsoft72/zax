class_name LaserBarrier
extends Node3D
## Energy barrier between two pylons with a permanent gap (like walls), switching
## on and off on a fixed cycle. Flickers for TELEGRAPH seconds before switching on.
## When off it is harmless; when on it blocks everything outside its gap.

const TELEGRAPH := 0.5
const HALF_WIDTH := FloorStrip.PARAPET_X
const BEAM_SPACING := 0.9

var on_time := 2.0
var off_time := 1.6
var phase := 0.0
## Gap in (x, altitude) space: Rect2(x_min, alt_min, width, height).
var gap := Rect2(-3.0, 2.0, 6.0, 2.5)
var _t := 0.0
var _hitboxes: Array[Area3D] = []
var _beams: Node3D
var _active := false


## True when the barrier is on at cycle time `t`.
static func is_on_at(t: float, on: float, off: float) -> bool:
	return fposmod(t, on + off) < on


## Reads timing and gap ([x_min, alt_min, width, height]) from the spawn spec.
func configure(spec: Dictionary) -> void:
	on_time = spec.get("on", on_time)
	off_time = spec.get("off", off_time)
	phase = spec.get("phase", phase)
	var g: Array = spec.get("gap", [gap.position.x, gap.position.y, gap.size.x, gap.size.y])
	gap = Rect2(g[0], g[1], g[2], g[3])


## Builds pylons, beam blocks around the gap and their hitboxes.
func _ready() -> void:
	for side in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		p.mesh = MeshCatalog.get_mesh("pylon")
		p.position = Vector3(HALF_WIDTH * side, 0.0, 0.0)
		add_child(p)
	_beams = Node3D.new()
	add_child(_beams)
	var beam_mat := StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.albedo_color = Palette.LASER * 1.3
	var sheet_mat := StandardMaterial3D.new()
	sheet_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sheet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sheet_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sheet_mat.albedo_color = Color(Palette.LASER.r, Palette.LASER.g, Palette.LASER.b, 0.1)
	for b in WallLayout.blocks(HALF_WIDTH, Wall.HEIGHT, gap):
		_build_block(b, beam_mat, sheet_mat)
	Wall.build_outline(self, gap, 0.0)
	_t = phase
	_set_active(is_on_at(_t, on_time, off_time))


## Beams, translucent sheet and hitbox for one solid block.
func _build_block(b: AABB, beam_mat: Material, sheet_mat: Material) -> void:
	var center := b.get_center()
	var count := maxi(int(b.size.y / BEAM_SPACING), 1)
	for i in count + 1:
		var y := b.position.y + b.size.y * float(i) / float(count)
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(b.size.x, 0.07, 0.07)
		box.material = beam_mat
		mi.mesh = box
		mi.position = Vector3(center.x, clampf(y, 0.1, Wall.HEIGHT - 0.1), 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_beams.add_child(mi)
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(b.size.x, b.size.y)
	quad.material = sheet_mat
	sheet.mesh = quad
	sheet.position = Vector3(center.x, center.y, 0.0)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beams.add_child(sheet)
	_hitboxes.append(Hitbox.box(self, Vector3(b.size.x, b.size.y, 0.4), center, Layers.SOLID, 0))


## Advances the on/off cycle.
func _process(delta: float) -> void:
	_t = fposmod(_t + delta, on_time + off_time)
	var on := is_on_at(_t, on_time, off_time)
	var warn := not on and _t > on_time + off_time - TELEGRAPH
	if warn:
		_beams.visible = int(Time.get_ticks_msec() / 60) % 2 == 0
	else:
		_beams.visible = on
	if on != _active: _set_active(on)


## Toggles solidity of every block.
func _set_active(on: bool) -> void:
	_active = on
	_beams.visible = on
	for h in _hitboxes:
		h.collision_layer = Layers.SOLID if on else 0
