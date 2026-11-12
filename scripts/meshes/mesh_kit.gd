class_name MeshKit
extends RefCounted
## Primitive builders on top of SurfaceTool. Triangles are never indexed so
## generate_normals() produces flat (faceted) shading.
## All "outside" winding arguments are counter-clockwise seen from outside.


## Adds one triangle (a, b, c counter-clockwise seen from outside).
static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	st.set_color(color)
	# Godot treats clockwise as front-facing, so emit in reversed order.
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)


## Adds a quad (a, b, c, d counter-clockwise seen from outside).
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	tri(st, a, b, c, color)
	tri(st, a, c, d, color)


## Adds an axis-aligned box of `size` centered at the transform origin.
static func box(st: SurfaceTool, xf: Transform3D, size: Vector3, color: Color) -> void:
	var h := size * 0.5
	var p := func(x: float, y: float, z: float) -> Vector3: return xf * Vector3(x * h.x, y * h.y, z * h.z)
	var v000: Vector3 = p.call(-1, -1, -1)
	var v100: Vector3 = p.call(1, -1, -1)
	var v010: Vector3 = p.call(-1, 1, -1)
	var v110: Vector3 = p.call(1, 1, -1)
	var v001: Vector3 = p.call(-1, -1, 1)
	var v101: Vector3 = p.call(1, -1, 1)
	var v011: Vector3 = p.call(-1, 1, 1)
	var v111: Vector3 = p.call(1, 1, 1)
	quad(st, v001, v101, v111, v011, color) # +Z
	quad(st, v100, v000, v010, v110, color) # -Z
	quad(st, v101, v100, v110, v111, color) # +X
	quad(st, v000, v001, v011, v010, color) # -X
	quad(st, v011, v111, v110, v010, color) # +Y
	quad(st, v000, v100, v101, v001, color) # -Y


## Adds a box whose top face is scaled by `top_scale` (x, z), useful for bevels and frustums.
static func frustum(st: SurfaceTool, xf: Transform3D, size: Vector3, top_scale: Vector2, color: Color) -> void:
	var h := size * 0.5
	var bottom := PackedVector3Array([
		Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, -h.y, h.z), Vector3(-h.x, -h.y, h.z)])
	var top := PackedVector3Array()
	for v in bottom:
		top.append(Vector3(v.x * top_scale.x, h.y, v.z * top_scale.y))
	loft(st, xf, [_rev(bottom), _rev(top)], color, true)


## Adds a cylinder along local Y, centered at the origin, with flat caps.
static func cylinder(st: SurfaceTool, xf: Transform3D, radius: float, height: float, segments: int, color: Color, caps := true) -> void:
	cylinder_tapered(st, xf, radius, radius, height, segments, color, caps)


## Adds a cylinder along local Y with different bottom and top radii.
static func cylinder_tapered(st: SurfaceTool, xf: Transform3D, r_bottom: float, r_top: float, height: float, segments: int, color: Color, caps := true) -> void:
	var rings: Array = [ring(r_bottom, r_bottom, segments, -height * 0.5), ring(r_top, r_top, segments, height * 0.5)]
	loft(st, xf, rings, color, caps)


## Adds a cone along local Y, base at -height/2, apex at +height/2.
static func cone(st: SurfaceTool, xf: Transform3D, radius: float, height: float, segments: int, color: Color) -> void:
	var base := ring(radius, radius, segments, -height * 0.5)
	var apex := xf * Vector3(0, height * 0.5, 0)
	for i in segments:
		var a := xf * base[i]
		var b := xf * base[(i + 1) % segments]
		tri(st, a, b, apex, color)
	_cap(st, xf, base, color, false)


## Returns an elliptical ring in the XZ plane at height `y` (counter-clockwise seen from +Y).
static func ring(rx: float, rz: float, segments: int, y: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		pts.append(Vector3(cos(a) * rx, y, -sin(a) * rz))
	return pts


## Connects consecutive rings (same vertex count, counter-clockwise seen from the
## direction the rings advance toward) and optionally caps both ends.
## `colors` may be a single Color or an Array of per-ring band colors.
static func loft(st: SurfaceTool, xf: Transform3D, rings: Array, colors, caps := true) -> void:
	if rings.size() < 2: return
	var n: int = rings[0].size()
	for r in rings.size() - 1:
		var c: Color = colors[r] if colors is Array else colors
		var r0: PackedVector3Array = rings[r]
		var r1: PackedVector3Array = rings[r + 1]
		for i in n:
			var j := (i + 1) % n
			quad(st, xf * r0[i], xf * r0[j], xf * r1[j], xf * r1[i], c)
	if not caps: return
	var c_first: Color = colors[0] if colors is Array else colors
	var c_last: Color = colors[colors.size() - 1] if colors is Array else colors
	_cap(st, xf, rings[0], c_first, false)
	_cap(st, xf, rings[rings.size() - 1], c_last, true)


## Builds a fan cap over a ring. `facing_forward` caps the far end of a loft.
static func _cap(st: SurfaceTool, xf: Transform3D, pts: PackedVector3Array, color: Color, facing_forward: bool) -> void:
	var center := Vector3.ZERO
	for p in pts:
		center += p
	center /= float(pts.size())
	var n := pts.size()
	for i in n:
		var a := xf * pts[i]
		var b := xf * pts[(i + 1) % n]
		if facing_forward:
			tri(st, xf * center, a, b, color)
		else:
			tri(st, xf * center, b, a, color)


## Returns the points in reversed order.
static func _rev(pts: PackedVector3Array) -> PackedVector3Array:
	var out := pts.duplicate()
	out.reverse()
	return out


## Builds an ArrayMesh with up to two surfaces: body (lit, vertex colors) and glow (emissive).
static func commit(body: SurfaceTool, glow: SurfaceTool = null) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	body.generate_normals()
	body.commit(mesh)
	mesh.surface_set_material(0, Palette.body_material())
	if glow == null: return mesh
	glow.generate_normals()
	glow.commit(mesh)
	mesh.surface_set_material(1, Palette.glow_material())
	return mesh


## Creates a SurfaceTool ready for triangles. `flat` gives faceted low-poly shading.
static func new_tool(flat := true) -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if flat: st.set_smooth_group(-1)
	return st
