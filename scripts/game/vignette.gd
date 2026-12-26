class_name Vignette
extends CanvasLayer
## Lens vignette drawn over the 3D view and under the HUD.


## Builds the full-screen overlay.
func _ready() -> void:
	layer = 0
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = Fx.material("vignette")
	add_child(rect)
	GameState.options_changed.connect(_apply)
	_apply()


## Hides the overlay with fast graphics.
func _apply() -> void:
	visible = not GameState.options["fast_graphics"]
