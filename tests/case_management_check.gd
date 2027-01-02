extends SceneTree
## Headless check for Milestone 3 (case management and Case 01).
## Run from the project folder:
##   godot --headless --path . -s res://tests/case_management_check.gd
## It plays Case 01 from arrival to storage through the real props, UI buttons, trolley and drawer,
## and checks the framework rules (gating, rejected entries, next-case unlock).
## It does NOT check how anything looks or sounds, or the real player and HUD.

var _failures: int = 0
var _morgue: MorgueEnvironment
var _manager: CaseManager
var _radio: RadioSystem
var _computer_ui: ComputerUi
var _overlay: CaseFileOverlay
var _world: CaseWorld
var _player: Node3D


func _initialize() -> void:
	_run()


func _expect(condition: bool, message: String) -> void:
	if condition:
		print("  ok    ", message)
	else:
		_failures += 1
		print("  FAIL  ", message)


func _find(name_: String) -> Node:
	return _morgue.find_child(name_, true, false)


func _all_text(node: Node, out: Array) -> void:
	if node is Label:
		out.append((node as Label).text)
	if node is Button:
		out.append((node as Button).text)
	for child in node.get_children():
		_all_text(child, out)


func _texts(node: Node) -> String:
	var out: Array = []
	_all_text(node, out)
	return "\n".join(out)


func _press(root: Node, part: String) -> bool:
	if root is Button and part in (root as Button).text and not (root as Button).disabled:
		(root as Button).pressed.emit()
		return true
	for child in root.get_children():
		if _press(child, part):
			return true
	return false


## Interacts like the player: the prop reacts and its feedback text is what the HUD would show.
func _use(node: Node) -> String:
	var target := node as Interactable
	target.interact(null)
	return target.get_feedback_text()


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _run() -> void:
	Engine.time_scale = 8.0
	CaseTrolley.speed_scale = 1.0
	InputBindings.register_all()
	_morgue = MorgueEnvironment.new()
	root.add_child(_morgue)
	_player = Node3D.new()
	root.add_child(_player)
	await process_frame
	_player.global_position = Vector3(-7.0, 0.05, 4.7)

	_manager = CaseManager.new()
	root.add_child(_manager)
	_radio = RadioSystem.new()
	_radio.speed_scale = 60.0
	root.add_child(_radio)
	_manager.radio = _radio
	_computer_ui = ComputerUi.new()
	root.add_child(_computer_ui)
	_computer_ui.setup(_manager)
	_overlay = CaseFileOverlay.new()
	root.add_child(_overlay)
	_overlay.setup(_manager)
	var hud := CaseHud.new()
	root.add_child(hud)
	hud.bind(_manager, _radio)
	_world = CaseWorld.new()
	root.add_child(_world)
	_world.setup(_manager, _morgue, _player, _radio, _computer_ui, _overlay)
	await process_frame

	_check_framework_graph()
	await _check_reception()
	await _check_full_case()
	await _check_next_case_unlock()

	print("RESULT: %s (%d failure(s))" % ["PASS" if _failures == 0 else "FAIL", _failures])
	quit(1 if _failures > 0 else 0)


# --- Framework only (no world): every task can be reached, in order -------------------

func _check_framework_graph() -> void:
	print("Framework task graph")
	var manager := CaseManager.new()
	root.add_child(manager)
	_expect(manager.start_case(0), "Case 01 starts")
	_expect(manager.status == CaseTypes.Status.PENDING, "new case is Pending")
	_expect(not manager.complete_task(&"store_body"), "a later task cannot be completed early")
	var steps := 0
	while not manager.is_closed and steps < 40:
		var task := manager.current_task()
		if task.is_empty():
			break
		manager.complete_task(task["id"])
		steps += 1
	_expect(manager.is_closed, "all %d tasks can be completed in order (no dead end)" % steps)
	_expect(manager.status == CaseTypes.Status.COMPLETED, "final status is Completed")
	_expect(manager.next_index == 1, "next case index is prepared")
	manager.queue_free()


# --- Reception -------------------------------------------------------------------------

func _check_reception() -> void:
	print("Reception")
	_expect(_manager.current == null, "no case before the shift")
	_manager.begin_shift(0.01)
	await _wait(0.3)
	# The player is 5.1 m from intake, so the body is delivered after the intro and the arrival delay.
	for i in 60:
		if _manager.current != null:
			break
		await _wait(0.5)
	_expect(_manager.current != null and _manager.current.case_id == "MR-0001", "Case MR-0001 arrived")
	_expect(_manager.status == CaseTypes.Status.PENDING, "status is Pending on arrival")
	var trolley := _find("CaseTrolley") as CaseTrolley
	_expect(trolley != null and trolley.body != null, "trolley with a body is at intake")
	_expect(_find("CaseFile") != null, "case file is on the intake desk")
	_expect(_manager.objective_text().begins_with("Take the case file"), "first objective: take the case file")
	var screen := _find("Computer").get_child(1) as Label3D
	_expect(screen != null and "Cases waiting: 1" in screen.text, "computer screen shows a waiting case")


# --- Whole workflow ---------------------------------------------------------------------

func _check_full_case() -> void:
	print("Workflow: blocked steps")
	var trolley := _find("CaseTrolley") as CaseTrolley
	var text := _use(_find("IntakeRegister"))
	_expect(text.begins_with("Not yet"), "register refuses to be signed before the identity check")
	text = _use(trolley)
	_expect(text.begins_with("Not yet") and trolley.place == CaseTrolley.Place.INTAKE, "trolley will not move before intake is signed")
	text = _use(_find("BodyFace"))
	_expect(not (_find("BodyFace") as Interactable).can_interact(), "face is not inspectable while the body is covered")
	_expect(not _manager.submit_findings(CaseTypes.Finding.ROUTINE)["ok"], "findings cannot be recorded yet")
	_expect(not _manager.complete_case()["ok"], "case cannot be completed yet")

	print("Workflow: documents and identification")
	_use(_find("CaseFile"))
	await process_frame
	await process_frame
	_expect(_manager.is_done(&"take_case_file"), "case file taken")
	_expect(_overlay.is_open(), "case file opens on pickup")
	var sheet := _texts(_overlay)
	for expected in ["MR-0001", "Sample Patient A", "64", "14 March 1962", "03 Nov 2026, 22:41", "St. Aldric General Hospital",
			"T-2291", "Margaret Hale", "Family Handover", "Release the personal effects bag", "CASE INFORMATION",
			"DISPOSITION REQUEST", "INSPECTION STATUS"]:
		_expect(expected in sheet, "case file shows: " + expected)
	_expect(_manager.status == CaseTypes.Status.UNDER_REVIEW, "status became Under Review")
	_press(_overlay, "MATCHES")
	_expect(not _manager.is_done(&"compare_identity"), "identity cannot be recorded before both tags are checked")
	_overlay.close()
	_expect(not UiFocus.is_active(), "closing the case file releases input focus")

	_expect("SAMPLE PATIENT A / MR-0001" in _use(_find("BodyWristband")), "wristband text shown")
	_expect(_manager.is_done(&"check_wristband"), "wristband checklist item ticked")
	_expect("AGE 64" in _use(_find("BodyBodyTag")), "body tag text shown")
	_overlay.open()
	_expect(_overlay.is_open(), "case file reopens (Tab)")
	_press(_overlay, "DOES NOT")
	_expect(not _manager.is_done(&"compare_identity") and _manager.rejected_entries == 1, "wrong identity verdict is rejected")
	_expect("agree on every detail" in _texts(_overlay), "rejection is explained on the file")
	_press(_overlay, "MATCHES")
	_expect(_manager.is_done(&"compare_identity"), "correct identity verdict accepted")
	_overlay.close()

	print("Workflow: intake and transport")
	_use(_find("IntakeRegister"))
	_expect(_manager.is_done(&"sign_intake"), "intake register signed")
	_use(trolley)
	_expect(trolley.place == CaseTrolley.Place.MOVING, "trolley starts moving")
	for i in 80:
		if trolley.place == CaseTrolley.Place.EXAM:
			break
		await _wait(0.5)
	_expect(trolley.place == CaseTrolley.Place.EXAM and _manager.is_done(&"wheel_to_exam"), "trolley reaches the examination room")
	_expect((_find("IntakeDoor") as DoorInteractable).is_open and (_find("ExamRoomDoor") as DoorInteractable).is_open, "route doors were opened")
	_expect(trolley.global_position.distance_to(CaseWorld.EXAM_DOCK) < 0.05, "trolley stops at the examination dock")

	print("Workflow: inspection")
	_use(_find("ExamTable"))
	await _wait(2.0)
	_expect(_manager.is_done(&"move_to_table") and trolley.body == null, "body moved onto the table")
	var body := _find("Body") as BodyActor
	_expect(not body.covered and body.global_position.distance_to(MorgueLayout.EXAM_TABLE_POSITION + Vector3(0, 0.925, 0)) < 0.05,
			"body lies uncovered on the examination table")
	_expect(not _manager.submit_findings(CaseTypes.Finding.ROUTINE)["ok"], "findings still blocked before the inspection")
	_use(_find("BodyFace"))
	_use(_find("BodyClothing"))
	_expect(not _manager.is_available(&"record_findings"), "findings need all three inspections")
	_use(_find("BodyGeneral"))
	_expect(_manager.is_available(&"record_findings"), "three inspections unlock the findings")

	print("Workflow: computer")
	_computer_ui.open()
	_expect(_computer_ui.is_open(), "computer opens")
	_press(_computer_ui, "FINDINGS")
	var findings_page := _texts(_computer_ui)
	_expect("[X] Examine the face." in findings_page and "calm" in findings_page, "checklist shows ticked items with observations")
	_press(_computer_ui, "SUBMIT FINDINGS")
	_expect(not _manager.is_done(&"record_findings"), "submitting without a selection does nothing")
	_press(_computer_ui, "Identity mismatch")
	_press(_computer_ui, "SUBMIT FINDINGS")
	_expect(not _manager.is_done(&"record_findings") and _manager.rejected_entries == 2, "unsupported finding is rejected")
	_press(_computer_ui, "Routine")
	_press(_computer_ui, "SUBMIT FINDINGS")
	_expect(_manager.is_done(&"record_findings") and _manager.findings == CaseTypes.Finding.ROUTINE, "routine finding recorded")
	_press(_computer_ui, "VERIFICATION")
	_expect("MV-48812" in _texts(_computer_ui), "verification record displays")
	_press(_computer_ui, "ACKNOWLEDGE")
	_expect(_manager.is_done(&"review_verification"), "verification acknowledged")
	_press(_computer_ui, "FAMILY")
	_expect(not _press(_computer_ui, "APPROVE REQUEST"), "request cannot be approved before the call")
	_computer_ui.close()

	print("Workflow: telephone")
	_use(_find("Telephone"))
	for i in 60:
		if _manager.is_done(&"call_family"):
			break
		await _wait(0.5)
	_expect(_manager.is_done(&"call_family"), "telephone call completes")
	_computer_ui.open()
	_press(_computer_ui, "FAMILY")
	_expect("CONFIRMED" in _texts(_computer_ui), "family page shows the confirmed call")
	_press(_computer_ui, "APPROVE REQUEST")
	_expect(_manager.is_done(&"approve_request"), "family request approved")
	_press(_computer_ui, "CLOSE CASE")
	_expect(_manager.status == CaseTypes.Status.UNDER_REVIEW, "status is still Under Review before completion")
	_press(_computer_ui, "COMPLETE CASE")
	_expect(_manager.status == CaseTypes.Status.COMPLETED and _manager.is_done(&"complete_case"), "case status is Completed")
	_expect("COMPLETED" in (_computer_ui._title_status.text), "computer title shows COMPLETED")
	_computer_ui.close()

	print("Workflow: storage")
	_expect(not _manager.is_closed, "case is not closed until the body is stored")
	_use(_find("ExamTable"))
	_expect(not _manager.is_done(&"load_body"), "body cannot return to the trolley before the storage assignment")
	for i in 60:
		if not _radio.is_busy():
			break
		await _wait(0.2)
	_use(_find("TwoWayRadio"))
	_expect(_manager.is_done(&"request_storage"), "radio call gives the storage assignment")
	_use(_find("ExamTable"))
	await _wait(2.0)
	_expect(_manager.is_done(&"load_body") and trolley.body == body and body.covered, "body covered and back on the trolley")
	_use(trolley)
	for i in 120:
		if trolley.place == CaseTrolley.Place.STORAGE:
			break
		await _wait(0.5)
	_expect(trolley.place == CaseTrolley.Place.STORAGE and _manager.is_done(&"wheel_to_storage"), "trolley reaches cold storage")
	_expect(trolley.global_position.distance_to(Vector3(4.925, 0, -3.3)) < 0.05, "trolley stops in front of drawer A-06")
	var drawer := _find("DrawerA06") as StorageDrawer
	_expect("closed" in _use(trolley) and not _manager.is_done(&"store_body"), "body cannot be stored while the drawer is closed")
	_use(drawer)
	await _wait(1.5)
	_expect(drawer.is_open, "drawer A-06 opens")
	_use(trolley)
	await _wait(1.5)
	_expect(_manager.is_done(&"store_body") and _manager.is_closed, "body stored and case closed")
	_expect(body.get_parent() == drawer, "body now rests in the drawer")
	_expect(body.visible, "stored body is visible while the drawer is open")
	_use(drawer)
	await _wait(3.0)
	_expect(not drawer.is_open and not body.visible, "stored body is hidden once the drawer closes")
	_expect(_manager.status == CaseTypes.Status.COMPLETED, "final status stays Completed")

	print("Notifications and archive")
	var joined := ""
	for message in _manager.messages:
		joined += String(message["text"]) + "\n"
	_expect("Case MR-0001 closed" in joined, "computer notification posted after completion")
	_expect(_manager.archive.size() == 1 and _manager.archive[0]["case_id"] == "MR-0001", "closed case is archived")
	var screen := _find("Computer").get_child(1) as Label3D
	_expect("Cases waiting: 0" in screen.text and "NEW MESSAGE" in screen.text, "computer screen shows the new message")
	_computer_ui.open()
	_press(_computer_ui, "MESSAGES")
	_expect("PREVIOUS CASES" in _texts(_computer_ui) and "MR-0001" in _texts(_computer_ui), "previous cases listed on the computer")
	_computer_ui.close()


# --- Next case unlock ----------------------------------------------------------------------

func _check_next_case_unlock() -> void:
	print("Next case")
	_expect(_manager.next_index == 1, "next case index is 1")
	var manager := CaseManager.new()
	root.add_child(manager)
	manager.case_provider = func(index: int) -> CaseData:
		if index > 1:
			return null
		var data := CaseLibrary.get_case(0)
		data.case_id = "MR-000%d" % (index + 1)
		return data
	var unlocked: Array = []
	manager.next_case_unlocked.connect(func(index: int) -> void: unlocked.append(index))
	manager.start_case(0)
	while not manager.is_closed:
		manager.complete_task(manager.current_task()["id"])
	_expect(unlocked == [1], "closing a case unlocks the next one")
	_expect(manager.start_case(1) and manager.current.case_id == "MR-0002" and manager.status == CaseTypes.Status.PENDING,
			"the next case starts from a clean state with the same framework")
	_expect(not manager.is_done(&"take_case_file"), "progress is reset for the new case")

	print("Language")
	var all_text := _texts(_computer_ui) + _manager.objective_text()
	for line in CaseLibrary.SHIFT_INTRO:
		all_text += line
	var ascii_only := true
	for i in all_text.length():
		if all_text.unicode_at(i) > 126:
			ascii_only = false
	_expect(ascii_only, "player-facing text is plain English (ASCII)")
