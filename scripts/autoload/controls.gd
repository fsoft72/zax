extends Node
## Registers all input actions (keyboard + gamepad) at startup.

const DEADZONE := 0.2

## Action name -> list of physical keys.
const KEY_BINDINGS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"stick_up": [KEY_W, KEY_UP],
	"stick_down": [KEY_S, KEY_DOWN],
	"fire": [KEY_SPACE, KEY_J],
	"pause": [KEY_ESCAPE, KEY_P],
	"cheat_life": [KEY_Q],
	"cheat_invuln": [KEY_I],
}

## Action name -> list of joypad buttons.
const BUTTON_BINDINGS := {
	"move_left": [JOY_BUTTON_DPAD_LEFT],
	"move_right": [JOY_BUTTON_DPAD_RIGHT],
	"stick_up": [JOY_BUTTON_DPAD_UP],
	"stick_down": [JOY_BUTTON_DPAD_DOWN],
	"fire": [JOY_BUTTON_A, JOY_BUTTON_X],
	"pause": [JOY_BUTTON_START],
}

## Action name -> [axis, direction sign].
const AXIS_BINDINGS := {
	"move_left": [JOY_AXIS_LEFT_X, -1.0],
	"move_right": [JOY_AXIS_LEFT_X, 1.0],
	"stick_up": [JOY_AXIS_LEFT_Y, -1.0],
	"stick_down": [JOY_AXIS_LEFT_Y, 1.0],
	"fire": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}


## Registers actions on startup.
func _ready() -> void:
	register_actions()


## Creates every action and binds keys, buttons and axes. Safe to call twice.
static func register_actions() -> void:
	for action in KEY_BINDINGS.keys():
		if InputMap.has_action(action): InputMap.erase_action(action)
		InputMap.add_action(action, DEADZONE)
		for key in KEY_BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
		for button in BUTTON_BINDINGS.get(action, []):
			var jb := InputEventJoypadButton.new()
			jb.button_index = button
			InputMap.action_add_event(action, jb)
		if AXIS_BINDINGS.has(action):
			var jm := InputEventJoypadMotion.new()
			jm.axis = AXIS_BINDINGS[action][0]
			jm.axis_value = AXIS_BINDINGS[action][1]
			InputMap.action_add_event(action, jm)
	_add_ui_joypad()


## Makes menus navigable with the gamepad d-pad/stick and A button.
static func _add_ui_joypad() -> void:
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	InputMap.action_add_event("ui_accept", accept)
	var fire_key := InputEventKey.new()
	fire_key.physical_keycode = KEY_J
	InputMap.action_add_event("ui_accept", fire_key)
