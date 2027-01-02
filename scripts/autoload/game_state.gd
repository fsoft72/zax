extends Node
## Session state shared by screens and gameplay: score, lives, loop, options, high scores.

const OPTIONS_PATH := "user://options.cfg"
const SCORES_PATH := "user://highscores.json"

signal options_changed

var keeper := ScoreKeeper.new()
var high_scores := HighScores.new()
var loop_index := 0
var progress := LoopProgress.new()
var options := {
	"invert_altitude": false,
	"altitude_line": true,
	"volume": 0.8,
	"fullscreen": false,
	"fast_graphics": false,
}


## Loads persisted options and high scores.
func _ready() -> void:
	load_options()
	if "fast" in OS.get_cmdline_user_args(): options["fast_graphics"] = true
	high_scores.load_from(SCORES_PATH)
	apply_options()


## Resets per-game state for a new game.
func new_game() -> void:
	keeper.reset()
	loop_index = 0
	progress.reset()


## Sets an option, applies and persists it.
func set_option(key: String, value) -> void:
	if not options.has(key):
		push_error("GameState.set_option: unknown option '%s'" % key)
		return
	options[key] = value
	apply_options()
	save_options()
	options_changed.emit()


## Applies volume, graphics quality and window mode.
func apply_options() -> void:
	if has_node("/root/Sfx"): Sfx.set_master_volume(float(options["volume"]))
	if DisplayServer.get_name() == "headless": return
	apply_graphics(get_viewport())
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if options["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode: DisplayServer.window_set_mode(mode)


## Sets the antialiasing of `view`: MSAA 4x, or the much cheaper FXAA with fast graphics.
func apply_graphics(view: Viewport) -> void:
	var fast: bool = options["fast_graphics"]
	view.msaa_3d = Viewport.MSAA_DISABLED if fast else Viewport.MSAA_4X
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if fast else Viewport.SCREEN_SPACE_AA_DISABLED


## Loads options from disk, keeping defaults for missing keys.
func load_options() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(OPTIONS_PATH) != OK: return
	for key in options.keys():
		options[key] = cfg.get_value("options", key, options[key])
	# Browsers only allow fullscreen on user input, never at startup.
	if OS.has_feature("web"): options["fullscreen"] = false


## Saves options to disk.
func save_options() -> void:
	var cfg := ConfigFile.new()
	for key in options.keys():
		cfg.set_value("options", key, options[key])
	var err := cfg.save(OPTIONS_PATH)
	if err != OK: push_error("Cannot save options: %s" % error_string(err))


## Records a final score; returns the rank or -1.
func submit_score(initials: String) -> int:
	var rank := high_scores.insert(initials, keeper.score)
	if rank < 0: return rank
	var err := high_scores.save_to(SCORES_PATH)
	if err != OK: push_error("Cannot save high scores: %s" % error_string(err))
	return rank
