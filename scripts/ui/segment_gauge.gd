class_name SegmentGauge
extends Control
## Framed segmented bar with a label (fuel, boss weak point). Blinks red when `low`.

const PADDING := 13.0

var label := "FUEL"
var segments := 24
var color := UiStyle.FUEL
var label_width := 86.0
var ratio := 1.0
var low := false


## Lets clicks through.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Redraws every frame (cheap, a few rects).
func _process(_delta: float) -> void:
	queue_redraw()


## Draws panel, label and segments.
func _draw() -> void:
	var accent := UiStyle.WARN if low else color
	HudFrame.draw_panel(self, Rect2(Vector2.ZERO, size), accent)
	draw_string(UiStyle.font(), Vector2(16.0, size.y * 0.5 + 8.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, accent if low else UiStyle.TEXT)
	var area := Rect2(label_width, PADDING, size.x - label_width - 20.0, size.y - PADDING * 2.0)
	var step := area.size.x / segments
	var blink := low and int(Time.get_ticks_msec() / 250) % 2 == 0
	for i in segments:
		var x := area.position.x + i * step
		var pts := PackedVector2Array([Vector2(x + 4.0, area.position.y), Vector2(x + step + 1.0, area.position.y),
			Vector2(x + step - 3.0, area.end.y), Vector2(x, area.end.y)])
		draw_colored_polygon(pts, Color(UiStyle.TEXT, 0.09))
		var fill := clampf(ratio * segments - i, 0.0, 1.0)
		if fill <= 0.0 or blink: continue
		draw_colored_polygon(pts, Color(UiStyle.WARN.lerp(color, clampf(float(i) / 7.0, 0.0, 1.0)), 0.25 + 0.75 * fill))
