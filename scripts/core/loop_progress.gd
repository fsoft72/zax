class_name LoopProgress
extends RefCounted
## Per-loop progress that must survive deaths/rewinds: radars destroyed
## (each counted once) and whether the boss was already defeated.

var boss_defeated := false
var _radars := {}


## Clears progress for a new loop.
func reset() -> void:
	boss_defeated = false
	_radars.clear()


## Registers a destroyed radar by its spawn key; returns false when already counted.
func register_radar(key: String) -> bool:
	if _radars.has(key): return false
	_radars[key] = true
	return true


## Number of distinct radars destroyed this loop.
func radar_count() -> int:
	return _radars.size()


## Returns false for spawns that must not come back (a defeated boss).
static func should_spawn(type: String, progress: LoopProgress) -> bool:
	if type == "boss" and progress.boss_defeated: return false
	return true
