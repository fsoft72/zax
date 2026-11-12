class_name HighScores
extends RefCounted
## Top-10 high score table with JSON persistence.

const MAX_ENTRIES := 10
const DEFAULT_NAME := "ZAX"

## Array of {"name": String, "score": int}, sorted by score descending.
var entries: Array = []


## Initializes with default entries.
func _init() -> void:
	reset_defaults()


## Fills the table with default entries (10000 down to 1000).
func reset_defaults() -> void:
	entries.clear()
	for i in MAX_ENTRIES:
		entries.append({"name": DEFAULT_NAME, "score": (MAX_ENTRIES - i) * 1000})


## Returns true when `score` would enter the table.
func qualifies(score: int) -> bool:
	if score <= 0: return false
	return entries.size() < MAX_ENTRIES or score > int(entries[entries.size() - 1]["score"])


## Inserts an entry; returns its rank index or -1 when it does not qualify.
func insert(name: String, score: int) -> int:
	if not qualifies(score): return -1
	var rank := entries.size()
	for i in entries.size():
		if score > int(entries[i]["score"]):
			rank = i
			break
	entries.insert(rank, {"name": name.substr(0, 3).to_upper(), "score": score})
	if entries.size() > MAX_ENTRIES: entries.resize(MAX_ENTRIES)
	return rank


## Highest score in the table.
func top_score() -> int:
	if entries.is_empty(): return 0
	return int(entries[0]["score"])


## Saves the table as JSON to `path`.
func save_to(path: String) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null: return FileAccess.get_open_error()
	f.store_string(JSON.stringify(entries))
	f.close()
	return OK


## Loads the table from `path`; falls back to defaults when missing or corrupt.
func load_from(path: String) -> void:
	reset_defaults()
	if not FileAccess.file_exists(path): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Array:
		push_warning("High score file corrupt, using defaults: %s" % path)
		return
	var loaded: Array = []
	for item in data:
		if not item is Dictionary or not item.has("name") or not item.has("score"): continue
		loaded.append({"name": str(item["name"]).substr(0, 3), "score": int(item["score"])})
	if loaded.is_empty(): return
	loaded.sort_custom(func(a, b): return a["score"] > b["score"])
	if loaded.size() > MAX_ENTRIES: loaded.resize(MAX_ENTRIES)
	entries = loaded
