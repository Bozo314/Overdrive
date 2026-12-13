extends Control

const MAIN_MENU := "res://main_menu.tscn"
const NARRATION_COLOR := Color("FF4A4A")

@export var player_name := "Player"
@export var left_speaker := "Player"
@export var right_speaker := "Jenna"
@export var left_faces: Dictionary[String, Texture2D] = {}
@export var right_faces: Dictionary[String, Texture2D] = {}
@export var name_colors: Dictionary[String, Color] = {}
@export var sounds: Dictionary[String, AudioStream] = {}
@export var room_texture: Texture2D
@export_multiline var script_text := ""
@export var characters_per_second := 45.0

@onready var background: TextureRect = $Background
@onready var black: ColorRect = $Black
@onready var left_char: TextureRect = $LeftCharacter
@onready var right_char: TextureRect = $RightCharacter
@onready var box: Control = $DialogueBox
@onready var name_label: Label = $DialogueBox/Name
@onready var text_label: Label = $DialogueBox/Text
@onready var hint_label: Label = $DialogueBox/Hint
@onready var sfx: AudioStreamPlayer = $Sfx

var lines: PackedStringArray
var index := -1
var typing: Tween
var waiting: SceneTreeTimer
var on_screen := {"L": false, "R": false}
var left_home: float
var right_home: float
var leaving := false


func _ready() -> void:
	Jukebox.play_track("menu")
	if room_texture:
		background.texture = room_texture
	left_home = left_char.position.x
	right_home = right_char.position.x
	left_char.position.x = -left_char.size.x - 20
	right_char.position.x = get_viewport_rect().size.x + 20
	black.modulate.a = 1.0
	box.hide()

	UIStyle.style_label(name_label, 34, UIStyle.CYAN, true)
	UIStyle.style_label(text_label, 30, Color.WHITE)
	UIStyle.style_label(hint_label, 18, Color("BBBBBB"))

	for raw in script_text.split("\n", false):
		var line := raw.strip_edges()
		if not line.is_empty():
			lines.append(line)
	_next()

func _unhandled_input(event: InputEvent) -> void:
	if leaving:
		return
	if event.is_action_pressed("ui_cancel"):
		_finish()
	elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if waiting:
			return
		if typing and typing.is_running():
			typing.kill()
			text_label.visible_ratio = 1.0
		else:
			_next()
	else:
		return
	get_viewport().set_input_as_handled()

func _next() -> void:
	while true:
		index += 1
		if index >= lines.size():
			_finish()
			return
		var line: String = lines[index]
		if line.begins_with("@"):
			if _run_command(line.substr(1).strip_edges()):
				return
		else:
			_show_line(line)
			return

func _run_command(command: String) -> bool:
	var parts := command.split(" ", false)
	match parts[0]:
		"black":
			_slide_out("L")
			_slide_out("R")
			create_tween().tween_property(black, "modulate:a", 1.0, 0.5)
		"room":
			create_tween().tween_property(black, "modulate:a", 0.0, 0.6)
		"sound":
			if parts.size() > 1 and sounds.has(parts[1]):
				sfx.stream = sounds[parts[1]]
				sfx.play()
		"wait":
			box.hide()
			waiting = get_tree().create_timer(float(parts[1]) if parts.size() > 1 else 1.0)
			waiting.timeout.connect(func():
				waiting = null
				_next())
			return true
	return false

func _show_line(line: String) -> void:
	box.show()
	var speaker := ""
	var face := ""
	var text := line
	var narration := line.begins_with(">")
	if narration:
		text = line.substr(1).strip_edges()
	else:
		var colon := line.find(":")
		if colon > 0:
			speaker = line.substr(0, colon).strip_edges()
			text = line.substr(colon + 1).strip_edges()
			var bracket := speaker.find("[")
			if bracket > 0 and speaker.ends_with("]"):
				face = speaker.substr(bracket + 1, speaker.length() - bracket - 2).strip_edges()
				speaker = speaker.substr(0, bracket).strip_edges()
	text = text.replace("{player}", player_name)
	var side := ""
	if speaker == left_speaker:
		side = "L"
	elif speaker == right_speaker:
		side = "R"
	if side != "" and face != "":
		var node := left_char if side == "L" else right_char
		var faces := left_faces if side == "L" else right_faces
		if faces.has(face):
			node.texture = faces[face]
		_slide_in(side)
	for e in ["L", "R"]:
		var node := left_char if e == "L" else right_char
		node.modulate = Color.WHITE if e == side else Color(0.55, 0.55, 0.6)
	if side != "" and on_screen[side]:
		UIStyle.pump(left_char if side == "L" else right_char)
	var shown_name := player_name if speaker == left_speaker else speaker
	name_label.text = "" if narration else shown_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if side == "R" else HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", name_colors.get(speaker, UIStyle.CYAN))
	text_label.add_theme_color_override("font_color", NARRATION_COLOR if narration else Color.WHITE)
	text_label.text = text
	text_label.visible_ratio = 0.0
	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, maxf(0.2, text.length() / characters_per_second))
	hint_label.text = "Enter: next   Esc: skip" if index < lines.size() - 1 else "Enter: start"

func _slide_in(side: String) -> void:
	if on_screen[side]:
		return
	on_screen[side] = true
	var node := left_char if side == "L" else right_char
	var target := left_home if side == "L" else right_home
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position:x", target, 0.45)

func _slide_out(side: String) -> void:
	if not on_screen[side]:
		return
	on_screen[side] = false
	var node := left_char if side == "L" else right_char
	var target := -node.size.x - 20 if side == "L" else get_viewport_rect().size.x + 20
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(node, "position:x", target, 0.35)

func _finish() -> void:
	if leaving:
		return
	leaving = true
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.BLACK, 0.4)
	tween.tween_callback(func(): get_tree().change_scene_to_file(MAIN_MENU))
	
