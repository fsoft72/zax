class_name DebugCapture
extends Node
## Developer aid. F12 saves a screenshot to user://. Command-line user args
## (after "--") enable automated captures:
##   capture=<path_prefix> times=<t1,t2,...>  saves <prefix>_<i>.png at those seconds, then quits
##   autopilot                                 the ship weaves and fires on its own

var _prefix := ""
var _times: Array[float] = []
var _elapsed := 0.0
var _index := 0
var autopilot := false
## When false, only the autopilot flag is read (avoids duplicate captures).
var screenshots_enabled := true


## Parses command-line args.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("capture="): _prefix = arg.substr(8)
		elif arg.begins_with("times="):
			for t in arg.substr(6).split(","):
				_times.append(float(t))
		elif arg == "autopilot": autopilot = true


## Returns the value of a "key=value" user arg, or `fallback`.
static func arg_value(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(key + "="): return arg.substr(key.length() + 1)
	return fallback


## Handles F12 screenshots.
func _unhandled_input(event: InputEvent) -> void:
	if not screenshots_enabled or not event is InputEventKey or not event.pressed or event.keycode != KEY_F12: return
	var path := "user://shot_%d.png" % Time.get_ticks_msec()
	get_viewport().get_texture().get_image().save_png(path)
	print("Screenshot saved: ", ProjectSettings.globalize_path(path))


## Takes scheduled captures.
func _process(delta: float) -> void:
	if not screenshots_enabled or _prefix == "" or _index >= _times.size(): return
	_elapsed += delta
	if _elapsed < _times[_index]: return
	get_viewport().get_texture().get_image().save_png("%s_%d.png" % [_prefix, _index])
	_index += 1
	if _index >= _times.size(): get_tree().quit()
