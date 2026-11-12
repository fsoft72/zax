class_name MeshCatalog
extends RefCounted
## Maps baked asset names to their builder callables.

const OUTPUT_DIR := "res://assets/meshes/"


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


## Loads a baked mesh by name; fails fast when the asset was not baked.
static func get_mesh(mesh_name: String) -> Mesh:
	var path := OUTPUT_DIR + mesh_name + ".res"
	assert(ResourceLoader.exists(path), "Mesh not baked: %s (run tools/build_assets.gd)" % path)
	return load(path)
