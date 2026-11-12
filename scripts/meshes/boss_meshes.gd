class_name BossMeshes
extends RefCounted
## Original boss "WARDEN": a heavy armored walker with a shoulder missile pod.
## Faces +Z (toward the player). Body pivot at hip height.


## Armored hull: wedge-shaped torso with a sensor visor and exhaust stacks.
static func body() -> ArrayMesh:
	var st := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	var id := Basis.IDENTITY
	MeshKit.frustum(st, Transform3D(id, Vector3(0, 0.6, 0)), Vector3(3.6, 1.2, 2.6), Vector2(0.9, 0.85), Palette.BOSS_DARK)
	MeshKit.frustum(st, Transform3D(id, Vector3(0, 1.9, 0)), Vector3(3.2, 1.4, 2.4), Vector2(0.75, 0.7), Palette.BOSS)
	MeshKit.frustum(st, Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 1.6, 1.25)), Vector3(2.6, 1.6, 0.4), Vector2(0.8, 1.0), Palette.BOSS)
	MeshKit.box(st, Transform3D(id, Vector3(0, 2.75, 0.3)), Vector3(1.4, 0.4, 1.0), Palette.BOSS_DARK)
	MeshKit.box(glow, Transform3D(id, Vector3(0, 2.75, 0.82)), Vector3(1.1, 0.14, 0.06), Palette.ENEMY_GLOW)
	for side in [-1.0, 1.0]:
		MeshKit.cylinder(st, Transform3D(id, Vector3(1.0 * side, 3.0, -0.8)), 0.22, 1.0, 8, Palette.BOSS_DARK)
		MeshKit.cylinder(glow, Transform3D(id, Vector3(1.0 * side, 3.52, -0.8)), 0.15, 0.04, 8, Palette.ACCENT)
		MeshKit.frustum(st, Transform3D(Basis(Vector3.BACK, 0.25 * side), Vector3(1.75 * side, 1.9, 0)), Vector3(0.5, 1.2, 1.8), Vector2(0.7, 0.8), Palette.HAZARD)
		MeshKit.box(st, Transform3D(id, Vector3(1.85 * side, 0.6, 0)), Vector3(0.5, 0.6, 1.0), Palette.BOSS_DARK)
	return MeshKit.commit(st, glow)


## One leg (hip at y = 0, foot at y = -3). Use mirrored placement for the other side.
static func leg() -> ArrayMesh:
	var st := MeshKit.new_tool()
	var id := Basis.IDENTITY
	MeshKit.cylinder(st, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0, 0)), 0.4, 0.7, 8, Palette.BOSS_DARK)
	MeshKit.frustum(st, Transform3D(Basis(Vector3.RIGHT, -0.3), Vector3(0, -0.8, -0.2)), Vector3(0.6, 1.6, 0.7), Vector2(1.2, 1.2), Palette.BOSS)
	MeshKit.cylinder(st, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, -1.5, -0.45)), 0.3, 0.6, 8, Palette.BOSS_DARK)
	MeshKit.frustum(st, Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, -2.2, -0.25)), Vector3(0.5, 1.4, 0.6), Vector2(1.3, 1.3), Palette.BOSS)
	MeshKit.frustum(st, Transform3D(id, Vector3(0, -2.85, 0.1)), Vector3(1.0, 0.3, 1.6), Vector2(0.8, 0.85), Palette.BOSS_DARK)
	MeshKit.box(st, Transform3D(id, Vector3(0, -2.9, 0.95)), Vector3(0.9, 0.2, 0.3), Palette.HAZARD)
	return MeshKit.commit(st)


## Missile launcher pod (weak point): box with 2x3 glowing tubes facing +Z.
static func pod() -> ArrayMesh:
	var st := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(st, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0)), Vector3(1.6, 1.8, 1.2), Vector2(0.9, 0.9), Palette.HAZARD)
	MeshKit.box(st, Transform3D(Basis.IDENTITY, Vector3(0, 0.66, -0.2)), Vector3(1.2, 0.12, 1.2), Palette.BOSS_DARK)
	var tube := Basis(Vector3.RIGHT, PI * 0.5)
	for row in 2:
		for col in 3:
			var at := Vector3((col - 1) * 0.42, (row - 0.5) * 0.45, 0.95)
			MeshKit.cylinder(st, Transform3D(tube, at), 0.16, 0.2, 8, Palette.BOSS_DARK)
			MeshKit.cylinder(glow, Transform3D(tube, at + Vector3(0, 0, 0.08)), 0.11, 0.06, 8, Palette.ACCENT)
	return MeshKit.commit(st, glow)
