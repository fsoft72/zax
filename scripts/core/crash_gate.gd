class_name CrashGate
extends RefCounted
## Lets exactly one crash through per life, whatever triggers it (collision,
## empty fuel, both in the same frame).

var _armed := true


## Returns true for the first crash since the last rearm.
func try_crash() -> bool:
	if not _armed: return false
	_armed = false
	return true


## Re-enables crash detection after a respawn.
func rearm() -> void:
	_armed = true
