class_name EnvironmentSetup
extends RefCounted
## Creates the WorldEnvironment and lights. The key light points straight down
## so every shadow falls exactly below its caster (altitude readability).


## Builds environment + lights under `parent`; returns the shadow-casting sun.
static func create(parent: Node3D) -> DirectionalLight3D:
	var sky := Sky.new()
	sky.sky_material = Fx.material("sky")
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.016)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 0.9
	env.ssao_intensity = 2.2
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.set_glow_level(0, 0.6)
	env.set_glow_level(1, 1.0)
	env.set_glow_level(2, 0.8)
	env.set_glow_level(3, 0.6)
	env.set_glow_level(4, 0.35)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.04
	env.adjustment_saturation = 1.1
	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	sun.light_energy = 1.75
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.95
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 0.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 90.0
	parent.add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-28.0, -8.0, 0.0)
	fill.light_energy = 0.55
	fill.light_color = Color(0.55, 0.74, 1.0)
	fill.shadow_enabled = false
	parent.add_child(fill)

	var warm := DirectionalLight3D.new()
	warm.name = "Warm"
	warm.rotation_degrees = Vector3(-22.0, 82.0, 0.0)
	warm.light_energy = 0.6
	warm.light_color = Color(1.0, 0.72, 0.5)
	warm.shadow_enabled = false
	parent.add_child(warm)
	return sun
