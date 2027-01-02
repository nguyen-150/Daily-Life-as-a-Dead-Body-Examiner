class_name CaseLibrary
extends RefCounted
## All case configurations in shift order. Only Case 01 exists so far.

const SHIFT_INTRO := [
	"Hello? Can you hear me?",
	"Good. I'm Martin, the night manager.",
	"Since this is your first shift, I'll go over a few things.",
	"Your job is simple. Receive the bodies, check their documentation, verify their identification, and process the family's requests.",
	"Don't skip the inspection. Paperwork can be wrong. Transport staff can make mistakes.",
	"If something doesn't match, stop the process and contact me.",
	"We have six cases scheduled for tonight. Your first one should arrive shortly.",
	"One more thing. There's an old handgun on your desk. Don't worry about it. It's been there longer than either of us.",
	"Leave it where it is.",
	"All right. Good luck with your first shift.",
]


static func get_case(index: int) -> CaseData:
	match index:
		0:
			return _case_01()
	return null


static func has_case(index: int) -> bool:
	return get_case(index) != null


static func _task(id: StringName, label: String, hint: String, after: Array, extra: Dictionary = {}) -> Dictionary:
	var task := {"id": id, "label": label, "hint": hint, "after": after}
	task.merge(extra)
	return task


# --- Case 01: a completely ordinary body -------------------------------------

static func _case_01() -> CaseData:
	var data := CaseData.new()
	data.case_id = "MR-0001"
	data.full_name = "Sample Patient A"
	data.age = 64
	data.date_of_birth = "14 March 1962"
	data.time_of_death = "03 Nov 2026, 22:41"
	data.receiving_hospital = "St. Aldric General Hospital, Mortuary Unit B1"
	data.transport_info = "Hospital porter team T-2291. Left Ward 4 North at 23:20. Delivered to Unit B1 intake at 23:55."
	data.family_contact = "Margaret Hale (daughter), tel. 555-0142"
	data.disposition = CaseTypes.Disposition.FAMILY_HANDOVER
	data.disposition_detail = "Collection tomorrow morning at 09:00 by Harlow & Finch Funeral Directors."
	data.special_instructions = "None. Release the personal effects bag with the body."
	data.identity_matches = true
	data.expected_finding = CaseTypes.Finding.ROUTINE
	data.storage_drawer_id = "A-06"

	data.verification_record = "MEDICAL VERIFICATION RECORD\n" \
		+ "Case: MR-0001      Patient: Sample Patient A\n" \
		+ "Recorded by: Dr. H. Okafor, Ward 4 North\n" \
		+ "Time recorded: 03 Nov 2026, 22:41\n" \
		+ "Certificate reference: MV-48812\n" \
		+ "Status: CONFIRMED BY QUALIFIED MEDICAL STAFF\n\n" \
		+ "Note: Medical verification is carried out by authorized hospital doctors only.\n" \
		+ "Mortuary attendants check that the record exists and that the reference matches the case file."

	data.family_call = [
		{"speaker": "MARGARET HALE", "text": "Hello? This is Margaret Hale."},
		{"speaker": "YOU", "text": "Good evening, Ms. Hale. This is the night attendant at St. Aldric's mortuary. I'm calling to confirm the collection arrangements for your father."},
		{"speaker": "MARGARET HALE", "text": "Yes. Thank you for calling. The funeral directors will collect him at nine tomorrow morning. Is that still all right?"},
		{"speaker": "YOU", "text": "That's confirmed. Please bring photo identification and the signed release form."},
		{"speaker": "MARGARET HALE", "text": "We will. Thank you for looking after him."},
	]

	data.admin_records = [
		{"title": "TRANSPORT LOG T-2291", "text": "Collected from Ward 4 North at 23:20. Delivered to Unit B1 intake at 23:55. Wristband and body tag attached by ward staff."},
		{"title": "INTAKE NOTE", "text": "The receiving attendant compares the wristband and body tag with the case file, then signs the intake register before the body is moved."},
	]

	data.inspection_points = [
		{"id": "wristband", "task": &"check_wristband", "part": "wristband", "display_name": "Wristband",
			"prompt": "Check wristband", "needs_uncover": false,
			"text": "Wristband: SAMPLE PATIENT A / MR-0001 / DOB 14 MAR 1962."},
		{"id": "body_tag", "task": &"check_body_tag", "part": "toe_tag", "display_name": "Body tag",
			"prompt": "Check body tag", "needs_uncover": false,
			"text": "Body tag: MR-0001 / SAMPLE PATIENT A / AGE 64 / WARD 4 NORTH."},
		{"id": "face", "task": &"inspect_face", "part": "head", "display_name": "Face",
			"prompt": "Examine face", "needs_uncover": true,
			"text": "An older man with short grey hair. His expression is calm. You see no marks or injuries on his face."},
		{"id": "clothing", "task": &"inspect_clothing", "part": "torso", "display_name": "Clothing",
			"prompt": "Examine clothing", "needs_uncover": true,
			"text": "A standard hospital gown. No jewellery and no pockets. A sealed personal effects bag tagged MR-0001 is tucked beside him."},
		{"id": "general", "task": &"inspect_general", "part": "arms", "display_name": "Hands and arms",
			"prompt": "Examine general appearance", "needs_uncover": true,
			"text": "Clean, pale skin. The hands rest at his sides. Nothing conflicts with the case file and there is nothing to report."},
	]

	data.tasks.append(_task(&"take_case_file", "Take the case file from the intake desk.",
			"The case file is on the intake desk in reception. Pick it up and read it.", []))
	data.tasks.append(_task(&"check_wristband", "Check the wristband on the body.",
			"The body is on the trolley in the intake area. The wristband is on the wrist.", [], {"checklist": true}))
	data.tasks.append(_task(&"check_body_tag", "Check the body tag on the foot.",
			"The body tag is on the foot, at the end of the trolley.", [], {"checklist": true}))
	data.tasks.append(_task(&"compare_identity", "Compare the identification with the case file.",
			"Press Tab to open the case file. Compare the details, then record whether they match.",
			[&"take_case_file", &"check_wristband", &"check_body_tag"], {"checklist": true}))
	data.tasks.append(_task(&"sign_intake", "Sign the intake register.",
			"The intake register is on the intake desk, next to the case file.", [&"compare_identity"]))
	data.tasks.append(_task(&"wheel_to_exam", "Wheel the trolley to the examination room.",
			"Use the trolley. The hallway doors open for you.", [&"sign_intake"]))
	data.tasks.append(_task(&"move_to_table", "Move the body onto the examination table.",
			"Use the examination table while the trolley is beside it.", [&"wheel_to_exam"]))
	data.tasks.append(_task(&"inspect_face", "Examine the face.",
			"Look at the body's face on the examination table.", [&"move_to_table"], {"checklist": true}))
	data.tasks.append(_task(&"inspect_clothing", "Examine the clothing.",
			"Look at the body's clothing on the examination table.", [&"move_to_table"], {"checklist": true}))
	data.tasks.append(_task(&"inspect_general", "Examine the general appearance.",
			"Look at the body's hands and arms on the examination table.", [&"move_to_table"], {"checklist": true}))
	data.tasks.append(_task(&"record_findings", "Record your findings on the computer.",
			"Use the computer in the office and open the Findings page.",
			[&"inspect_face", &"inspect_clothing", &"inspect_general"]))
	data.tasks.append(_task(&"review_verification", "Review the medical verification record on the computer.",
			"Open the Verification page on the computer and acknowledge the record.", [&"record_findings"]))
	data.tasks.append(_task(&"call_family", "Call the family contact on the telephone.",
			"Use the telephone on the desk. The family contact is in the case file.", [&"review_verification"]))
	data.tasks.append(_task(&"approve_request", "Approve the family request on the computer.",
			"Open the Family Request page on the computer.", [&"call_family"]))
	data.tasks.append(_task(&"complete_case", "Complete the case on the computer.",
			"Open the Close Case page on the computer.", [&"approve_request"],
			{"status": CaseTypes.Status.COMPLETED}))
	data.tasks.append(_task(&"request_storage", "Radio the manager for the storage assignment.",
			"Use the two-way radio on the desk.", [&"complete_case"]))
	data.tasks.append(_task(&"load_body", "Move the body from the table back onto the trolley.",
			"Use the examination table while the trolley is beside it.", [&"request_storage"]))
	data.tasks.append(_task(&"wheel_to_storage", "Wheel the trolley to cold storage.",
			"Use the trolley. The hallway doors open for you.", [&"load_body"]))
	data.tasks.append(_task(&"store_body", "Open drawer %s and move the body into it." % data.storage_drawer_id,
			"Open the assigned drawer first, then use the trolley to move the body into it.",
			[&"wheel_to_storage"], {"closes_case": true}))

	data.radio_lines = {
		"arrival": [
			"Transport just dropped off your first case at intake. The case file should be on the desk there.",
			"Read it first. Then check the wristband and the body tag. The procedure is on the wall.",
		],
		"available:compare_identity": [
			"Now compare what you found with the file. Press Tab to open it. If everything agrees, record the match on the file.",
		],
		"available:sign_intake": ["Identity confirmed. Sign the intake register."],
		"available:wheel_to_exam": ["Good. Take the trolley through to the examination room."],
		"available:move_to_table": ["Use the examination table to move him over."],
		"available:inspect_face": ["Do a visual inspection. Face, clothing, general appearance. Take your time."],
		"available:record_findings": ["Inspection done. Go back to your desk and record your findings on the computer."],
		"available:review_verification": ["Next, open the medical verification record. The ward doctor signs that, not us. You only check it."],
		"available:call_family": ["Use the phone to confirm the collection with the family contact."],
		"available:approve_request": ["Good. Approve the family request on the computer."],
		"available:complete_case": ["Then close the case on the computer."],
		"available:request_storage": ["Call me on the radio when you're ready for the storage assignment."],
		"task:request_storage": [
			"Use drawer A-06. Bank A, middle row.",
			"Put him back on the trolley first. Open the drawer, then wheel him across.",
		],
		"task:store_body": [
			"That's the first one done. Well done.",
			"Close the drawer when you're ready. Take a moment. I'll call when the next case is ready.",
		],
	}
	return data
