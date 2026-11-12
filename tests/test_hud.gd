extends TestCase
## Tests for HUD helpers.


## Altimeter maps ALT_MAX to the top and ALT_MIN to the bottom of the gauge.
func test_altimeter_mapping() -> void:
	assert_eq(Altimeter.alt_to_y(AltitudeMath.ALT_MAX, 100.0, 300.0), 100.0)
	assert_eq(Altimeter.alt_to_y(AltitudeMath.ALT_MIN, 100.0, 300.0), 400.0)
	assert_eq(Altimeter.alt_to_y(100.0, 100.0, 300.0), 100.0)
	assert_eq(Altimeter.alt_to_y(-5.0, 100.0, 300.0), 400.0)


## Scores are zero-padded to 6 digits.
func test_score_format() -> void:
	assert_eq(Hud.format_score(1234), "001234")
	assert_eq(Hud.format_score(1234567), "1234567")
