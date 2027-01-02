class_name CaseFileView
extends VBoxContainer
## The case file form. Used on paper (with identity check buttons) and read-only on the computer.
## Call refresh() whenever the case state changes.

var manager: CaseManager
var identity_actions: bool = false

var _feedback: String = ""


func setup(p_manager: CaseManager, with_identity_actions: bool) -> void:
	manager = p_manager
	identity_actions = with_identity_actions
	add_theme_constant_override("separation", 8)


func refresh() -> void:
	UiKit.clear(self)
	var data := manager.current
	if data == null:
		add_child(UiKit.label("No case is assigned."))
		return
	add_child(UiKit.label("ST. ALDRIC GENERAL HOSPITAL", 20, UiKit.NAVY))
	add_child(UiKit.label("Mortuary Unit B1 - Body Reception Case File"))

	add_child(UiKit.section("CASE INFORMATION"))
	add_child(UiKit.form([
		["Case Number", data.case_id],
		["Full Name", data.full_name],
		["Age", str(data.age)],
		["Date of Birth", data.date_of_birth],
		["Recorded Time of Death", data.time_of_death],
		["Receiving Hospital", data.receiving_hospital],
		["Transport Information", data.transport_info],
		["Family Contact", data.family_contact],
	]))

	add_child(UiKit.section("DISPOSITION REQUEST"))
	add_child(UiKit.form([
		["Requested Disposition", CaseTypes.disposition_text(data.disposition)],
		["Details", data.disposition_detail],
		["Special Instructions", data.special_instructions],
	]))

	add_child(UiKit.section("INSPECTION STATUS"))
	var identity_text := "Pending"
	if manager.is_done(&"compare_identity"):
		identity_text = "Recorded - " + manager.observation(&"compare_identity")
	add_child(UiKit.form([
		["Status", CaseTypes.status_text(manager.status).to_upper(), CaseTypes.status_color(manager.status)],
		["Identification Check", identity_text],
	]))

	if identity_actions:
		_add_identity_check()


func _add_identity_check() -> void:
	add_child(UiKit.section("IDENTIFICATION CHECK (ATTENDANT)"))
	var wristband := manager.observation(&"check_wristband")
	var tag := manager.observation(&"check_body_tag")
	add_child(UiKit.form([
		["Wristband", wristband if wristband != "" else "Not yet checked"],
		["Body Tag", tag if tag != "" else "Not yet checked"],
	]))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	var can_record := manager.is_available(&"compare_identity")
	buttons.add_child(UiKit.button("Identity MATCHES the file", _submit.bind(true), can_record))
	buttons.add_child(UiKit.button("Identity DOES NOT match", _submit.bind(false), can_record))
	add_child(buttons)
	if not manager.is_done(&"compare_identity") and not can_record:
		add_child(UiKit.label("Check both the wristband and the body tag first.", 15, UiKit.MUTED, 600.0))
	if _feedback != "":
		add_child(UiKit.label(_feedback, 15, UiKit.NAVY, 600.0))


func _submit(matches: bool) -> void:
	var result := manager.submit_identity(matches)
	_feedback = String(result["message"])
	refresh()
