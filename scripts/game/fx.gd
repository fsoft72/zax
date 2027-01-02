class_name Fx
extends RefCounted
## Building blocks for visual effects: plumes, smoke trails, flares, bolts and lights.

## Meta flag marking an instance that already owns its material.
const OWN_MATERIAL := &"own_material"

static var _quad: QuadMesh
static var _cone: ArrayMesh
static var _flash_material: ShaderMaterial
static var _exhaust_material: ShaderMaterial
static var _smoke_material: ShaderMaterial


## Material running one of the shaders in res://shaders/.
static func material(shader_name: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/%s.gdshader" % shader_name)
	return mat


## True when the renderer cannot hold instance uniforms for a whole level (Compatibility).
static func needs_material_params() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"


## Sets a PER_INSTANCE shader parameter on `mi`. With `copy_material` the instance gets
## its own copy of the override (or first surface) material on the first call.
static func set_param(mi: MeshInstance3D, param: StringName, value: Variant, copy_material := needs_material_params()) -> void:
	if not copy_material:
		mi.set_instance_shader_parameter(param, value)
		return
	if not mi.has_meta(OWN_MATERIAL):
		var source := mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		mi.material_override = source.duplicate()
		mi.set_meta(OWN_MATERIAL, true)
	(mi.material_override as ShaderMaterial).set_shader_parameter(param, value)


## Binds the baked texture set ("deck" or "wall") to a surface material.
static func bind_surface(mat: ShaderMaterial, set_name: String) -> void:
	for kind in ["normal", "ao", "mask"]:
		mat.set_shader_parameter("%s_%s" % [set_name, kind], load("res://assets/textures/%s_%s.png" % [set_name, kind]))


## Unit quad (2 x 2) shared by billboards.
static func quad() -> QuadMesh:
	if _quad != null: return _quad
	_quad = QuadMesh.new()
	_quad.size = Vector2(2.0, 2.0)
	return _quad


## Small shadowless light for projectiles and glows.
static func light(color: Color, energy: float, radius: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.light_specular = 0.3
	l.shadow_enabled = false
	return l


## Engine plume starting at `at` and extending toward +Z.
static func exhaust(at: Vector3, radius: float, length: float, color: Color) -> MeshInstance3D:
	if _exhaust_material == null: _exhaust_material = material("exhaust")
	var mi := MeshInstance3D.new()
	mi.mesh = _plume_mesh()
	mi.material_override = _exhaust_material
	mi.position = at
	mi.scale = Vector3(radius, radius, length)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_param(mi, "color", color)
	return mi


## Teardrop bolt pointing to -Z: rounded head of `radius`, straight body and tapered tail.
static func bolt_mesh(radius: float, body: float, tail: float, mat: Material) -> ArrayMesh:
	var profile := [[-0.5 * body - radius, 0.05], [-0.5 * body - radius * 0.7, 0.7], [-0.5 * body, 1.0],
		[0.5 * body, 0.85], [0.5 * body + tail * 0.5, 0.45], [0.5 * body + tail, 0.04]]
	return _revolve(profile, radius, 12, mat)


## World-space smoke ribbon for missiles; add it to the moving node.
static func smoke_trail(size: float, lifetime: float) -> CPUParticles3D:
	var p := puffs(46, lifetime, size, Color(Palette.FIRE, 0.42))
	p.one_shot = false
	p.explosiveness = 0.0
	p.initial_velocity_max = 0.5
	p.local_coords = false
	return p


## Billboard puffs using the fireball shader. `tint.a` is the heat (0 = plain smoke).
static func puffs(amount: int, lifetime: float, size: float, tint: Color) -> CPUParticles3D:
	if _smoke_material == null: _smoke_material = material("fireball")
	var p := CPUParticles3D.new()
	p.mesh = quad()
	p.material_override = _smoke_material
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = maxi(amount, 1)
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime_randomness = 0.35
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3(0.0, 0.6, 0.0)
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 1.0
	p.scale_amount_min = size * 0.7
	p.scale_amount_max = size * 1.25
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.color = tint
	p.scale_amount_curve = curve(0.35, 1.0)
	return p


## Two-point curve from `a` to `b`, easing out.
static func curve(a: float, b: float) -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0.0, a), 0.0, (b - a) * 2.5)
	c.add_point(Vector2(1.0, b))
	return c


## Billboard flare that fades in `time` seconds and frees itself.
static func flash(parent: Node, pos: Vector3, color: Color, size: float, time: float) -> void:
	if _flash_material == null: _flash_material = material("flash")
	var mi := MeshInstance3D.new()
	mi.mesh = quad()
	mi.material_override = _flash_material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.scale = Vector3.ONE * size
	set_param(mi, "color", color)
	parent.add_child(mi)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float): set_param(mi, "intensity", v), 1.0, 0.0, time)
	tw.tween_callback(mi.queue_free)


## Bolt impact: flare plus a few streaks. `parent` must sit at the world origin.
static func impact(parent: Node, pos: Vector3, color: Color) -> void:
	flash(parent, pos, color, 0.8, 0.12)
	var p := streaks(6, 0.22, 7.0, color)
	p.position = pos
	parent.add_child(p)


## One-shot sparks stretched along their velocity.
static func streaks(amount: int, lifetime: float, speed: float, color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = _streak_mesh(color)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = maxi(amount, 2)
	p.lifetime = lifetime
	p.lifetime_randomness = 0.5
	p.one_shot = true
	p.explosiveness = 1.0
	p.particle_flag_align_y = true
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector3(0.0, -7.0, 0.0)
	p.damping_min = 1.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	p.scale_amount_curve = curve(1.0, 0.0)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Thin spark mesh along +Y in the given energy color.
static func _streak_mesh(color: Color) -> Mesh:
	var box := BoxMesh.new()
	box.size = Vector3(0.05, 0.5, 0.05)
	box.material = Palette.bolt_material(color, 6.0)
	return box


## Unit plume cone: radius 1 at z = 0, tip at z = 1.
static func _plume_mesh() -> ArrayMesh:
	if _cone != null: return _cone
	_cone = _revolve([[0.0, 0.85], [0.12, 1.05], [0.35, 0.85], [0.7, 0.4], [1.0, 0.02]], 1.0, 16, null)
	return _cone


## Surface of revolution around Z. `profile` holds [z, radius factor] rows; UV.y follows z.
static func _revolve(profile: Array, radius: float, segments: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z0: float = profile[0][0]
	var z1: float = profile[profile.size() - 1][0]
	for row in profile:
		for i in segments + 1:
			var a := TAU * float(i) / float(segments)
			st.set_uv(Vector2(float(i) / float(segments), (row[0] - z0) / (z1 - z0)))
			st.set_normal(Vector3(cos(a), sin(a), 0.0))
			st.add_vertex(Vector3(cos(a) * radius * row[1], sin(a) * radius * row[1], row[0]))
	var stride := segments + 1
	for r in profile.size() - 1:
		for i in segments:
			var v := r * stride + i
			for index in [v, v + stride, v + 1, v + 1, v + stride, v + stride + 1]:
				st.add_index(index)
	var mesh := st.commit()
	if mat != null: mesh.surface_set_material(0, mat)
	return mesh
