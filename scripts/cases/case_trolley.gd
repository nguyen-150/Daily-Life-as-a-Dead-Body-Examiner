class_name CaseTrolley
extends Interactable
## The body transport trolley used by cases. Its look is copied from the morgue's parked trolley
## ("TransportTrolley"), so a replacement model for that prop applies here too.
## It is moved by a scripted glide along waypoints, not by physics. Collision is off while it moves.

signal glide_finished(place: int)

enum Place { INTAKE, EXAM, STORAGE, MOVING }

const SPEED := 1.5
const SURFACE_Y := 0.89

## Tests raise this to shorten glides.
static var speed_scale: float = 1.0

var place: int = Place.INTAKE
var body: BodyActor = null

var _tween: Tween
var _roll: AudioStreamPlayer3D


func build_from(template: Node3D) -> void:
	if template != null:
		for child in template.get_children():
			add_child(child.duplicate())
	else:
		push_warning("CaseTrolley: no template trolley found; using a plain box.")
		CaseProps.add_box(self, Vector3(0.0, 0.85, 0.0), Vector3(0.6, 0.08, 1.9), CaseProps.make_material(Color(0.7, 0.72, 0.74), 0.4))
	_roll = AudioStreamPlayer3D.new()
	_roll.name = "RollSound"
	_roll.stream = ProceduralAudio.get_stream(&"trolley_roll")
	_roll.volume_db = -10.0
	_roll.max_distance = 14.0
	add_child(_roll)


func attach_body(actor: BodyActor) -> void:
	body = actor
	add_child(actor)
	actor.position = Vector3(0.0, SURFACE_Y, 0.0)


## Glide through world-space waypoints with a yaw (degrees) for each.
func glide(destination: int, waypoints: Array, yaws: Array) -> void:
	place = Place.MOVING
	collision_layer = 0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_speed_scale(speed_scale)
	var from := global_position
	var from_yaw := rotation_degrees.y
	for i in waypoints.size():
		var target: Vector3 = waypoints[i]
		var yaw: float = yaws[i]
		var seconds := maxf(from.distance_to(target) / SPEED, absf(yaw - from_yaw) / 90.0 * 0.6)
		seconds = maxf(seconds, 0.05)
		_tween.tween_property(self, "global_position", target, seconds)
		_tween.parallel().tween_property(self, "rotation_degrees:y", yaw, seconds)
		from = target
		from_yaw = yaw
	_tween.tween_callback(_finish.bind(destination))
	_roll.play()


func _finish(destination: int) -> void:
	collision_layer = 1
	place = destination
	_roll.stop()
	glide_finished.emit(destination)
