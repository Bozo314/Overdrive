extends Node

signal key_registered(keycode: Key, first_time: bool)

const SAVE_PATH := "user://keys.cfg"

const GAME_KEYS := [KEY_ESCAPE, KEY_QUOTELEFT, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS, KEY_EQUAL, KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_Y, KEY_U, KEY_I, KEY_O, KEY_P, KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_BACKSLASH, KEY_CAPSLOCK, KEY_A, KEY_D, KEY_F, KEY_G, KEY_H, KEY_J, KEY_K, KEY_L, KEY_SEMICOLON, KEY_ENTER, KEY_SHIFT, KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_N, KEY_M, KEY_COMMA, KEY_PERIOD, KEY_SPACE, KEY_DELETE, KEY_LEFT, KEY_UP, KEY_DOWN, KEY_RIGHT]

var counts := {}
var total_presses := 0
var _unsaved := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()

func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if not _in_game():
		return
	var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
	if code == KEY_NONE:
		return
	var first_time := not counts.has(code)
	counts[code] = counts.get(code, 0) + 1
	total_presses += 1
	_unsaved += 1
	if first_time or _unsaved >= 25:
		_save()
	key_registered.emit(code, first_time)

func _in_game() -> bool:
	if get_tree().paused:
		return false
	var scene := get_tree().current_scene
	return scene != null and scene.has_method("finish") and scene.get("running") == true

func times_pressed(code: Key) -> int:
	return counts.get(code, 0)

func game_keys_hit() -> int:
	var hit := 0
	for code in GAME_KEYS:
		if counts.has(code):
			hit += 1
	return hit

func all_game_keys_hit() -> bool:
	return game_keys_hit() == GAME_KEYS.size()

func reset() -> void:
	counts.clear()
	total_presses = 0
	_save()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()

func _save() -> void:
	_unsaved = 0
	var file := ConfigFile.new()
	file.set_value("keys", "counts", counts)
	file.set_value("keys", "total", total_presses)
	file.save(SAVE_PATH)

func _load() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) == OK:
		counts = file.get_value("keys", "counts", {})
		total_presses = file.get_value("keys", "total", 0)
