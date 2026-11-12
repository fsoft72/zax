class_name Difficulty
extends RefCounted
## Per-loop difficulty scaling. All tuning factors live here.

const BASE_SCROLL_SPEED := 9.0
const SPEED_STEP := 1.12
const SPEED_CAP := 1.6
const FIRE_STEP := 1.2
const FIRE_CAP := 2.0
const GAP_SHRINK_STEP := 0.15
const GAP_SHRINK_CAP := 0.6
const BOSS_TIME_BASE := 45.0
const BOSS_TIME_STEP := 3.0
const BOSS_TIME_MIN := 30.0


## Scroll speed (units/s) for the given loop index (0 = first loop).
static func scroll_speed(loop: int) -> float:
	return BASE_SCROLL_SPEED * minf(pow(SPEED_STEP, loop), SPEED_CAP)


## Enemy fire rate multiplier for the given loop.
static func fire_rate_mult(loop: int) -> float:
	return minf(pow(FIRE_STEP, loop), FIRE_CAP)


## Amount (units) removed from wall gap heights for the given loop.
static func gap_shrink(loop: int) -> float:
	return minf(GAP_SHRINK_STEP * loop, GAP_SHRINK_CAP)


## Boss fight time limit (s) for the given loop.
static func boss_time_limit(loop: int) -> float:
	return maxf(BOSS_TIME_BASE - BOSS_TIME_STEP * loop, BOSS_TIME_MIN)
