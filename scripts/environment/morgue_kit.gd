class_name MorgueKit
extends RefCounted
## Base class for the room builders. Provides box/cylinder/label helpers, interactable prop
## factories and the asset-replacement hook.
##
## Asset replacement: any prop made with make_interactable() or make_static_prop() checks for
## res://assets/models/<prop_id>.tscn. If it exists, that scene is instanced as the visual and the
## placeholder boxes are skipped. Collision and gameplay behaviour stay in code, so no gameplay
## script has to change. See assets/README.md.

const WALL_HEIGHT := MorgueLayout.WALL_HEIGHT
const MODEL_OVERRIDE_DIR := "res://assets/models/"
const OVERRIDE_META := &"visual_overridden"

var root: Node3D
var mats: MorgueMaterials


func setup(p_root: Node3D, p_mats: MorgueMaterials) -> void:
	root = p_root
	mats = p_mats


## Overridden by each room builder.
func build() -> void:
	pass


static func yaw_deg_for(normal: Vector3) -> float:
	return rad_to_deg(atan2(normal.x, normal.z))


# --- Geometry ---------------------------------------------------------------

## Axis-aligned box between two world-space corners, parented to `root`.
func solid_box(min_corner: Vector3, max_corner: Vector3, material: Material, collide: bool = true) -> Node3D:
	var size := max_corner - min_corner
	var center := min_corner + size * 0.5
	if collide:
		var body := StaticBody3D.new()
		body.position = center
		add_box(body, Vector3.ZERO, size, material)
		root.add_child(body)
		return body
	var instance := add_box(root, center, size, material, false)
	return instance


## Box relative to `parent`. Adds a collision shape when `parent` is a physics body and `collide` is true.
func add_box(parent: Node3D, center: Vector3, size: Vector3, material: Material, collide: bool = true,
		rotation_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance: MeshInstance3D = null
	if not parent.has_meta(OVERRIDE_META):
		instance = MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = size
		mesh.material = material
		instance.mesh = mesh
		instance.position = center
		instance.rotation_degrees = rotation_deg
		parent.add_child(instance)
	if collide and parent is CollisionObject3D:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = center
		collision.rotation_degrees = rotation_deg
		parent.add_child(collision)
	return instance


func add_cylinder(parent: Node3D, center: Vector3, radius: float, height: float, material: Material,
		collide: bool = true, rotation_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance: MeshInstance3D = null
	if not parent.has_meta(OVERRIDE_META):
		instance = MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 16
		mesh.rings = 1
		mesh.material = material
		instance.mesh = mesh
		instance.position = center
		instance.rotation_degrees = rotation_deg
		parent.add_child(instance)
	if collide and parent is CollisionObject3D:
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = center
		collision.rotation_degrees = rotation_deg
		parent.add_child(collision)
	return instance


## Text that faces along `normal` (horizontal). `text_height` is the font size in metres.
func add_label(parent: Node3D, text: String, position: Vector3, normal: Vector3, text_height: float,
		color: Color = Color(0.78, 0.83, 0.81)) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.pixel_size = text_height / 48.0
	label.outline_size = 0
	label.modulate = color
	label.double_sided = false
	label.position = position
	label.rotation.y = atan2(normal.x, normal.z)
	parent.add_child(label)
	return label


## A flat plate with text, mounted on a wall face. `face_point` is on the wall surface.
func add_wall_sign(face_point: Vector3, normal: Vector3, text: String, plate_size: Vector2,
		text_height: float, plate_material: Material = null, text_color: Color = Color(0.86, 0.9, 0.88)) -> Node3D:
	var holder := Node3D.new()
	holder.position = face_point
	holder.rotation.y = atan2(normal.x, normal.z)
	var material: Material = plate_material if plate_material != null else mats.plate_blue
	add_box(holder, Vector3(0.0, 0.0, 0.01), Vector3(plate_size.x, plate_size.y, 0.02), material, false)
	add_label(holder, text, Vector3(0.0, 0.0, 0.0225), Vector3(0.0, 0.0, 1.0), text_height, text_color)
	root.add_child(holder)
	return holder


# --- Props ------------------------------------------------------------------

## Empty interactable; the caller adds boxes afterwards. It is parented immediately, but nothing
## runs _ready() until the whole stage enters the scene tree, so meshes added later are still
## picked up by the highlight system.
func make_interactable(prop_id: String, display_name: String, verb: String, text: String,
		position: Vector3, yaw_deg: float = 0.0, parent: Node3D = null) -> Interactable:
	var body := Interactable.new()
	body.name = prop_id.to_pascal_case()
	body.display_name = display_name
	body.prompt_verb = verb
	body.description = text
	body.position = position
	body.rotation_degrees.y = yaw_deg
	_apply_visual_override(body, prop_id)
	(parent if parent != null else root).add_child(body)
	return body


func make_static_prop(prop_id: String, position: Vector3, yaw_deg: float = 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = prop_id.to_pascal_case()
	body.position = position
	body.rotation_degrees.y = yaw_deg
	_apply_visual_override(body, prop_id)
	root.add_child(body)
	return body


func _apply_visual_override(body: Node3D, prop_id: String) -> void:
	var path := "%s%s.tscn" % [MODEL_OVERRIDE_DIR, prop_id]
	if not ResourceLoader.exists(path):
		return
	var scene := load(path) as PackedScene
	var visual: Node3D = scene.instantiate() as Node3D if scene != null else null
	if visual == null:
		push_warning("MorgueKit: '%s' exists but is not a usable Node3D scene; using the placeholder." % path)
		return
	visual.name = "Visual"
	body.add_child(visual)
	body.set_meta(OVERRIDE_META, true)


func add_fixture(position: Vector3, color: Color = Color(0.85, 1.0, 0.95), energy: float = 1.5,
		light_range: float = 7.0, tube_length: float = 1.2) -> FluorescentFixture:
	var fixture := FluorescentFixture.new()
	fixture.position = position
	fixture.light_color = color
	fixture.light_energy = energy
	fixture.light_range = light_range
	fixture.tube_length = tube_length
	root.add_child(fixture)
	return fixture


## Wall switch. `face_point` is on the wall surface, `normal` points into the room.
func add_light_switch(face_point: Vector3, normal: Vector3, targets: Array, verb: String = "Toggle lights") -> LightSwitch:
	var wall_switch := LightSwitch.new()
	wall_switch.name = "WallSwitch"
	wall_switch.display_name = "Light switch"
	wall_switch.prompt_verb = verb
	wall_switch.position = face_point
	wall_switch.rotation_degrees.y = yaw_deg_for(normal)
	add_box(wall_switch, Vector3(0.0, 0.0, 0.015), Vector3(0.1, 0.16, 0.03), mats.switch_plate)
	add_box(wall_switch, Vector3(0.0, 0.02, 0.035), Vector3(0.03, 0.05, 0.02), mats.dark_plastic, false)
	wall_switch.setup(targets, true)
	root.add_child(wall_switch)
	return wall_switch


func add_sound(parent: Node, key: StringName, position: Vector3, volume_db: float,
		max_distance: float = 10.0, unit_size: float = 3.0) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.stream = ProceduralAudio.get_stream(key)
	player.position = position
	player.volume_db = volume_db
	player.unit_size = unit_size
	player.max_distance = max_distance
	player.autoplay = true
	parent.add_child(player)
	return player


## Ceiling vent grille with a quiet air-movement sound. `position` is on the ceiling plane.
func add_vent(position: Vector3) -> void:
	solid_box(position + Vector3(-0.3, -0.02, -0.15), position + Vector3(0.3, 0.0, 0.15), mats.steel_dark, false)
	add_sound(root, &"ventilation", position + Vector3(0.0, -0.2, 0.0), -19.0, 9.0, 3.0)
