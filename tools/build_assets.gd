extends SceneTree
## Bakes every procedural mesh to assets/meshes/<name>.res.
## Usage: godot --headless --path . -s tools/build_assets.gd


## Builds and saves all meshes, then quits (exit code 1 on any failure).
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(MeshCatalog.OUTPUT_DIR)
	var builders := MeshCatalog.builders()
	var errors := 0
	for key in builders.keys():
		var mesh: ArrayMesh = builders[key].call()
		var path: String = MeshCatalog.OUTPUT_DIR + key + ".res"
		var err := ResourceSaver.save(mesh, path)
		if err != OK:
			printerr("Failed to save %s: %s" % [path, error_string(err)])
			errors += 1
			continue
		var tris := 0
		for s in mesh.get_surface_count():
			tris += mesh.surface_get_array_len(s) / 3
		print("baked %-16s %5d tris" % [key, tris])
	quit(1 if errors > 0 else 0)
