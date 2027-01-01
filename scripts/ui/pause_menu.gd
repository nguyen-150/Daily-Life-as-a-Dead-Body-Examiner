class_name PauseMenu
extends CanvasLayer
## Pause menu: Resume, mouse sensitivity slider, Quit. Toggled with the "pause" action.

var is_open: bool = false

var _root: Control
var _resume_button: Button
var _sensitivity_slider: HSlider
var _sensitivity_label: Label


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if is_open:
			close_menu()
		else:
			open_menu()
		get_viewport().set_input_as_handled()


func open_menu() -> void:
	is_open = true
	_root.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_sensitivity_slider.set_value_no_signal(GameSettings.mouse_sensitivity)
	_update_sensitivity_label()
	_resume_button.grab_focus()


func close_menu() -> void:
	is_open = false
	_root.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameSettings.save_settings()


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "Root"
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 26)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	box.add_child(title)

	_resume_button = Button.new()
	_resume_button.text = "Resume"
	_resume_button.pressed.connect(close_menu)
	box.add_child(_resume_button)

	_sensitivity_label = Label.new()
	box.add_child(_sensitivity_label)

	_sensitivity_slider = HSlider.new()
	_sensitivity_slider.min_value = GameSettings.MIN_SENSITIVITY
	_sensitivity_slider.max_value = GameSettings.MAX_SENSITIVITY
	_sensitivity_slider.step = 0.05
	_sensitivity_slider.value = GameSettings.mouse_sensitivity
	_sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	box.add_child(_sensitivity_slider)

	var controls := Label.new()
	controls.text = "Controls\nW A S D  -  Move\nMouse  -  Look\nE or Left Click  -  Interact\nEsc  -  Pause"
	controls.add_theme_color_override("font_color", Color(0.75, 0.8, 0.8))
	box.add_child(controls)

	var quit_button := Button.new()
	quit_button.text = "Quit Game"
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(quit_button)


func _on_sensitivity_changed(value: float) -> void:
	GameSettings.set_mouse_sensitivity(value)
	_update_sensitivity_label()


func _update_sensitivity_label() -> void:
	_sensitivity_label.text = "Mouse sensitivity: %.2fx" % GameSettings.mouse_sensitivity
