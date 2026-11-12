extends TestCase
## Tests for procedural mesh builders.


## Counts triangles over all surfaces of a non-indexed mesh.
func _tris(mesh: ArrayMesh) -> int:
	var total := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		total += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return total


## Box faces produced by MeshKit have outward pointing normals.
func test_box_normals_point_outward() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	MeshKit.box(st, Transform3D.IDENTITY, Vector3(2, 2, 2), Color.WHITE)
	st.generate_normals()
	var arrays := st.commit_to_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	assert_eq(verts.size(), 36)
	for i in verts.size():
		assert_true(normals[i].dot(verts[i]) > 0.0, "normal %d points inward" % i)


## Cylinder normals point outward too.
func test_cylinder_normals_point_outward() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	MeshKit.cylinder(st, Transform3D.IDENTITY, 1.0, 2.0, 8, Color.WHITE)
	st.generate_normals()
	var arrays := st.commit_to_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in verts.size():
		assert_true(normals[i].dot(verts[i]) > 0.0, "cylinder normal %d points inward" % i)


## The hero ship is mid-poly.
func test_ship_is_mid_poly() -> void:
	var tris := _tris(ShipMesh.build())
	assert_true(tris >= 1500 and tris <= 4000, "ship has %d triangles" % tris)


## Every other asset respects the low-poly budget.
func test_lowpoly_budget() -> void:
	for builder in MeshCatalog.low_poly_builders():
		var mesh: ArrayMesh = builder.call()
		var tris := _tris(mesh)
		assert_true(tris > 12 and tris < 1200, "low-poly asset has %d triangles" % tris)


## The catalog lists every baked asset name with a builder.
func test_catalog_complete() -> void:
	var names: Array = MeshCatalog.builders().keys()
	for n in ["ship", "fighter", "fuel_tank", "turret_base", "turret_head", "silo", "radar_base", "radar_dish", "pylon", "missile", "tracer_launcher", "boss_body", "boss_leg", "boss_pod", "floor_tile", "asteroid", "wall_trim", "raider", "capsule"]:
		assert_true(n in names, "missing mesh %s" % n)


## Closed meshes have outward-facing triangles (negative signed volume in Godot's clockwise front order).
func test_meshes_face_outward() -> void:
	var all := MeshCatalog.builders()
	for key in all.keys():
		var mesh: ArrayMesh = all[key].call()
		var arrays := mesh.surface_get_arrays(0)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var vol := 0.0
		for i in range(0, v.size(), 3):
			vol += v[i].dot(v[i + 1].cross(v[i + 2]))
		assert_true(vol < 0.0, "%s body faces inward (volume %f)" % [key, vol])
