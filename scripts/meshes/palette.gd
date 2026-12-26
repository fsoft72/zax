class_name Palette
extends RefCounted
## Color palette and shared materials for all generated assets.

const HULL := Color(0.86, 0.88, 0.92)
const HULL_DARK := Color(0.22, 0.24, 0.30)
const ACCENT := Color(1.0, 0.45, 0.08)
const ACCENT_DARK := Color(0.65, 0.22, 0.05)
const CANOPY := Color(0.08, 0.35, 0.65)
const ENGINE_GLOW := Color(0.35, 0.9, 1.0)
const ENEMY := Color(0.55, 0.12, 0.2)
const ENEMY_DARK := Color(0.18, 0.06, 0.1)
const ENEMY_GLOW := Color(1.0, 0.2, 0.35)
const FORT := Color(0.42, 0.47, 0.56)
const FORT_DARK := Color(0.24, 0.27, 0.34)
const FORT_LIGHT := Color(0.62, 0.67, 0.75)
const FUEL := Color(1.0, 0.7, 0.1)
const FUEL_STRIPE := Color(0.95, 0.95, 0.9)
const HAZARD := Color(0.95, 0.75, 0.1)
const LASER := Color(1.0, 0.25, 0.85)
const ROCK := Color(0.4, 0.33, 0.3)
const ROCK_DARK := Color(0.26, 0.21, 0.2)
const BOSS := Color(0.3, 0.35, 0.28)
const BOSS_DARK := Color(0.16, 0.18, 0.15)
## Saturated sRGB energy colors for bolts, plumes and lights.
const PLAYER_ENERGY := Color(0.12, 0.72, 1.0)
const ENEMY_ENERGY := Color(1.0, 0.12, 0.62)
const FIRE := Color(1.0, 0.42, 0.08)
## Laser barriers: violet, so hot pink always means a hostile shot.
const BARRIER_ENERGY := Color(0.48, 0.14, 1.0)
const GLOW_ENERGY := 3.0

static var _body: StandardMaterial3D
static var _glow: ShaderMaterial
static var _model: ShaderMaterial
static var _bolts := {}


## Shared material of the Blender models (look stored in vertex data).
static func model_material() -> ShaderMaterial:
	if _model != null: return _model
	_model = ShaderMaterial.new()
	_model.shader = load("res://shaders/model.gdshader")
	return _model


## Glowing energy material for projectiles, cached per color.
static func bolt_material(color: Color, energy := 5.0, pulse_speed := 0.0) -> ShaderMaterial:
	var key := [color, energy, pulse_speed]
	if _bolts.has(key): return _bolts[key]
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/bolt.gdshader")
	mat.set_shader_parameter("color", color)
	mat.set_shader_parameter("energy", energy)
	mat.set_shader_parameter("pulse_speed", pulse_speed)
	_bolts[key] = mat
	return mat


## Lit material using vertex colors (shared).
static func body_material() -> StandardMaterial3D:
	if _body != null: return _body
	_body = StandardMaterial3D.new()
	_body.vertex_color_use_as_albedo = true
	_body.roughness = 0.55
	_body.metallic = 0.25
	_body.metallic_specular = 0.6
	return _body


## Unshaded HDR material using vertex colors, feeds the glow post effect (shared).
static func glow_material() -> ShaderMaterial:
	if _glow != null: return _glow
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float energy = %s;
void fragment() {
	ALBEDO = COLOR.rgb * energy;
}
""" % str(GLOW_ENERGY)
	_glow = ShaderMaterial.new()
	_glow.shader = shader
	return _glow
