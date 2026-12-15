extends Node

signal changed(value: int)

const MIN := 0
const MAX := 11

var value := 3
var freeze_duration := 0.0
var freeze_left := 0.0

func _process(delta: float) -> void:
	freeze_left = maxf(0.0, freeze_left - delta)
	if Input.is_action_just_pressed("volume_up"):
		set_value(value + 1)
	elif Input.is_action_just_pressed("volume_down"):
		set_value(value - 1)

func set_value(new_value: int) -> void:
	new_value = clampi(new_value, MIN, MAX)
	if new_value == value:
		return
	value = new_value
	freeze_left = freeze_duration
	changed.emit(value)

func is_frozen() -> bool:
	return freeze_left > 0.0
	
func ratio() -> float:
	return float(value) / MAX

func reset(start_value: int = 3) -> void:
	freeze_left = 0.0
	value = clampi(start_value, MIN, MAX)
	changed.emit(value)
	
