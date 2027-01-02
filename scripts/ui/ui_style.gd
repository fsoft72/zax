class_name UiStyle
extends RefCounted
## Shared fonts and label settings for HUD and menus.

const TEXT := Color(0.85, 0.95, 1.0)
const ACCENT := Color(0.35, 0.9, 1.0)
const WARN := Color(1.0, 0.35, 0.2)
const FUEL := Color(1.0, 0.62, 0.12)

## Bundled, so every platform (Web included) shows the same glyph sizes.
const FONT: FontFile = preload("res://assets/fonts/DejaVuSansMono-Bold.ttf")


## Bold monospace font of the HUD and menus.
static func font() -> Font:
	return FONT


## Label settings with outline at the given size and color.
static func label_settings(size: int, color := TEXT) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = font()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = maxi(size / 6, 2)
	ls.outline_color = Color(0.0, 0.02, 0.08, 0.9)
	return ls


## Creates a configured label.
static func label(text: String, size: int, color := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.label_settings = label_settings(size, color)
	return l
