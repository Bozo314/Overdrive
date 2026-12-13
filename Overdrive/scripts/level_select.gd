extends Control

const MAIN_MENU := "res://main_menu.tscn"
const BOSS_PATH := "res://levels/boss.tscn"

const THEMES := [
	{"name": "HIP-HOP", "verb": "crank it up", "color": Color("19C3E6"), "ids": ["hiphop_1", "hiphop_2"], "timed": true},
	{"name": "WALTZ", "verb": "crank it down", "color": Color("9FE870"), "ids": ["waltz_1", "waltz_2"], "timed": true},
	{"name": "COUNTRY", "verb": "crank it more", "color": Color("F4A261"), "ids": ["country_1", "country_2"], "timed": true},
	{"name": "EDM", "verb": "crank it around", "color": Color("C77DFF"), "ids": ["edm_1", "edm_2"], "timed": true},
	{"name": "ROCK", "verb": "crank it harder", "color": Color("FF4D4D"), "ids": ["rock_1", "rock_2"], "timed": false},
]

var first_button: Button

func _ready() -> void:
	Jukebox.play_track("menu")
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	add_child(margin)
	var page := VBoxContainer.new()
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_theme_constant_override("separation", 22)
	margin.add_child(page)
	var title := Label.new()
	title.text = "SELECT A LEVEL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIStyle.style_label(title, 72, UIStyle.CYAN, true)
	page.add_child(title)
	var total := Label.new()
	total.text = "TOTAL FANS: %d" % GameState.total_fans()
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIStyle.style_label(total, 28, Color("FFD23F"))
	page.add_child(total)
	var columns := HBoxContainer.new()
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.add_theme_constant_override("separation", 18)
	page.add_child(columns)
	var number := 1
	for theme in THEMES:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		col.custom_minimum_size.x = 220
		columns.add_child(col)
		var name_label := Label.new()
		name_label.text = theme.name
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UIStyle.style_label(name_label, 34, theme.color)
		col.add_child(name_label)
		var verb := Label.new()
		verb.text = theme.verb
		verb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UIStyle.style_label(verb, 20, Color("DDDDDD"))
		col.add_child(verb)
		for id in theme.ids:
			var e := Button.new()
			e.text = "LEVEL %d%s" % [number, _record_text(id, theme.timed)]
			e.custom_minimum_size = Vector2(220, 92)
			UIStyle.style_button(e, 26)
			e.pressed.connect(_play.bind(GameState.level_path(id)))
			col.add_child(e)
			if first_button == null:
				first_button = e
			number += 1
	var boss := Button.new()
	boss.custom_minimum_size = Vector2(560, 72)
	boss.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIStyle.style_button(boss, 30)
	boss.text = "LEVEL 11: OVERDRIVE  (coming soon)"
	boss.disabled = true
	page.add_child(boss)
	var back := Button.new()
	back.text = "BACK"
	back.custom_minimum_size = Vector2(200, 60)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIStyle.style_button(back, 28)
	back.pressed.connect(_back)
	page.add_child(back)
	first_button.grab_focus()

func _record_text(id: String, timed: bool) -> String:
	if not GameState.best_fans.has(id):
		return ""
	var line := "\n%d fans" % GameState.best_fans[id]
	var best: float = GameState.get_best_time(id)
	if timed and best >= 0.0:
		line += " | %s" % GameState.format_time(best)
	return line

func _play(path: String) -> void:
	GameState.rules_shown_for = ""
	get_tree().change_scene_to_file(path)

func _back() -> void:
	get_tree().change_scene_to_file(MAIN_MENU)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()
		
