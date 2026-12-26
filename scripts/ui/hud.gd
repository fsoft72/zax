class_name Hud
extends CanvasLayer
## In-game HUD: score, high score, lives, FUEL bar, altimeter, phase banner,
## boss weak point pips. Polls the GameWorld each frame.

const BANNER_TIME := 2.6

var world: GameWorld
var _score: Label
var _hi: Label
var _phase: Label
var _altimeter: Altimeter
var _fuel_gauge: SegmentGauge
var _life_icon: Texture2D
var _lives: Control
var _banner: VBoxContainer
var _banner_title: Label
var _banner_sub: Label
var _boss_gauge: SegmentGauge
var _banner_tween: Tween


## Zero-pads a score to 6 digits.
static func format_score(score: int) -> String:
	return "%06d" % score


## Builds the HUD controls.
func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_frame(root, Control.PRESET_TOP_LEFT, Rect2(12, 10, 236, 42), UiStyle.ACCENT)
	_frame(root, Control.PRESET_CENTER_TOP, Rect2(-98, 10, 196, 42), Palette.ACCENT)
	_frame(root, Control.PRESET_TOP_RIGHT, Rect2(-262, 10, 250, 58), UiStyle.ACCENT)
	_score = UiStyle.label("SCORE 000000", 26)
	_score.position = Vector2(26, 13)
	root.add_child(_score)
	_hi = UiStyle.label("HI 000000", 26, UiStyle.ACCENT)
	_hi.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_hi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hi.position.y = 13
	root.add_child(_hi)
	_phase = UiStyle.label("", 18, Color(UiStyle.TEXT, 0.75))
	_phase.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_phase.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_phase.offset_left = -360
	_phase.offset_right = -26
	_phase.offset_top = 15
	root.add_child(_phase)
	_altimeter = Altimeter.new()
	_altimeter.anchor_top = 0.5
	_altimeter.anchor_bottom = 0.5
	_altimeter.offset_left = 18
	_altimeter.offset_right = 78
	_altimeter.offset_top = -190
	_altimeter.offset_bottom = 190
	root.add_child(_altimeter)
	_build_fuel(root)
	_life_icon = _render_life_icon()
	_lives = Control.new()
	_lives.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_lives.position = Vector2(24, -46)
	_lives.draw.connect(_draw_lives)
	root.add_child(_lives)
	_boss_gauge = SegmentGauge.new()
	_boss_gauge.label = "WARDEN"
	_boss_gauge.segments = Boss.POD_HP
	_boss_gauge.color = UiStyle.WARN
	_boss_gauge.label_width = 108.0
	_boss_gauge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_boss_gauge.offset_left = -190
	_boss_gauge.offset_right = 190
	_boss_gauge.offset_top = 60
	_boss_gauge.offset_bottom = 98
	root.add_child(_boss_gauge)
	_build_banner(root)


## Connects to the world's banner signal.
func bind(game_world: GameWorld) -> void:
	world = game_world
	world.banner.connect(show_banner)


## Refreshes values from the world.
func _process(_delta: float) -> void:
	if world == null: return
	var keeper := GameState.keeper
	_score.text = "SCORE " + format_score(keeper.score)
	_hi.text = "HI " + format_score(maxi(GameState.high_scores.top_score(), keeper.score))
	_phase.text = "LOOP %d  %s\nGUN %s" % [GameState.loop_index + 1, world.phase_name, WeaponLevel.display_name(world.ship.weapon_level)]
	_altimeter.altitude = world.ship.motion.position.y
	_altimeter.gap = world.runner.next_wall_gap(world.distance)
	_altimeter.alarm = world.alarm_strength
	_fuel_gauge.ratio = world.fuel.ratio()
	_fuel_gauge.low = world.fuel.is_low()
	_lives.queue_redraw()
	_boss_gauge.visible = world.boss != null and world.boss.state != Boss.State.WAIT
	if _boss_gauge.visible: _boss_gauge.ratio = float(world.boss.pod_hp_left()) / Boss.POD_HP


## Shows a centered fading banner.
func show_banner(title: String, subtitle: String) -> void:
	_banner_title.text = title
	_banner_sub.text = subtitle
	_banner.modulate.a = 1.0
	if _banner_tween: _banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME * 0.6)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, BANNER_TIME * 0.4)


## FUEL bar in the bottom right corner, where the ship never flies.
func _build_fuel(root: Control) -> void:
	_fuel_gauge = SegmentGauge.new()
	_fuel_gauge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_fuel_gauge.offset_left = -372
	_fuel_gauge.offset_right = -12
	_fuel_gauge.offset_top = -58
	_fuel_gauge.offset_bottom = -14
	root.add_child(_fuel_gauge)


## Adds a cut-corner panel anchored to `preset`; `rect` is relative to that anchor.
func _frame(root: Control, preset: int, rect: Rect2, accent: Color) -> void:
	var f := HudFrame.new()
	f.accent = accent
	f.set_anchors_preset(preset)
	f.offset_left = rect.position.x
	f.offset_top = rect.position.y
	f.offset_right = rect.end.x
	f.offset_bottom = rect.end.y
	root.add_child(f)


## Renders the ship model once from above, used as the life icon.
func _render_life_icon() -> Texture2D:
	var view := SubViewport.new()
	view.size = Vector2i(96, 96)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshCatalog.get_mesh("ship")
	view.add_child(mi)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-65.0, 30.0, 0.0)
	sun.light_energy = 2.4
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.6
	cam.position = Vector3(0.0, 6.0, 0.0)
	cam.rotation_degrees.x = -90.0
	view.add_child(cam)
	return view.get_texture()


## Centered phase banner.
func _build_banner(root: Control) -> void:
	_banner = VBoxContainer.new()
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_banner.offset_left = -400
	_banner.offset_right = 400
	_banner.offset_top = -245
	_banner.offset_bottom = -145
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.modulate.a = 0.0
	root.add_child(_banner)
	_banner_title = UiStyle.label("", 46, UiStyle.ACCENT)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_child(_banner_title)
	_banner_sub = UiStyle.label("", 22)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_child(_banner_sub)


## Draws remaining lives as mini ships.
func _draw_lives() -> void:
	for i in mini(GameState.keeper.lives, 8):
		_lives.draw_texture_rect(_life_icon, Rect2(i * 34.0 - 4.0, -14.0, 40.0, 40.0), false)
