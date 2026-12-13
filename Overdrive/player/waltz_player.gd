extends Node2D

signal stepped(number: int)
signal stumbled
signal stood_still
signal poster_time
signal caught

const SEQUENCE := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]

@export var beat_clock: BeatClock
@export var step_distance := 48.0
@export var hit_window := 0.15
@export var get_out_of_jail_free := 1
@export var fans_per_poster := 5
@export var poster_scene: PackedScene
@export_range(0, 11) var min_volume := 0
@export var bar_miss_limit := 0
@export var frozen_color := Color(0.5, 0.8, 1.0)

var next_index := 0
var last_beat_stepped := -1
var last_checked_beat := 0
var missed_in_a_row := 0
var missed_anywhere := 0
var is_caught := false
var started := false

@onready var hitbox: Area2D = $Hitbox
@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode not in SEQUENCE:
		return
	get_viewport().set_input_as_handled()
	if is_frozen():
		_stumble()
		return
	var right_key: bool = key.physical_keycode == SEQUENCE[next_index]
	var on_beat := absf(beat_clock.offset_from_beat()) <= hit_window
	var beat_number := beat_clock.nearest_beat()
	var already_stepped := beat_number == last_beat_stepped
	
	if right_key and on_beat and not already_stepped:
		_step(beat_number)
	else:
		_stumble()
	
func _process(_delta: float) -> void:
	var window_closed := beat_clock.time_since_beat() > hit_window
	if beat_clock.beat_count > last_checked_beat and window_closed:
		last_checked_beat = beat_clock.beat_count
		if last_beat_stepped != beat_clock.beat_count:
			stood_still.emit()
			_on_missed_beat()
	if not is_caught:
		sprite.modulate = frozen_color if is_frozen() else Color.WHITE

func _step(beat_number: int) -> void:
	started = true
	missed_in_a_row = 0
	missed_anywhere = 0
	last_beat_stepped = beat_number
	var num := (next_index + 1) % 10
	next_index = (next_index + 1) % SEQUENCE.size()
	if num == 0:
		_put_up_poster()
	else:
		sprite.play("walk_right")
		var tween := create_tween()
		tween.tween_property(self, "position:x", position.x + step_distance, 0.3)
		tween.tween_callback(sprite.play.bind("idle_right"))
		stepped.emit(num)
	
func _stumble() -> void:
	stumbled.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1, 0.4, 0.4), 0.05)
	tween.tween_property(self, "modulate", Color.WHITE, 0.2)

func in_cover() -> bool:
	for area in hitbox.get_overlapping_areas():
		if area.is_in_group("cover"):
			return true
	return false
	
func _on_missed_beat() -> void:
	if is_caught:
		return
	if started and bar_miss_limit > 0:
		missed_anywhere += 1
		if missed_anywhere >= bar_miss_limit:
			_get_caught()
			return
	if in_cover():
		missed_in_a_row = 0
		return
	missed_in_a_row += 1
	if missed_in_a_row > get_out_of_jail_free:
		_get_caught()
		
func is_frozen() -> bool:
	return Volume.value < min_volume
		
func _get_caught() -> void:
	is_caught = true
	caught.emit()
	sprite.modulate = Color(1, 0.4, 0.4)
	set_process(false)
	set_process_unhandled_input(false)
	await get_tree().create_timer(0.8).timeout
	get_tree().reload_current_scene()
	
func _put_up_poster() -> void:
	GameState.add_fans(fans_per_poster)
	if poster_scene:
		var poster := poster_scene.instantiate() as Node2D
		get_parent().add_child(poster)
		poster.global_position = global_position + Vector2(0, -50)
	poster_time.emit()
