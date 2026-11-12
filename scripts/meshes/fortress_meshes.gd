class_name FortressMeshes
extends RefCounted
## Low-poly ground installations. Y is up, objects stand on y = 0.
## Weapons aim toward -Z in local space.

const UP := Transform3D.IDENTITY


## Returns a transform translated to `at`.
static func _at(at: Vector3, basis := Basis.IDENTITY) -> Transform3D:
	return Transform3D(basis, at)


## Fuel tank: striped cylinder with a dome top. Height ~2.2, radius 0.7.
static func fuel_tank() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.1, 0)), Vector3(1.8, 0.2, 1.8), Vector2(0.9, 0.9), Palette.FORT_DARK)
	var rings: Array = []
	var colors: Array = []
	var heights := [0.2, 0.45, 0.75, 1.05, 1.35, 1.65, 1.8]
	for i in heights.size():
		rings.append(MeshKit.ring(0.7, 0.7, 12, heights[i]))
		colors.append(Palette.FUEL_STRIPE if i % 2 == 1 else Palette.FUEL)
	for k in [0.85, 0.55, 0.15]:
		rings.append(MeshKit.ring(0.7 * k, 0.7 * k, 12, 1.8 + 0.45 * sqrt(1.0 - k * k)))
		colors.append(Palette.FUEL)
	MeshKit.loft(body, UP, rings, colors, true)
	MeshKit.cylinder(glow, _at(Vector3(0, 2.28, 0)), 0.1, 0.12, 6, Palette.HAZARD)
	return MeshKit.commit(body, glow)


## Turret base: armored octagonal plinth.
static func turret_base() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var rings := [MeshKit.ring(1.0, 1.0, 8, 0.0), MeshKit.ring(0.95, 0.95, 8, 0.5), MeshKit.ring(0.7, 0.7, 8, 0.75)]
	MeshKit.loft(body, UP, rings, [Palette.FORT_DARK, Palette.HAZARD], true)
	return MeshKit.commit(body)


## Turret head: rotating housing with twin barrels toward -Z. Pivot at its base.
static func turret_head() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.3, 0)), Vector3(1.0, 0.6, 1.1), Vector2(0.75, 0.7), Palette.FORT)
	var fwd := Basis(Vector3.RIGHT, -PI * 0.5)
	for side in [-0.22, 0.22]:
		MeshKit.cylinder(body, _at(Vector3(side, 0.35, -0.9), fwd), 0.09, 1.0, 8, Palette.FORT_DARK)
		MeshKit.cylinder(glow, _at(Vector3(side, 0.35, -1.41), fwd), 0.06, 0.04, 8, Palette.ENEMY_GLOW)
	MeshKit.box(glow, _at(Vector3(0, 0.45, -0.42)), Vector3(0.4, 0.1, 0.06), Palette.ENEMY_GLOW)
	return MeshKit.commit(body, glow)


## Missile silo: square bunker with open hatch and a hazard ring.
static func silo() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.35, 0)), Vector3(2.0, 0.7, 2.0), Vector2(0.8, 0.8), Palette.FORT)
	MeshKit.cylinder(body, _at(Vector3(0, 0.72, 0)), 0.55, 0.06, 12, Palette.HAZARD)
	MeshKit.cylinder(glow, _at(Vector3(0, 0.73, 0)), 0.42, 0.06, 12, Palette.ACCENT)
	for side in [-1.0, 1.0]:
		MeshKit.box(body, _at(Vector3(0.75 * side, 0.95, 0), Basis(Vector3.BACK, 0.9 * side)), Vector3(0.08, 0.6, 0.9), Palette.FORT_DARK)
	return MeshKit.commit(body, glow)


## Radar base: bunker with mast.
static func radar_base() -> ArrayMesh:
	var body := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.3, 0)), Vector3(1.6, 0.6, 1.6), Vector2(0.7, 0.7), Palette.FORT_DARK)
	MeshKit.cylinder_tapered(body, _at(Vector3(0, 1.2, 0)), 0.18, 0.1, 1.3, 8, Palette.FORT_LIGHT)
	return MeshKit.commit(body)


## Radar dish: shallow parabola facing +Z with feed horn. Pivot at the mast top.
static func radar_dish() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	var face := Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.RIGHT, -0.35)
	var rings := [MeshKit.ring(0.1, 0.1, 12, 0.0), MeshKit.ring(0.7, 0.7, 12, 0.2), MeshKit.ring(1.2, 1.2, 12, 0.45)]
	MeshKit.loft(body, Transform3D(face, Vector3(0, 0.3, 0)), rings, [Palette.FORT_LIGHT, Palette.HULL], true)
	MeshKit.cylinder(body, Transform3D(face, Vector3(0, 0.3, 0) + face * Vector3(0, 0.6, 0)), 0.04, 1.0, 6, Palette.FORT_DARK)
	MeshKit.box(glow, Transform3D(face, Vector3(0, 0.3, 0) + face * Vector3(0, 1.1, 0)), Vector3(0.18, 0.18, 0.18), Palette.ENEMY_GLOW)
	return MeshKit.commit(body, glow)


## Laser barrier pylon: tall post with glowing emitters on its inner face (+X).
static func pylon() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.25, 0)), Vector3(1.0, 0.5, 1.0), Vector2(0.8, 0.8), Palette.FORT_DARK)
	MeshKit.frustum(body, _at(Vector3(0, 4.25, 0)), Vector3(0.6, 7.5, 0.6), Vector2(0.7, 0.7), Palette.FORT)
	MeshKit.cone(body, _at(Vector3(0, 8.3, 0)), 0.3, 0.6, 6, Palette.HAZARD)
	for i in 6:
		MeshKit.box(glow, _at(Vector3(0, 1.0 + i * 1.15, 0)), Vector3(0.55, 0.12, 0.55), Palette.LASER)
	return MeshKit.commit(body, glow)


## Vertical tracer launcher: low armored box with a glowing muzzle.
static func tracer_launcher() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.3, 0)), Vector3(1.4, 0.6, 1.4), Vector2(0.75, 0.75), Palette.FORT_DARK)
	MeshKit.cylinder_tapered(body, _at(Vector3(0, 0.75, 0)), 0.35, 0.28, 0.4, 8, Palette.HAZARD)
	MeshKit.cylinder(glow, _at(Vector3(0, 0.96, 0)), 0.2, 0.04, 8, Palette.LASER)
	return MeshKit.commit(body, glow)


## Deck panel decoration 4x4 with greebles, top at y = 0.15.
static func floor_tile() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.frustum(body, _at(Vector3(0, 0.075, 0)), Vector3(4.0, 0.15, 4.0), Vector2(0.92, 0.92), Palette.FORT_LIGHT)
	MeshKit.box(body, _at(Vector3(-0.9, 0.22, -0.9)), Vector3(1.0, 0.14, 0.6), Palette.FORT_DARK)
	MeshKit.box(body, _at(Vector3(0.9, 0.2, 0.7)), Vector3(0.5, 0.1, 1.2), Palette.FORT)
	MeshKit.cylinder(body, _at(Vector3(0.8, 0.25, -0.9)), 0.3, 0.2, 8, Palette.FORT_DARK)
	MeshKit.box(glow, _at(Vector3(-0.9, 0.3, 0.9)), Vector3(0.12, 0.02, 0.12), Palette.ENGINE_GLOW)
	return MeshKit.commit(body, glow)


## Unit glowing trim bar (1 x 0.12 x 0.12) along X, used to outline wall gaps.
static func wall_trim() -> ArrayMesh:
	var body := MeshKit.new_tool()
	var glow := MeshKit.new_tool()
	MeshKit.box(body, UP, Vector3(1.0, 0.14, 0.14), Palette.FORT_DARK)
	MeshKit.box(glow, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.0)), Vector3(1.0, 0.08, 0.18), Palette.ENGINE_GLOW)
	return MeshKit.commit(body, glow)
