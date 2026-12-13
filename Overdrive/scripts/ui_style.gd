class_name UIStyle
extends RefCounted

const RED := Color("E00000")
const CYAN := Color("19F0F0")
const BUTTON_FONT := preload("res://fonts/PermanentMarker-Regular.ttf")
const TITLE_FONT := preload("res://fonts/SedgwickAveDisplay-Regular.ttf")

static func box(bg: Color, border: Color, border_width := 4) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = bg
	e.border_color = border
	e.set_border_width_all(border_width)
	e.set_content_margin_all(10)
	return e

static func style_button(e: Button, font_size := 30, invisible := false) -> void:
	e.add_theme_font_override("font", BUTTON_FONT)
	e.add_theme_font_size_override("font_size", font_size)
	e.add_theme_stylebox_override("focus", box(Color(0, 0, 0, 0), CYAN, 5))
	if invisible:
		var empty := StyleBoxEmpty.new()
		for state in ["normal", "hover", "pressed", "disabled"]:
			e.add_theme_stylebox_override(state, empty)
	else:
		e.add_theme_stylebox_override("normal", box(RED, Color.BLACK))
		e.add_theme_stylebox_override("hover", box(RED.lightened(0.2), Color.BLACK))
		e.add_theme_stylebox_override("pressed", box(RED.darkened(0.25), Color.BLACK))
		e.add_theme_stylebox_override("disabled", box(Color("555555"), Color.BLACK))
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			e.add_theme_color_override(color_name, Color.BLACK)
		e.add_theme_color_override("font_disabled_color", Color("2a2a2a"))
	e.mouse_entered.connect(e.grab_focus)
	e.focus_entered.connect(func(): pump(e))

static func style_label(e: Label, font_size: int, color: Color, title := false) -> void:
	e.add_theme_font_override("font", TITLE_FONT if title else BUTTON_FONT)
	e.add_theme_font_size_override("font_size", font_size)
	e.add_theme_color_override("font_color", color)
	e.add_theme_color_override("font_outline_color", Color.BLACK)
	e.add_theme_constant_override("outline_size", 10 if title else 6)

static func pump(e: Control) -> void:
	e.pivot_offset = e.size / 2.0
	e.scale = Vector2(1.08, 1.08)
	e.create_tween().tween_property(e, "scale", Vector2.ONE, 0.15)
	
