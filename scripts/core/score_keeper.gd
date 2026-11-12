class_name ScoreKeeper
extends RefCounted
## Tracks score and lives, awarding extra lives at score thresholds.

const START_LIVES := 3
const EXTRA_LIFE_SCORES: Array[int] = [10000, 30000]
const EXTRA_LIFE_EVERY := 50000

var score := 0
var lives := START_LIVES
var _next_extra_index := 0


## Resets score and lives for a new game.
func reset() -> void:
	score = 0
	lives = START_LIVES
	_next_extra_index = 0


## Adds points; returns true when at least one extra life was awarded.
func add(points: int) -> bool:
	score += points
	var awarded := false
	while score >= _threshold(_next_extra_index):
		lives += 1
		_next_extra_index += 1
		awarded = true
	return awarded


## Adds one life (extra life cheat).
func grant_life() -> void:
	lives += 1


## Removes one life; returns true when the game is over.
func lose_life() -> bool:
	lives = maxi(lives - 1, 0)
	return lives == 0


## Returns the score needed for the extra life with the given index.
func _threshold(index: int) -> int:
	if index < EXTRA_LIFE_SCORES.size(): return EXTRA_LIFE_SCORES[index]
	var last: int = EXTRA_LIFE_SCORES[EXTRA_LIFE_SCORES.size() - 1]
	return last + EXTRA_LIFE_EVERY * (index - EXTRA_LIFE_SCORES.size() + 1)
