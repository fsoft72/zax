class_name Altimeter
extends Control
## Vertical altitude gauge: H/L marks, low-altitude danger band, the next wall
## gap band (cyan) and the ship cursor (flashes red on altitude-match alarm).

const GAUGE_WIDTH := 22.0
const MARGIN_TOP := 26.0
const MARGIN_BOTTOM := 26.0

var altitude := 3.0
var gap := Rect2()
var alarm := 0.0
var show_gauge := true


## Maps an altitude to a y coordinate inside a gauge spanning [top, top + height].
static func alt_to_y(alt: float, top: float, height: float) -> float:
	return top + (1.0 - AltitudeMath.normalized(alt)) * height


## Redraws every frame.
func _process(_delta: float) -> void:
	queue_redraw()


## Draws the gauge.
func _draw() -> void:
	if not show_gauge: return
	var top := MARGIN_TOP
	var h := size.y - MARGIN_TOP - MARGIN_BOTTOM
	var x := (size.x - GAUGE_WIDTH) * 0.5
	var font := UiStyle.font()
	HudFrame.draw_panel(self, Rect2(-6.0, -8.0, size.x + 12.0, size.y + 16.0), UiStyle.WARN if alarm > 0.2 else UiStyle.ACCENT)
	var low_y := alt_to_y(AltitudeMath.ALT_MIN + AltitudeMath.LOW_MARGIN, top, h)
	draw_rect(Rect2(x, low_y, GAUGE_WIDTH, top + h - low_y), Color(UiStyle.WARN, 0.45))
	if gap.size != Vector2.ZERO:
		var gy0 := alt_to_y(gap.end.y, top, h)
		var gy1 := alt_to_y(gap.position.y, top, h)
		draw_rect(Rect2(x, gy0, GAUGE_WIDTH, gy1 - gy0), Color(UiStyle.ACCENT, 0.35 + 0.2 * sin(Time.get_ticks_msec() * 0.01)))
		draw_rect(Rect2(x, gy0, GAUGE_WIDTH, gy1 - gy0), UiStyle.ACCENT, false, 2.0)
	for i in 11:
		var ty := top + h * float(i) / 10.0
		var w := 10.0 if i % 5 == 0 else 5.0
		draw_line(Vector2(x + GAUGE_WIDTH, ty), Vector2(x + GAUGE_WIDTH + w, ty), Color(UiStyle.TEXT, 0.7), 2.0)
	draw_rect(Rect2(x, top, GAUGE_WIDTH, h), Color(UiStyle.TEXT, 0.8), false, 2.0)
	draw_string(font, Vector2(x + 3, top - 8), "H", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiStyle.TEXT)
	draw_string(font, Vector2(x + 4, top + h + 22), "L", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiStyle.WARN)
	var cy := alt_to_y(altitude, top, h)
	var flashing := alarm > 0.2 and int(Time.get_ticks_msec() / 90) % 2 == 0
	var col := UiStyle.WARN if flashing or AltitudeMath.is_low(altitude) else Color(1.0, 1.0, 1.0)
	var pts := PackedVector2Array([Vector2(x - 14, cy - 9), Vector2(x - 1, cy), Vector2(x - 14, cy + 9)])
	draw_colored_polygon(pts, col)
	draw_line(Vector2(x, cy), Vector2(x + GAUGE_WIDTH, cy), col, 3.0)
