extends Label

func _ready() -> void:
	Volume.changed.connect(_update)
	_update(Volume.value)
	
func _update(value: int) -> void:
	text = "VOLUME %d / 11" % value
