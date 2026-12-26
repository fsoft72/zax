class_name HudFrame
extends Control
## Translucent cut-corner panel with an accent edge, used behind HUD readouts.

const CUT := 12.0
const FILL := Color(0.01, 0.025, 0.06, 0.55)

var accent := UiStyle.ACCENT


## Lets clicks through.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Draws the panel.
func _draw() -> void:
	draw_panel(self, Rect2(Vector2.ZERO, size), accent)


## Draws one panel on any canvas item (shared with the gauges).
static func draw_panel(item: CanvasItem, rect: Rect2, color: Color) -> void:
	var a := rect.position
	var b := rect.end
	var pts := PackedVector2Array([Vector2(a.x + CUT, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y - CUT),
		Vector2(b.x - CUT, b.y), Vector2(a.x, b.y), Vector2(a.x, a.y + CUT)])
	item.draw_colored_polygon(pts, FILL)
	pts.append(pts[0])
	item.draw_polyline(pts, Color(color, 0.35), 1.5, true)
	item.draw_polyline(PackedVector2Array([Vector2(a.x, a.y + CUT + 10.0), Vector2(a.x, a.y + CUT), Vector2(a.x + CUT, a.y), Vector2(a.x + CUT + 26.0, a.y)]), color, 3.0, true)
	item.draw_polyline(PackedVector2Array([Vector2(b.x, b.y - CUT - 10.0), Vector2(b.x, b.y - CUT), Vector2(b.x - CUT, b.y), Vector2(b.x - CUT - 26.0, b.y)]), color, 3.0, true)
