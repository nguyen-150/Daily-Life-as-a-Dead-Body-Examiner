class_name CaseFileOverlay
extends CanvasLayer
## The paper case file. Available with Tab once the player has picked it up from the intake desk.

signal opened
signal closed

var _manager: CaseManager
var _root: Control
var _view: CaseFileView


func setup(manager: CaseManager) -> void:
	_manager = manager
	layer = 15
	visible = false
	_root = Control.new()
	_root.theme = UiKit.make_theme(true)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760.0, 0.0)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	var header := HBoxContainer.new()
	var title := UiKit.label("CASE FILE", 22, UiKit.NAVY)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(UiKit.label("[Tab] or [Esc] to close   ", 14, UiKit.MUTED))
	header.add_child(UiKit.button("Close", close))
	column.add_child(header)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(720.0, 560.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_view = CaseFileView.new()
	_view.setup(manager, true)
	_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_view)
	manager.state_changed.connect(_on_state_changed)


func is_open() -> bool:
	return visible


func open() -> void:
	if visible or not UiFocus.acquire(self):
		return
	visible = true
	_view.refresh()
	opened.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	UiFocus.release(self)
	closed.emit()


func _on_state_changed() -> void:
	if visible:
		_view.refresh()


func _input(event: InputEvent) -> void:
	if _manager == null:
		return
	if visible:
		if event.is_action_pressed(&"case_file") or event.is_action_pressed(&"pause"):
			close()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"case_file") and _manager.is_done(&"take_case_file") and not UiFocus.is_active():
		open()
		get_viewport().set_input_as_handled()
