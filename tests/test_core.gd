extends TestCase
## Tests for Fuel, ScoreKeeper and Difficulty.


## Fuel drains over time and stays clamped in [0, FUEL_MAX].
func test_fuel_drain_and_clamp() -> void:
	var fuel := Fuel.new()
	fuel.drain(10.0)
	assert_eq(fuel.amount, 80.0)
	fuel.refill(50.0)
	assert_eq(fuel.amount, 100.0)
	fuel.drain(60.0)
	assert_eq(fuel.amount, 0.0)
	assert_true(fuel.is_empty(), "fuel should be empty")


## Fuel reports low under LOW_THRESHOLD.
func test_fuel_low() -> void:
	var fuel := Fuel.new()
	fuel.amount = 20.0
	assert_true(fuel.is_low(), "20 should be low")
	fuel.amount = 50.0
	assert_true(not fuel.is_low(), "50 should not be low")


## Extra lives are awarded at fixed thresholds and then every EXTRA_LIFE_EVERY.
func test_extra_life() -> void:
	var keeper := ScoreKeeper.new()
	assert_eq(keeper.add(9999), false)
	assert_eq(keeper.lives, 3)
	assert_eq(keeper.add(1), true)
	assert_eq(keeper.lives, 4)
	assert_eq(keeper.add(20000), true)
	assert_eq(keeper.lives, 5)
	assert_eq(keeper.add(50000), true)
	assert_eq(keeper.lives, 6)
	assert_eq(keeper.add(100), false)


## Losing the last life reports game over.
func test_game_over() -> void:
	var keeper := ScoreKeeper.new()
	assert_eq(keeper.lose_life(), false)
	assert_eq(keeper.lose_life(), false)
	assert_eq(keeper.lose_life(), true)
	assert_eq(keeper.lives, 0)


## Difficulty scales per loop and respects caps.
func test_difficulty_scaling() -> void:
	assert_eq(Difficulty.scroll_speed(0), 9.0)
	assert_eq(Difficulty.scroll_speed(1), 10.08)
	assert_eq(Difficulty.scroll_speed(20), 9.0 * 1.6)
	assert_eq(Difficulty.fire_rate_mult(0), 1.0)
	assert_eq(Difficulty.fire_rate_mult(20), 2.0)
	assert_eq(Difficulty.gap_shrink(10), 0.6)
	assert_eq(Difficulty.boss_time_limit(0), 45.0)
	assert_eq(Difficulty.boss_time_limit(10), 30.0)


## The cheat key grants exactly one extra life.
func test_grant_life() -> void:
	var keeper := ScoreKeeper.new()
	keeper.grant_life()
	assert_eq(keeper.lives, ScoreKeeper.START_LIVES + 1)


## The extra life cheat is bound to Q.
func test_cheat_life_bound_to_q() -> void:
	Controls.register_actions()
	assert_true(InputMap.has_action("cheat_life"), "cheat_life action missing")
	var bound := false
	for ev in InputMap.action_get_events("cheat_life"):
		if ev is InputEventKey and ev.physical_keycode == KEY_Q: bound = true
	assert_true(bound, "Q not bound")


## The invulnerability cheat lasts INVULN_CHEAT_TIME seconds.
func test_grant_invulnerability() -> void:
	var ship := PlayerShip.new()
	ship.grant_invulnerability(PlayerShip.INVULN_CHEAT_TIME)
	assert_true(ship.invulnerable, "ship should be invulnerable")
	assert_eq(ship.invulnerability_left(), 5.0)
	ship.free()


## The invulnerability cheat is bound to I.
func test_cheat_invuln_bound_to_i() -> void:
	Controls.register_actions()
	var bound := false
	for ev in InputMap.action_get_events("cheat_invuln") if InputMap.has_action("cheat_invuln") else []:
		if ev is InputEventKey and ev.physical_keycode == KEY_I: bound = true
	assert_true(bound, "I not bound")
