class_name Hitbox
extends RefCounted
## Factory for Area3D hitboxes tagged with their owning entity.

const ENTITY_META := &"entity"


## Creates a box Area3D under `owner_node` on `layer`, detecting `mask`.
static func box(owner_node: Node3D, size: Vector3, offset: Vector3, layer: int, mask: int) -> Area3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return _make(owner_node, shape, offset, layer, mask)


## Creates a vertical cylinder Area3D.
static func cylinder(owner_node: Node3D, radius: float, height: float, offset: Vector3, layer: int, mask: int) -> Area3D:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	return _make(owner_node, shape, offset, layer, mask)


## Returns the entity attached to an area, or null.
static func entity_of(area: Area3D) -> Node:
	if area == null or not area.has_meta(ENTITY_META): return null
	var e = area.get_meta(ENTITY_META)
	if not is_instance_valid(e): return null
	return e


## Builds the Area3D with one collision shape.
static func _make(owner_node: Node3D, shape: Shape3D, offset: Vector3, layer: int, mask: int) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = layer
	area.collision_mask = mask
	area.monitoring = mask != 0
	area.set_meta(ENTITY_META, owner_node)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = offset
	area.add_child(cs)
	owner_node.add_child(area)
	return area
