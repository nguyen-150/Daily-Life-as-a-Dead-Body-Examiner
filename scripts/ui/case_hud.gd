class_name CaseHud
extends CanvasLayer
## Always-on case information: current objective, case status, radio and phone subtitles,
## and short computer notifications. Sits below the interaction HUD (layer 10).

var _case_label: Label
var _objective_label: Label
var _subtitle_label: Label
var _toast_label: Label
var _toast_tween: Tween
var _manager: CaseManager


func _ready() -> void:
	layer = 9
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.45)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(20.0, 20.0)
	root.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	_case_label = _make_label(14, Color(0.7, 0.8, 0.78))
	box.add_child(_case_label)
	_objective_label = _make_label(18, Color(0.95, 0.97, 0.95))
	_objective_label.custom_minimum_size = Vector2(380.0, 0.0)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_objective_label)

	_subtitle_label = _make_label(21, Color(0.95, 0.97, 0.95))
	_subtitle_label.anchor_left = 0.1
	_subtitle_label.anchor_right = 0.9
	_subtitle_label.anchor_top = 1.0
	_subtitle_label.anchor_bottom = 1.0
	_subtitle_label.offset_top = -250.0
	_subtitle_label.offset_bottom = -170.0
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.visible = false
	root.add_child(_subtitle_label)

	_toast_label = _make_label(18, Color(0.6, 1.0, 0.7))
	_toast_label.anchor_left = 1.0
	_toast_label.anchor_right = 1.0
	_toast_label.offset_left = -520.0
	_toast_label.offset_right = -20.0
	_toast_label.offset_top = 20.0
	_toast_label.offset_bottom = 90.0
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.modulate.a = 0.0
	root.add_child(_toast_label)


func bind(manager: CaseManager, radio: RadioSystem) -> void:
	_manager = manager
	manager.state_changed.connect(_refresh)
	manager.message_posted.connect(_on_message)
	radio.line_started.connect(_on_line_started)
	radio.line_ended.connect(_on_line_ended)
	_refresh()


func _refresh() -> void:
	if _manager.current == null:
		_case_label.text = "NIGHT SHIFT"
	else:
		var status_name := CaseTypes.status_text(_manager.status).to_upper()
		_case_label.text = "%s  |  %s" % [_manager.current.case_id, status_name]
		_case_label.add_theme_color_override("font_color", CaseTypes.status_color(_manager.status).lightened(0.55))
	_objective_label.text = "Objective: " + _manager.objective_text()


func _on_line_started(speaker: String, text: String) -> void:
	_subtitle_label.text = "%s: %s" % [speaker, text] if speaker != "" else text
	_subtitle_label.visible = true


func _on_line_ended() -> void:
	_subtitle_label.visible = false


func _on_message(text: String) -> void:
	_toast_label.text = "COMPUTER: " + text
	_toast_label.modulate.a = 1.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(4.0)
	_toast_tween.tween_property(_toast_label, "modulate:a", 0.0, 0.8)


func _make_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 5)
	return label
