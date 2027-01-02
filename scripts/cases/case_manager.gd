class_name CaseManager
extends Node
## The case management framework. Holds the state of the active case, gates its tasks, validates
## the player's records and reports everything through signals. It knows nothing about the 3D world
## or the screens; CaseWorld and the UI classes listen to it.
##
## Tasks run in the order of CaseData.tasks. A task is available when all of its `after` tasks are done.
## The case is closed when the task flagged `closes_case` is done.

signal shift_started
signal arrival_due(index: int)
signal case_started(case_data: CaseData)
signal task_completed(task_id: StringName)
signal status_changed(new_status: int)
signal case_closed(case_data: CaseData)
signal next_case_unlocked(index: int)
signal message_posted(text: String)
## Emitted after any change, so screens and prompts can refresh.
signal state_changed

## Dialogue output. Null means silent (used by tests).
var radio: RadioSystem = null
## Returns the CaseData for an index, or null. Replaceable for tests.
var case_provider: Callable = CaseLibrary.get_case

var current: CaseData = null
var current_index: int = -1
var next_index: int = 0
var status: int = CaseTypes.Status.PENDING
var findings: int = CaseTypes.Finding.NONE
var is_closed: bool = false
var rejected_entries: int = 0
## Computer messages: Array of {text, read}.
var messages: Array = []
## Closed cases: Array of {case_id, name, status, drawer, disposition}.
var archive: Array = []

var _done: Dictionary = {}
var _observations: Dictionary = {}


# --- Shift and arrival ---------------------------------------------------------

func begin_shift(intro_delay: float = 4.0) -> void:
	shift_started.emit()
	get_tree().create_timer(intro_delay).timeout.connect(_play_intro)


func _play_intro() -> void:
	if radio == null:
		queue_arrival(0, 1.0)
		return
	radio.speak(CaseLibrary.SHIFT_INTRO, "MANAGER", RadioSystem.CHANNEL_RADIO,
			func() -> void: queue_arrival(0, 10.0))


## Announces that a case is due. CaseWorld decides when and where the body appears.
func queue_arrival(index: int, delay: float) -> void:
	if case_provider.call(index) == null:
		return
	get_tree().create_timer(delay).timeout.connect(func() -> void: arrival_due.emit(index))


func start_case(index: int) -> bool:
	var data: CaseData = case_provider.call(index)
	if data == null:
		return false
	current = data
	current_index = index
	is_closed = false
	status = CaseTypes.Status.PENDING
	findings = CaseTypes.Finding.NONE
	rejected_entries = 0
	_done.clear()
	_observations.clear()
	post_message("New case assigned: %s, %s. The body is at the intake area." % [data.case_id, data.full_name])
	case_started.emit(data)
	status_changed.emit(status)
	data.logic.on_case_arrived(self)
	state_changed.emit()
	return true


# --- Task queries --------------------------------------------------------------

func is_done(id: StringName) -> bool:
	return _done.has(StringName(id))


func is_available(id: StringName) -> bool:
	id = StringName(id)
	if current == null or is_closed or _done.has(id):
		return false
	var task := current.get_task(id)
	if task.is_empty():
		return false
	for prerequisite in task["after"]:
		if not _done.has(prerequisite):
			return false
	return true


func current_task() -> Dictionary:
	if current == null or is_closed:
		return {}
	for task in current.tasks:
		if is_available(task["id"]):
			return task
	return {}


func objective_text() -> String:
	if current == null:
		return "Explore the morgue. The first case will arrive soon."
	if is_closed:
		return "Case %s is closed. Wait for the next assignment." % current.case_id
	return String(current_task().get("label", ""))


func blocked_reason(_id: StringName) -> String:
	var task := current_task()
	if current == null or task.is_empty():
		return "There is nothing to do here right now."
	return "Not yet. Next step: %s" % task["label"]


func observation(task_id: StringName) -> String:
	return String(_observations.get(StringName(task_id), ""))


func remaining_tasks_before(task_id: StringName) -> Array:
	var remaining: Array = []
	if current == null:
		return remaining
	for task in current.tasks:
		if task["id"] == task_id:
			break
		if not _done.has(task["id"]):
			remaining.append(task)
	return remaining


# --- Completion ------------------------------------------------------------------

func complete_task(id: StringName) -> bool:
	id = StringName(id)
	if not is_available(id):
		return false
	var before := _available_ids()
	var task := current.get_task(id)
	_done[id] = true
	if task.has("status"):
		set_status(task["status"])
	elif status == CaseTypes.Status.PENDING:
		set_status(CaseTypes.Status.UNDER_REVIEW)
	var newly_available: Array = []
	for available_id in _available_ids():
		if not before.has(available_id):
			newly_available.append(available_id)
	task_completed.emit(id)
	current.logic.on_task_completed(id, self, newly_available)
	if task.get("closes_case", false):
		_close_case()
	state_changed.emit()
	return true


func set_status(new_status: int) -> void:
	if new_status == status:
		return
	status = new_status
	status_changed.emit(new_status)
	post_message("Case %s status changed to %s." % [current.case_id, CaseTypes.status_text(new_status).to_upper()])


func post_message(text: String) -> void:
	messages.append({"text": text, "read": false})
	message_posted.emit(text)
	state_changed.emit()


func unread_count() -> int:
	var count := 0
	for message in messages:
		if not message["read"]:
			count += 1
	return count


func mark_messages_read() -> void:
	for message in messages:
		message["read"] = true
	state_changed.emit()


func _available_ids() -> Array:
	var ids: Array = []
	if current == null or is_closed:
		return ids
	for task in current.tasks:
		if is_available(task["id"]):
			ids.append(task["id"])
	return ids


func _close_case() -> void:
	is_closed = true
	archive.append({
		"case_id": current.case_id,
		"name": current.full_name,
		"status": status,
		"drawer": current.storage_drawer_id,
		"disposition": CaseTypes.disposition_text(current.disposition),
	})
	post_message("Case %s closed. The body is stored in drawer %s." % [current.case_id, current.storage_drawer_id])
	next_index = current_index + 1
	if case_provider.call(next_index) != null:
		post_message("The next case is scheduled. Awaiting transport.")
		next_case_unlocked.emit(next_index)
	else:
		post_message("No further transports are scheduled at this time.")
	case_closed.emit(current)
	current.logic.on_case_closed(self)


# --- Player actions. Each returns {ok: bool, message: String}. ----------------------

## Records an inspection of a body part (wristband, tag, face ...). Returns the observation text.
func inspect_point(point_id: String) -> Dictionary:
	if current == null:
		return {"ok": false, "text": ""}
	var point := current.get_point(point_id)
	if point.is_empty():
		return {"ok": false, "text": ""}
	var task_id := StringName(point["task"])
	if is_done(task_id):
		return {"ok": true, "text": point["text"]}
	if not is_available(task_id):
		return {"ok": false, "text": blocked_reason(task_id)}
	_observations[task_id] = point["text"]
	complete_task(task_id)
	return {"ok": true, "text": point["text"]}


func submit_identity(matches: bool) -> Dictionary:
	if not is_available(&"compare_identity"):
		return _fail("You cannot record the identity comparison yet.")
	if matches != current.identity_matches:
		rejected_entries += 1
		if current.identity_matches:
			return _fail("The wristband, the body tag and the case file agree on every detail. Compare them again before reporting a mismatch.")
		return _fail("The details do not all agree. Compare the wristband, the body tag and the case file again.")
	if not matches:
		set_status(CaseTypes.Status.VERIFICATION_REQUIRED)
	_observations[&"compare_identity"] = "All details agree." if matches else "Mismatch reported."
	complete_task(&"compare_identity")
	return _ok("Identity comparison recorded: %s." % ("details match the case file" if matches else "mismatch reported"))


func submit_findings(finding: int) -> Dictionary:
	if not is_available(&"record_findings"):
		return _fail(blocked_reason(&"record_findings"))
	if finding == CaseTypes.Finding.NONE:
		return _fail("Select a result before submitting.")
	if finding != current.expected_finding:
		rejected_entries += 1
		return _fail("Entry rejected. The recorded observations do not support this result. Review the checklist and try again.")
	findings = finding
	match finding:
		CaseTypes.Finding.DOCUMENTATION_DISCREPANCY, CaseTypes.Finding.IDENTITY_MISMATCH, \
		CaseTypes.Finding.REQUIRES_VERIFICATION:
			set_status(CaseTypes.Status.VERIFICATION_REQUIRED)
		CaseTypes.Finding.EMERGENCY_ASSISTANCE:
			set_status(CaseTypes.Status.EMERGENCY_HOLD)
	complete_task(&"record_findings")
	return _ok("Findings recorded: %s." % CaseTypes.finding_text(finding))


func acknowledge_verification() -> Dictionary:
	if not is_available(&"review_verification"):
		return _fail(blocked_reason(&"review_verification"))
	complete_task(&"review_verification")
	return _ok("Medical verification record acknowledged.")


func finish_family_call() -> void:
	complete_task(&"call_family")


func approve_request() -> Dictionary:
	if not is_available(&"approve_request"):
		return _fail(blocked_reason(&"approve_request"))
	complete_task(&"approve_request")
	return _ok("Family request approved: %s" % CaseTypes.disposition_text(current.disposition))


func can_complete_case() -> bool:
	return is_available(&"complete_case") and status != CaseTypes.Status.VERIFICATION_REQUIRED \
			and status != CaseTypes.Status.EMERGENCY_HOLD


func complete_case() -> Dictionary:
	if not can_complete_case():
		if current != null and (status == CaseTypes.Status.VERIFICATION_REQUIRED or status == CaseTypes.Status.EMERGENCY_HOLD):
			return _fail("This case is on hold. It cannot be completed until the manager clears it.")
		return _fail("The case cannot be completed yet. Finish the remaining steps first.")
	complete_task(&"complete_case")
	return _ok("Case %s completed. Request the storage assignment from the manager." % current.case_id)


func request_storage() -> void:
	complete_task(&"request_storage")


## The player calls the manager on the radio without anything to report: he suggests the next step.
func request_radio_hint() -> void:
	if radio == null:
		return
	var task := current_task()
	if current == null or task.is_empty():
		radio.speak(["Nothing is waiting for you right now. I'll call you when the next case is ready."])
	else:
		radio.speak(["Here's what I'd do next. " + String(task["hint"])])


func say_lines(key: String) -> void:
	if radio == null or current == null:
		return
	var lines: Array = current.radio_lines.get(key, [])
	if not lines.is_empty():
		radio.speak(lines)


func _ok(text: String) -> Dictionary:
	return {"ok": true, "message": text}


func _fail(text: String) -> Dictionary:
	return {"ok": false, "message": text}
