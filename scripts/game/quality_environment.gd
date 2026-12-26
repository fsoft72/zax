class_name QualityEnvironment
extends WorldEnvironment
## World environment that drops the glow pass when the FAST graphics option is on.


## Applies the current option and follows later changes.
func _ready() -> void:
	GameState.options_changed.connect(_apply)
	_apply()


## Enables glow only with full quality graphics.
func _apply() -> void:
	environment.glow_enabled = not GameState.options["fast_graphics"]
