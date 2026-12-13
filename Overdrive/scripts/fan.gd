extends Area2D

@export var value := 1
@export var textures: Array[Texture2D] = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if not textures.is_empty():
		$Sprite2D.texture = textures.pick_random()
	_pop_in()

func _pop_in() -> void:
	var sprite: Sprite2D = $Sprite2D
	var full_scale := sprite.scale
	sprite.scale = Vector2.ZERO
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(randf_range(0.0, 0.3))
	tween.tween_property(sprite, "scale", full_scale, 0.35)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameState.add_fans(value)
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.12)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
