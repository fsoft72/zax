extends TestCase
## Tests for the weapon power-up ladder and capsule kinds.


## The ladder goes base -> double rate -> triple -> quad -> fan and stops at fan.
func test_weapon_ladder() -> void:
	assert_eq(WeaponLevel.upgrade(WeaponLevel.BASE), WeaponLevel.DOUBLE_RATE)
	assert_eq(WeaponLevel.upgrade(WeaponLevel.DOUBLE_RATE), WeaponLevel.TRIPLE)
	assert_eq(WeaponLevel.upgrade(WeaponLevel.TRIPLE), WeaponLevel.QUAD)
	assert_eq(WeaponLevel.upgrade(WeaponLevel.QUAD), WeaponLevel.FAN)
	assert_eq(WeaponLevel.upgrade(WeaponLevel.FAN), WeaponLevel.FAN)
	assert_true(WeaponLevel.is_max(WeaponLevel.FAN), "fan is max")


## Bolt count per level: 2, 2, 3, 4, 5.
func test_bolt_counts() -> void:
	var expected := [2, 2, 3, 4, 5]
	for level in 5:
		assert_eq(WeaponLevel.pattern(level).size(), expected[level])


## Base fires at the normal rate, every upgrade at double rate.
func test_fire_interval() -> void:
	assert_eq(WeaponLevel.fire_interval(WeaponLevel.BASE), WeaponLevel.BASE_INTERVAL)
	for level in range(1, 5):
		assert_eq(WeaponLevel.fire_interval(level), WeaponLevel.BASE_INTERVAL * 0.5)


## Only the fan spreads (horizontally); every pattern is symmetric.
func test_fan_spread() -> void:
	for level in 4:
		for bolt in WeaponLevel.pattern(level):
			assert_eq(bolt["yaw"], 0.0)
	var yaws: Array = []
	var xs := 0.0
	for bolt in WeaponLevel.pattern(WeaponLevel.FAN):
		yaws.append(bolt["yaw"])
		xs += bolt["x"]
	assert_true(yaws.min() < -0.1 and yaws.max() > 0.1, "fan must spread")
	assert_eq(xs, 0.0)


## Every capsule kind has a letter and a color.
func test_capsule_kinds() -> void:
	for kind in ["life", "fuel", "invuln", "power"]:
		assert_true(CapsuleKind.letter(kind) != "", "letter for %s" % kind)
		assert_true(CapsuleKind.color(kind).a > 0.0, "color for %s" % kind)
