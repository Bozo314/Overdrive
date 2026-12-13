extends Camera2D

@export var zoom_at_0 := 2.2
@export var zoom_at_11 := 1.5
@export var zoom_speed := 3.0

func _process(delta: float) -> void:
	var target := lerpf(zoom_at_0, zoom_at_11, Volume.ratio())
	var e := lerpf(zoom.x, target, zoom_speed * delta)
	zoom = Vector2(e, e)
	
