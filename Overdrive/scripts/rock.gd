extends Node2D

const START_KEYS := [KEY_PERIOD, KEY_SEMICOLON, KEY_BRACKETLEFT, KEY_EQUAL]
const DIAGONALS := [[KEY_Z, KEY_S, KEY_E, KEY_4], [KEY_X, KEY_D, KEY_R, KEY_5], [KEY_C, KEY_F, KEY_T, KEY_6], [KEY_V, KEY_G, KEY_Y, KEY_7], [KEY_B, KEY_H, KEY_U, KEY_8], [KEY_N, KEY_J, KEY_I, KEY_9], [KEY_M, KEY_K, KEY_O, KEY_0], [KEY_COMMA, KEY_L, KEY_P, KEY_MINUS], [KEY_PERIOD, KEY_SEMICOLON, KEY_BRACKETLEFT, KEY_EQUAL]]
const SHORT_NAMES := {KEY_PERIOD: ".", KEY_SEMICOLON: ";", KEY_BRACKETLEFT: "[", KEY_EQUAL: "=", KEY_MINUS: "-", KEY_COMMA: ","}

@export var left_crowd: Node2D
@export var right_crowd: Node2D
@export var sequence_label: Label
@export var burnout := false
@export var drummer_x := 640.0
@export var ground_y := 560.0
@export var reach_distance := 50.0
@export var start_distance := 560.0
@export var max_distance := 640.0
@export var crowd_speed := 35.0
@export var speed_increase := 1.5
@export var push_back := 250.0
@export var survive_time := 45.0
@export var fans_per_blast := 3

var keys: Array = START_KEYS.duplicate()
var deck: Array = []
var progress := 0
var side := 1
var distance := {-1: 0.0, 1: 0.0}
var elapsed := 0.0
var done := false

func _ready() -> void:
	distance[-1] = start_distance
	distance[1] = start_distance
	_place_crowds(1.0)

func _process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	var speed := crowd_speed + elapsed * speed_increase
	for e in [-1, 1]:
		distance[e] -= speed * delta
		if distance[e] <= reach_distance:
			done = true
			get_tree().current_scene.restart()
			return
	_place_crowds(minf(1.0, 12.0 * delta))
	if elapsed >= survive_time:
		done = true
		get_tree().current_scene.finish()
		return
	_update_label()

func _place_crowds(weight: float) -> void:
	if left_crowd:
		left_crowd.position.x = lerpf(left_crowd.position.x, drummer_x - distance[-1], weight)
		left_crowd.position.y = ground_y
	if right_crowd:
		right_crowd.position.x = lerpf(right_crowd.position.x, drummer_x + distance[1], weight)
		right_crowd.position.y = ground_y

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or done:
		return
	if key.keycode == KEY_LEFT:
		side = -1
	elif key.keycode == KEY_RIGHT:
		side = 1
	elif key.keycode == keys[progress]:
		progress += 1
		if progress >= keys.size():
			_blast()
	elif key.keycode in keys:
		progress = 0
	else:
		return
	get_viewport().set_input_as_handled()
	
func _blast() -> void:
	progress = 0
	distance[side] = minf(distance[side] + push_back, max_distance)
	GameState.add_fans(fans_per_blast)
	var crowd_node: Node2D = right_crowd if side == 1 else left_crowd
	if crowd_node:
		var tween := crowd_node.create_tween()
		tween.tween_property(crowd_node, "modulate", Color(1.6, 1.6, 1.6), 0.05)
		tween.tween_property(crowd_node, "modulate", Color.WHITE, 0.2)
	if burnout:
		_burn_keys()

func _burn_keys() -> void:
	if deck.is_empty():
		deck = DIAGONALS.duplicate()
		deck.shuffle()
	var next: Array = deck.pop_back()
	if next == keys:
		deck.push_front(next)
		next = deck.pop_back()
	keys = next.duplicate()

func _key_name(e: Key) -> String:
	if SHORT_NAMES.has(e):
		return SHORT_NAMES[e]
	return OS.get_keycode_string(e)

func _update_label() -> void:
	if sequence_label == null:
		return
	var parts: Array[String] = []
	for e in keys.size():
		var key_text := _key_name(keys[e])
		if e < progress:
			parts.append("*")
		elif e == progress:
			parts.append(">%s<" % key_text)
		else:
			parts.append(key_text)
	var facing := "<<< LEFT" if side == -1 else "RIGHT >>>"
	var time_left := maxf(0.0, survive_time - elapsed)
	sequence_label.text = "%s\nCHARGE:  %s\nSurvive: %d s" % [facing, "  ".join(parts), ceili(time_left)]
	
