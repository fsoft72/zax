extends TestCase
## Tests for the FAST graphics option.


## Full quality is the default and the viewport antialiasing follows the option.
func test_fast_graphics_sets_antialiasing() -> void:
	var state: Node = load("res://scripts/autoload/game_state.gd").new()
	assert_true(not state.options["fast_graphics"], "full quality must be the default")
	var view := SubViewport.new()
	state.apply_graphics(view)
	assert_eq(view.msaa_3d, Viewport.MSAA_4X)
	state.options["fast_graphics"] = true
	state.apply_graphics(view)
	assert_eq(view.msaa_3d, Viewport.MSAA_DISABLED)
	assert_eq(view.screen_space_aa, Viewport.SCREEN_SPACE_AA_FXAA)
	view.free()
	state.free()
