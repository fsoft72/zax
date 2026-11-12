extends TestCase
## Tests for level data.


## Phases come in the designed order.
func test_phases_order() -> void:
	var names: Array = []
	for p in LevelData.phases(0, 0):
		names.append(p["name"])
	assert_eq(names, ["FORTRESS A", "DEEP SPACE", "FORTRESS B", "WARDEN"])


## Spawns within each phase are sorted and inside the phase length.
func test_spawns_sorted() -> void:
	for p in LevelData.phases(0, 0):
		var last := -1.0
		for s in p["spawns"]:
			assert_true(s["at"] >= last, "%s spawns not sorted at %s" % [p["name"], s["at"]])
			assert_true(s["at"] < p["length"], "%s spawn beyond phase length" % p["name"])
			last = s["at"]


## Phase lengths align to floor chunks so fortress edges are clean.
func test_lengths_align_to_chunks() -> void:
	for p in LevelData.phases(0, 0):
		assert_eq(fmod(p["length"], FloorStrip.CHUNK_LENGTH), 0.0, p["name"])


## Every wall and laser barrier has a gap that stays passable after heavy loop
## shrinking and lies inside the corridor.
func test_gaps_passable() -> void:
	for p in LevelData.phases(9, 0):
		for s in p["spawns"]:
			if s["type"] != "wall" and s["type"] != "barrier": continue
			assert_true(s.has("gap"), "%s at %s has no gap" % [s["type"], s["at"]])
			if not s.has("gap"): continue
			var g: Array = s["gap"]
			assert_true(g[3] >= 1.4 - 0.001, "gap too thin at %s" % s["at"])
			assert_true(g[1] >= 0.0 and g[1] + g[3] >= AltitudeMath.ALT_MIN + 0.7, "gap unreachable at %s" % s["at"])
			assert_true(g[1] <= AltitudeMath.ALT_MAX - 0.7, "gap above max altitude at %s" % s["at"])
			assert_true(g[2] >= 3.0, "gap too narrow at %s" % s["at"])


## Destroyed radars remove fighters from deep space, down to a minimum.
func test_radar_reduces_fighters() -> void:
	assert_true(LevelData.fighter_count(0) > LevelData.fighter_count(3), "radars should reduce fighters")
	assert_eq(LevelData.fighter_count(100), LevelData.MIN_FIGHTERS)
	var space: Dictionary = LevelData.phases(0, 2)[1]
	var count := 0
	for s in space["spawns"]:
		if s["type"] == "fighter": count += 1
	assert_eq(count, LevelData.fighter_count(2))


## The first fortress opens gently: first wall gap is wide and the first targets are fuel tanks.
func test_gentle_opening() -> void:
	var spawns: Array = LevelData.phases(0, 0)[0]["spawns"]
	var first_wall: Dictionary = {}
	for s in spawns:
		if s["type"] == "wall":
			first_wall = s
			break
	assert_true(first_wall["gap"][3] >= 3.0, "first gap should be generous")
	assert_eq(spawns[0]["type"], "tank")


## Builds a runner over the real phases collecting spawned specs.
func _runner(spawned: Array) -> LevelRunner:
	var r := LevelRunner.new()
	var phases := LevelData.phases(0, 0)
	r.spawn_provider = func(i: int) -> Array: return phases[i]["spawns"]
	r.spawn_func = func(spec: Dictionary, abs_at: float) -> void: spawned.append(abs_at)
	r.setup(phases)
	return r


## The runner spawns only what is within SPAWN_AHEAD and in order.
func test_runner_streams_ahead() -> void:
	var spawned: Array = []
	var r := _runner(spawned)
	r.update(0.0)
	for d in spawned:
		assert_true(d <= LevelRunner.SPAWN_AHEAD, "spawned too early: %s" % d)
	var before := spawned.size()
	r.update(300.0)
	assert_true(spawned.size() > before, "should spawn more")
	for i in range(1, spawned.size()):
		assert_true(spawned[i] >= spawned[i - 1], "spawn order")


## Floor ranges cover fortress A and fortress B + boss, not space.
func test_runner_floor_ranges() -> void:
	var r := _runner([])
	var ranges := r.floor_ranges()
	assert_eq(ranges.size(), 2)
	assert_eq(ranges[0], Vector2(0.0, 600.0))
	assert_eq(ranges[1], Vector2(1020.0, 1780.0))


## Checkpoints snap to blocks inside the phase; rewind re-queues spawns.
func test_runner_checkpoint_and_rewind() -> void:
	var spawned: Array = []
	var r := _runner(spawned)
	assert_eq(r.checkpoint_for(170.0), 160.0)
	assert_eq(r.checkpoint_for(1030.0), 1020.0)
	r.update(200.0)
	spawned.clear()
	r.rewind(160.0)
	r.update(160.0)
	assert_true(spawned.size() > 0, "rewind should respawn")
	assert_true(spawned.min() >= 160.0, "rewind spawned before checkpoint")


## The next wall gap is reported for the altimeter.
func test_runner_next_wall_gap() -> void:
	var r := _runner([])
	r.update(20.0)
	var g := r.next_wall_gap(20.0)
	assert_eq(g, Rect2(-5.0, 0.0, 10.0, 4.0))


## Barrier gaps are reported to the altimeter like wall gaps.
func test_runner_reports_barrier_gap() -> void:
	var r := _runner([])
	r.update(190.0)
	assert_eq(r.next_wall_gap(190.0), Rect2(-9.2, 0.0, 9.2, 3.0))


## Counts spawns of a type (optionally a capsule kind) across a loop.
func _count(type: String, kind := "") -> int:
	var n := 0
	for p in LevelData.phases(0, 0):
		for s in p["spawns"]:
			if s["type"] != type: continue
			if kind != "" and s.get("kind", "") != kind: continue
			n += 1
	return n


## Capsule rarity per loop: life rare, invulnerability medium, fuel common.
func test_capsule_rarity() -> void:
	assert_eq(_count("capsule", "life"), 1)
	assert_eq(_count("capsule", "invuln"), 3)
	assert_eq(_count("capsule", "power"), 4)
	assert_true(_count("capsule", "fuel") >= 8, "fuel capsules should be common")


## Capsules float at reachable altitudes inside the corridor.
func test_capsules_reachable() -> void:
	for p in LevelData.phases(0, 0):
		for s in p["spawns"]:
			if s["type"] != "capsule": continue
			assert_true(s["alt"] >= AltitudeMath.ALT_MIN and s["alt"] <= AltitudeMath.ALT_MAX, "capsule alt at %s" % s["at"])
			assert_true(absf(s["x"]) <= ShipMotion.HALF_WIDTH, "capsule x at %s" % s["at"])


## Raider waves appear in every phase, with no wall or barrier in their flight path.
func test_raiders_everywhere_with_clear_path() -> void:
	for p in LevelData.phases(0, 0):
		var raiders: Array = []
		var blockers: Array = []
		for s in p["spawns"]:
			if s["type"] == "raider": raiders.append(s["at"])
			if s["type"] == "wall" or s["type"] == "barrier": blockers.append(s["at"])
		assert_true(raiders.size() >= 2, "%s needs raiders" % p["name"])
		for r in raiders:
			for b in blockers:
				assert_true(b > r or b < r - LevelData.RAIDER_PATH, "%s raider at %s crosses blocker at %s" % [p["name"], r, b])
