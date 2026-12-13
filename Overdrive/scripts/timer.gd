extends Label

func _process(_delta: float) -> void:
	text = GameState.format_time(get_tree().current_scene.time)
	
