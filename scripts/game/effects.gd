class_name Effects
extends Node3D
## Explosion and impact effects (particles + flash light).

const FLASH_TIME := 0.35

static var _spark_mesh: Mesh
static var _debris_mesh: Mesh


## Spawns an explosion at `pos`. `size` ~1 small, ~3 big. `color` tints the fireball.
func explode(pos: Vector3, size: float, color := Palette.ACCENT) -> void:
	var sparks := _particles(_spark(), int(24 * size), 0.6 + 0.2 * size, 6.0 * size, color * 2.5)
	sparks.position = pos
	add_child(sparks)
	var debris := _particles(_debris(), int(10 * size), 1.1, 5.0 * size, Palette.FORT_DARK)
	debris.position = pos
	debris.gravity = Vector3(0.0, -14.0, 0.0)
	add_child(debris)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 4.0 * size
	light.omni_range = 4.0 + 3.0 * size
	light.position = pos + Vector3(0.0, 0.5, 0.0)
	add_child(light)
	var tw := light.create_tween()
	tw.tween_property(light, "light_energy", 0.0, FLASH_TIME)
	tw.tween_callback(light.queue_free)


## Small spark burst for hits that do not destroy.
func spark(pos: Vector3) -> void:
	var p := _particles(_spark(), 6, 0.25, 4.0, Palette.ENGINE_GLOW * 2.0)
	p.position = pos
	add_child(p)


## Creates a one-shot particle burst that frees itself.
func _particles(mesh: Mesh, amount: int, lifetime: float, speed: float, color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = maxi(amount, 2)
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0.0, -4.0, 0.0)
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.color = color
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Shared glowing spark mesh (uses particle color).
static func _spark() -> Mesh:
	if _spark_mesh != null: return _spark_mesh
	var box := BoxMesh.new()
	box.size = Vector3(0.22, 0.22, 0.22)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	box.material = mat
	_spark_mesh = box
	return box


## Shared debris chunk mesh.
static func _debris() -> Mesh:
	if _debris_mesh != null: return _debris_mesh
	var box := BoxMesh.new()
	box.size = Vector3(0.3, 0.18, 0.25)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	box.material = mat
	_debris_mesh = box
	return box
