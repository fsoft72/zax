class_name ShipMesh
extends RefCounted
## Mid-poly hero ship. Nose points to -Z, Y is up. Length ~3.2, span ~3.0.

const HULL_SEGMENTS := 20

## Fuselage profile: [t (forward position), half width, half height, vertical offset, band color index].
## Color index: 0 hull, 1 accent, 2 dark.
const HULL_PROFILE := [
	[-1.35, 0.30, 0.20, 0.05, 2],
	[-1.25, 0.38, 0.26, 0.05, 2],
	[-1.05, 0.44, 0.30, 0.05, 0],
	[-0.75, 0.48, 0.32, 0.05, 0],
	[-0.45, 0.50, 0.33, 0.04, 1],
	[-0.30, 0.50, 0.33, 0.04, 0],
	[-0.05, 0.48, 0.32, 0.03, 0],
	[0.25, 0.44, 0.30, 0.02, 0],
	[0.55, 0.38, 0.27, 0.01, 0],
	[0.80, 0.32, 0.23, 0.0, 1],
	[0.95, 0.28, 0.21, 0.0, 0],
	[1.20, 0.21, 0.16, -0.02, 0],
	[1.45, 0.13, 0.10, -0.04, 0],
	[1.65, 0.06, 0.05, -0.05, 2],
	[1.78, 0.015, 0.015, -0.06, 2],
]


## Builds the ship mesh (body + glow surfaces).
static func build() -> ArrayMesh:
	var body := MeshKit.new_tool(false)
	var glow := MeshKit.new_tool()
	_fuselage(body)
	_canopy(body)
	_wing(body, glow, 1.0)
	_wing(body, glow, -1.0)
	_nacelle(body, glow, 1.0)
	_nacelle(body, glow, -1.0)
	_fins(body)
	_intakes(body)
	return MeshKit.commit(body, glow)


## Transform mapping local +Y (loft axis) to world -Z (forward).
static func _forward_xf(origin := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), origin)


## Hull ring with a flattened belly: local z maps to world altitude.
static func _hull_ring(w: float, h: float, t: float, yoff: float, segs: int) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in segs:
		var a := TAU * float(i) / float(segs)
		var up := sin(a)
		var height := up * h if up > 0.0 else up * h * 0.55
		pts.append(Vector3(cos(a) * w, t, height + yoff))
	# Local +Z maps to world +Y, which mirrors the ring: reverse to keep it counter-clockwise.
	pts.reverse()
	return pts


## Main fuselage loft with paint bands.
static func _fuselage(st: SurfaceTool) -> void:
	var rings: Array = []
	var colors: Array = []
	var band := [Palette.HULL, Palette.ACCENT, Palette.HULL_DARK]
	for p in HULL_PROFILE:
		rings.append(_hull_ring(p[1], p[2], p[0], p[3], HULL_SEGMENTS))
		colors.append(band[p[4]])
	MeshKit.loft(st, _forward_xf(), rings, colors, true)


## Bubble canopy on top of the fuselage.
static func _canopy(st: SurfaceTool) -> void:
	var rings: Array = []
	var count := 9
	for i in count:
		var k := float(i) / float(count - 1)
		var t := lerpf(0.05, 0.95, k)
		var s := sin(k * PI)
		var w := 0.02 + 0.22 * s
		var h := 0.02 + 0.2 * s
		var pts := PackedVector3Array()
		for j in 14:
			var a := TAU * float(j) / 14.0
			var up := maxf(sin(a), -0.15)
			pts.append(Vector3(cos(a) * w, t, up * h + 0.26))
		pts.reverse()
		rings.append(pts)
	MeshKit.loft(st, _forward_xf(), rings, Palette.CANOPY, true)


## Swept wing with wingtip cannon. `side` is +1 (right) or -1 (left).
static func _wing(body: SurfaceTool, glow: SurfaceTool, side: float) -> void:
	var xf := Transform3D(Basis(Vector3.BACK, -PI * 0.5 * side), Vector3.ZERO)
	var rings: Array = []
	var colors: Array = []
	var stations := 7
	for i in stations:
		var k := float(i) / float(stations - 1)
		var span := lerpf(0.35, 1.45, k)
		var chord := lerpf(1.35, 0.42, k)
		var sweep := lerpf(-0.1, 0.55, k)
		var thick := lerpf(0.07, 0.035, k)
		var dihedral := -0.08 * k
		var pts := PackedVector3Array()
		for j in 10:
			var a := TAU * float(j) / 10.0
			# Airfoil-ish: thicker toward the leading edge (-Z).
			var z := sin(a) * chord * 0.5
			var x := cos(a) * thick * (1.0 - 0.5 * clampf(-z / chord + 0.5, 0.0, 1.0))
			pts.append(Vector3(x * side + dihedral * side, span, -z + sweep))
		if side < 0.0: pts.reverse()
		rings.append(pts)
		colors.append(Palette.ACCENT if i == stations - 2 else Palette.HULL)
	MeshKit.loft(body, xf, rings, colors, true)
	_cannon(body, glow, Vector3(1.5 * side, -0.02, 0.35))


## Wingtip laser cannon pointing forward.
static func _cannon(body: SurfaceTool, glow: SurfaceTool, at: Vector3) -> void:
	MeshKit.cylinder_tapered(body, _forward_xf(at + Vector3(0, 0, -0.1)), 0.09, 0.06, 1.0, 10, Palette.HULL_DARK)
	MeshKit.cylinder(body, _forward_xf(at + Vector3(0, 0, -0.75)), 0.035, 0.4, 8, Palette.HULL_DARK)
	MeshKit.cylinder(glow, _forward_xf(at + Vector3(0, 0, -0.97)), 0.045, 0.06, 8, Palette.ENGINE_GLOW)


## Engine nacelle with glowing exhaust. `side` is +1 or -1.
static func _nacelle(body: SurfaceTool, glow: SurfaceTool, side: float) -> void:
	var origin := Vector3(0.55 * side, -0.02, 0.0)
	var profile := [[-1.55, 0.2], [-1.45, 0.24], [-1.1, 0.25], [-0.5, 0.23], [0.1, 0.17], [0.4, 0.06]]
	var rings: Array = []
	for p in profile:
		rings.append(MeshKit.ring(p[1], p[1], 16, p[0]))
	var colors := [Palette.HULL_DARK, Palette.HULL, Palette.HULL, Palette.ACCENT, Palette.HULL]
	MeshKit.loft(body, _forward_xf(origin), rings, colors, true)
	MeshKit.cylinder(glow, _forward_xf(origin + Vector3(0, 0, 1.56)), 0.17, 0.04, 16, Palette.ENGINE_GLOW)
	MeshKit.cone(glow, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), origin + Vector3(0, 0, 1.7)), 0.12, 0.3, 8, Palette.ENGINE_GLOW)


## Twin canted tail fins.
static func _fins(st: SurfaceTool) -> void:
	for side in [-1.0, 1.0]:
		var basis := Basis(Vector3.BACK, -0.35 * side)
		MeshKit.frustum(st, Transform3D(basis, Vector3(0.28 * side, 0.45, 1.0)), Vector3(0.05, 0.6, 0.6), Vector2(1.0, 0.45), Palette.HULL)
		MeshKit.box(st, Transform3D(basis, Vector3(0.39 * side, 0.74, 1.08)), Vector3(0.06, 0.06, 0.32), Palette.ACCENT)


## Side air intakes.
static func _intakes(st: SurfaceTool) -> void:
	for side in [-1.0, 1.0]:
		MeshKit.frustum(st, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.42 * side, 0.08, -0.25)), Vector3(0.2, 0.7, 0.16), Vector2(0.8, 0.8), Palette.HULL_DARK)
