class_name PlayerController
extends CharacterBody3D
## First-person player: WASD movement, mouse look, collision and interaction.
## The body, camera and interaction detector are created in code in _ready().

@export var walk_speed: float = 3.2
@export var acceleration: float = 14.0
@export var deceleration: float = 18.0
@export var gravity: float = 20.0
@export var eye_height: float = 1.6
@export var max_pitch_degrees: float = 85.0
@export var field_of_view: float = 75.0

var input_enabled: bool = true
var camera: Camera3D
var detector: InteractionDetector

var _head: Node3D
var _pitch: float = 0.0


func _ready() -> void:
	collision_layer = 2  # Player layer.
	collision_mask = 1   # Collides with the world.
	_build_body()


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		var sensitivity := GameSettings.get_radians_per_pixel()
		rotate_y(-motion.relative.x * sensitivity)
		var limit := deg_to_rad(max_pitch_degrees)
		_pitch = clampf(_pitch - motion.relative.y * sensitivity, -limit, limit)
		_head.rotation.x = _pitch
	elif event.is_action_pressed(&"interact"):
		detector.try_interact(self)


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if input_enabled:
		var input_vector := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
		direction = (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()

	var target_velocity := direction * walk_speed
	var rate := acceleration if direction != Vector3.ZERO else deceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta

	move_and_slide()


func set_input_enabled(value: bool) -> void:
	input_enabled = value
	detector.enabled = value
	if not value:
		detector.clear_target()


func _build_body() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.7
	collision.shape = capsule
	collision.position = Vector3(0.0, capsule.height * 0.5, 0.0)
	add_child(collision)

	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0.0, eye_height, 0.0)
	add_child(_head)

	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = field_of_view
	camera.near = 0.05
	camera.current = true
	_head.add_child(camera)

	detector = InteractionDetector.new()
	detector.name = "InteractionDetector"
	detector.excluded_bodies = [get_rid()]
	camera.add_child(detector)
