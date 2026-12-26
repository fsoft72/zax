extends SceneTree
## Renders an effect on the fortress deck as a sequence of screenshots.
## Usage: godot --path . -s tools/preview_effects.gd -- <out_prefix> [small|big|pickup|launch]

const TIMES := [0.03, 0.1, 0.2, 0.35, 0.55, 0.85, 1.3, 2.0]
const WARMUP := 1.0

var _out := "user://effect"
var _kind := "small"
var _elapsed := 0.0
var _index := -1
var _effects: Effects


## Builds the stage (after the first frame, when nodes receive _ready at once).
func _build() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: _out = args[0]
	if args.size() > 1: _kind = args[1]
	var stage := Node3D.new()
	get_root().add_child(stage)
	EnvironmentSetup.create(stage)
	var camera := CameraRig.new()
	stage.add_child(camera)
	camera.follow(0.0, 0.0)
	camera.size = 11.0
	var deck := FloorStrip.new()
	stage.add_child(deck)
	deck.set_ranges([Vector2(-100.0, 200.0)])
	deck.update(0.0)
	_effects = Effects.new()
	stage.add_child(_effects)


## Triggers the effect after a warm-up and saves the scheduled frames.
func _process(delta: float) -> bool:
	if _effects == null: _build()
	_elapsed += minf(delta, 0.05)
	if _elapsed < WARMUP: return false
	if _index < 0:
		_index = 0
		_trigger(Vector3(0.0, 1.0, -11.0))
	if _elapsed - WARMUP < TIMES[_index]: return false
	get_root().get_texture().get_image().save_png("%s_%d.png" % [_out, _index])
	_index += 1
	return _index >= TIMES.size()


## Starts the selected effect.
func _trigger(pos: Vector3) -> void:
	match _kind:
		"big": _effects.explode(pos, 3.0)
		"pickup": _effects.pickup(pos, CapsuleKind.color("fuel"))
		"launch": _effects.launch_blast(pos)
		_: _effects.explode(pos, 1.0)
