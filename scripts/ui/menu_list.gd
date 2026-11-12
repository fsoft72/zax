class_name MenuList
extends VBoxContainer
## Keyboard/gamepad navigable vertical menu. Items are dictionaries:
## {"text": Callable() -> String, "accept": Callable, "left": Callable, "right": Callable}
## ("left"/"right" optional; "accept" defaults to "right" when missing).

signal cancelled

var items: Array = []
var selected := 0
var active := true
var font_size := 30
var _labels: Array[Label] = []


## Replaces the menu items and rebuilds labels.
func set_items(new_items: Array) -> void:
	items = new_items
	selected = 0
	for l in _labels:
		l.queue_free()
	_labels.clear()
	for i in items.size():
		var l := UiStyle.label("", font_size)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
		_labels.append(l)
	refresh()


## Updates label texts and highlight.
func refresh() -> void:
	for i in _labels.size():
		var text: String = items[i]["text"].call()
		var is_sel := i == selected
		_labels[i].text = ("> %s <" % text) if is_sel else text
		_labels[i].label_settings.font_color = UiStyle.ACCENT if is_sel else Color(UiStyle.TEXT, 0.7)


## Polls navigation input.
func _process(_delta: float) -> void:
	if not active or not is_visible_in_tree() or items.is_empty(): return
	if _just("ui_up", "stick_up"): _move(-1)
	elif _just("ui_down", "stick_down"): _move(1)
	elif _just("ui_left", "move_left"): _call("left")
	elif _just("ui_right", "move_right"): _call("right")
	elif _just("ui_accept", "fire"): _call("accept")
	elif Input.is_action_just_pressed("ui_cancel"): cancelled.emit()


## True when either action was just pressed.
func _just(a: String, b: String) -> bool:
	return Input.is_action_just_pressed(a) or Input.is_action_just_pressed(b)


## Moves the selection.
func _move(dir: int) -> void:
	selected = wrapi(selected + dir, 0, items.size())
	Sfx.play(&"ui_move")
	refresh()


## Invokes a handler of the selected item.
func _call(key: String) -> void:
	var item: Dictionary = items[selected]
	var handler: Callable = item.get(key, Callable())
	if not handler.is_valid() and key == "accept": handler = item.get("right", Callable())
	if not handler.is_valid(): return
	Sfx.play(&"ui_select")
	handler.call()
	refresh()
