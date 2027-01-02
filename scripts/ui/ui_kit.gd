class_name UiKit
extends RefCounted
## Old hospital software look (grey panels, navy title bars, monospaced text) and small widget helpers.

const INK := Color(0.07, 0.08, 0.07)
const MUTED := Color(0.32, 0.34, 0.3)
const NAVY := Color(0.1, 0.2, 0.36)
const SOFTWARE_BG := Color(0.74, 0.75, 0.7)
const PAPER_BG := Color(0.91, 0.89, 0.8)
const BUTTON_BG := Color(0.82, 0.83, 0.78)


static func make_theme(paper: bool) -> Theme:
	var theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono", "monospace"])
	theme.default_font = font
	theme.default_font_size = 16
	theme.set_color("font_color", "Label", INK)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		theme.set_color(color_name, "Button", INK)
	theme.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.46))
	theme.set_stylebox("normal", "Button", _box(BUTTON_BG, INK, 2, 8))
	theme.set_stylebox("hover", "Button", _box(Color(0.92, 0.93, 0.85), INK, 2, 8))
	theme.set_stylebox("pressed", "Button", _box(Color(0.6, 0.62, 0.55), INK, 2, 8))
	theme.set_stylebox("disabled", "Button", _box(Color(0.7, 0.7, 0.66), Color(0.5, 0.5, 0.46), 2, 8))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	var panel_color := PAPER_BG if paper else SOFTWARE_BG
	theme.set_stylebox("panel", "PanelContainer", _box(panel_color, INK, 3, 14))
	return theme


static func _box(background: Color, border: Color, border_width: int, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_content_margin_all(margin)
	return box


static func label(text: String, size: int = 16, color: Color = INK, min_width: float = 0.0) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	if min_width > 0.0:
		result.custom_minimum_size = Vector2(min_width, 0.0)
		result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result


## Section heading with an underline, e.g. "CASE INFORMATION".
static func section(text: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.add_child(label(text, 17, NAVY))
	box.add_child(HSeparator.new())
	return box


static func button(text: String, callback: Callable, enabled: bool = true) -> Button:
	var result := Button.new()
	result.text = text
	result.disabled = not enabled
	result.pressed.connect(callback)
	return result


## Two-column form rows: rows is an Array of [field name, value] pairs.
static func form(rows: Array, value_width: float = 420.0) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 4)
	for row in rows:
		grid.add_child(label(String(row[0]).to_upper(), 15, MUTED, 210.0))
		var value: Label = label(String(row[1]), 16, INK, value_width)
		if row.size() > 2:
			value.add_theme_color_override("font_color", row[2])
		grid.add_child(value)
	return grid


static func clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
