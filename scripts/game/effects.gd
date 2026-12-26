class_name Effects
extends Node3D
## Explosions, launch blasts, pickups and scorch marks. Sits at the world origin.

const FLASH_TIME := 0.45
const SCORCH_TIME := 7.0
## Blasts below this altitude mark the deck.
const SCORCH_ALTITUDE := 2.4

## False in open space: no scorch marks.
var floor_present := true

static var _scorch_texture: GradientTexture2D
static var _ring_material: ShaderMaterial


## Spawns an explosion at `pos`. `size` ~1 small, ~3 big. `color` tints the fireball.
func explode(pos: Vector3, size: float, color := Palette.FIRE) -> void:
	Fx.flash(self, pos, color, 2.6 * size, 0.16)
	_puffs(pos, int(8 + 5 * size), 0.65 + 0.2 * size, 0.55 + 0.45 * size, Color(color, 1.0), 2.0 + 2.2 * size)
	_puffs(pos, int(5 + 3 * size), 1.5 + 0.4 * size, 0.7 + 0.5 * size, Color(color, 0.45), 1.4 + 1.2 * size)
	_smoke_column(pos, size)
	_add(Fx.streaks(int(16 * size), 0.55 + 0.1 * size, 11.0 + 2.5 * size, color), pos)
	for i in 3:
		_add(_debris(i, int(2 + 4 * size), 3.5 + 1.8 * size), pos)
	_ring(pos, 2.4 * size, color)
	_glow(pos + Vector3(0.0, 0.5, 0.0), color, 5.0 * size, 5.0 + 3.0 * size)
	if floor_present and pos.y < SCORCH_ALTITUDE: _scorch(pos, 1.3 * size)


## Small spark burst for hits that do not destroy.
func spark(pos: Vector3) -> void:
	Fx.flash(self, pos, Palette.FIRE, 1.1, 0.12)
	_add(Fx.streaks(9, 0.3, 8.0, Palette.FIRE), pos)


## Back-blast of a missile leaving its tube.
func launch_blast(pos: Vector3) -> void:
	Fx.flash(self, pos, Palette.FIRE, 2.2, 0.2)
	_puffs(pos, 12, 1.3, 0.85, Color(Palette.FIRE, 0.7), 2.2)
	_glow(pos, Palette.FIRE, 5.0, 6.0)


## Energy burst when a capsule is collected.
func pickup(pos: Vector3, color: Color) -> void:
	Fx.flash(self, pos, color, 2.6, 0.25)
	_ring(pos, 2.6, color)
	_add(Fx.streaks(22, 0.5, 9.0, color), pos)
	_glow(pos, color, 5.0, 6.0)


## Adds an effect node at `pos`.
func _add(node: Node3D, pos: Vector3) -> void:
	node.position = pos
	add_child(node)


## Burst of fire/smoke billboards.
func _puffs(pos: Vector3, amount: int, lifetime: float, size: float, tint: Color, speed: float) -> void:
	var p := Fx.puffs(amount, lifetime, size, tint)
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.damping_min = speed
	p.damping_max = speed * 1.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = size * 0.35
	p.emitting = true
	p.finished.connect(p.queue_free)
	_add(p, pos)


## Slow smoke that keeps rising after the fire is gone.
func _smoke_column(pos: Vector3, size: float) -> void:
	var p := Fx.puffs(int(4 + 3 * size), 2.4, 0.5 + 0.45 * size, Color(1.0, 1.0, 1.0, 0.0))
	p.explosiveness = 0.55
	p.spread = 35.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.4 + size
	p.gravity = Vector3(0.0, 1.0, 0.0) if floor_present else Vector3.ZERO
	p.emitting = true
	p.finished.connect(p.queue_free)
	_add(p, pos)


## Tumbling hull fragments (Blender models) that rain down.
func _debris(variant: int, amount: int, speed: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = MeshCatalog.get_mesh("debris_%d" % variant)
	p.amount = maxi(amount, 1)
	p.lifetime = 1.3
	p.lifetime_randomness = 0.3
	p.one_shot = true
	p.explosiveness = 1.0
	p.particle_flag_rotate_y = true
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0.0, -13.0 if floor_present else 0.0, 0.0)
	p.angle_max = 360.0
	p.angular_velocity_min = -720.0
	p.angular_velocity_max = 720.0
	p.scale_amount_min = 0.9
	p.scale_amount_max = 2.4
	p.scale_amount_curve = Fx.curve(1.0, 0.0)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Horizontal shockwave.
func _ring(pos: Vector3, radius: float, color: Color) -> void:
	if _ring_material == null: _ring_material = Fx.material("ring")
	var mi := MeshInstance3D.new()
	mi.mesh = Fx.quad()
	mi.material_override = _ring_material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.rotation.x = -PI * 0.5
	mi.scale = Vector3.ONE * radius
	mi.set_instance_shader_parameter("color", color)
	_add(mi, pos)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float): mi.set_instance_shader_parameter("age", v), 0.0, 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(mi.queue_free)


## Light pulse that fades out.
func _glow(pos: Vector3, color: Color, energy: float, radius: float) -> void:
	var light := Fx.light(color, energy, radius)
	_add(light, pos)
	var tw := light.create_tween()
	tw.tween_property(light, "light_energy", 0.0, FLASH_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(light.queue_free)


## Burn mark on the deck, slowly fading.
func _scorch(pos: Vector3, radius: float) -> void:
	if _scorch_texture == null: _scorch_texture = _build_scorch_texture()
	var d := Decal.new()
	d.size = Vector3(radius * 2.0, 1.0, radius * 2.0)
	d.texture_albedo = _scorch_texture
	d.modulate = Color(0.02, 0.015, 0.012, 0.9)
	d.cull_mask = Layers.RENDER_WORLD
	d.rotation.y = randf() * TAU
	_add(d, Vector3(pos.x, 0.0, pos.z))
	var tw := d.create_tween()
	tw.tween_interval(SCORCH_TIME * 0.6)
	tw.tween_property(d, "modulate:a", 0.0, SCORCH_TIME * 0.4)
	tw.tween_callback(d.queue_free)


## Soft radial mask for scorch decals.
static func _build_scorch_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 0.95))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	grad.add_point(0.4, Color(1.0, 1.0, 1.0, 0.75))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	return tex
