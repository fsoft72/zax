class_name LevelRunner
extends RefCounted
## Streams spawns from phase data as the track distance advances, tracks the
## current phase, the next wall gap and respawn checkpoints.

signal phase_started(index: int, phase_name: String, kind: String)

const SPAWN_AHEAD := 60.0
const CHECKPOINT_BLOCK := 80.0

## Callable(index: int) -> Array of spawn specs (lets space fighters depend on radars destroyed).
var spawn_provider: Callable
## Callable(spec: Dictionary, absolute_distance: float) -> void
var spawn_func: Callable

var phase_meta: Array = []
var offsets: Array[float] = []
var total_length := 0.0
var current_phase := -1
var _loaded: Array[bool] = []
var _pending: Array = []
var _walls: Array = []


## Sets the phases (name/kind/length) and resets streaming.
func setup(phases: Array) -> void:
	phase_meta = phases
	offsets.clear()
	_loaded.clear()
	var acc := 0.0
	for p in phases:
		offsets.append(acc)
		_loaded.append(false)
		acc += float(p["length"])
	total_length = acc
	current_phase = -1
	_pending.clear()
	_walls.clear()


## Fortress floor ranges (fortress and boss phases) as Vector2(start, end).
func floor_ranges() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in phase_meta.size():
		if phase_meta[i]["kind"] == "space": continue
		var r := Vector2(offsets[i], offsets[i] + float(phase_meta[i]["length"]))
		if not out.is_empty() and is_equal_approx(out[out.size() - 1].y, r.x):
			out[out.size() - 1].y = r.y
		else:
			out.append(r)
	return out


## Index of the phase containing `distance` (clamped to the last phase).
func phase_at(distance: float) -> int:
	for i in range(offsets.size() - 1, -1, -1):
		if distance >= offsets[i]: return i
	return 0


## Loads, spawns and emits phase changes for the given distance.
func update(distance: float) -> void:
	for i in offsets.size():
		if _loaded[i] or distance + SPAWN_AHEAD < offsets[i]: continue
		_load_phase(i, -INF)
	while not _pending.is_empty() and _pending[0]["abs"] <= distance + SPAWN_AHEAD:
		var item: Dictionary = _pending.pop_front()
		spawn_func.call(item["spec"], item["abs"])
	var p := phase_at(distance)
	if p != current_phase:
		current_phase = p
		phase_started.emit(p, phase_meta[p]["name"], phase_meta[p]["kind"])


## Start of the checkpoint block containing `distance` (never before its phase start).
func checkpoint_for(distance: float) -> float:
	var p := phase_at(distance)
	var local := distance - offsets[p]
	return offsets[p] + floor(local / CHECKPOINT_BLOCK) * CHECKPOINT_BLOCK


## Re-queues every spawn from `distance` on (after a death).
func rewind(distance: float) -> void:
	_pending.clear()
	_walls.clear()
	for i in offsets.size():
		_loaded[i] = false
	for i in offsets.size():
		var end := offsets[i] + float(phase_meta[i]["length"])
		if end <= distance:
			_loaded[i] = true
			continue
		if distance + SPAWN_AHEAD >= offsets[i]: _load_phase(i, distance)
	current_phase = -1


## Next wall gap ahead of `distance` within `max_ahead`, or an empty Rect2.
func next_wall_gap(distance: float, max_ahead := 90.0) -> Rect2:
	for w in _walls:
		var d: float = w["abs"]
		if d < distance - 0.5: continue
		if d > distance + max_ahead: break
		var g: Array = w["spec"]["gap"]
		return Rect2(g[0], g[1], g[2], g[3])
	return Rect2()


## Queues the spawns of phase `i` at or after `min_distance`.
func _load_phase(i: int, min_distance: float) -> void:
	_loaded[i] = true
	var spawns: Array = spawn_provider.call(i)
	for spec in spawns:
		var abs_at: float = offsets[i] + float(spec["at"])
		if abs_at < min_distance: continue
		var item := {"abs": abs_at, "spec": spec}
		_pending.append(item)
		if spec["type"] == "wall": _walls.append(item)
	_pending.sort_custom(func(a, b): return a["abs"] < b["abs"])
	_walls.sort_custom(func(a, b): return a["abs"] < b["abs"])
