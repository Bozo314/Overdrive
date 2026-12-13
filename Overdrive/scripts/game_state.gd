extends Node

signal fans_changed(level_fans: int)

const SAVE_PATH := "user://save.cfg"

const LEVEL_ORDER := ["hiphop_1", "hiphop_2", "waltz_1", "waltz_2", "country_1", "country_2", "edm_1", "edm_2", "rock_1", "rock_2"]

var level_fans := 0
var rules_shown_for := ""
var best_times := {}
var best_fans := {}

func _ready() -> void:
	load_game()

func level_path(level_id: String) -> String:
	return "res://levels/%s.tscn" % level_id

func next_level_path(current_scene_path: String) -> String:
	var e := LEVEL_ORDER.find(current_scene_path.get_file().get_basename())
	if e == -1 or e + 1 >= LEVEL_ORDER.size():
		return ""
	return level_path(LEVEL_ORDER[e + 1])

func add_fans(amount: int) -> void:
	level_fans += amount
	fans_changed.emit(level_fans)
	
func reset_level() -> void:
	level_fans = 0
	fans_changed.emit(level_fans)

func complete_level(level_id: String, time: float) -> bool:
	var new_best : bool = not best_times.has(level_id) or time < best_times[level_id]
	if new_best:
		best_times[level_id] = time
	best_fans[level_id] = maxi(best_fans.get(level_id, 0), level_fans)
	save_game()
	return new_best
	
func total_fans() -> int:
	var total := 0
	for amount in best_fans.values():
		total += amount
	return total
	
func get_best_time(level_id: String) -> float:
	return best_times.get(level_id, -1.0)

static func format_time(seconds: float) -> String:
	var minutes := int(seconds) / 60
	return "%d:%05.2f" % [minutes, fmod(seconds, 60.0)]

func save_game() -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "best_times", best_times)
	file.set_value("progress", "best_fans", best_fans)
	file.save(SAVE_PATH)
	
func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) == OK:
		best_times = file.get_value("progress", "best_times", {})
		best_fans = file.get_value("progress", "best_fans", {})
