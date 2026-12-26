extends TestCase
## Tests for the Blender models: every GLB follows the vertex data convention of `model.gdshader`.

const MAX_TRIANGLES := 12000
## Maximum distance between a model's half size and its reference half size.
const SIZE_TOLERANCE := 0.9


## Every model loads as one surface carrying the data the shared shader reads.
func test_models_carry_shader_data() -> void:
	for model_name in MeshCatalog.MODELS:
		var mesh := MeshCatalog.get_mesh(model_name)
		assert_true(mesh != null, "%s does not load" % model_name)
		if mesh == null: continue
		assert_eq(mesh.get_surface_count(), 1)
		var arrays := mesh.surface_get_arrays(0)
		for channel in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
			assert_true(arrays[channel] != null, "%s misses vertex channel %d" % [model_name, channel])
		assert_true(mesh.surface_get_material(0) is ShaderMaterial, "%s has no shared material" % model_name)


## Triangle counts stay inside the budget.
func test_models_respect_budget() -> void:
	for model_name in MeshCatalog.MODELS:
		var arrays := MeshCatalog.get_mesh(model_name).surface_get_arrays(0)
		var tris := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_true(tris > 0 and tris <= MAX_TRIANGLES, "%s has %d triangles" % [model_name, tris])


## Gameplay models keep the footprint of the meshes they replace, so hitboxes still match what is seen.
func test_models_keep_original_footprint() -> void:
	var builders := MeshCatalog.builders()
	for model_name in ["ship", "fighter", "raider", "missile", "capsule", "fuel_tank", "turret_base", "silo", "radar_base", "boss_body", "boss_leg", "boss_pod"]:
		var old_size: Vector3 = (builders[model_name].call() as Mesh).get_aabb().size
		var new_size := MeshCatalog.get_mesh(model_name).get_aabb().size
		var gap := (new_size - old_size).abs() * 0.5
		assert_true(maxf(gap.x, maxf(gap.y, gap.z)) <= SIZE_TOLERANCE, "%s changed size: %s -> %s" % [model_name, old_size, new_size])
