extends CanvasLayer

signal closed

@export var mc_texture: Texture2D

@onready var mc: TextureRect = $MC
@onready var title_label: Label = $Panel/Margin/Box/Title
@onready var verb_label: Label = $Panel/Margin/Box/Verb
@onready var text_label: Label = $Panel/Margin/Box/Text
@onready var hint_label: Label = $Panel/Margin/Box/Hint

var pages: Array = []
var page := 0
var typing: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if mc_texture:
		mc.texture = mc_texture

func open(info: Dictionary) -> void:
	pages = info.pages
	UIStyle.style_label(title_label, 52, info.color, true)
	UIStyle.style_label(verb_label, 28, Color("FFD23F"))
	UIStyle.style_label(text_label, 28, Color.WHITE)
	UIStyle.style_label(hint_label, 20, Color("BBBBBB"))
	title_label.text = info.title
	verb_label.text = info.verb
	get_tree().paused = true
	var mc_x := mc.position.x
	mc.position.x = -mc.size.x
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(mc, "position:x", mc_x, 0.45)
	_show_page()

func _show_page() -> void:
	text_label.text = pages[page]
	text_label.visible_ratio = 0.0
	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, clampf(pages[page].length() / 90.0, 0.3, 1.5))
	var last := page == pages.size() - 1
	hint_label.text = "ENTER: start!      ESC: level select" if last else "ENTER: next  (%d/%d)" % [page + 1, pages.size()]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		get_tree().change_scene_to_file("res://level_select.tscn")
		return
	var key := event as InputEventKey
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var enter: bool = key != null and key.pressed and not key.echo and key.keycode in [KEY_ENTER, KEY_KP_ENTER]
	if not (enter or click):
		return
	get_viewport().set_input_as_handled()
	if typing and typing.is_running():
		typing.kill()
		text_label.visible_ratio = 1.0
	elif page < pages.size() - 1:
		page += 1
		_show_page()
	else:
		_close()

func _close() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()
	
