class_name TitleScreen
extends Node3D
## Title: the ship cruising over the fortress deck, the ZAX logo, menu and
## a high score table.

signal start_requested

const CRUISE_SPEED := 6.0

var _distance := 0.0
var _camera: CameraRig
var _floor: FloorStrip
var _stars: Starfield
var _ship: MeshInstance3D
var _menu: MenuList
var _options: OptionsMenu
var _main_box: VBoxContainer
var _scores: Label


## Builds the 3D backdrop and the UI.
func _ready() -> void:
	EnvironmentSetup.create(self)
	_camera = CameraRig.new()
	add_child(_camera)
	_stars = Starfield.new()
	add_child(_stars)
	_floor = FloorStrip.new()
	add_child(_floor)
	_floor.set_ranges([Vector2(0.0, 1.0e9)])
	_ship = MeshInstance3D.new()
	_ship.mesh = MeshCatalog.get_mesh("ship")
	add_child(_ship)
	_build_ui()
	Sfx.set_engine(true, 0.5)


## Scrolls the backdrop and bobs the ship.
func _process(delta: float) -> void:
	_distance += CRUISE_SPEED * delta
	var t := Time.get_ticks_msec() * 0.001
	_ship.position = Vector3(4.0 + sin(t * 0.6) * 2.0, 3.2 + sin(t * 1.3) * 0.5, -_distance - 9.0)
	_ship.rotation.z = -cos(t * 0.6) * 0.25
	_camera.follow(_distance, delta)
	_floor.update(_distance)
	_stars.update(_distance)


## Creates logo, menu, options and high score table.
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.01, 0.06, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	_main_box = VBoxContainer.new()
	_main_box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_main_box.offset_left = 90
	_main_box.offset_top = -230
	_main_box.offset_right = 600
	_main_box.offset_bottom = 230
	_main_box.add_theme_constant_override("separation", 8)
	layer.add_child(_main_box)
	var logo := UiStyle.label("ZAX", 170, UiStyle.ACCENT)
	logo.label_settings.outline_size = 18
	logo.label_settings.outline_color = Color(0.02, 0.1, 0.25)
	logo.label_settings.shadow_size = 12
	logo.label_settings.shadow_color = Color(1.0, 0.45, 0.08, 0.6)
	logo.label_settings.shadow_offset = Vector2(8, 8)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_box.add_child(logo)
	var tag := UiStyle.label("FORTRESS ASSAULT", 22, Palette.ACCENT)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_box.add_child(tag)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 30
	_main_box.add_child(spacer)
	_menu = MenuList.new()
	_main_box.add_child(_menu)
	_menu.set_items([
		{"text": func(): return "START", "accept": func(): start_requested.emit()},
		{"text": func(): return "OPTIONS", "accept": func(): _show_options(true)},
		{"text": func(): return "QUIT", "accept": func(): get_tree().quit()},
	])
	_options = OptionsMenu.new()
	_options.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_options.offset_left = 90
	_options.offset_top = -200
	_options.offset_right = 600
	_options.offset_bottom = 200
	layer.add_child(_options)
	_options.closed.connect(func(): _show_options(false))
	_options.set_active(false)
	_scores = UiStyle.label("", 22)
	_scores.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_scores.offset_left = -420
	_scores.offset_right = -80
	_scores.offset_top = -200
	_scores.offset_bottom = 200
	layer.add_child(_scores)
	var lines := PackedStringArray(["HIGH SCORES", ""])
	for i in GameState.high_scores.entries.size():
		var e: Dictionary = GameState.high_scores.entries[i]
		lines.append("%2d. %s  %s" % [i + 1, e["name"], Hud.format_score(int(e["score"]))])
	_scores.text = "\n".join(lines)
	var help := UiStyle.label("MOVE: ARROWS/WASD/STICK   FIRE: SPACE/J/A   PULL BACK TO CLIMB", 16, Color(UiStyle.TEXT, 0.55))
	help.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.offset_top = -40
	help.offset_left = -500
	help.offset_right = 500
	layer.add_child(help)


## Swaps between the main menu and options.
func _show_options(on: bool) -> void:
	_options.set_active(on)
	_main_box.visible = not on
	_menu.active = not on
