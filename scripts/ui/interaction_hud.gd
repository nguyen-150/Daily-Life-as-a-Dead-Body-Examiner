class_name InteractionHud
extends CanvasLayer
## Crosshair, interaction prompt ("[E] Open door") and a fading message line.

const KEY_HINT := "E"
const CROSSHAIR_IDLE := Color(1.0, 1.0, 1.0, 0.55)
const CROSSHAIR_FOCUS := Color(0.55, 1.0, 0.8, 1.0)

var _crosshair: ColorRect
var _prompt_label: Label
var _message_label: Label
var _message_tween: Tween


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_crosshair = ColorRect.new()
	_crosshair.custom_minimum_size = Vector2(4, 4)
	_crosshair.color = CROSSHAIR_IDLE
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_crosshair)

	_prompt_label = _make_label(22)
	_prompt_label.anchor_left = 0.5
	_prompt_label.anchor_right = 0.5
	_prompt_label.anchor_top = 0.5
	_prompt_label.anchor_bottom = 0.5
	_prompt_label.offset_left = -250.0
	_prompt_label.offset_right = 250.0
	_prompt_label.offset_top = 26.0
	_prompt_label.offset_bottom = 60.0
	_prompt_label.visible = false
	root.add_child(_prompt_label)

	_message_label = _make_label(20)
	_message_label.anchor_left = 0.1
	_message_label.anchor_right = 0.9
	_message_label.anchor_top = 1.0
	_message_label.anchor_bottom = 1.0
	_message_label.offset_left = 0.0
	_message_label.offset_right = 0.0
	_message_label.offset_top = -150.0
	_message_label.offset_bottom = -70.0
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message_label.modulate.a = 0.0
	root.add_child(_message_label)


func on_focus_changed(target: Interactable) -> void:
	if target == null or not is_instance_valid(target):
		_prompt_label.visible = false
		_crosshair.color = CROSSHAIR_IDLE
		return
	_prompt_label.text = "[%s]  %s" % [KEY_HINT, target.get_prompt_text()]
	_prompt_label.visible = true
	_crosshair.color = CROSSHAIR_FOCUS


func show_message(text: String, duration: float = -1.0) -> void:
	if text.is_empty():
		return
	if duration < 0.0:
		duration = 2.5 + text.length() * 0.04
	_message_label.text = text
	_message_label.modulate.a = 1.0
	if _message_tween != null:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(duration)
	_message_tween.tween_property(_message_label, "modulate:a", 0.0, 0.6)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.96, 0.95))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 6)
	return label
