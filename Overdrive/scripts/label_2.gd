extends Label

func _ready() -> void:
	GameState.fans_changed.connect(_update)
	_update(GameState.level_fans)
	
func _update(fans: int) -> void:
	text = "FANS %d" % fans
