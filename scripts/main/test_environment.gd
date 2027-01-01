class_name TestEnvironment
extends Node3D
## Milestone 1 test level built entirely from code: a small office, a corridor,
## a working door, a locked door and a few interactable props.
## Throwaway placeholder geometry; Milestone 2 replaces it with the real morgue.

const WALL_HEIGHT := 2.8
const DOOR_WIDTH := 1.0
const DOOR_HEIGHT := 2.1

var _wall_material: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _ceiling_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _metal_material: StandardMaterial3D

var _office_light: OmniLight3D
var _desk_lamp_light: OmniLight3D
var _corridor_light: OmniLight3D
var _corridor_base_energy: float = 1.0
var _flicker_timer: float = 6.0


func _ready() -> void:
	_create_materials()
	_build_world_environment()
	_build_office()
	_build_corridor()
	_build_doors()
	_build_lights()
	_build_office_props()


func get_spawn_position() -> Vector3:
	return Vector3(0.0, 0.05, 1.5)


func _process(delta: float) -> void:
	_flicker_timer -= delta
	if _flicker_timer <= 0.0:
		_flicker_timer = randf_range(5.0, 14.0)
		_flicker_corridor_light()


# --- Construction -----------------------------------------------------------

func _create_materials() -> void:
	_wall_material = _make_material(Color(0.52, 0.58, 0.56), 0.95)
	_floor_material = _make_material(Color(0.28, 0.32, 0.32), 0.45)
	_ceiling_material = _make_material(Color(0.6, 0.63, 0.62), 1.0)
	_wood_material = _make_material(Color(0.3, 0.22, 0.16), 0.8)
	_metal_material = _make_material(Color(0.62, 0.66, 0.68), 0.35, 0.8)


func _build_world_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.015, 0.015)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.6, 0.58)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.2, 0.28, 0.27)
	env.fog_density = 0.012
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)


func _build_office() -> void:
	# Floor and ceiling.
	_add_solid_box(Vector3(-3.1, -0.2, -2.6), Vector3(3.1, 0.0, 2.6), _floor_material)
	_add_solid_box(Vector3(-3.1, WALL_HEIGHT, -2.6), Vector3(3.1, WALL_HEIGHT + 0.2, 2.6), _ceiling_material)
	# South, west and east walls.
	_add_solid_box(Vector3(-3.1, 0.0, 2.4), Vector3(3.1, WALL_HEIGHT, 2.6), _wall_material)
	_add_solid_box(Vector3(-3.1, 0.0, -2.6), Vector3(-2.9, WALL_HEIGHT, 2.6), _wall_material)
	_add_solid_box(Vector3(2.9, 0.0, -2.6), Vector3(3.1, WALL_HEIGHT, 2.6), _wall_material)
	# North wall with a doorway in the middle.
	var half := DOOR_WIDTH * 0.5
	_add_solid_box(Vector3(-3.1, 0.0, -2.6), Vector3(-half, WALL_HEIGHT, -2.4), _wall_material)
	_add_solid_box(Vector3(half, 0.0, -2.6), Vector3(3.1, WALL_HEIGHT, -2.4), _wall_material)
	_add_solid_box(Vector3(-half, DOOR_HEIGHT, -2.6), Vector3(half, WALL_HEIGHT, -2.4), _wall_material)


func _build_corridor() -> void:
	_add_solid_box(Vector3(-1.7, -0.2, -10.2), Vector3(1.7, 0.0, -2.6), _floor_material)
	_add_solid_box(Vector3(-1.7, WALL_HEIGHT, -10.2), Vector3(1.7, WALL_HEIGHT + 0.2, -2.6), _ceiling_material)
	_add_solid_box(Vector3(-1.7, 0.0, -10.2), Vector3(-1.5, WALL_HEIGHT, -2.6), _wall_material)
	_add_solid_box(Vector3(1.5, 0.0, -10.2), Vector3(1.7, WALL_HEIGHT, -2.6), _wall_material)
	_add_solid_box(Vector3(-1.7, 0.0, -10.2), Vector3(1.7, WALL_HEIGHT, -10.0), _wall_material)


func _build_doors() -> void:
	var half := DOOR_WIDTH * 0.5

	var office_door := _make_door(Vector3(-half, 0.0, -2.5))
	office_door.name = "OfficeDoor"
	office_door.display_name = "Office door"
	add_child(office_door)

	var service_door := _make_door(Vector3(-half, 0.0, -9.95))
	service_door.name = "ServiceDoor"
	service_door.display_name = "Service door"
	service_door.locked = true
	service_door.locked_message = "The service door is locked. A sign reads: AUTHORIZED STAFF ONLY."
	add_child(service_door)


func _build_lights() -> void:
	_office_light = OmniLight3D.new()
	_office_light.name = "OfficeLight"
	_office_light.position = Vector3(0.0, 2.6, 0.0)
	_office_light.light_color = Color(0.85, 1.0, 0.95)
	_office_light.light_energy = 1.6
	_office_light.omni_range = 8.0
	_office_light.shadow_enabled = true
	add_child(_office_light)

	_corridor_base_energy = 1.0
	_corridor_light = OmniLight3D.new()
	_corridor_light.name = "CorridorLight"
	_corridor_light.position = Vector3(0.0, 2.6, -6.2)
	_corridor_light.light_color = Color(0.8, 0.95, 1.0)
	_corridor_light.light_energy = _corridor_base_energy
	_corridor_light.omni_range = 7.0
	add_child(_corridor_light)


func _build_office_props() -> void:
	# Decoration only: desk and filing cabinets (not interactive).
	_add_solid_box(Vector3(1.7, 0.0, -2.0), Vector3(2.85, 0.76, -0.6), _wood_material)
	_add_solid_box(Vector3(-2.85, 0.0, -2.35), Vector3(-2.25, 1.35, -1.75), _metal_material)
	_add_solid_box(Vector3(-2.85, 0.0, -1.7), Vector3(-2.25, 1.35, -1.1), _metal_material)

	# Interactable props.
	_add_prop(Vector3(2.2, 0.78, -1.3), Vector3(0.22, 0.04, 0.09), Color(0.08, 0.08, 0.09),
		"Handgun", "Inspect",
		"An old handgun. Its presence in the office feels strangely out of place.")

	_add_prop(Vector3(2.7, 0.86, -1.8), Vector3(0.12, 0.2, 0.06), Color(0.12, 0.13, 0.13),
		"Two-way radio", "Inspect",
		"A two-way radio. Faint static hisses from the speaker.")

	_add_prop(Vector3(2.0, 0.765, -0.9), Vector3(0.21, 0.01, 0.3), Color(0.9, 0.9, 0.85),
		"Note", "Read note",
		"A handwritten note: \"Night shift reminder: if anything does not match, stop the process and contact the manager.\"")

	_add_prop(Vector3(-2.87, 2.0, 0.0), Vector3(0.05, 0.4, 0.4), Color(0.85, 0.85, 0.8),
		"Wall clock", "Check the time",
		"The wall clock reads 11:48 PM.")

	var lamp := _add_prop(Vector3(2.7, 0.91, -0.9), Vector3(0.12, 0.3, 0.12), Color(0.2, 0.3, 0.22),
		"Desk lamp", "Toggle desk lamp", "")
	_desk_lamp_light = OmniLight3D.new()
	_desk_lamp_light.name = "DeskLampLight"
	_desk_lamp_light.position = Vector3(0.0, 0.25, 0.0)
	_desk_lamp_light.light_color = Color(1.0, 0.85, 0.6)
	_desk_lamp_light.light_energy = 0.8
	_desk_lamp_light.omni_range = 3.0
	lamp.add_child(_desk_lamp_light)
	lamp.interacted.connect(func(_who: Node) -> void:
		_desk_lamp_light.visible = not _desk_lamp_light.visible)

	var wall_switch := _add_prop(Vector3(1.0, 1.3, -2.37), Vector3(0.1, 0.16, 0.04), Color(0.8, 0.8, 0.75),
		"Light switch", "Toggle lights", "")
	wall_switch.interacted.connect(func(_who: Node) -> void:
		_office_light.visible = not _office_light.visible)


# --- Helpers ----------------------------------------------------------------

func _make_material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material


func _add_solid_box(min_corner: Vector3, max_corner: Vector3, material: Material) -> StaticBody3D:
	var size := max_corner - min_corner
	var body := StaticBody3D.new()
	body.position = min_corner + size * 0.5
	_fill_box(body, size, material)
	add_child(body)
	return body


func _add_prop(center: Vector3, size: Vector3, color: Color,
		prop_name: String, verb: String, text: String) -> Interactable:
	var prop := Interactable.new()
	prop.name = prop_name.replace(" ", "")
	prop.position = center
	prop.display_name = prop_name
	prop.prompt_verb = verb
	prop.description = text
	_fill_box(prop, size, _make_material(color, 0.6))
	add_child(prop)
	return prop


## Door with its origin at the hinge; the panel is offset by half its width.
func _make_door(hinge_position: Vector3) -> DoorInteractable:
	var door := DoorInteractable.new()
	door.position = hinge_position
	var panel_size := Vector3(DOOR_WIDTH, DOOR_HEIGHT, 0.06)
	var panel_material := _make_material(Color(0.36, 0.42, 0.4), 0.7)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = panel_size
	mesh.material = panel_material
	mesh_instance.mesh = mesh
	mesh_instance.position = Vector3(DOOR_WIDTH * 0.5, DOOR_HEIGHT * 0.5, 0.0)
	door.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = panel_size
	collision.shape = shape
	collision.position = mesh_instance.position
	door.add_child(collision)
	return door


func _fill_box(body: CollisionObject3D, size: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	mesh_instance.mesh = mesh
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)


func _flicker_corridor_light() -> void:
	var tween := create_tween()
	tween.tween_property(_corridor_light, "light_energy", 0.1, 0.05)
	tween.tween_property(_corridor_light, "light_energy", _corridor_base_energy, 0.06)
	tween.tween_property(_corridor_light, "light_energy", 0.25, 0.05)
	tween.tween_property(_corridor_light, "light_energy", _corridor_base_energy, 0.08)
