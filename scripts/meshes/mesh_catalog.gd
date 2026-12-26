class_name MeshCatalog
extends RefCounted
## Loads the Blender models used in game, and maps the legacy procedural assets
## to their builder callables.

const OUTPUT_DIR := "res://assets/meshes/"
## Blender models used by the game (source: art/zax_models.blend).
const MODEL_DIR := "res://assets/models/"
const MODELS: Array[String] = [
	"ship", "fighter", "raider", "missile", "capsule", "asteroid_0", "asteroid_1", "asteroid_2",
	"debris_0", "debris_1", "debris_2", "fuel_tank", "turret_base", "turret_head", "silo",
	"radar_base", "radar_dish", "pylon", "tracer_launcher", "wall_trim", "gap_corner", "beacon",
	"buttress", "parapet", "mod_block", "mod_vent", "mod_tanks", "mod_tower", "mod_pipes", "mod_pad", "mod_refinery", "mod_reactor",
	"boss_body", "boss_leg", "boss_pod", "logo",
]

static var _cache := {}


## Returns {name: Callable} for every asset.
static func builders() -> Dictionary:
	return {
		"ship": ShipMesh.build,
		"fighter": EnemyMeshes.fighter,
		"missile": EnemyMeshes.missile,
		"asteroid": EnemyMeshes.asteroid,
		"raider": EnemyMeshes.raider,
		"capsule": EnemyMeshes.capsule,
		"fuel_tank": FortressMeshes.fuel_tank,
		"turret_base": FortressMeshes.turret_base,
		"turret_head": FortressMeshes.turret_head,
		"silo": FortressMeshes.silo,
		"radar_base": FortressMeshes.radar_base,
		"radar_dish": FortressMeshes.radar_dish,
		"pylon": FortressMeshes.pylon,
		"tracer_launcher": FortressMeshes.tracer_launcher,
		"floor_tile": FortressMeshes.floor_tile,
		"wall_trim": FortressMeshes.wall_trim,
		"boss_body": BossMeshes.body,
		"boss_leg": BossMeshes.leg,
		"boss_pod": BossMeshes.pod,
	}


## Builders for every asset except the mid-poly ship.
static func low_poly_builders() -> Array:
	var list: Array = []
	var all := builders()
	for key in all.keys():
		if key == "ship": continue
		list.append(all[key])
	return list


## Loads a Blender model (assets/models/<name>.glb) as a mesh with the shared model
## material; fails fast when the model does not exist.
static func get_mesh(mesh_name: String) -> Mesh:
	if _cache.has(mesh_name): return _cache[mesh_name]
	var path := MODEL_DIR + mesh_name + ".glb"
	assert(ResourceLoader.exists(path), "Model not found: %s" % path)
	var root: Node = (load(path) as PackedScene).instantiate()
	var found := root.find_children("*", "MeshInstance3D", true, false)
	assert(found.size() == 1, "%s must contain exactly one mesh" % path)
	var mesh: Mesh = (found[0] as MeshInstance3D).mesh
	root.free()
	for i in mesh.get_surface_count():
		mesh.surface_set_material(i, Palette.model_material())
	_cache[mesh_name] = mesh
	return mesh
