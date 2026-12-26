extends SceneTree
## Renders every Blender model in a grid and saves a screenshot to the given path.
## Usage: godot --path . -s tools/preview_meshes.gd -- <out.png> [mesh_name]

var _frames := 0
var _out := "user://preview.png"


## Builds the preview scene.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _out = args[0]
	var only := args[1] if args.size() > 1 else ""
	var root3d := Node3D.new()
	get_root().add_child(root3d)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.05, 0.06, 0.1)
	env.environment.ambient_light_color = Color(0.4, 0.45, 0.55)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.glow_enabled = true
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	root3d.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	root3d.add_child(sun)
	var names := MeshCatalog.MODELS.duplicate()
	if only != "": names = [only]
	var cols := 6
	for i in names.size():
		var mi := MeshInstance3D.new()
		mi.mesh = MeshCatalog.get_mesh(names[i])
		mi.position = Vector3((i % cols) * 5.0, 0, (i / cols) * 6.0)
		if names[i].begins_with("boss"): mi.scale = Vector3.ONE * 0.6
		root3d.add_child(mi)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 22.0 if only == "" else 5.0
	var center := Vector3(12.5, 0, 6) if only == "" else Vector3.ZERO
	root3d.add_child(cam)
	cam.look_at_from_position(center + Vector3(14, 16, 14), center, Vector3.UP)


## Waits a few frames then saves the screenshot and quits.
func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 10: return false
	get_root().get_texture().get_image().save_png(_out)
	return true
