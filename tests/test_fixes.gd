extends TestCase
## Regression tests for the final review findings.


## A radar destroyed twice (respawned after a death) counts once.
func test_radar_counted_once() -> void:
	var p := LoopProgress.new()
	assert_eq(p.register_radar("180.0"), true)
	assert_eq(p.register_radar("180.0"), false)
	assert_eq(p.register_radar("350.0"), true)
	assert_eq(p.radar_count(), 2)
	p.reset()
	assert_eq(p.radar_count(), 0)


## A defeated boss is not spawned again in the same loop.
func test_defeated_boss_not_respawned() -> void:
	var p := LoopProgress.new()
	assert_true(LoopProgress.should_spawn("boss", p), "boss spawns before defeat")
	p.boss_defeated = true
	assert_true(not LoopProgress.should_spawn("boss", p), "boss must not respawn")
	assert_true(LoopProgress.should_spawn("tank", p), "other spawns unaffected")
	p.reset()
	assert_true(LoopProgress.should_spawn("boss", p), "new loop spawns the boss again")


## A crash and empty fuel in the same frame cost a single life.
func test_lose_life_once_per_death() -> void:
	var gate := CrashGate.new()
	assert_eq(gate.try_crash(), true)
	assert_eq(gate.try_crash(), false)
	assert_eq(gate.try_crash(), false)
	gate.rearm()
	assert_eq(gate.try_crash(), true)


## The boss approaches its fighting distance smoothly (no teleport).
func test_boss_approach_is_smooth() -> void:
	var z := -100.0
	var target := -85.0
	var next := Boss.approach_z(z, target, 0.016)
	assert_true(absf(next - z) <= Boss.APPROACH_SPEED * 0.016 + 0.0001, "boss jumped %f" % (next - z))
	assert_eq(Boss.approach_z(-85.1, target, 1.0), target)


## The boss stops acting once the game is over.
func test_boss_idle_after_game_over() -> void:
	assert_true(Boss.should_act(GameWorld.State.PLAYING), "acts while playing")
	assert_true(not Boss.should_act(GameWorld.State.OVER), "idle after game over")


## Initials entry ignores input right after the game over screen appears.
func test_game_over_input_delay() -> void:
	assert_true(not GameOverScreen.accepts_input(0.1), "too early")
	assert_true(GameOverScreen.accepts_input(GameOverScreen.INPUT_DELAY + 0.01), "after delay")


## A barrier only blocks outside its gap and starts with the correct solidity.
func test_barrier_cycle_state() -> void:
	assert_eq(LaserBarrier.is_on_at(0.0, 2.0, 1.6), true)
	assert_eq(LaserBarrier.is_on_at(2.5, 2.0, 1.6), false)
	assert_eq(LaserBarrier.is_on_at(3.7, 2.0, 1.6), true)
