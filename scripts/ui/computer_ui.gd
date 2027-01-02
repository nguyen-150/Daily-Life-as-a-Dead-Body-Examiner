class_name ComputerUi
extends CanvasLayer
## The office computer: old hospital records software. Pages: case file, findings, medical
## verification, family request, close case and messages.

signal opened
signal closed

const PAGE_NAMES := ["CASE FILE", "FINDINGS", "VERIFICATION", "FAMILY REQUEST", "CLOSE CASE", "MESSAGES"]

var _manager: CaseManager
var _root: Control
var _content: VBoxContainer
var _nav: Array[Button] = []
var _status_bar: Label
var _title_status: Label
var _feedback: Label
var _beep: AudioStreamPlayer
var _page: int = 0
var _selected_finding: int = CaseTypes.Finding.NONE
var _feedback_text: String = "Ready."


func setup(manager: CaseManager) -> void:
	_manager = manager
	layer = 15
	visible = false
	_beep = AudioStreamPlayer.new()
	_beep.stream = ProceduralAudio.get_stream(&"computer_beep")
	_beep.volume_db = -12.0
	add_child(_beep)

	_root = Control.new()
	_root.theme = UiKit.make_theme(false)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.75)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var window := PanelContainer.new()
	center.add_child(window)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	window.add_child(column)

	var title_bar := PanelContainer.new()
	var title_style := StyleBoxFlat.new()
	title_style.bg_color = UiKit.NAVY
	title_style.set_content_margin_all(6)
	title_bar.add_theme_stylebox_override("panel", title_style)
	var title_row := HBoxContainer.new()
	var title := UiKit.label("MORTUARY RECORDS SYSTEM  v3.1  -  Basement Unit B1  -  Operator: NIGHT ATTENDANT", 15, Color.WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	_title_status = UiKit.label("", 15, Color(0.85, 0.95, 0.85))
	title_row.add_child(_title_status)
	title_bar.add_child(title_row)
	column.add_child(title_bar)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	column.add_child(body)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size = Vector2(190.0, 0.0)
	nav.add_theme_constant_override("separation", 6)
	body.add_child(nav)
	for i in PAGE_NAMES.size():
		var button := UiKit.button(PAGE_NAMES[i], _show_page.bind(i))
		nav.add_child(button)
		_nav.append(button)
	nav.add_child(Control.new())
	nav.add_child(UiKit.button("LOG OUT  [Esc]", close))

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(740.0, 520.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 8)
	scroll.add_child(_content)

	_feedback = UiKit.label("", 15, UiKit.NAVY, 930.0)
	column.add_child(_feedback)
	manager.state_changed.connect(_on_state_changed)


func is_open() -> bool:
	return visible


func open() -> void:
	if visible or not UiFocus.acquire(self):
		return
	visible = true
	_page = 5 if _manager.unread_count() > 0 else _page
	_feedback_text = "Ready."
	_rebuild()
	opened.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	UiFocus.release(self)
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pause"):
		close()
		get_viewport().set_input_as_handled()


func _on_state_changed() -> void:
	if visible:
		_rebuild()


func _show_page(index: int) -> void:
	_page = index
	_feedback_text = "Ready."
	_rebuild()


## Runs a manager action and shows its result line.
func _act(result: Dictionary) -> void:
	_feedback_text = String(result["message"])
	_beep.play()
	_rebuild()


func _rebuild() -> void:
	UiKit.clear(_content)
	for i in _nav.size():
		var text: String = PAGE_NAMES[i]
		if i == 5 and _manager.unread_count() > 0:
			text += " (%d)" % _manager.unread_count()
		_nav[i].text = ("> " if i == _page else "  ") + text
	if _manager.current != null:
		_title_status.text = "%s  %s" % [_manager.current.case_id, CaseTypes.status_text(_manager.status).to_upper()]
	else:
		_title_status.text = "NO ACTIVE CASE"
	match _page:
		0:
			_page_case_file()
		1:
			_page_findings()
		2:
			_page_verification()
		3:
			_page_family()
		4:
			_page_close()
		5:
			_page_messages()
	_feedback.text = "SYSTEM: " + _feedback_text


func _no_case() -> void:
	_content.add_child(UiKit.label("No case is currently assigned. Awaiting transport.", 17))


func _checklist_line(done: bool, text: String) -> Label:
	return UiKit.label(("[X] " if done else "[  ] ") + text, 16, UiKit.INK, 700.0)


# --- Pages ---------------------------------------------------------------------------

func _page_case_file() -> void:
	var data := _manager.current
	if data == null:
		_no_case()
		return
	var view := CaseFileView.new()
	view.setup(_manager, false)
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	view.refresh()
	_content.add_child(UiKit.section("ADMINISTRATIVE RECORDS"))
	for record in data.admin_records:
		_content.add_child(UiKit.label(String(record["title"]), 15, UiKit.NAVY))
		_content.add_child(UiKit.label(String(record["text"]), 15, UiKit.INK, 700.0))


func _page_findings() -> void:
	var data := _manager.current
	if data == null:
		_no_case()
		return
	_content.add_child(UiKit.section("INSPECTION CHECKLIST"))
	for task in data.tasks:
		if not task.get("checklist", false):
			continue
		var done := _manager.is_done(task["id"])
		_content.add_child(_checklist_line(done, String(task["label"])))
		var note := _manager.observation(task["id"])
		if note != "":
			_content.add_child(UiKit.label("      " + note, 14, UiKit.MUTED, 700.0))
	_content.add_child(UiKit.section("RECORD FINDINGS"))
	if _manager.is_done(&"record_findings"):
		_content.add_child(UiKit.label("Findings recorded: %s. Entry accepted." % CaseTypes.finding_text(_manager.findings), 17, Color(0.1, 0.4, 0.15)))
		return
	if not _manager.is_available(&"record_findings"):
		_content.add_child(UiKit.label("Inspection is incomplete. Examine the body in the examination room first.", 16, UiKit.MUTED, 700.0))
		return
	var group := ButtonGroup.new()
	var results := [CaseTypes.Finding.ROUTINE, CaseTypes.Finding.DOCUMENTATION_DISCREPANCY,
			CaseTypes.Finding.IDENTITY_MISMATCH, CaseTypes.Finding.REQUIRES_VERIFICATION,
			CaseTypes.Finding.EMERGENCY_ASSISTANCE]
	for finding in results:
		var option := Button.new()
		option.text = CaseTypes.finding_text(finding)
		option.toggle_mode = true
		option.button_group = group
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.button_pressed = (finding == _selected_finding)
		option.pressed.connect(func() -> void: _selected_finding = finding)
		_content.add_child(option)
	_content.add_child(UiKit.button("SUBMIT FINDINGS", func() -> void: _act(_manager.submit_findings(_selected_finding))))


func _page_verification() -> void:
	var data := _manager.current
	if data == null:
		_no_case()
		return
	_content.add_child(UiKit.section("MEDICAL VERIFICATION"))
	if not _manager.is_done(&"record_findings"):
		_content.add_child(UiKit.label("Record the inspection findings first.", 16, UiKit.MUTED, 700.0))
		return
	_content.add_child(UiKit.label(data.verification_record, 15, UiKit.INK, 700.0))
	if _manager.is_done(&"review_verification"):
		_content.add_child(_checklist_line(true, "Record acknowledged."))
	else:
		_content.add_child(UiKit.button("ACKNOWLEDGE RECORD", func() -> void: _act(_manager.acknowledge_verification())))


func _page_family() -> void:
	var data := _manager.current
	if data == null:
		_no_case()
		return
	_content.add_child(UiKit.section("FAMILY REQUEST"))
	var called := _manager.is_done(&"call_family")
	_content.add_child(UiKit.form([
		["Family Contact", data.family_contact],
		["Requested Disposition", CaseTypes.disposition_text(data.disposition)],
		["Details", data.disposition_detail],
		["Special Instructions", data.special_instructions],
		["Telephone Confirmation", "CONFIRMED" if called else "NOT YET MADE"],
	], 480.0))
	if _manager.is_done(&"approve_request"):
		_content.add_child(_checklist_line(true, "Request approved."))
	elif _manager.is_available(&"approve_request"):
		_content.add_child(UiKit.button("APPROVE REQUEST", func() -> void: _act(_manager.approve_request())))
	else:
		_content.add_child(UiKit.label("Call the family contact on the desk telephone to confirm the request. Review the medical verification record first.", 16, UiKit.MUTED, 700.0))


func _page_close() -> void:
	var data := _manager.current
	if data == null:
		_no_case()
		return
	_content.add_child(UiKit.section("CLOSE CASE"))
	if _manager.is_done(&"complete_case"):
		_content.add_child(UiKit.label("Case %s is completed." % data.case_id, 17, Color(0.1, 0.4, 0.15)))
		var storage := "Storage: drawer %s." % data.storage_drawer_id if _manager.is_done(&"request_storage") \
				else "Storage: waiting for the manager's assignment (use the radio)."
		_content.add_child(UiKit.label(storage, 16, UiKit.INK, 700.0))
		return
	var remaining := _manager.remaining_tasks_before(&"complete_case")
	if remaining.is_empty():
		_content.add_child(UiKit.label("All required steps are complete.", 16, UiKit.INK, 700.0))
	else:
		_content.add_child(UiKit.label("Steps still open:", 16, UiKit.INK))
		for task in remaining:
			_content.add_child(_checklist_line(false, String(task["label"])))
	_content.add_child(UiKit.button("COMPLETE CASE", func() -> void: _act(_manager.complete_case()), _manager.can_complete_case()))


func _page_messages() -> void:
	_content.add_child(UiKit.section("MESSAGES"))
	if _manager.messages.is_empty():
		_content.add_child(UiKit.label("No messages.", 16))
	for i in range(_manager.messages.size() - 1, -1, -1):
		var message: Dictionary = _manager.messages[i]
		var prefix := "NEW  " if not message["read"] else "     "
		_content.add_child(UiKit.label(prefix + String(message["text"]), 15, UiKit.INK, 700.0))
	_content.add_child(UiKit.section("PREVIOUS CASES"))
	if _manager.archive.is_empty():
		_content.add_child(UiKit.label("None yet.", 15, UiKit.MUTED))
	for entry in _manager.archive:
		_content.add_child(UiKit.label("%s  %s  -  %s  -  drawer %s  -  %s" % [entry["case_id"], entry["name"],
				CaseTypes.status_text(entry["status"]), entry["drawer"], entry["disposition"]], 15, UiKit.INK, 700.0))
	if _manager.unread_count() > 0:
		_manager.mark_messages_read.call_deferred()
