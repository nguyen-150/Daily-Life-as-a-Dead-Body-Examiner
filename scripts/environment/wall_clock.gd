class_name WallClock
extends Interactable
## Analogue wall clock. The node origin is the wall contact point; the face points along local +Z.
## Later milestones can drive it with set_time(hour, minute).

@export var hours: int = MorgueLayout.SHIFT_START_HOUR
@export var minutes: int = MorgueLayout.SHIFT_START_MINUTE

var _hour_pivot: Node3D
var _minute_pivot: Node3D


func _ready() -> void:
	_build()
	super()
	set_time(hours, minutes)


func get_feedback_text() -> String:
	var hour_12 := hours % 12
	if hour_12 == 0:
		hour_12 = 12
	return "The wall clock reads %d:%02d %s." % [hour_12, minutes, "PM" if hours >= 12 else "AM"]


func set_time(new_hours: int, new_minutes: int) -> void:
	hours = new_hours
	minutes = new_minutes
	if _hour_pivot == null:
		return
	_hour_pivot.rotation_degrees.z = -((hours % 12) * 30.0 + minutes * 0.5)
	_minute_pivot.rotation_degrees.z = -(minutes * 6.0)


func _build() -> void:
	var rim_material := _material(Color(0.08, 0.08, 0.09))
	var face_material := _material(Color(0.88, 0.88, 0.82))
	var hand_material := _material(Color(0.04, 0.04, 0.04))

	_add_cylinder(0.22, 0.03, 0.015, rim_material)
	_add_cylinder(0.2, 0.04, 0.02, face_material)

	for i in 12:
		var angle := deg_to_rad(i * 30.0)
		var tick := _add_box(Vector3(sin(angle) * 0.17, cos(angle) * 0.17, 0.042), Vector3(0.012, 0.03, 0.004), hand_material)
		tick.rotation_degrees.z = -i * 30.0

	_hour_pivot = Node3D.new()
	_hour_pivot.position = Vector3(0.0, 0.0, 0.048)
	add_child(_hour_pivot)
	_add_box_to(_hour_pivot, Vector3(0.0, 0.05, 0.0), Vector3(0.016, 0.11, 0.006), hand_material)

	_minute_pivot = Node3D.new()
	_minute_pivot.position = Vector3(0.0, 0.0, 0.055)
	add_child(_minute_pivot)
	_add_box_to(_minute_pivot, Vector3(0.0, 0.075, 0.0), Vector3(0.01, 0.16, 0.005), hand_material)

	var shape := CylinderShape3D.new()
	shape.radius = 0.22
	shape.height = 0.05
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(0.0, 0.0, 0.02)
	collision.rotation_degrees.x = 90.0
	add_child(collision)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.6
	return material


func _add_cylinder(radius: float, height: float, z: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = material
	instance.mesh = mesh
	instance.position = Vector3(0.0, 0.0, z)
	instance.rotation_degrees.x = 90.0
	add_child(instance)


func _add_box(center: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	return _add_box_to(self, center, size, material)


func _add_box_to(parent: Node3D, center: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	instance.mesh = mesh
	instance.position = center
	parent.add_child(instance)
	return instance
