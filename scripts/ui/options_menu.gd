class_name OptionsMenu
extends VBoxContainer
## Options panel: invert altitude, altitude line, volume, graphics quality, fullscreen.

signal closed

const VOLUME_STEP := 0.1

var _menu: MenuList


## Builds the panel.
func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	var title := UiStyle.label("OPTIONS", 40, UiStyle.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	_menu = MenuList.new()
	_menu.font_size = 26
	add_child(_menu)
	_menu.set_items([
		_toggle("ALTITUDE CONTROL", "invert_altitude", "INVERTED", "FLIGHT STICK"),
		_toggle("ALTITUDE LINE", "altitude_line", "ON", "OFF"),
		{"text": func(): return "VOLUME  %d%%" % roundi(float(GameState.options["volume"]) * 100.0),
			"left": func(): _volume(-VOLUME_STEP), "right": func(): _volume(VOLUME_STEP)},
		_toggle("GRAPHICS", "fast_graphics", "FAST", "FULL"),
		_toggle("FULLSCREEN", "fullscreen", "ON", "OFF"),
		{"text": func(): return "BACK", "accept": func(): closed.emit()},
	])
	_menu.cancelled.connect(func(): closed.emit())
	var hint := UiStyle.label("UP/DOWN SELECT  LEFT/RIGHT CHANGE", 16, Color(UiStyle.TEXT, 0.5))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


## Enables/disables input handling.
func set_active(on: bool) -> void:
	visible = on
	_menu.active = on
	if on:
		_menu.selected = 0
		_menu.refresh()


## Builds a boolean option item.
func _toggle(label_text: String, key: String, on_text: String, off_text: String) -> Dictionary:
	var flip := func(): GameState.set_option(key, not GameState.options[key])
	return {"text": func(): return "%s  %s" % [label_text, on_text if GameState.options[key] else off_text],
		"left": flip, "right": flip, "accept": flip}


## Changes the master volume.
func _volume(delta: float) -> void:
	GameState.set_option("volume", clampf(snappedf(float(GameState.options["volume"]) + delta, 0.1), 0.0, 1.0))
