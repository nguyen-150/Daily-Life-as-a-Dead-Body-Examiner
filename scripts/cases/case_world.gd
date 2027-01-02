class_name CaseWorld
extends Node
## Connects the case framework to the 3D morgue. It finds the existing props by name and gives them
## their case behaviour (computer, telephone, radio, register, examination table, drawer), spawns the
## case file, trolley and body when a case arrives, and moves the trolley and body between stations.
## It does not edit the morgue builders. Assumes the morgue root sits at the origin.

const ARRIVAL_MIN_DISTANCE := 4.5
const ARRIVAL_MAX_WAIT := 45.0
const DOOR_OPEN_WAIT := 0.85
const RING_SECONDS := 1.8
const DRAWER_SETTLE := 1.0
const TABLE_TOP_Y := 0.925
const BODY_MOVE_SECONDS := 1.2
const CASE_FILE_POSITION := Vector3(-8.0, 0.96, -2.05)
const AMBULANCE_BAY_POINT := Vector3(-9.6, 1.0, -0.5)
const EXAM_DOCK := Vector3(1.25, 0.0, -4.2)
const DEFAULT_STORAGE_DOCK := Vector3(4.925, 0.0, -3.3)
const DRAWER_BODY_POSITION := Vector3(0.0, -0.105, 0.3)

## Trolley routes as world positions with a yaw (degrees) per waypoint. Turns happen on the spot.
const ROUTE_TO_EXAM: Array = [
	[Vector3(-6.5, 0.0, 0.0), 90.0], [Vector3(-4.0, 0.0, 0.0), 90.0], [Vector3(1.5, 0.0, 0.0), 90.0],
	[Vector3(1.5, 0.0, 0.0), 0.0], [Vector3(1.5, 0.0, -2.9), 0.0], [Vector3(1.5, 0.0, -2.9), 90.0],
	[EXAM_DOCK, 90.0],
]
const ROUTE_TO_STORAGE: Array = [
	[Vector3(1.5, 0.0, -2.9), 90.0], [Vector3(1.5, 0.0, -2.9), 0.0], [Vector3(1.5, 0.0, 0.0), 0.0],
	[Vector3(1.5, 0.0, 0.0), 90.0], [Vector3(6.0, 0.0, 0.0), 90.0], [Vector3(6.0, 0.0, 0.0), 0.0],
	[Vector3(6.0, 0.0, -2.2), 0.0], [Vector3(6.0, 0.0, -2.2), 90.0],
]

var manager: CaseManager
var morgue: Node3D
var player: Node3D
var radio: RadioSystem
var computer_ui: ComputerUi
var case_overlay: CaseFileOverlay

var _computer: Interactable
var _phone: Interactable
var _radio_prop: Interactable
var _register: Interactable
var _table: Interactable
var _drawer: StorageDrawer
var _case_file: Interactable
var _trolley: CaseTrolley
var _body: BodyActor
var _body_on_table: bool = false
var _stored: Array = []
var _original_text: Dictionary = {}
var _pending_arrival: int = -1
var _arrival_wait: float = 0.0
var _call_in_progress: bool = false


func setup(p_manager: CaseManager, p_morgue: Node3D, p_player: Node3D, p_radio: RadioSystem,
		p_computer_ui: ComputerUi, p_overlay: CaseFileOverlay) -> void:
	manager = p_manager
	morgue = p_morgue
	player = p_player
	radio = p_radio
	computer_ui = p_computer_ui
	case_overlay = p_overlay
	_computer = _bind("Computer", "Use computer", _on_computer)
	_phone = _bind("Telephone", "Use telephone", _on_phone)
	_radio_prop = _bind("TwoWayRadio", "Call manager", _on_radio)
	_register = _bind("IntakeRegister", "Read register", _on_register)
	_table = _bind("ExamTable", "Inspect", _on_table)
	manager.arrival_due.connect(_on_arrival_due)
	manager.state_changed.connect(_refresh)
	manager.message_posted.connect(_on_message_posted)
	set_process(false)
	_refresh()


func _bind(node_name: String, verb: String, handler: Callable) -> Interactable:
	var node := morgue.find_child(node_name, true, false) as Interactable
	if node == null:
		push_warning("CaseWorld: prop '%s' not found in the morgue." % node_name)
		return null
	_original_text[node] = node.description
	node.prompt_verb = verb
	node.interacted.connect(handler.bind(node))
	return node


# --- Arrival ---------------------------------------------------------------------

func _on_arrival_due(index: int) -> void:
	_pending_arrival = index
	_arrival_wait = 0.0
	set_process(true)


## The body is delivered when the player is away from the intake area (or after a long wait),
## so it does not pop into existence in front of them.
func _process(delta: float) -> void:
	if _pending_arrival < 0:
		set_process(false)
		return
	_arrival_wait += delta
	var away := player == null or player.global_position.distance_to(MorgueLayout.INTAKE_ZONE_CENTER) > ARRIVAL_MIN_DISTANCE
	if away or _arrival_wait >= ARRIVAL_MAX_WAIT:
		var index := _pending_arrival
		_pending_arrival = -1
		set_process(false)
		_deliver(index)


func _deliver(index: int) -> void:
	if not manager.start_case(index):
		return
	_spawn_case_objects(manager.current)
	_play_at_point(AMBULANCE_BAY_POINT, &"door_thud")
	_refresh()


func _spawn_case_objects(data: CaseData) -> void:
	if is_instance_valid(_trolley):
		_trolley.queue_free()
	if is_instance_valid(_case_file):
		_case_file.queue_free()
	_body_on_table = false
	_drawer = morgue.find_child("Drawer" + data.storage_drawer_id.replace("-", ""), true, false) as StorageDrawer
	if _drawer == null:
		push_warning("CaseWorld: drawer '%s' not found; the body will be stored without it." % data.storage_drawer_id)

	_case_file = Interactable.new()
	_case_file.name = "CaseFile"
	_case_file.display_name = "Case file"
	_case_file.prompt_verb = "Pick up case file"
	CaseProps.apply_override(_case_file, "case_file")
	CaseProps.add_box(_case_file, Vector3(0.0, 0.01, 0.0), Vector3(0.3, 0.02, 0.38), CaseProps.make_material(Color(0.35, 0.22, 0.12), 0.8))
	CaseProps.add_box(_case_file, Vector3(0.0, 0.024, 0.0), Vector3(0.25, 0.008, 0.33), CaseProps.make_material(Color(0.9, 0.9, 0.85), 0.95), false)
	_case_file.interacted.connect(_on_case_file.bind(_case_file))
	morgue.add_child(_case_file)
	_case_file.position = CASE_FILE_POSITION
	_case_file.rotation_degrees.y = 8.0

	_trolley = CaseTrolley.new()
	_trolley.name = "CaseTrolley"
	_trolley.display_name = "Transport trolley"
	_trolley.build_from(morgue.find_child("TransportTrolley", true, false) as Node3D)
	_trolley.interacted.connect(_on_trolley.bind(_trolley))
	_trolley.glide_finished.connect(_on_glide_finished)
	morgue.add_child(_trolley)
	_trolley.global_position = MorgueLayout.INTAKE_ZONE_CENTER
	_body = BodyActor.new()
	_body.name = "Body"
	_body.build(data)
	_trolley.attach_body(_body)
	_body.part_interacted.connect(_on_body_part)
	_push_player_out()


# --- Prompts -----------------------------------------------------------------------

func _refresh() -> void:
	_sync_computer_screen()
	if _register != null:
		_register.prompt_verb = "Sign the intake register" if manager.is_available(&"sign_intake") else "Read register"
	if _phone != null:
		_phone.prompt_verb = "Call family contact" if manager.is_available(&"call_family") else "Use telephone"
	if _radio_prop != null:
		_radio_prop.prompt_verb = "Request storage assignment" if manager.is_available(&"request_storage") else "Call manager"
	if is_instance_valid(_trolley):
		match _trolley.place:
			CaseTrolley.Place.INTAKE:
				_trolley.prompt_verb = "Wheel trolley to the examination room"
			CaseTrolley.Place.EXAM:
				_trolley.prompt_verb = "Wheel trolley to cold storage" if manager.is_available(&"wheel_to_storage") else "Inspect trolley"
			CaseTrolley.Place.STORAGE:
				_trolley.prompt_verb = "Move body into the drawer" if _trolley.body != null else "Inspect trolley"
			_:
				_trolley.prompt_verb = "Inspect trolley"
	if _table != null:
		if manager.is_available(&"move_to_table"):
			_table.prompt_verb = "Move body onto the table"
		elif manager.is_available(&"load_body"):
			_table.prompt_verb = "Move body onto the trolley"
		else:
			_table.prompt_verb = "Inspect"


func _sync_computer_screen() -> void:
	if _computer == null:
		return
	var waiting := 1 if (manager.current != null and not manager.is_closed) else 0
	for child in _computer.get_children():
		var label := child as Label3D
		if label != null and label.text.begins_with("MORTUARY RECORDS SYSTEM"):
			label.text = "MORTUARY RECORDS SYSTEM\nVersion 3.1 - Basement Unit B1\n\nLogged in: NIGHT ATTENDANT\nCases waiting: %d" % waiting
			if manager.unread_count() > 0:
				label.text += "\nNEW MESSAGE"


func _on_message_posted(_text: String) -> void:
	if _computer != null:
		_play_at(_computer, &"computer_beep")


# --- Props -------------------------------------------------------------------------

func _on_computer(_who: Node, node: Interactable) -> void:
	node.description = ""
	computer_ui.open.call_deferred()


func _on_phone(_who: Node, node: Interactable) -> void:
	node.description = ""
	if manager.is_available(&"call_family"):
		if not _call_in_progress:
			_start_family_call(node)
	elif manager.is_done(&"call_family"):
		node.description = "You have already confirmed the collection with the family contact."
	else:
		node.description = String(_original_text[node])


func _start_family_call(phone: Node3D) -> void:
	_call_in_progress = true
	_play_at(phone, &"phone_ring")
	await get_tree().create_timer(RING_SECONDS / maxf(1.0, Engine.time_scale)).timeout
	radio.speak(manager.current.family_call, "", RadioSystem.CHANNEL_PHONE, _on_call_finished)


func _on_call_finished() -> void:
	_call_in_progress = false
	manager.finish_family_call()


func _on_radio(_who: Node, node: Interactable) -> void:
	if radio.is_busy():
		node.description = "The manager is still talking."
		return
	node.description = "You call the manager on the radio."
	if manager.is_available(&"request_storage"):
		manager.request_storage()
	else:
		manager.request_radio_hint()


func _on_register(_who: Node, node: Interactable) -> void:
	if manager.current == null:
		node.description = String(_original_text[node])
	elif manager.is_available(&"sign_intake"):
		manager.complete_task(&"sign_intake")
		node.description = "You sign the intake register: %s, %s." % [manager.current.case_id, manager.current.full_name]
	elif manager.is_done(&"sign_intake"):
		node.description = "The register shows %s signed in." % manager.current.case_id
	else:
		node.description = manager.blocked_reason(&"sign_intake")


func _on_case_file(_who: Node, node: Interactable) -> void:
	node.description = ""
	if not manager.is_available(&"take_case_file"):
		return
	node.enabled = false
	node.visible = false
	node.collision_layer = 0
	manager.complete_task(&"take_case_file")
	case_overlay.open.call_deferred()


func _on_body_part(point_id: String) -> void:
	var result := manager.inspect_point(point_id)
	var part := _body.get_part(point_id)
	if part != null:
		part.description = String(result["text"])


# --- Trolley and body ------------------------------------------------------------------

func _on_trolley(_who: Node, node: Interactable) -> void:
	node.description = ""
	match _trolley.place:
		CaseTrolley.Place.MOVING:
			node.description = "The trolley is already moving."
		CaseTrolley.Place.INTAKE:
			if manager.is_available(&"wheel_to_exam"):
				node.description = "You release the brakes and wheel the trolley towards the examination room."
				_send_trolley(CaseTrolley.Place.EXAM, ["IntakeDoor", "ExamRoomDoor"], ROUTE_TO_EXAM)
			else:
				node.description = manager.blocked_reason(&"wheel_to_exam")
		CaseTrolley.Place.EXAM:
			if _trolley.body == null:
				node.description = "The trolley is empty. The body is on the examination table."
			elif manager.is_available(&"wheel_to_storage"):
				node.description = "You wheel the trolley towards cold storage."
				_send_trolley(CaseTrolley.Place.STORAGE, ["ExamRoomDoor", "ColdStorageDoor"],
						ROUTE_TO_STORAGE + [[_storage_dock(), _storage_yaw()]])
			else:
				node.description = manager.blocked_reason(&"wheel_to_storage")
		CaseTrolley.Place.STORAGE:
			if _trolley.body == null:
				node.description = "The trolley is empty."
			elif not manager.is_available(&"store_body"):
				node.description = manager.blocked_reason(&"store_body")
			elif _drawer != null and not _drawer.is_open:
				node.description = "Drawer %s is closed. Open it first." % manager.current.storage_drawer_id
			else:
				node.description = "You slide the body into drawer %s." % manager.current.storage_drawer_id
				_store_body()


func _send_trolley(destination: int, door_names: Array, route: Array) -> void:
	_trolley.place = CaseTrolley.Place.MOVING
	var opened_a_door := false
	for door_name in door_names:
		var door := morgue.find_child(door_name, true, false) as DoorInteractable
		if door != null and not door.locked and not door.is_open:
			door.interact(null)
			opened_a_door = true
	if opened_a_door:
		await get_tree().create_timer(DOOR_OPEN_WAIT / maxf(1.0, Engine.time_scale)).timeout
	var waypoints: Array = []
	var yaws: Array = []
	for step in route:
		waypoints.append(step[0])
		yaws.append(step[1])
	_trolley.glide(destination, waypoints, yaws)


func _on_glide_finished(destination: int) -> void:
	_push_player_out()
	if destination == CaseTrolley.Place.EXAM:
		manager.complete_task(&"wheel_to_exam")
	elif destination == CaseTrolley.Place.STORAGE:
		manager.complete_task(&"wheel_to_storage")
	_refresh()


func _on_table(_who: Node, node: Interactable) -> void:
	var at_exam := is_instance_valid(_trolley) and _trolley.place == CaseTrolley.Place.EXAM
	if at_exam and _trolley.body != null and not _body_on_table:
		if manager.is_available(&"move_to_table"):
			node.description = "You slide the body onto the examination table and fold the sheet back."
			_move_body_to_table()
		else:
			node.description = manager.blocked_reason(&"move_to_table")
	elif at_exam and _body_on_table:
		if manager.is_available(&"load_body"):
			node.description = "You cover the body and slide it back onto the trolley."
			_move_body_to_trolley()
		else:
			node.description = "The body lies on the examination table."
	else:
		node.description = String(_original_text[node])


func _move_body_to_table() -> void:
	_body.reparent(morgue, true)
	_body.set_covered(false)
	_trolley.body = null
	_body_on_table = true
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_body, "global_position", MorgueLayout.EXAM_TABLE_POSITION + Vector3(0.0, TABLE_TOP_Y, 0.0), BODY_MOVE_SECONDS)
	manager.complete_task(&"move_to_table")


func _move_body_to_trolley() -> void:
	_body.reparent(_trolley, true)
	_body.set_covered(true)
	_trolley.body = _body
	_body_on_table = false
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_body, "position", Vector3(0.0, CaseTrolley.SURFACE_Y, 0.0), BODY_MOVE_SECONDS)
	tween.parallel().tween_property(_body, "rotation_degrees:y", 0.0, BODY_MOVE_SECONDS)
	manager.complete_task(&"load_body")


func _store_body() -> void:
	var drawer_node: Node3D = _drawer if _drawer != null else morgue
	_body.reparent(drawer_node, true)
	_body.set_interaction_enabled(false)
	_trolley.body = null
	if _drawer != null:
		_stored.append({"body": _body, "drawer": _drawer})
		if not _drawer.interacted.is_connected(_sync_stored):
			_drawer.interacted.connect(_sync_stored)
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(_body, "position", DRAWER_BODY_POSITION, BODY_MOVE_SECONDS)
		tween.parallel().tween_property(_body, "rotation_degrees:y", 0.0, BODY_MOVE_SECONDS)
	else:
		_body.visible = false
	manager.complete_task(&"store_body")


## A stored body shows while its drawer is open and is hidden once the drawer has closed
## (the placeholder drawer trays are shorter than a body).
func _sync_stored(_who: Node = null) -> void:
	_apply_stored_visibility(false)
	await get_tree().create_timer(DRAWER_SETTLE / maxf(1.0, Engine.time_scale)).timeout
	_apply_stored_visibility(true)


func _apply_stored_visibility(hide_closed: bool) -> void:
	for item in _stored:
		var drawer: StorageDrawer = item["drawer"]
		var stored_body: BodyActor = item["body"]
		if not is_instance_valid(drawer) or not is_instance_valid(stored_body):
			continue
		if drawer.is_open:
			stored_body.visible = true
		elif hide_closed:
			stored_body.visible = false


func _storage_dock() -> Vector3:
	if _drawer == null:
		return DEFAULT_STORAGE_DOCK
	var dock := _drawer.global_position + _drawer.global_basis.z * 2.6
	return Vector3(dock.x, 0.0, dock.z)


func _storage_yaw() -> float:
	if _drawer == null:
		return 90.0
	return _yaw_of(_drawer.global_basis.z) + 90.0


static func _yaw_of(normal: Vector3) -> float:
	return rad_to_deg(atan2(normal.x, normal.z))


## If the player is standing where the trolley stops, move them to its side.
func _push_player_out() -> void:
	if player == null or not is_instance_valid(_trolley):
		return
	var local := _trolley.to_local(player.global_position)
	if absf(local.x) < 0.75 and absf(local.z) < 1.35:
		var side := 1.0 if local.x >= 0.0 else -1.0
		var target := _trolley.to_global(Vector3(side * 1.0, 0.0, clampf(local.z, -0.9, 0.9)))
		player.global_position = Vector3(target.x, player.global_position.y, target.z)


# --- Sound ---------------------------------------------------------------------------

func _play_at(node: Node3D, key: StringName) -> void:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = ProceduralAudio.get_stream(key)
	sound.max_distance = 25.0
	sound.unit_size = 4.0
	sound.finished.connect(sound.queue_free)
	node.add_child(sound)
	sound.play()


func _play_at_point(point: Vector3, key: StringName) -> void:
	var holder := Node3D.new()
	morgue.add_child(holder)
	holder.global_position = point
	_play_at(holder, key)
	get_tree().create_timer(3.0).timeout.connect(holder.queue_free)
