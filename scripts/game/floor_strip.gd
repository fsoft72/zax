class_name FloorStrip
extends Node3D
## Streams fortress floor chunks (grid deck, parapets, decorations) for the
## track-distance ranges where a fortress exists.

const CHUNK_LENGTH := 20.0
const FLOOR_WIDTH := 46.0
const FLOOR_THICKNESS := 3.0
const AHEAD := 150.0
const BEHIND := 40.0
const PARAPET_X := ShipMotion.HALF_WIDTH + 2.4

var _ranges: Array[Vector2] = []
var _chunks := {}
var _floor_material: ShaderMaterial
var _parapet_material: StandardMaterial3D
var _trim_material: StandardMaterial3D


## Prepares shared materials.
func _ready() -> void:
	_floor_material = ShaderMaterial.new()
	_floor_material.shader = load("res://scripts/game/floor_grid.gdshader")
	_parapet_material = StandardMaterial3D.new()
	_parapet_material.albedo_color = Palette.FORT
	_parapet_material.roughness = 0.7
	_trim_material = StandardMaterial3D.new()
	_trim_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trim_material.albedo_color = Palette.ENGINE_GLOW * 1.3


## Sets the fortress ranges as Vector2(start_distance, end_distance) and rebuilds.
func set_ranges(ranges: Array[Vector2]) -> void:
	_ranges = ranges
	for key in _chunks.keys():
		_chunks[key].queue_free()
	_chunks.clear()


## Returns true when the floor exists at the given track distance.
func has_floor_at(distance: float) -> bool:
	for r in _ranges:
		if distance >= r.x and distance < r.y: return true
	return false


## Creates chunks entering the window and frees the ones that left it.
func update(distance: float) -> void:
	var first := int(floor((distance - BEHIND) / CHUNK_LENGTH))
	var last := int(ceil((distance + AHEAD) / CHUNK_LENGTH))
	for key in _chunks.keys():
		if key >= first and key <= last: continue
		_chunks[key].queue_free()
		_chunks.erase(key)
	for i in range(first, last + 1):
		if _chunks.has(i): continue
		if not has_floor_at((i + 0.5) * CHUNK_LENGTH): continue
		_chunks[i] = _build_chunk(i)


## Builds one chunk covering distances [i * L, (i + 1) * L].
func _build_chunk(i: int) -> Node3D:
	var chunk := Node3D.new()
	chunk.position = Vector3(0.0, 0.0, -(i + 0.5) * CHUNK_LENGTH)
	add_child(chunk)
	var deck := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(FLOOR_WIDTH, FLOOR_THICKNESS, CHUNK_LENGTH)
	deck.mesh = box
	deck.material_override = _floor_material
	deck.position.y = -FLOOR_THICKNESS * 0.5
	chunk.add_child(deck)
	for side in [-1.0, 1.0]:
		var parapet := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(1.4, 1.1, CHUNK_LENGTH)
		pb.material = _parapet_material
		parapet.mesh = pb
		parapet.position = Vector3(PARAPET_X * side, 0.55, 0.0)
		chunk.add_child(parapet)
		var trim := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(0.18, 0.08, CHUNK_LENGTH)
		tb.material = _trim_material
		trim.mesh = tb
		trim.position = Vector3((PARAPET_X - 0.72) * side, 0.95, 0.0)
		chunk.add_child(trim)
	_decorate(chunk, i)
	return chunk


## Adds deterministic decorations outside the flight corridor.
func _decorate(chunk: Node3D, i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = i * 7919 + 13
	for n in 3:
		var tile := MeshInstance3D.new()
		tile.mesh = MeshCatalog.get_mesh("floor_tile")
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		tile.position = Vector3(side * rng.randf_range(11.0, 20.0), 0.0, rng.randf_range(-8.0, 8.0))
		tile.rotation.y = rng.randi_range(0, 3) * PI * 0.5
		chunk.add_child(tile)
	if rng.randf() < 0.35:
		var tank := MeshInstance3D.new()
		tank.mesh = MeshCatalog.get_mesh("radar_base")
		tank.position = Vector3((-1.0 if rng.randf() < 0.5 else 1.0) * rng.randf_range(12.0, 19.0), 0.0, rng.randf_range(-6.0, 6.0))
		chunk.add_child(tank)
