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
var _fuel_bar: ColorRect
var _fuel_back: ColorRect
var _fuel_label: Label
var _lives: Control
var _banner: VBoxContainer
var _banner_title: Label
var _banner_sub: Label
var _boss_label: Label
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
	_score = UiStyle.label("SCORE 000000", 26)
	_score.position = Vector2(24, 14)
	root.add_child(_score)
	_hi = UiStyle.label("HI 000000", 26, UiStyle.ACCENT)
	_hi.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_hi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hi.position.y = 14
	root.add_child(_hi)
	_phase = UiStyle.label("", 18, Color(UiStyle.TEXT, 0.75))
	_phase.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_phase.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_phase.offset_left = -360
	_phase.offset_right = -24
	_phase.offset_top = 18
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
	_lives = Control.new()
	_lives.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_lives.position = Vector2(24, -46)
	_lives.draw.connect(_draw_lives)
	root.add_child(_lives)
	_boss_label = UiStyle.label("", 20, UiStyle.WARN)
	_boss_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_label.position.y = 52
	root.add_child(_boss_label)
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
	var ratio := world.fuel.ratio()
	_fuel_bar.size.x = _fuel_back.size.x * ratio
	var blink := world.fuel.is_low() and int(Time.get_ticks_msec() / 250) % 2 == 0
	_fuel_bar.color = UiStyle.WARN if blink else UiStyle.FUEL
	_fuel_label.label_settings.font_color = UiStyle.WARN if world.fuel.is_low() else UiStyle.TEXT
	_lives.queue_redraw()
	if world.boss != null and world.boss.state != Boss.State.WAIT:
		_boss_label.text = "POD " + "■ ".repeat(world.boss.pod_hp_left()) + "□ ".repeat(world.boss.pod_hits)
	else:
		_boss_label.text = ""


## Shows a centered fading banner.
func show_banner(title: String, subtitle: String) -> void:
	_banner_title.text = title
	_banner_sub.text = subtitle
	_banner.modulate.a = 1.0
	if _banner_tween: _banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME * 0.6)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, BANNER_TIME * 0.4)


## FUEL bar at the bottom center.
func _build_fuel(root: Control) -> void:
	var box := Control.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	box.offset_left = -200
	box.offset_right = 200
	box.offset_top = -52
	box.offset_bottom = -20
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(box)
	_fuel_label = UiStyle.label("FUEL", 22)
	_fuel_label.position = Vector2(0, 0)
	box.add_child(_fuel_label)
	_fuel_back = ColorRect.new()
	_fuel_back.color = Color(0.0, 0.03, 0.08, 0.7)
	_fuel_back.position = Vector2(80, 6)
	_fuel_back.size = Vector2(320, 20)
	box.add_child(_fuel_back)
	_fuel_bar = ColorRect.new()
	_fuel_bar.color = UiStyle.FUEL
	_fuel_bar.position = _fuel_back.position
	_fuel_bar.size = _fuel_back.size
	box.add_child(_fuel_bar)


## Centered phase banner.
func _build_banner(root: Control) -> void:
	_banner = VBoxContainer.new()
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_banner.offset_left = -400
	_banner.offset_right = 400
	_banner.offset_top = -120
	_banner.offset_bottom = -20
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
	var lives := GameState.keeper.lives
	for i in mini(lives, 8):
		var o := Vector2(i * 30.0, 10.0)
		var pts := PackedVector2Array([o + Vector2(10, -12), o + Vector2(20, 10), o + Vector2(10, 5), o + Vector2(0, 10)])
		_lives.draw_colored_polygon(pts, Palette.HULL)
		_lives.draw_line(o + Vector2(10, -12), o + Vector2(10, 5), Palette.ACCENT, 2.0)
