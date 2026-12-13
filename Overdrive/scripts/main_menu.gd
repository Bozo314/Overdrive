extends Control

const LEVEL_SELECT := "res://level_select.tscn"

@onready var play_button: BaseButton = $PlayButton
@onready var settings_button: BaseButton = $SettingsButton
@onready var credits_button: BaseButton = $CreditsButton
@onready var settings_panel: Control = $SettingsPanel
@onready var credits_panel: Control = $CreditsPanel
@onready var sound_slider: HSlider = $SettingsPanel/Center/Panel/Box/SoundRow/SoundSlider
@onready var fullscreen: CheckButton = $SettingsPanel/Center/Panel/Box/Fullscreen
@onready var credits_back: Button = $CreditsPanel/Center/Panel/Box/BackButton

var return_focus: Control

func _ready() -> void:
	Jukebox.play_track("menu")
	for e in [play_button, settings_button, credits_button] + get_tree().get_nodes_in_group("menu_button"):
		e.mouse_entered.connect(e.grab_focus)
		e.focus_entered.connect(UIStyle.pump.bind(e))
	sound_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(0)))
	fullscreen.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	play_button.grab_focus()

func _on_play() -> void:
	get_tree().change_scene_to_file(LEVEL_SELECT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (settings_panel.visible or credits_panel.visible):
		_close()
		get_viewport().set_input_as_handled()

func _open_settings() -> void:
	return_focus = settings_button
	settings_panel.show()
	sound_slider.grab_focus()

func _open_credits() -> void:
	return_focus = credits_button
	credits_panel.show()
	credits_back.grab_focus()

func _close() -> void:
	settings_panel.hide()
	credits_panel.hide()
	if return_focus:
		return_focus.grab_focus()

func _on_sound_changed(value: float) -> void:
	AudioServer.set_bus_mute(0, value <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value, 0.0001)))

func _on_fullscreen_toggled(on: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
		
