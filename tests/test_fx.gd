extends TestCase
## Tests for per-instance shader parameters on both renderer paths.


## Without instance uniforms each instance gets its own material copy.
func test_set_param_copies_shared_material() -> void:
	var shared := Fx.material("ring")
	var first := MeshInstance3D.new()
	var second := MeshInstance3D.new()
	first.material_override = shared
	second.material_override = shared
	Fx.set_param(first, "age", 0.25, true)
	Fx.set_param(second, "age", 0.75, true)
	assert_eq((first.material_override as ShaderMaterial).get_shader_parameter("age"), 0.25)
	assert_eq((second.material_override as ShaderMaterial).get_shader_parameter("age"), 0.75)
	assert_true(shared.get_shader_parameter("age") == null, "shared material was modified")
	first.free()
	second.free()


## The copy is made once and starts from the mesh surface material when there is no override.
func test_set_param_reuses_copy_of_surface_material() -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshCatalog.get_mesh("beacon")
	Fx.set_param(mi, "shade", 0.5, true)
	var copy := mi.material_override
	Fx.set_param(mi, "glow_boost", 2.0, true)
	assert_true(copy != null and copy == mi.material_override, "material copied twice")
	assert_true(copy != mi.mesh.surface_get_material(0), "surface material not copied")
	assert_eq((copy as ShaderMaterial).get_shader_parameter("shade"), 0.5)
	mi.free()


## With instance uniforms the shared material stays in place.
func test_set_param_keeps_material_with_instance_uniforms() -> void:
	var shared := Fx.material("ring")
	var mi := MeshInstance3D.new()
	mi.material_override = shared
	Fx.set_param(mi, "age", 0.5, false)
	assert_true(mi.material_override == shared, "material was replaced")
	assert_eq(mi.get_instance_shader_parameter("age"), 0.5)
	mi.free()
