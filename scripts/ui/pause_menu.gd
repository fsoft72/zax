class_name PauseMenu
extends CanvasLayer
## Pause overlay: resume, options, quit to title. Pauses the scene tree.

signal quit_to_title

var _root: Control
var _menu: MenuList
var _options: OptionsMenu


## Builds the overlay (hidden).
func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = ColorRect.new()
	(_root as ColorRect).color = Color(0.0, 0.01, 0.05, 0.7)
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var box := VBoxContainer.new()
	center.add_child(box)
	var title := UiStyle.label("PAUSED", 56, UiStyle.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_menu = MenuList.new()
	box.add_child(_menu)
	_menu.set_items([
		{"text": func(): return "RESUME", "accept": func(): close()},
		{"text": func(): return "OPTIONS", "accept": func(): _show_options(true)},
		{"text": func(): return "QUIT TO TITLE", "accept": func(): _quit()},
	])
	_options = OptionsMenu.new()
	box.add_child(_options)
	_options.closed.connect(func(): _show_options(false))
	_options.set_active(false)
	_root.visible = false


## Toggles pause on the pause action.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"): return
	if _root.visible: close()
	else: open()
	get_viewport().set_input_as_handled()


## Opens the overlay and pauses the game.
func open() -> void:
	_root.visible = true
	_show_options(false)
	get_tree().paused = true
	Sfx.set_alarm(0.0)


## Closes the overlay and resumes.
func close() -> void:
	_root.visible = false
	get_tree().paused = false


## Swaps between main pause menu and options.
func _show_options(on: bool) -> void:
	_options.set_active(on)
	_menu.visible = not on
	_menu.active = not on


## Leaves the game.
func _quit() -> void:
	close()
	quit_to_title.emit()
