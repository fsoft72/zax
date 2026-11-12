class_name GameOverScreen
extends CanvasLayer
## Game over overlay: initials entry when the score qualifies, then the table.

signal finished

const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789."
const TABLE_TIME := 5.0
## Seconds during which input is ignored (players are often still mashing fire).
const INPUT_DELAY := 0.8

var _initials := [0, 0, 0]
var _cursor := 0
var _entering := false
var _title: Label
var _info: Label
var _entry: Label
var _table: Label
var _timer := 0.0
var _elapsed := 0.0


## True once enough time has passed to accept initials input.
static func accepts_input(elapsed: float) -> bool:
	return elapsed >= INPUT_DELAY


## Builds the overlay and decides whether initials are needed.
func _ready() -> void:
	layer = 5
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.01, 0.05, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	_title = _centered(UiStyle.label("GAME OVER", 72, UiStyle.WARN))
	box.add_child(_title)
	_info = _centered(UiStyle.label("SCORE %s" % Hud.format_score(GameState.keeper.score), 30))
	box.add_child(_info)
	_entry = _centered(UiStyle.label("", 54, UiStyle.ACCENT))
	box.add_child(_entry)
	_table = _centered(UiStyle.label("", 22))
	box.add_child(_table)
	_entering = GameState.high_scores.qualifies(GameState.keeper.score)
	if _entering:
		_info.text += "\nNEW HIGH SCORE! ENTER YOUR INITIALS"
	else:
		_show_table(-1)
	_refresh_entry()


## Handles initials entry or waits on the table.
func _process(delta: float) -> void:
	_elapsed += delta
	if not accepts_input(_elapsed): return
	if not _entering:
		_timer -= delta
		if _timer <= 0.0 or Input.is_action_just_pressed("fire") and _timer < TABLE_TIME - 1.0:
			finished.emit()
			set_process(false)
		return
	if Input.is_action_just_pressed("stick_up") or Input.is_action_just_pressed("ui_up"): _change(1)
	elif Input.is_action_just_pressed("stick_down") or Input.is_action_just_pressed("ui_down"): _change(-1)
	elif Input.is_action_just_pressed("move_left"): _cursor = maxi(_cursor - 1, 0)
	elif Input.is_action_just_pressed("move_right"): _cursor = mini(_cursor + 1, 2)
	elif Input.is_action_just_pressed("fire") or Input.is_action_just_pressed("ui_accept"): _confirm_letter()
	_refresh_entry()


## Cycles the letter under the cursor.
func _change(dir: int) -> void:
	_initials[_cursor] = wrapi(_initials[_cursor] + dir, 0, LETTERS.length())
	Sfx.play(&"ui_move")


## Confirms a letter; the third one submits the score.
func _confirm_letter() -> void:
	Sfx.play(&"ui_select")
	if _cursor < 2:
		_cursor += 1
		return
	var name := ""
	for i in _initials:
		name += LETTERS[i]
	var rank := GameState.submit_score(name)
	_entering = false
	_show_table(rank)


## Shows the high score table, highlighting `rank`.
func _show_table(rank: int) -> void:
	_entry.text = ""
	var lines := PackedStringArray()
	for i in GameState.high_scores.entries.size():
		var e: Dictionary = GameState.high_scores.entries[i]
		var mark := "<" if i == rank else " "
		lines.append("%2d. %s  %s %s" % [i + 1, e["name"], Hud.format_score(int(e["score"])), mark])
	_table.text = "\n".join(lines)
	_timer = TABLE_TIME


## Redraws the initials with the cursor.
func _refresh_entry() -> void:
	if not _entering: return
	var parts := PackedStringArray()
	for i in 3:
		var ch := LETTERS[_initials[i]]
		parts.append("[%s]" % ch if i == _cursor else " %s " % ch)
	_entry.text = "".join(parts)


## Centers a label horizontally.
func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
