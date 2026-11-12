class_name WallLayout
extends RefCounted
## Splits a corridor-wide wall with one rectangular gap into solid blocks.
## Gap rect uses (x, altitude) coordinates: Rect2(x_min, alt_min, width, height).

const WALL_THICKNESS := 1.0
const MIN_SIZE := 0.01


## Returns the solid boxes (left, right, below, above the gap), skipping empty ones.
static func blocks(half_width: float, height: float, gap: Rect2) -> Array[AABB]:
	var result: Array[AABB] = []
	var t := WALL_THICKNESS
	var gx0 := clampf(gap.position.x, -half_width, half_width)
	var gx1 := clampf(gap.end.x, -half_width, half_width)
	var gy0 := clampf(gap.position.y, 0.0, height)
	var gy1 := clampf(gap.end.y, 0.0, height)
	_append(result, Vector3(-half_width, 0.0, -t * 0.5), Vector3(gx0 + half_width, height, t))
	_append(result, Vector3(gx1, 0.0, -t * 0.5), Vector3(half_width - gx1, height, t))
	_append(result, Vector3(gx0, 0.0, -t * 0.5), Vector3(gx1 - gx0, gy0, t))
	_append(result, Vector3(gx0, gy1, -t * 0.5), Vector3(gx1 - gx0, height - gy1, t))
	return result


## Shrinks a gap vertically around its center, never below `min_height`.
static func shrink_gap(gap: Rect2, amount: float, min_height: float) -> Rect2:
	var center := gap.get_center()
	var h := maxf(gap.size.y - amount, minf(min_height, gap.size.y))
	return Rect2(gap.position.x, center.y - h * 0.5, gap.size.x, h)


## Appends a box when both its width and height are non-trivial.
static func _append(list: Array[AABB], pos: Vector3, size: Vector3) -> void:
	if size.x < MIN_SIZE or size.y < MIN_SIZE: return
	list.append(AABB(pos, size))
