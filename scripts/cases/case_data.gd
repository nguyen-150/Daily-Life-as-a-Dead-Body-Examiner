class_name CaseData
extends RefCounted
## Everything that defines one body case. The framework (CaseManager, UI, CaseWorld) only reads this
## object, so a new case is a new configuration in CaseLibrary, not new systems.

var case_id: String = ""
var full_name: String = ""
var age: int = 0
var date_of_birth: String = ""
var time_of_death: String = ""
var receiving_hospital: String = ""
var transport_info: String = ""
var family_contact: String = ""
var disposition: int = CaseTypes.Disposition.FAMILY_HANDOVER
var disposition_detail: String = ""
var special_instructions: String = ""

## Whether the wristband, body tag and case file really agree (the correct answer to the identity check).
var identity_matches: bool = true
## The finding the inspection evidence supports (the only finding the computer accepts).
var expected_finding: int = CaseTypes.Finding.ROUTINE
var storage_drawer_id: String = ""

## Fictional hospital record of the medical verification. Attendants only review it.
var verification_record: String = ""
## Telephone call with the family contact: Array of {speaker, text}.
var family_call: Array = []
## Administrative records shown on the computer: Array of {title, text}.
var admin_records: Array = []
## Inspectable parts of the body: Array of {id, task, part, display_name, prompt, needs_uncover, text}.
var inspection_points: Array = []
## Ordered task list: Array of {id, label, hint, after, [checklist], [status], [closes_case]}.
var tasks: Array = []
## Manager dialogue by event key. See CaseEventLogic.
var radio_lines: Dictionary = {}
var logic: CaseEventLogic = CaseEventLogic.new()


func get_task(id: StringName) -> Dictionary:
	for task in tasks:
		if task["id"] == id:
			return task
	return {}


func get_point(point_id: String) -> Dictionary:
	for point in inspection_points:
		if point["id"] == point_id:
			return point
	return {}


func disposition_summary() -> String:
	var text := CaseTypes.disposition_text(disposition)
	if disposition_detail != "":
		text += " - " + disposition_detail
	return text
