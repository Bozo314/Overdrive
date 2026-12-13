extends Sprite2D

@export var scroll_factor := 0.3
@export var mirror_repeat := false

func _ready() -> void:
	centered = false
	region_enabled = true
	texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR if mirror_repeat else CanvasItem.TEXTURE_REPEAT_ENABLED
	var size := texture.get_size()
	region_rect = Rect2(Vector2.ZERO, size)
	scale = Vector2.ONE * (get_viewport_rect().size.y / size.y)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and scroll_factor != 0.0:
		region_rect.position.x = cam.get_screen_center_position().x * scroll_factor / scale.x
		
