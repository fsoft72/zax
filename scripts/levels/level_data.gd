class_name LevelData
extends RefCounted
## Hand-authored layouts for the four phases of a loop.
## Spawn spec: {"at": distance within phase, "type": String, "x": float, ...params}.
## Wall and barrier gaps: [x_min, alt_min, width, height]; +-9.2 means "open to the side".

const BASE_FIGHTERS := 18
const FIGHTERS_PER_RADAR := 2
const MIN_FIGHTERS := 6
const MIN_GAP_HEIGHT := 1.4
const L := -9.2
const R := 9.2

const FORTRESS_A_LENGTH := 600.0
const SPACE_LENGTH := 420.0
const FORTRESS_B_LENGTH := 560.0
const BOSS_LENGTH := 200.0

const FORTRESS_A := [
	[30, "tank", -2], [45, "tank", 3],
	[70, "wall", 0, {"gap": [-5.0, 0.0, 10.0, 4.0]}],
	[95, "turret", 4], [110, "tank", -3],
	[130, "wall", 0, {"gap": [L, 4.0, 18.4, 4.2]}],
	[150, "silo", 0], [160, "tank", 4],
	[180, "radar", -4],
	[200, "barrier", 0, {"on": 2.0, "off": 1.8, "gap": [L, 0.0, 9.2, 3.0]}],
	[225, "turret", -4], [235, "turret", 4], [250, "tank", 0],
	[270, "wall", 0, {"gap": [L, 0.0, 9.2, 2.6]}],
	[290, "silo", 3], [300, "tank", -3],
	[320, "wall", 0, {"gap": [0.0, 2.0, 9.2, 2.6]}],
	[340, "tank", 2], [350, "radar", 4],
	[370, "barrier", 0, {"on": 1.6, "off": 1.6, "gap": [L, 3.6, 18.4, 4.6]}],
	[395, "turret", 0], [410, "silo", -4], [420, "tank", 4],
	[440, "wall", 0, {"gap": [-3.0, 4.2, 6.0, 2.6]}],
	[460, "tank", -4], [470, "turret", 3],
	[490, "barrier", 0, {"on": 1.8, "off": 1.6, "phase": 1.0, "gap": [0.0, 3.5, 9.2, 3.0]}],
	[515, "radar", 0], [525, "tank", 3],
	[545, "wall", 0, {"gap": [L, 0.0, 18.4, 2.4]}],
	[565, "tank", -2], [580, "turret", 4],
]

const FORTRESS_B := [
	[20, "wall", 0, {"gap": [-4.0, 2.5, 8.0, 3.0]}],
	[45, "tank", 3], [55, "tracer", -2], [70, "tank", -4],
	[85, "wall", 0, {"gap": [1.0, 0.0, 8.2, 2.2]}],
	[100, "tracer", 3], [108, "turret", -4],
	[120, "wall", 0, {"gap": [L, 4.5, 14.2, 2.2]}],
	[135, "tank", 0], [145, "tracer", -3], [150, "tracer", 3],
	[165, "barrier", 0, {"on": 1.4, "off": 1.4, "gap": [-3.0, 1.0, 6.0, 2.4]}],
	[185, "silo", 0], [195, "tank", 4],
	[210, "wall", 0, {"gap": [-2.0, 2.6, 4.0, 2.0]}],
	[225, "radar", -4], [235, "tracer", 2],
	[250, "barrier", 0, {"on": 1.5, "off": 1.5, "gap": [L, 0.0, 18.4, 3.5]}],
	[270, "tank", -3], [280, "turret", 3],
	[295, "wall", 0, {"gap": [L, 0.0, 13.2, 2.0]}],
	[310, "tracer", -1], [318, "tracer", 4],
	[335, "wall", 0, {"gap": [2.0, 4.6, 7.2, 2.0]}],
	[350, "tank", 2], [360, "silo", -3],
	[380, "barrier", 0, {"on": 1.6, "off": 1.4, "phase": 0.8, "gap": [2.0, 4.0, 7.2, 2.4]}],
	[400, "tracer", 0], [410, "turret", -4], [420, "tank", 4],
	[440, "wall", 0, {"gap": [-5.0, 2.0, 4.0, 2.0]}],
	[455, "wall", 0, {"gap": [1.0, 3.5, 4.0, 2.0]}],
	[475, "tank", -2], [485, "tracer", 3],
	[505, "radar", 0], [520, "tank", -4],
	[540, "wall", 0, {"gap": [-3.0, 1.5, 6.0, 3.0]}],
]

const ASTEROIDS := [
	[50, -3.0, 2.0, 1.4, 0.5], [110, 4.0, 5.5, 1.1, -0.6], [170, 0.0, 3.5, 1.6, 0.0],
	[230, -5.0, 1.5, 1.2, 0.8], [290, 3.0, 4.5, 1.5, -0.4], [350, -1.0, 6.0, 1.0, 0.3],
]

## Distance a raider wave covers before meeting the ship; keep it free of walls/barriers.
const RAIDER_PATH := 40.0

## Capsules per phase: [at, kind, x, alt].
const CAPSULES_A := [
	[60, "fuel", 0.0, 1.5], [115, "power", -3.0, 3.0], [215, "invuln", 3.0, 2.5], [310, "fuel", -4.0, 1.2],
	[385, "fuel", 3.0, 5.0], [455, "power", 0.0, 5.0], [535, "fuel", -2.0, 1.5],
]
const CAPSULES_SPACE := [[80, "fuel", 2.0, 4.0], [150, "power", -3.0, 2.0], [260, "invuln", 0.0, 5.5], [330, "fuel", 4.0, 3.0]]
const CAPSULES_B := [
	[60, "fuel", -1.0, 1.2], [130, "power", -4.0, 5.2], [240, "invuln", -3.0, 3.0], [305, "fuel", -3.0, 1.0],
	[345, "life", 4.0, 5.4], [470, "fuel", 0.0, 2.0],
]
const CAPSULES_BOSS := [[50, "fuel", 0.0, 3.0]]

## Raider waves per phase: [at, center x, alt, count].
const RAIDERS_A := [[175, 0.0, 4.5, 3], [420, -2.0, 2.0, 2], [535, 2.0, 5.5, 3]]
const RAIDERS_SPACE := [[120, 0.0, 3.5, 3], [280, 2.0, 1.5, 3]]
const RAIDERS_B := [[205, 0.0, 5.0, 2], [430, -2.0, 2.5, 3]]
const RAIDERS_BOSS := [[45, 0.0, 4.0, 2]]
const RAIDER_SPACING := 2.6

const FIGHTER_PATTERNS := ["straight", "weave", "dive", "cross"]
const FIGHTER_ALTS := [1.5, 5.5, 3.0, 6.5, 2.2, 4.5]


## Returns the four phases for `loop` with fighters thinned by `radars` destroyed.
static func phases(loop: int, radars: int) -> Array:
	var shrink := Difficulty.gap_shrink(loop)
	return [
		{"name": "FORTRESS A", "kind": "fortress", "length": FORTRESS_A_LENGTH,
			"spawns": _with_extras(_expand(FORTRESS_A, shrink), CAPSULES_A, RAIDERS_A)},
		{"name": "DEEP SPACE", "kind": "space", "length": SPACE_LENGTH,
			"spawns": _with_extras(_space(radars), CAPSULES_SPACE, RAIDERS_SPACE)},
		{"name": "FORTRESS B", "kind": "fortress", "length": FORTRESS_B_LENGTH,
			"spawns": _with_extras(_expand(FORTRESS_B, shrink), CAPSULES_B, RAIDERS_B)},
		{"name": "WARDEN", "kind": "boss", "length": BOSS_LENGTH, "spawns": _with_extras([
			{"at": 10.0, "type": "tank", "x": -3.0}, {"at": 22.0, "type": "tank", "x": 3.0},
			{"at": 70.0, "type": "boss", "x": 0.0}], CAPSULES_BOSS, RAIDERS_BOSS)},
	]


## Number of deep-space fighters after `radars` radars were destroyed.
static func fighter_count(radars: int) -> int:
	return maxi(BASE_FIGHTERS - FIGHTERS_PER_RADAR * radars, MIN_FIGHTERS)


## Adds capsules and raider waves to a phase's spawns, keeping them sorted.
static func _with_extras(spawns: Array, capsules: Array, waves: Array) -> Array:
	var out := spawns.duplicate()
	for c in capsules:
		out.append({"at": float(c[0]), "type": "capsule", "kind": c[1], "x": c[2], "alt": c[3]})
	for w in waves:
		var count: int = w[3]
		for i in count:
			var x: float = w[1] + (i - (count - 1) * 0.5) * RAIDER_SPACING
			out.append({"at": float(w[0]) + absf(i - (count - 1) * 0.5) * 1.5, "type": "raider", "x": x, "alt": w[2]})
	out.sort_custom(func(p, q): return p["at"] < q["at"])
	return out


## Converts compact rows to spawn dictionaries, shrinking wall gaps.
static func _expand(rows: Array, shrink: float) -> Array:
	var out: Array = []
	for row in rows:
		var spec := {"at": float(row[0]), "type": row[1], "x": float(row[2])}
		if row.size() > 3: spec.merge(row[3].duplicate(true))
		if spec.has("gap"): spec["gap"] = _shrunk(spec["gap"], shrink)
		out.append(spec)
	return out


## Applies the loop shrink to a gap array.
static func _shrunk(g: Array, shrink: float) -> Array:
	var r := WallLayout.shrink_gap(Rect2(g[0], g[1], g[2], g[3]), shrink, MIN_GAP_HEIGHT)
	return [r.position.x, r.position.y, r.size.x, r.size.y]


## Builds the deep-space phase: evenly spread fighters plus asteroids.
static func _space(radars: int) -> Array:
	var out: Array = []
	var count := fighter_count(radars)
	for i in count:
		var at := lerpf(40.0, SPACE_LENGTH - 50.0, float(i) / float(maxi(count - 1, 1)))
		var x: float = [-4.0, 3.0, 0.0, 5.0, -2.0, 2.0][i % 6]
		out.append({"at": at, "type": "fighter", "x": x, "alt": FIGHTER_ALTS[i % FIGHTER_ALTS.size()],
			"pattern": FIGHTER_PATTERNS[i % FIGHTER_PATTERNS.size()]})
	for a in ASTEROIDS:
		out.append({"at": float(a[0]), "type": "asteroid", "x": a[1], "alt": a[2], "size": a[3], "drift": a[4]})
	out.sort_custom(func(p, q): return p["at"] < q["at"])
	return out
