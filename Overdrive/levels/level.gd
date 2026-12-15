extends Node2D

@export var level_id := "hiphop_1"
@export_range(0, 11) var start_volume := 3
@export_enum("normal", "flipped") var layout := "normal"
@export var fall_limit := 1000.0
@export var top_limit := -1000.0
@export var result_label: Label
@export var timer_label: Label
@export var hide_on_finish: Array[CanvasItem]
@export var beat_clock: BeatClock
@export var timed := true
@export var volume_freeze := 0.0

const LEVEL_SELECT := "res://level_select.tscn"

var time := 0.0
var running := true
var finished_at_ms := 0

@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	Jukebox.play_track(level_id.get_slice("_", 0))
	if result_label == null:
		result_label = find_child("Result", true, false) as Label
	if timer_label == null:
		timer_label = find_child("Timer", true, false) as Label
	if timer_label and not timed:
		timer_label.hide()
	GameState.reset_level()
	Volume.freeze_duration = volume_freeze
	Volume.reset(start_volume)
	Controls.apply_layout(layout)
	if result_label:
		result_label.hide()
	_show_rules()

func _show_rules() -> void:
	if not LevelTexts.RULES.has(level_id) or GameState.rules_shown_for == level_id:
		return
	GameState.rules_shown_for = level_id
	var intro = load("res://scenes/level_intro.tscn").instantiate()
	add_child(intro)
	intro.open(LevelTexts.RULES[level_id])

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		restart()
		return
	if not running:
		return
	if not Volume.is_frozen():
		time += delta
	if player and (player.global_position.y > fall_limit or player.global_position.y < top_limit):
		restart()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(LEVEL_SELECT)
		return
	if running:
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		if Time.get_ticks_msec() - finished_at_ms < 600:
			return
		var next: String = GameState.next_level_path(scene_file_path)
		get_tree().change_scene_to_file(next if next != "" else LEVEL_SELECT)

func restart() -> void:
	get_tree().reload_current_scene()

func finish() -> void:
	if not running:
		return
	running = false
	finished_at_ms = Time.get_ticks_msec()
	if player:
		player.set_physics_process(false)
		player.set_process(false)
		player.set_process_unhandled_input(false)
	if beat_clock:
		beat_clock.set_process(false)
	if timer_label:
		timer_label.hide()
	for item in hide_on_finish:
		if item:
			item.hide()
	for item in get_tree().get_nodes_in_group("hide_on_finish"):
		item.hide()
	var new_best: bool = GameState.complete_level(level_id, time)
	var best: float = GameState.get_best_time(level_id)
	var is_last: bool = GameState.next_level_path(scene_file_path) == ""
	var controls_line := "R retry   Enter %s   Esc levels" % ("level select" if is_last else "next level")
	if result_label:
		if timed:
			result_label.text = "FINISHED  %s%s\nBest  %s\nFans  %d\n\nPost your best time in the comments!\n%s" % [
				GameState.format_time(time),
				"   NEW BEST!" if new_best else "",
				GameState.format_time(best),
				GameState.level_fans,
				controls_line,
			]
		else:
			result_label.text = "SURVIVED!\nFans  %d\n\n%s" % [GameState.level_fans, controls_line]
		result_label.show()
		
