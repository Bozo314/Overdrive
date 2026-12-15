class_name Prompt
extends Node2D

const SHORT_NAMES := {KEY_DELETE: "DEL", KEY_CAPSLOCK: "CAPS", KEY_ENTER: "ENTER", KEY_QUOTELEFT: "~ `", KEY_BACKSLASH: "\\ |", KEY_BRACKETRIGHT: "] }", KEY_COMMA: ", <"}

@export var enter_distance := 300.0
@export var enter_time := 0.5

var keycode: Key
var target_beat := 0
var intro: Tween

func _pop_in() -> void:
	var home_x := position.x
	position.x += enter_distance
	modulate.a = 0.0
	intro = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	intro.tween_property(self, "position:x", home_x, enter_time)
	intro.parallel().tween_property(self, "modulate:a", 1.0, 0.2)

static func key_label(e: Key) -> String:
	if SHORT_NAMES.has(e):
		return SHORT_NAMES[e]
	return OS.get_keycode_string(e)

func setup(new_key: Key, beat: int) -> void:
	$Ring.pivot_offset = $Ring.size / 2.0
	keycode = new_key
	target_beat = beat
	$Key.text = key_label(new_key)
	_pop_in()

func set_ring(amount: float) -> void:
	$Ring.scale = Vector2.ONE * (1.0 + clampf(amount, 0.0, 1.0) * 1.5)

func pop(hit: bool) -> void:
	if intro:
		intro.kill()
	$Ring.hide()
	var tween := create_tween()
	if hit:
		$Sprite2D.modulate = Color(0.6, 1.0, 0.6)
		$Box.color = Color.GREEN
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(self, "position:y", position.y + 800.0, 0.6)
		tween.parallel().tween_property(self, "rotation", randf_range(-1.0, 1.0), 0.6)
	else:
		$Sprite2D.modulate = Color(0.5, 0.5, 0.5)
		$Box.color = Color.DIM_GRAY
		tween.tween_property(self, "position:x", position.x + 400.0, 0.5)
		tween.parallel().tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
	
