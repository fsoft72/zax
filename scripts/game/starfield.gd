class_name Starfield
extends MultiMeshInstance3D
## Deep space backdrop: stars below and around the track that drift slower than
## the foreground (fake parallax).

const STAR_COUNT := 1500
const RANGE := 220.0
const FRONT := 50.0
const PARALLAX := 0.45

var _base: Array[Vector3] = []


## Creates the star instances.
func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var quad := BoxMesh.new()
	quad.size = Vector3(0.12, 0.12, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = STAR_COUNT
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in STAR_COUNT:
		_base.append(Vector3(rng.randf_range(-70.0, 90.0), rng.randf_range(-45.0, -8.0), rng.randf_range(0.0, RANGE)))
		var b := rng.randf_range(0.5, 2.6)
		var roll := rng.randf()
		var tint := Color(0.8, 0.9, 1.0)
		if roll > 0.8: tint = Color(1.0, 0.8, 0.6)
		elif roll > 0.7: tint = Color(0.9, 0.5, 1.0)
		multimesh.set_instance_color(i, tint * b)


## Repositions stars for the given track distance.
func update(distance: float) -> void:
	for i in STAR_COUNT:
		var b := _base[i]
		var rel_z := FRONT - fposmod(b.z - distance * PARALLAX, RANGE)
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(b.x, b.y, -distance + rel_z)))
