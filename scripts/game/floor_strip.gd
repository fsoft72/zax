class_name FloorStrip
extends Node3D
## Streams fortress floor chunks (armoured deck, parapets, flank machinery) for the
## track-distance ranges where a fortress exists.

const CHUNK_LENGTH := 20.0
const FLOOR_WIDTH := 46.0
const FLOOR_THICKNESS := 3.0
const AHEAD := 150.0
const BEHIND := 40.0
const PARAPET_X := ShipMotion.HALF_WIDTH + 2.4
## Length of one modelled segment (parapet, pipes and flank module rows).
const SEGMENT := 5.0
const PIPES_X := 10.75
## Brightness of the scenery outside the corridor.
const FLANK_SHADE := 0.42
const PIPES_SHADE := 0.16
## Phase moods as [plate tint, lamp color, scenery tint, landmark model], picked per phase.
const THEMES := {
	"FORTRESS A": [Vector3(1.0, 1.0, 1.0), Color(0.2, 0.8, 1.0), Vector3(1.0, 1.0, 1.0), ""],
	"FORTRESS B": [Vector3(1.25, 0.9, 0.66), Color(1.0, 0.5, 0.1), Vector3(1.5, 1.0, 0.62), "mod_refinery"],
	"WARDEN": [Vector3(0.95, 0.56, 0.6), Color(1.0, 0.12, 0.1), Vector3(1.35, 0.62, 0.66), "mod_reactor"],
}
const LANDMARK_CHANCE := 0.4
const FLANK_COLUMNS := [14.7, 19.9]
## Flank modules. The camera looks from the right, so only low ones may stand there.
const MODULES_LEFT := ["mod_block", "mod_tower", "mod_vent", "mod_tanks", "mod_pad", "mod_block"]
const MODULES_RIGHT := ["mod_block", "mod_vent", "mod_tanks", "mod_pad", "mod_vent"]

var _ranges: Array[Vector2] = []
var _chunks := {}
## Mood of the chunk being built.
var _theme: Array = THEMES["FORTRESS A"]
## Returns the phase name at a track distance; unset on the title screen.
var phase_name_at := Callable()
var _floor_material: ShaderMaterial


## Prepares shared materials.
func _ready() -> void:
	_floor_material = ShaderMaterial.new()
	_floor_material.shader = load("res://shaders/deck.gdshader")
	Fx.bind_surface(_floor_material, "deck")
	Fx.bind_surface(_floor_material, "wall")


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
	_theme = THEMES["FORTRESS A"]
	if phase_name_at.is_valid(): _theme = THEMES.get(phase_name_at.call((i + 0.5) * CHUNK_LENGTH), _theme)
	deck.set_instance_shader_parameter("tint", _theme[0])
	deck.set_instance_shader_parameter("lamp_tint", _theme[1])
	chunk.add_child(deck)
	for side in [-1.0, 1.0]:
		var yaw := 0.0 if side > 0.0 else PI
		for n in int(CHUNK_LENGTH / SEGMENT):
			var z := (n + 0.5) * SEGMENT - CHUNK_LENGTH * 0.5
			_model(chunk, "parapet", Vector3(PARAPET_X * side, 0.0, z), yaw)
			_model(chunk, "mod_pipes", Vector3(PIPES_X * side, 0.0, z), yaw)
	_decorate(chunk, i)
	return chunk


## Adds one Blender model to the chunk.
func _model(chunk: Node3D, mesh_name: String, pos: Vector3, yaw: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshCatalog.get_mesh(mesh_name)
	mi.position = pos
	mi.rotation.y = yaw
	mi.set_instance_shader_parameter("tint", _theme[2])
	mi.set_instance_shader_parameter("shade", PIPES_SHADE if mesh_name == "mod_pipes" else (1.0 if mesh_name == "parapet" else FLANK_SHADE))
	# Occlusion is baked in the models: real shadows here would only cost a second draw.
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.add_child(mi)
	return mi


## Fills the flanks with deterministic machinery outside the flight corridor.
func _decorate(chunk: Node3D, i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = i * 7919 + 13
	for side in [-1.0, 1.0]:
		var pool: Array = MODULES_LEFT if side < 0.0 else MODULES_RIGHT
		for column in FLANK_COLUMNS:
			for n in int(CHUNK_LENGTH / SEGMENT):
				if rng.randf() < 0.12: continue
				var z := (n + 0.5) * SEGMENT - CHUNK_LENGTH * 0.5
				var type: String = pool[rng.randi() % pool.size()]
				if _theme[3] != "" and rng.randf() < LANDMARK_CHANCE: type = _theme[3]
				var pos := Vector3(column * side, 0.0, z)
				_model(chunk, type, pos, rng.randi_range(0, 1) * PI)
				if type == "mod_vent": _steam(chunk, pos + Vector3(0.0, 1.1, 0.0))
				if type == "mod_pad" and rng.randf() < 0.6:
					_model(chunk, "raider" if rng.randf() < 0.5 else "fighter", pos + Vector3(0.0, 0.62, 0.0), rng.randf() * TAU)


## Slow steam rising from a vent.
func _steam(chunk: Node3D, pos: Vector3) -> void:
	var p := Fx.puffs(7, 2.6, 0.9, Color(1.0, 1.0, 1.0, 0.0))
	p.one_shot = false
	p.explosiveness = 0.0
	p.preprocess = 2.6
	p.spread = 15.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.2
	p.position = pos
	chunk.add_child(p)
