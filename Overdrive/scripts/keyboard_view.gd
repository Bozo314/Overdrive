class_name KeyboardView
extends VBoxContainer

@export var style_idle: StyleBox
@export var style_game: StyleBox
@export var style_pressed_game: StyleBox
@export var style_pressed_other: StyleBox
@export var text_dim: LabelSettings
@export var text_white: LabelSettings
@export var text_black: LabelSettings
@export var status_normal: LabelSettings
@export var status_done: LabelSettings

@onready var status_label: Label = $Status
@onready var total_label: Label = $Total

var keys: Array[Panel] = []

func _ready() -> void:
	for row in get_children():
		for e in row.get_children():
			if e is Panel and e.has_meta("code"):
				keys.append(e)
	KeyTracker.key_registered.connect(func(_code, _first): refresh())
	refresh()

func refresh() -> void:
	for e in keys:
		var code: Key = e.get_meta("code")
		var count: int = KeyTracker.times_pressed(code)
		var used: bool = code in KeyTracker.GAME_KEYS
		var label := e.get_node("Text") as Label
		if count > 0:
			e.add_theme_stylebox_override("panel", style_pressed_game if used else style_pressed_other)
			label.label_settings = text_black
		else:
			e.add_theme_stylebox_override("panel", style_game if used else style_idle)
			label.label_settings = text_white if used else text_dim
		e.tooltip_text = "Pressed %d times" % count
	var hit: int = KeyTracker.game_keys_hit()
	var needed: int = KeyTracker.GAME_KEYS.size()
	if KeyTracker.all_game_keys_hit():
		status_label.text = "ALL %d KEYS HIT!" % needed
		status_label.label_settings = status_done
	else:
		status_label.text = "KEYS HIT: %d / %d" % [hit, needed]
		status_label.label_settings = status_normal
	total_label.text = "Total key presses: %d" % KeyTracker.total_presses
	
