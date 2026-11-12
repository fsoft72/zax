extends TestCase
## Tests for AltitudeMath, WallLayout, HighScores and ShipMotion.

const TMP_SCORES := "user://test_highscores.json"


## Alignment strength is 1 at equal altitude and fades linearly to 0 at tolerance.
func test_alignment() -> void:
	assert_eq(AltitudeMath.alignment_strength(3.0, 3.0, 0.9), 1.0)
	assert_eq(AltitudeMath.alignment_strength(3.0, 3.45, 0.9), 0.5)
	assert_eq(AltitudeMath.alignment_strength(3.0, 5.0, 0.9), 0.0)
	assert_eq(AltitudeMath.normalized(AltitudeMath.ALT_MIN), 0.0)
	assert_eq(AltitudeMath.normalized(AltitudeMath.ALT_MAX), 1.0)
	assert_true(AltitudeMath.is_low(AltitudeMath.ALT_MIN), "min altitude is low")
	assert_true(not AltitudeMath.is_low(3.0), "3.0 is not low")


## A gap in the middle of a wall yields 4 blocks covering everything but the gap.
func test_wall_blocks_center_gap() -> void:
	var blocks := WallLayout.blocks(6.0, 8.0, Rect2(-2.0, 2.0, 4.0, 2.0))
	assert_eq(blocks.size(), 4)
	var area := 0.0
	for b: AABB in blocks:
		area += b.size.x * b.size.y
	assert_eq(area, 12.0 * 8.0 - 4.0 * 2.0)


## A gap touching the floor yields 3 blocks (no block below).
func test_wall_blocks_floor_gap() -> void:
	var blocks := WallLayout.blocks(6.0, 8.0, Rect2(-2.0, 0.0, 4.0, 2.0))
	assert_eq(blocks.size(), 3)


## Gap shrinking keeps the vertical center and respects the minimum height.
func test_shrink_gap() -> void:
	var g := WallLayout.shrink_gap(Rect2(0.0, 2.0, 4.0, 3.0), 1.0, 1.4)
	assert_eq(g.size.y, 2.0)
	assert_eq(g.get_center().y, 3.5)
	var g2 := WallLayout.shrink_gap(Rect2(0.0, 2.0, 4.0, 3.0), 5.0, 1.4)
	assert_eq(g2.size.y, 1.4)


## High score insertion ranks entries and survives a save/load roundtrip.
func test_high_scores_insert_and_persist() -> void:
	var hs := HighScores.new()
	hs.load_from("user://does_not_exist.json")
	assert_eq(hs.entries.size(), HighScores.MAX_ENTRIES)
	assert_true(hs.qualifies(15000), "15000 qualifies")
	assert_eq(hs.insert("ABC", 15000), 0)
	assert_eq(hs.entries.size(), HighScores.MAX_ENTRIES)
	assert_eq(hs.save_to(TMP_SCORES), OK)
	var hs2 := HighScores.new()
	hs2.load_from(TMP_SCORES)
	assert_eq(hs2.entries[0]["name"], "ABC")
	assert_eq(hs2.entries[0]["score"], 15000)
	assert_eq(hs.insert("LOW", 1), -1)


## A corrupt high score file falls back to defaults without crashing.
func test_high_scores_corrupt_file() -> void:
	var f := FileAccess.open(TMP_SCORES, FileAccess.WRITE)
	f.store_string("garbage{")
	f.close()
	var hs := HighScores.new()
	hs.load_from(TMP_SCORES)
	assert_eq(hs.entries.size(), HighScores.MAX_ENTRIES)
	assert_eq(hs.entries[0]["score"], 10000)


## Ship motion never leaves the corridor or altitude range.
func test_ship_motion_clamps() -> void:
	var m := ShipMotion.new()
	for i in 1000:
		m.step(Vector2(1, 1), 0.016)
	assert_eq(m.position.x, ShipMotion.HALF_WIDTH)
	assert_eq(m.position.y, AltitudeMath.ALT_MAX)
	for i in 1000:
		m.step(Vector2(-1, -1), 0.016)
	assert_eq(m.position.x, -ShipMotion.HALF_WIDTH)
	assert_eq(m.position.y, AltitudeMath.ALT_MIN)
