class_name Starfield
extends MeshInstance3D
## Deep space backdrop: a full-screen quad running the nebula shader, scrolled
## along the on-screen flight direction.

## Track distance over which the planet crosses the whole view.
const PLANET_SPAN := 900.0
const PLANET_TRAVEL := 3.4

var _material: ShaderMaterial
var _flight := Vector2.ZERO


## Builds the quad and computes the on-screen direction of forward flight.
func _ready() -> void:
	_material = Fx.material("space")
	_material.render_priority = Material.RENDER_PRIORITY_MIN
	mesh = Fx.quad()
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0
	var view := Basis.looking_at(-CameraRig.OFFSET, Vector3.UP)
	_flight = Vector2(view.x.dot(Vector3.FORWARD), view.y.dot(Vector3.FORWARD)) / CameraRig.ORTHO_SIZE


## Scrolls nebula, stars and planet for the given track distance.
func update(distance: float) -> void:
	_material.set_shader_parameter("scroll", _flight * distance)
	var t := fposmod(distance + 60.0, PLANET_SPAN) / PLANET_SPAN - 0.5
	_material.set_shader_parameter("planet_pos", Vector2(0.3, 0.02) - _flight.normalized() * t * PLANET_TRAVEL)
