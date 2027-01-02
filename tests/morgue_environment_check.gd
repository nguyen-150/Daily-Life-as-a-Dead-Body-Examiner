extends SceneTree
## Headless structural check for the morgue environment (Milestone 2).
## Run from the project folder:
##   godot --headless --path . -s res://tests/morgue_environment_check.gd
## It checks construction, collision, door/drawer wiring and walkability with a capsule that matches
## the player. It does NOT replace playing the game: lighting, audio and feel need a human.

const WALK_SPEED := 3.2
const EXPECTED_DOORS := ["EntranceDoor", "ReceptionDoor", "AmbulanceBayDoor", "IntakeDoor", "OfficeDoor",
		"AdminDoor", "OfficeAdminDoor", "ExamRoomDoor", "ColdStorageDoor", "ServiceDoor"]
const EXPECTED_PROPS := ["Computer", "Telephone", "TwoWayRadio", "Handgun", "Note", "Paperwork", "DeskLamp",
		"WallClock", "SecurityMonitor", "FilingCabinetA", "FilingCabinetB", "ExamTable", "TransportTrolley",
		"SupplyCabinet", "TagCabinet", "HandWashStation", "XrayViewer", "InstrumentShelf", "ExaminationLamp",
		"TemperaturePanel", "RefrigerationUnit", "FireExtinguisher", "NoticeBoard", "VisitorLog",
		"IntakeRegister", "FormsRack", "ArchiveShelves", "CoffeeMachine", "Photocopier", "RecordsDesk"]

var _failures: int = 0
var _morgue: MorgueEnvironment
var _walker: CharacterBody3D


func _initialize() -> void:
	_run()


func _run() -> void:
	_morgue = MorgueEnvironment.new()
	root.add_child(_morgue)
	await process_frame
	await physics_frame

	_check_inventory()
	await _check_doors()
	await _check_drawers()
	_make_walker()
	await _check_navigation()
	await _check_blocked_paths()

	print("RESULT: %s (%d failure(s))" % ["PASS" if _failures == 0 else "FAIL", _failures])
	quit(1 if _failures > 0 else 0)


func _expect(condition: bool, message: String) -> void:
	if condition:
		print("  ok    ", message)
	else:
		_failures += 1
		print("  FAIL  ", message)


func _gather(node: Node, out: Array) -> void:
	for child in node.get_children():
		out.append(child)
		_gather(child, out)


func _nodes_of_type(predicate: Callable) -> Array:
	var all: Array = []
	_gather(_morgue, all)
	return all.filter(predicate)


# --- Checks -----------------------------------------------------------------

func _check_inventory() -> void:
	print("Inventory")
	for door_name in EXPECTED_DOORS:
		_expect(_morgue.find_child(door_name, true, false) is MorgueDoor, "door exists: " + door_name)
	for prop_name in EXPECTED_PROPS:
		_expect(_morgue.find_child(prop_name, true, false) is Interactable, "interactable exists: " + prop_name)

	var drawers := _nodes_of_type(func(n: Node) -> bool: return n is StorageDrawer)
	_expect(drawers.size() == 18, "18 storage drawers (found %d)" % drawers.size())

	var interactables := _nodes_of_type(func(n: Node) -> bool: return n is Interactable)
	var incomplete := 0
	for item in interactables:
		var has_shape := false
		var has_mesh := false
		var children: Array = []
		_gather(item, children)
		for child in children:
			has_shape = has_shape or child is CollisionShape3D
			has_mesh = has_mesh or child is MeshInstance3D
		if not (has_shape and has_mesh):
			incomplete += 1
			print("        missing collision or mesh: ", item.name)
	_expect(incomplete == 0, "every interactable (%d) has collision and a mesh" % interactables.size())

	var omni := _nodes_of_type(func(n: Node) -> bool: return n is OmniLight3D)
	var spots := _nodes_of_type(func(n: Node) -> bool: return n is SpotLight3D)
	var meshes := _nodes_of_type(func(n: Node) -> bool: return n is MeshInstance3D)
	print("  info  %d omni lights, %d spot lights, %d meshes, %d nodes total" % [omni.size(), spots.size(), meshes.size(),
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])


func _check_doors() -> void:
	print("Doors")
	var doors := _nodes_of_type(func(n: Node) -> bool: return n is MorgueDoor)
	for door: MorgueDoor in doors:
		door.interact(null)
	await create_timer(1.0).timeout
	for door: MorgueDoor in doors:
		if door.locked:
			_expect(not door.is_open and door.get_feedback_text() != "", "locked door stays shut and explains itself: " + door.name)
		else:
			_expect(door.is_open, "door opens: " + door.name)


func _check_drawers() -> void:
	print("Drawers")
	var drawers := _nodes_of_type(func(n: Node) -> bool: return n is StorageDrawer)
	var closed_positions: Array[Vector3] = []
	for drawer: StorageDrawer in drawers:
		closed_positions.append(drawer.position)
		drawer.interact(null)
	await create_timer(1.3).timeout
	var all_moved := true
	for i in drawers.size():
		var drawer: StorageDrawer = drawers[i]
		if not drawer.is_open or absf(drawer.position.distance_to(closed_positions[i]) - drawer.slide_distance) > 0.02:
			all_moved = false
			print("        did not slide correctly: ", drawer.name)
	_expect(all_moved, "all drawers slide out by their slide distance")
	for drawer: StorageDrawer in drawers:
		drawer.interact(null)
	await create_timer(1.3).timeout
	var all_closed := true
	for i in drawers.size():
		var drawer: StorageDrawer = drawers[i]
		if drawer.is_open or drawer.position.distance_to(closed_positions[i]) > 0.02:
			all_closed = false
	_expect(all_closed, "all drawers close again")


# --- Navigation -------------------------------------------------------------

func _make_walker() -> void:
	_walker = CharacterBody3D.new()
	_walker.collision_layer = 2
	_walker.collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.85, 0.0)
	_walker.add_child(shape)
	_walker.position = MorgueLayout.SPAWN_POSITION
	root.add_child(_walker)


func _teleport(target: Vector3) -> void:
	_walker.position = target
	_walker.velocity = Vector3.ZERO


## Returns true if the capsule reaches the target (horizontal distance) before the frame budget runs out.
func _walk_to(target: Vector3) -> bool:
	var tick := 1.0 / float(Engine.physics_ticks_per_second)
	var budget := int(_walker.position.distance_to(target) / WALK_SPEED / tick * 2.5) + 60
	for i in budget:
		await physics_frame
		var flat := Vector3(target.x - _walker.position.x, 0.0, target.z - _walker.position.z)
		if flat.length() < 0.12:
			return true
		var direction := flat.normalized()
		_walker.velocity.x = direction.x * WALK_SPEED
		_walker.velocity.z = direction.z * WALK_SPEED
		if _walker.is_on_floor():
			_walker.velocity.y = 0.0
		else:
			_walker.velocity.y -= 20.0 * tick
		_walker.move_and_slide()
	return false


func _check_navigation() -> void:
	print("Navigation (all unlocked doors are open)")
	for i in 5:
		await physics_frame
		_walker.velocity.y -= 0.3
		_walker.move_and_slide()
	_expect(_walker.is_on_floor() and _walker.position.y < 0.06, "spawn point rests on the floor")
	var route: Array = [
		["entrance lobby to reception", Vector3(-7.0, 0.05, 1.5)],
		["reception intake zone", Vector3(-6.9, 0.05, -0.4)],
		["reception to hallway", Vector3(-3.0, 0.05, 0.0)],
		["hallway to exam door", Vector3(1.5, 0.05, 0.0)],
		["into the examination room", Vector3(1.5, 0.05, -3.2)],
		["beside the examination table", Vector3(-0.6, 0.05, -2.9)],
		["back to the exam door", Vector3(1.5, 0.05, -3.2)],
		["back to the hallway", Vector3(1.5, 0.05, 0.0)],
		["hallway to cold storage door", Vector3(6.0, 0.05, 0.0)],
		["into cold storage", Vector3(6.0, 0.05, -4.0)],
		["back to the hallway", Vector3(6.0, 0.05, 0.0)],
		["hallway to office door", Vector3(-1.0, 0.05, 0.0)],
		["into the office", Vector3(-1.0, 0.05, 3.6)],
		["to the office desk area", Vector3(0.4, 0.05, 3.8)],
		["to the connecting door", Vector3(1.2, 0.05, 3.5)],
		["into the administrative area", Vector3(3.6, 0.05, 3.5)],
		["across the administrative area", Vector3(5.0, 0.05, 3.0)],
		["out to the hallway", Vector3(5.0, 0.05, 0.0)],
		["to the east end of the hallway", Vector3(10.0, 0.05, 0.0)],
	]
	for step in route:
		var reached := await _walk_to(step[1])
		_expect(reached, "can walk: " + String(step[0]))


func _check_blocked_paths() -> void:
	print("Collision (these must be blocked)")
	var cases: Array = [
		["service door (locked)", Vector3(10.0, 0.05, 0.0), Vector3(12.5, 0.05, 0.0)],
		["entrance door (locked)", Vector3(-7.0, 0.05, 4.7), Vector3(-7.0, 0.05, 6.8)],
		["ambulance bay door (locked)", Vector3(-8.0, 0.05, -0.5), Vector3(-11.0, 0.05, -0.5)],
		["reception north wall", Vector3(-6.0, 0.05, 1.5), Vector3(-6.0, 0.05, -4.0)],
		["office south wall", Vector3(-1.0, 0.05, 3.6), Vector3(-1.0, 0.05, 7.5)],
		["cold storage drawers", Vector3(6.0, 0.05, -4.0), Vector3(6.0, 0.05, -6.5)],
	]
	for entry in cases:
		_teleport(entry[1])
		await physics_frame
		var reached := await _walk_to(entry[2])
		_expect(not reached, "blocked: " + String(entry[0]))
