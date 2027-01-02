class_name FluorescentFixture
extends Node3D
## A ceiling fluorescent fixture: glowing tube, shadow-casting light and a faint electrical buzz.
## Position the node on the ceiling plane. Use set_on() / toggle() / flicker().

const GLOW_ENERGY := 2.4

@export var light_color: Color = Color(0.85, 1.0, 0.95)
@export var light_energy: float = 1.5
@export var light_range: float = 7.0
@export var tube_length: float = 1.2
@export var hum_volume_db: float = -26.0

var is_on: bool = true

var _light: OmniLight3D
var _glow_material: StandardMaterial3D
var _hum: AudioStreamPlayer3D
var _flicker_tween: Tween


func _ready() -> void:
	var housing_material := StandardMaterial3D.new()
	housing_material.albedo_color = Color(0.7, 0.72, 0.72)
	housing_material.roughness = 0.6
	_add_mesh(Vector3(0.0, -0.03, 0.0), Vector3(tube_length + 0.1, 0.06, 0.3), housing_material)

	_glow_material = StandardMaterial3D.new()
	_glow_material.albedo_color = light_color.darkened(0.3)
	_glow_material.emission_enabled = true
	_glow_material.emission = light_color
	_glow_material.emission_energy_multiplier = GLOW_ENERGY
	_add_mesh(Vector3(0.0, -0.065, 0.0), Vector3(tube_length, 0.02, 0.22), _glow_material)

	_light = OmniLight3D.new()
	_light.name = "Light"
	_light.position = Vector3(0.0, -0.3, 0.0)
	_light.light_color = light_color
	_light.omni_range = light_range
	_light.shadow_enabled = true
	add_child(_light)

	_hum = AudioStreamPlayer3D.new()
	_hum.name = "Hum"
	_hum.stream = ProceduralAudio.get_stream(&"fluorescent_hum")
	_hum.volume_db = hum_volume_db
	_hum.unit_size = 2.0
	_hum.max_distance = 9.0
	_hum.position = Vector3(0.0, -0.1, 0.0)
	add_child(_hum)

	_apply(1.0 if is_on else 0.0)
	if is_on:
		_hum.play()


func set_on(value: bool) -> void:
	is_on = value
	if _light == null:
		return
	_kill_flicker()
	_apply(1.0 if is_on else 0.0)
	if is_on:
		_hum.play()
	else:
		_hum.stop()


func toggle() -> void:
	set_on(not is_on)


## Quick stutter, then back to normal. Does nothing while the fixture is off.
func flicker() -> void:
	if _light == null or not is_on:
		return
	_kill_flicker()
	_flicker_tween = create_tween()
	_flicker_tween.tween_method(_apply, 1.0, 0.1, 0.05)
	_flicker_tween.tween_method(_apply, 0.1, 1.0, 0.06)
	_flicker_tween.tween_method(_apply, 1.0, 0.25, 0.05)
	_flicker_tween.tween_method(_apply, 0.25, 1.0, 0.08)


func _apply(level: float) -> void:
	_light.light_energy = light_energy * level
	_light.visible = level > 0.001
	_glow_material.emission_energy_multiplier = GLOW_ENERGY * level


func _kill_flicker() -> void:
	if _flicker_tween != null and _flicker_tween.is_valid():
		_flicker_tween.kill()


func _add_mesh(center: Vector3, size: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	instance.mesh = mesh
	instance.position = center
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
