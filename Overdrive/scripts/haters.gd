extends Node2D

var speed := 90.0
var target_x := 640.0
var blasted := false

func _process(delta: float) -> void:
	if blasted:
		return
	position.x = move_toward(position.x, target_x, speed * delta)
	
func blast(direction: int) -> void:
	blasted = true
	var tween := create_tween()
	tween.tween_property(self, "position", position + Vector2(direction * 700.0, -300.0), 0.6) 
	tween.parallel().tween_property(self, "rotation", direction * 8.0, 0.6)
	tween.tween_callback(queue_free)
	
