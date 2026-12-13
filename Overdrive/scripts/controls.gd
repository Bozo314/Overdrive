extends Node

signal layout_changed(layout_name: String)

const LAYOUTS := {
	"normal": {
		"move_left": [KEY_A],
		"move_right": [KEY_D],
		"jump": [KEY_W, KEY_SPACE],
		"volume_up": [KEY_UP],
		"volume_down": [KEY_DOWN],
	},
	"flipped": {
		"move_left": [KEY_J],
		"move_right": [KEY_L],
		"jump": [KEY_I, KEY_SPACE],
		"volume_up": [KEY_F],
		"volume_down": [KEY_V],
	},
}

var current := ""

func apply_layout(layout_name: String) -> void:
	var layout: Dictionary = LAYOUTS[layout_name]
	for action in layout:
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for key in layout[action]:
			var e := InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action, e)
	current = layout_name
	layout_changed.emit(layout_name)
		
func key_name(action: String) -> String:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			var shown:= DisplayServer.keyboard_get_keycode_from_physical(e.physical_keycode)
			return OS.get_keycode_string(shown)
	return "?"
