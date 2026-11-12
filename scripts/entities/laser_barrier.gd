class_name LaserBarrier
extends Node3D
## Energy barrier between two pylons, switching on and off on a fixed cycle.
## Flickers for TELEGRAPH seconds before switching on.

const TELEGRAPH := 0.5
const HALF_WIDTH := FloorStrip.PARAPET_X
const BEAM_COUNT := 7

var on_time := 2.0
var off_time := 1.6
var phase := 0.0
var alt_min := 0.0
var alt_max := Wall.HEIGHT
var _t := 0.0
var _hitbox: Area3D
var _beams: Node3D
var _active := false


## Reads timing and altitude band from the spawn spec.
func configure(spec: Dictionary) -> void:
	on_time = spec.get("on", on_time)
	off_time = spec.get("off", off_time)
	phase = spec.get("phase", phase)
	alt_min = spec.get("alt_min", alt_min)
	alt_max = spec.get("alt_max", alt_max)


## Builds pylons, beams and the hitbox.
func _ready() -> void:
	for side in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		p.mesh = MeshCatalog.get_mesh("pylon")
		p.position = Vector3(HALF_WIDTH * side, 0.0, 0.0)
		add_child(p)
	_beams = Node3D.new()
	add_child(_beams)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Palette.LASER * 3.0
	for i in BEAM_COUNT:
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(HALF_WIDTH * 2.0, 0.07, 0.07)
		box.material = mat
		mi.mesh = box
		mi.position.y = lerpf(alt_min + 0.3, alt_max - 0.3, float(i) / float(BEAM_COUNT - 1))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_beams.add_child(mi)
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(HALF_WIDTH * 2.0, alt_max - alt_min)
	var sheet_mat := StandardMaterial3D.new()
	sheet_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sheet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sheet_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sheet_mat.albedo_color = Color(Palette.LASER.r, Palette.LASER.g, Palette.LASER.b, 0.18)
	quad.material = sheet_mat
	sheet.mesh = quad
	sheet.position.y = (alt_min + alt_max) * 0.5
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beams.add_child(sheet)
	var size := Vector3(HALF_WIDTH * 2.0, alt_max - alt_min, 0.4)
	_hitbox = Hitbox.box(self, size, Vector3(0.0, (alt_min + alt_max) * 0.5, 0.0), Layers.SOLID, 0)
	_t = phase
	_apply(false, false)


## Advances the on/off cycle.
func _process(delta: float) -> void:
	_t = fposmod(_t + delta, on_time + off_time)
	var on := _t < on_time
	var warn := not on and _t > on_time + off_time - TELEGRAPH
	_apply(on, warn)


## Shows/hides beams and toggles the solid hitbox.
func _apply(on: bool, warn: bool) -> void:
	if warn:
		_beams.visible = int(Time.get_ticks_msec() / 60) % 2 == 0
	else:
		_beams.visible = on
	if on == _active: return
	_active = on
	_hitbox.collision_layer = Layers.SOLID if on else 0
