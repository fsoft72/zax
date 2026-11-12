class_name EnemyMeshes
extends RefCounted
## Low-poly enemy and projectile meshes. Forward is -Z.


## Enemy fighter: aggressive forward-swept silhouette.
static func fighter() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	var fwd := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	var rings: Array = []
	for p in [[-0.9, 0.22], [-0.6, 0.3], [0.0, 0.28], [0.6, 0.16], [1.0, 0.03]]:
		rings.append(MeshKit.ring(p[1], p[1] * 0.7, 8, p[0]))
	MeshKit.loft(body, fwd, rings, [Palette.ENEMY_DARK, Palette.ENEMY, Palette.ENEMY, Palette.ENEMY_DARK], true)
	for side in [-1.0, 1.0]:
		var a := Vector3(0.25 * side, 0.0, -0.3)
		var b := Vector3(1.3 * side, 0.05, -0.6)
		var c := Vector3(1.2 * side, 0.05, 0.1)
		var d := Vector3(0.25 * side, 0.0, 0.6)
		var up := Vector3(0, 0.05, 0)
		if side > 0.0:
			MeshKit.quad(body, a + up, d + up, c + up, b + up, Palette.ENEMY)
			MeshKit.quad(body, a - up, b - up, c - up, d - up, Palette.ENEMY_DARK)
		else:
			MeshKit.quad(body, a + up, b + up, c + up, d + up, Palette.ENEMY)
			MeshKit.quad(body, a - up, d - up, c - up, b - up, Palette.ENEMY_DARK)
		MeshKit.box(body, Transform3D(Basis.IDENTITY, Vector3(1.25 * side, 0.12, -0.2)), Vector3(0.1, 0.3, 0.8), Palette.ENEMY_DARK)
		MeshKit.cylinder(glow, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.12 * side, 0.0, 0.95)), 0.1, 0.08, 6, Palette.ENEMY_GLOW)
	MeshKit.box(glow, Transform3D(Basis.IDENTITY, Vector3(0, 0.2, -0.35)), Vector3(0.22, 0.08, 0.3), Palette.ENEMY_GLOW)
	return MeshKit.commit(body, glow)


## Raider: twin-boom attack plane with a straight wing. Points to -Z.
static func raider() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	var fwd := Basis(Vector3.RIGHT, -PI * 0.5)
	var rings: Array = []
	for p in [[-0.8, 0.18], [-0.5, 0.32], [0.3, 0.3], [0.7, 0.12]]:
		rings.append(MeshKit.ring(p[1], p[1] * 0.8, 8, p[0]))
	MeshKit.loft(body, Transform3D(fwd, Vector3.ZERO), rings, [Palette.HAZARD, Palette.ENEMY_DARK, Palette.ENEMY_DARK], true)
	MeshKit.box(body, Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.1)), Vector3(3.0, 0.08, 0.6), Palette.ENEMY_DARK)
	for side in [-1.0, 1.0]:
		MeshKit.cylinder_tapered(body, Transform3D(fwd, Vector3(0.8 * side, 0.0, 0.3)), 0.12, 0.07, 1.6, 6, Palette.ENEMY_DARK)
		MeshKit.box(body, Transform3D(Basis.IDENTITY, Vector3(0.8 * side, 0.2, 1.05)), Vector3(0.06, 0.4, 0.3), Palette.HAZARD)
		MeshKit.box(body, Transform3D(Basis.IDENTITY, Vector3(1.45 * side, 0.0, -0.1)), Vector3(0.1, 0.1, 0.7), Palette.HAZARD)
		MeshKit.cylinder(glow, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.8 * side, 0.0, 1.12)), 0.08, 0.05, 6, Palette.HAZARD)
	MeshKit.box(body, Transform3D(Basis.IDENTITY, Vector3(0, 0.38, 1.05)), Vector3(1.7, 0.06, 0.25), Palette.ENEMY_DARK)
	MeshKit.box(glow, Transform3D(Basis.IDENTITY, Vector3(0, 0.16, -0.45)), Vector3(0.18, 0.06, 0.25), Palette.HAZARD)
	return MeshKit.commit(body, glow)


## Capsule shell: pill lying along X, body only (the glowing band is added per kind).
static func capsule() -> ArrayMesh:
	var body := MeshKit.new_tool(false)
	var side := Basis(Vector3.BACK, -PI * 0.5)
	var rings: Array = []
	var profile := [[-0.75, 0.05], [-0.7, 0.22], [-0.6, 0.33], [-0.45, 0.38], [0.45, 0.38], [0.6, 0.33], [0.7, 0.22], [0.75, 0.05]]
	for p in profile:
		rings.append(MeshKit.ring(p[1], p[1], 12, p[0]))
	MeshKit.loft(body, Transform3D(side, Vector3.ZERO), rings, Palette.HULL, true)
	return MeshKit.commit(body)


## Missile: body, nose, fins, glowing exhaust. Points to -Z.
static func missile() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	var fwd := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	MeshKit.cylinder(body, fwd, 0.14, 1.1, 8, Palette.HULL)
	MeshKit.cone(body, Transform3D(fwd.basis, Vector3(0, 0, -0.75)), 0.14, 0.4, 8, Palette.ACCENT)
	for i in 4:
		var basis := Basis(Vector3.BACK, PI * 0.5 * i)
		MeshKit.frustum(body, Transform3D(basis, basis * Vector3(0.22, 0, 0.4)), Vector3(0.18, 0.03, 0.35), Vector2(0.4, 0.6), Palette.ACCENT_DARK)
	MeshKit.cone(glow, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.75)), 0.11, 0.4, 8, Palette.ENGINE_GLOW.lerp(Palette.ACCENT, 0.6))
	return MeshKit.commit(body, glow)


## Asteroid: displaced icosphere, deterministic.
static func asteroid() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var verts := _icosphere_vertices()
	var faces := _icosphere_faces()
	var sub := _subdivide(verts, faces)
	verts = sub[0]
	faces = sub[1]
	var displaced := PackedVector3Array()
	for v in verts:
		displaced.append(v.normalized() * rng.randf_range(0.8, 1.15))
	for f in faces:
		var c := Palette.ROCK if rng.randf() > 0.3 else Palette.ROCK_DARK
		MeshKit.tri(body, displaced[f[0]], displaced[f[1]], displaced[f[2]], c)
	return MeshKit.commit(body)


## Base icosahedron vertices.
static func _icosphere_vertices() -> PackedVector3Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var raw := [[-1, t, 0], [1, t, 0], [-1, -t, 0], [1, -t, 0], [0, -1, t], [0, 1, t], [0, -1, -t], [0, 1, -t], [t, 0, -1], [t, 0, 1], [-t, 0, -1], [-t, 0, 1]]
	var out := PackedVector3Array()
	for r in raw:
		out.append(Vector3(r[0], r[1], r[2]).normalized())
	return out


## Base icosahedron faces (counter-clockwise from outside).
static func _icosphere_faces() -> Array:
	return [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]


## Splits each triangle in 4, returning [vertices, faces].
static func _subdivide(verts: PackedVector3Array, faces: Array) -> Array:
	var out_v := verts.duplicate()
	var out_f: Array = []
	var cache := {}
	var mid := func(a: int, b: int) -> int:
		var key := Vector2i(mini(a, b), maxi(a, b))
		if cache.has(key): return cache[key]
		out_v.append(((out_v[a] + out_v[b]) * 0.5).normalized())
		cache[key] = out_v.size() - 1
		return out_v.size() - 1
	for f in faces:
		var ab: int = mid.call(f[0], f[1])
		var bc: int = mid.call(f[1], f[2])
		var ca: int = mid.call(f[2], f[0])
		out_f.append([f[0], ab, ca])
		out_f.append([f[1], bc, ab])
		out_f.append([f[2], ca, bc])
		out_f.append([ab, bc, ca])
	return [out_v, out_f]
