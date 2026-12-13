extends Area2D

func _ready() -> void:
	body_entered.connect(_on_entered)
	area_entered.connect(_on_entered)

func _on_entered(yeh: Node2D) -> void:
	if yeh.is_in_group("player") or yeh.get_parent().is_in_group("player"):
		get_tree().current_scene.finish()
		
