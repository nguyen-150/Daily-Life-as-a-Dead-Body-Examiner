class_name MorgueEnvironment
extends Node3D
## The complete morgue (Milestone 2): shell (floors, walls, ceilings), doors, lighting, ambience and
## the props of every room. Geometry is built in code from MorgueLayout, following the Milestone 1
## approach. Room contents are built by the *Builder classes.

var _mats: MorgueMaterials
var _kit: MorgueKit
var _stage: Node3D
var _doors: Dictionary = {}
var _hall_fixtures: Array[FluorescentFixture] = []
var _flicker_timer: float = 8.0


func _ready() -> void:
	_mats = MorgueMaterials.new()
	# Everything is assembled under a detached stage node and attached at the end. That way each
	# Interactable runs _ready() only after all of its meshes exist (needed for the highlight).
	_stage = Node3D.new()
	_stage.name = "Geometry"
	_kit = MorgueKit.new()
	_kit.setup(_stage, _mats)

	_build_world_environment()
	_build_shell()
	_build_doors()

	var hallway := HallwayBuilder.new()
	var builders: Array[MorgueKit] = [
		IntakeAreaBuilder.new(), hallway, ExamRoomBuilder.new(),
		ColdStorageBuilder.new(), OfficeBuilder.new(), AdminAreaBuilder.new(),
	]
	for builder in builders:
		builder.setup(_stage, _mats)
		builder.build()
	_hall_fixtures = hallway.fixtures

	add_child(_stage)
	var ambience := MorgueAmbience.new()
	ambience.name = "Ambience"
	add_child(ambience)


func get_spawn_position() -> Vector3:
	return MorgueLayout.SPAWN_POSITION


func get_door(door_id: String) -> MorgueDoor:
	return _doors.get(door_id) as MorgueDoor


func _process(delta: float) -> void:
	_flicker_timer -= delta
	if _flicker_timer > 0.0 or _hall_fixtures.is_empty():
		return
	_flicker_timer = randf_range(5.0, 14.0)
	_hall_fixtures[randi() % _hall_fixtures.size()].flicker()


# --- World ------------------------------------------------------------------

func _build_world_environment() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.42, 0.52, 0.55)
	sky_material.sky_horizon_color = Color(0.5, 0.6, 0.6)
	sky_material.ground_horizon_color = Color(0.5, 0.6, 0.6)
	sky_material.ground_bottom_color = Color(0.2, 0.26, 0.26)
	sky_material.energy_multiplier = 0.6
	var sky := Sky.new()
	sky.sky_material = sky_material

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.015, 0.015)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.6, 0.58)
	env.ambient_light_energy = 0.3
	# Reflections come from the dim sky above so stainless steel reads as steel instead of black.
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.2, 0.28, 0.27)
	env.fog_density = 0.008
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)


func _build_shell() -> void:
	var rooms: Array = [
		[MorgueLayout.VESTIBULE, _mats.floor_tile],
		[MorgueLayout.RECEPTION, _mats.floor_tile],
		[MorgueLayout.HALLWAY, _mats.floor_tile],
		[MorgueLayout.EXAM_ROOM, _mats.floor_tile],
		[MorgueLayout.COLD_STORAGE, _mats.floor_epoxy],
		[MorgueLayout.OFFICE, _mats.floor_tile],
		[MorgueLayout.ADMIN_AREA, _mats.floor_tile],
	]
	for entry in rooms:
		var rect: Rect2 = entry[0]
		var floor_material: Material = entry[1]
		_kit.solid_box(Vector3(rect.position.x, -0.2, rect.position.y), Vector3(rect.end.x, 0.0, rect.end.y), floor_material)
		_kit.solid_box(Vector3(rect.position.x, MorgueLayout.WALL_HEIGHT, rect.position.y),
				Vector3(rect.end.x, MorgueLayout.WALL_HEIGHT + 0.2, rect.end.y), _mats.ceiling, false)

	# Reception and body intake.
	_wall_z(-10.0, -2.5, 2.5, [[-0.5, 1.6]])            # West wall with the ambulance bay door.
	_wall_x(-2.5, -10.0, -4.0)                          # North wall.
	_wall_x(2.5, -10.0, -4.0, [[-7.0, 1.2]])            # South wall with the door to the entrance lobby.
	# Main entrance lobby.
	_wall_z(-9.0, 2.5, 5.5)
	_wall_z(-5.0, 2.5, 5.5)
	_wall_x(5.5, -9.0, -5.0, [[-7.0, 1.2]])             # Entrance door to the outside stairwell.
	# West wall of the main block (reception, exam room, office).
	_wall_z(-4.0, -7.0, 6.0, [[0.0, 1.3]])              # Door between reception and hallway.
	# Hallway.
	_wall_x(-1.3, -4.0, 11.0, [[1.5, 1.3], [6.0, 1.3]]) # Exam room and cold storage doors.
	_wall_x(1.3, -4.0, 11.0, [[-1.0, 1.0], [5.0, 1.0]]) # Office and administration doors.
	_wall_z(11.0, -1.3, 1.3, [[0.0, 1.0]])              # Restricted service door.
	# Exam room and cold storage.
	_wall_x(-7.0, -4.0, 9.0)
	_wall_z(3.0, -7.0, -1.3)
	_wall_z(9.0, -7.0, -1.3)
	# Office and administrative area.
	_wall_x(6.0, -4.0, 8.0)
	_wall_z(2.0, 1.3, 6.0, [[3.5, 1.0]])                # Door between office and administration.
	_wall_z(8.0, 1.3, 6.0)

	# Worn path down the middle of the hallway floor.
	_kit.solid_box(Vector3(-3.9, 0.0, -0.45), Vector3(10.9, 0.004, 0.45), _mats.floor_wear, false)


## Wall along the X axis on the line z. Openings are [centre_x, width], in ascending order.
func _wall_x(z: float, x_start: float, x_end: float, openings: Array = []) -> void:
	var half := MorgueLayout.WALL_THICKNESS * 0.5
	var cursor := x_start - half
	for opening in openings:
		var a: float = float(opening[0]) - float(opening[1]) * 0.5
		var b: float = float(opening[0]) + float(opening[1]) * 0.5
		_wall_piece(Vector3(cursor, 0.0, z - half), Vector3(a, MorgueLayout.WALL_HEIGHT, z + half))
		_wall_piece(Vector3(a, MorgueLayout.DOOR_HEIGHT, z - half), Vector3(b, MorgueLayout.WALL_HEIGHT, z + half))
		cursor = b
	_wall_piece(Vector3(cursor, 0.0, z - half), Vector3(x_end + half, MorgueLayout.WALL_HEIGHT, z + half))


## Wall along the Z axis on the line x. Openings are [centre_z, width], in ascending order.
func _wall_z(x: float, z_start: float, z_end: float, openings: Array = []) -> void:
	var half := MorgueLayout.WALL_THICKNESS * 0.5
	var cursor := z_start
	for opening in openings:
		var a: float = float(opening[0]) - float(opening[1]) * 0.5
		var b: float = float(opening[0]) + float(opening[1]) * 0.5
		_wall_piece(Vector3(x - half, 0.0, cursor), Vector3(x + half, MorgueLayout.WALL_HEIGHT, a))
		_wall_piece(Vector3(x - half, MorgueLayout.DOOR_HEIGHT, a), Vector3(x + half, MorgueLayout.WALL_HEIGHT, b))
		cursor = b
	_wall_piece(Vector3(x - half, 0.0, cursor), Vector3(x + half, MorgueLayout.WALL_HEIGHT, z_end))


func _wall_piece(min_corner: Vector3, max_corner: Vector3) -> void:
	if max_corner.x - min_corner.x < 0.001 or max_corner.z - min_corner.z < 0.001:
		return
	_kit.solid_box(min_corner, max_corner, _mats.wall)


# --- Doors ------------------------------------------------------------------

func _build_doors() -> void:
	_door_in_x_wall("EntranceDoor", 5.5, -7.0, 1.2, -1.0, &"exterior",
			"This is the basement entrance you came in through. Your shift has only just started.")
	_door_in_x_wall("ReceptionDoor", 2.5, -7.0, 1.2, -1.0, &"standard")
	_door_in_z_wall("AmbulanceBayDoor", -10.0, -0.5, 1.6, 1.0, &"steel",
			"The ambulance bay door is locked from this side. Transport crews are let in when a body arrives.")
	_door_in_z_wall("IntakeDoor", -4.0, 0.0, 1.3, -1.0, &"standard")
	_door_in_x_wall("OfficeDoor", 1.3, -1.0, 1.0, 1.0, &"standard")
	_door_in_x_wall("AdminDoor", 1.3, 5.0, 1.0, 1.0, &"standard")
	_door_in_z_wall("OfficeAdminDoor", 2.0, 3.5, 1.0, -1.0, &"standard")
	_door_in_x_wall("ExamRoomDoor", -1.3, 1.5, 1.3, -1.0, &"standard")
	_door_in_x_wall("ColdStorageDoor", -1.3, 6.0, 1.3, -1.0, &"steel")
	_door_in_z_wall("ServiceDoor", 11.0, 0.0, 1.0, -1.0, &"exterior",
			"The service door is locked. A sign reads: AUTHORIZED STAFF ONLY.")


## Door in a wall that runs along X. The hinge is on the low-X jamb. swing_z is +1 (south) or -1 (north).
func _door_in_x_wall(id: String, z: float, center_x: float, width: float, swing_z: float,
		style: StringName, locked_message: String = "") -> void:
	_spawn_door(id, Vector3(center_x - width * 0.5, 0.0, z), Vector3(1, 0, 0), Vector3(0, 0, swing_z),
			width, style, locked_message)


## Door in a wall that runs along Z. The hinge is on the low-Z jamb. swing_x is +1 (east) or -1 (west).
func _door_in_z_wall(id: String, x: float, center_z: float, width: float, swing_x: float,
		style: StringName, locked_message: String = "") -> void:
	_spawn_door(id, Vector3(x, 0.0, center_z - width * 0.5), Vector3(0, 0, 1), Vector3(swing_x, 0, 0),
			width, style, locked_message)


func _spawn_door(id: String, hinge: Vector3, panel_dir: Vector3, swing_dir: Vector3, width: float,
		style: StringName, locked_message: String) -> void:
	var door := MorgueDoor.new()
	door.name = id
	door.display_name = id.capitalize()
	door.position = hinge
	door.rotation_degrees.y = rad_to_deg(atan2(-panel_dir.z, panel_dir.x))
	# Opening rotates the panel towards local +Z when the angle is negative, else towards -Z.
	var local_z := Vector3(-panel_dir.z, 0.0, panel_dir.x)
	door.open_angle_degrees = -95.0 if local_z.dot(swing_dir) > 0.0 else 95.0
	door.door_width = width
	if locked_message != "":
		door.locked = true
		door.locked_message = locked_message

	var panel_material: Material = _mats.door_paint
	match style:
		&"steel":
			panel_material = _mats.door_steel
		&"exterior":
			panel_material = _mats.door_exterior
	var panel_size := Vector3(width - 0.02, MorgueLayout.DOOR_HEIGHT - 0.02, 0.05)
	_kit.add_box(door, Vector3(width * 0.5, MorgueLayout.DOOR_HEIGHT * 0.5 + 0.005, 0.0), panel_size, panel_material)
	_kit.add_box(door, Vector3(width - 0.12, 1.0, 0.0), Vector3(0.1, 0.035, 0.09), _mats.steel, false)
	_kit.add_box(door, Vector3(width * 0.5, 0.15, 0.0), Vector3(width - 0.1, 0.24, 0.056), _mats.steel, false)
	_stage.add_child(door)
	_doors[id] = door
