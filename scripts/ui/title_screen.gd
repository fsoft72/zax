class_name TitleScreen
extends Node3D
## Title: the ship cruising over the fortress deck, the ZAX logo, menu and
## a high score table.

signal start_requested

const CRUISE_SPEED := 6.0
const SHIP_SCALE := 1.9
## Logo placement in camera space.
const LOGO_POSITION := Vector3(-8.6, 4.3, -4.0)
const SHADE_DEPTH := -7.0
const LOGO_SCALE := 1.45

var _distance := 0.0
var _camera: CameraRig
var _floor: FloorStrip
var _stars: Starfield
var _ship: MeshInstance3D
var _logo: MeshInstance3D
var _shade: MeshInstance3D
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
	_ship.scale = Vector3.ONE * SHIP_SCALE
	for spec in [[-0.52, 0.0, 1.26, 0.165, 1.9], [0.52, 0.0, 1.26, 0.165, 1.9], [0.0, 0.05, 1.5, 0.08, 0.9]]:
		_ship.add_child(Fx.exhaust(Vector3(spec[0], spec[1], spec[2]), spec[3], spec[4], Palette.PLAYER_ENERGY))
	add_child(_ship)
	_logo = MeshInstance3D.new()
	_logo.mesh = MeshCatalog.get_mesh("logo")
	_logo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_logo.position = LOGO_POSITION
	_logo.scale = Vector3.ONE * LOGO_SCALE
	Fx.set_param(_logo, "glow_boost", 1.0)
	_camera.add_child(_logo)
	_build_shade()
	add_child(Vignette.new())
	_build_ui()
	Sfx.set_engine(true, 0.5)


## Scrolls the backdrop and bobs the ship.
func _process(delta: float) -> void:
	_distance += CRUISE_SPEED * delta
	var t := Time.get_ticks_msec() * 0.001
	_ship.position = Vector3(2.6 + sin(t * 0.6) * 1.2, 4.2 + sin(t * 1.3) * 0.4, -_distance - 11.0)
	_ship.rotation.z = -cos(t * 0.6) * 0.25
	_logo.rotation = Vector3(PI * 0.5 - 0.16 + sin(t * 0.7) * 0.05, 0.0, 0.0)
	_logo.rotate_y(0.22 + sin(t * 0.5) * 0.16)
	var view := get_viewport().get_visible_rect().size
	_shade.scale.x = view.x / view.y
	_camera.follow(_distance, delta)
	_floor.update(_distance)
	_stars.update(_distance)


## Darkens both sides of the view behind the logo and the texts.
func _build_shade() -> void:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.0, 0.004, 0.016, 0.93))
	grad.set_color(1, Color(0.0, 0.004, 0.016, 0.9))
	grad.add_point(0.26, Color(0.0, 0.004, 0.016, 0.72))
	grad.add_point(0.47, Color(0.0, 0.004, 0.016, 0.0))
	grad.add_point(0.62, Color(0.0, 0.004, 0.016, 0.0))
	grad.add_point(0.76, Color(0.0, 0.004, 0.016, 0.72))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = tex
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * (CameraRig.ORTHO_SIZE + 1.0)
	quad.material = mat
	_shade = MeshInstance3D.new()
	_shade.mesh = quad
	_shade.position.z = SHADE_DEPTH
	_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_camera.add_child(_shade)


## Creates menu, options and high score table.
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_main_box = VBoxContainer.new()
	_main_box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_main_box.offset_left = 90
	_main_box.offset_top = -230
	_main_box.offset_right = 600
	_main_box.offset_bottom = 230
	_main_box.add_theme_constant_override("separation", 8)
	layer.add_child(_main_box)
	var logo_space := Control.new()
	logo_space.custom_minimum_size.y = 84
	_main_box.add_child(logo_space)
	var tag := UiStyle.label("FORTRESS ASSAULT", 26, Palette.ACCENT)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_box.add_child(tag)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 120
	_main_box.add_child(spacer)
	_menu = MenuList.new()
	_main_box.add_child(_menu)
	var items := [
		{"text": func(): return "START", "accept": func(): start_requested.emit()},
		{"text": func(): return "OPTIONS", "accept": func(): _show_options(true)},
	]
	# A browser tab cannot be closed by the game.
	if not OS.has_feature("web"): items.append({"text": func(): return "QUIT", "accept": func(): get_tree().quit()})
	_menu.set_items(items)
	_options = OptionsMenu.new()
	_options.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_options.offset_left = 90
	_options.offset_top = -200
	_options.offset_right = 600
	_options.offset_bottom = 200
	layer.add_child(_options)
	_options.closed.connect(func(): _show_options(false))
	_options.set_active(false)
	var panel := HudFrame.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -450
	panel.offset_right = -110
	panel.offset_top = -222
	panel.offset_bottom = 176
	layer.add_child(panel)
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
	var help := UiStyle.label("MOVE: ARROWS/WASD/STICK   FIRE: SPACE/J/A   PULL BACK TO CLIMB", 16, Color(UiStyle.TEXT, 0.85))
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
