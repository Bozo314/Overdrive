extends Node

signal changed(value: int)

const MIN := 0
const MAX := 11

var value := 3

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("volume_up"):
		set_value(value + 1)
	elif Input.is_action_just_pressed("volume_down"):
		set_value(value - 1)

func set_value(new_value: int) -> void:
	new_value = clampi(new_value, MIN, MAX)
	if new_value == value:
		return
	value = new_value
	changed.emit(value)
	
func ratio() -> float:
	return float(value) / MAX

func reset(start_value: int = 3) -> void:
	value = clampi(start_value, MIN, MAX)
	changed.emit(value)
	
