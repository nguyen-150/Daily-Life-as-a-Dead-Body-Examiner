class_name MorgueDoor
extends DoorInteractable
## DoorInteractable plus sound effects. Build the panel as children; the node origin is the hinge.

@export var door_width: float = 1.0

var _sfx: AudioStreamPlayer3D


func _ready() -> void:
	super()
	_sfx = AudioStreamPlayer3D.new()
	_sfx.name = "DoorSound"
	_sfx.position = Vector3(door_width * 0.5, 1.0, 0.0)
	_sfx.unit_size = 4.0
	_sfx.max_distance = 20.0
	_sfx.volume_db = -6.0
	add_child(_sfx)


func unlock() -> void:
	locked = false


func _on_interact(interactor: Node) -> void:
	var was_open := is_open
	super(interactor)
	if locked:
		_play(&"door_rattle")
	elif is_open != was_open:
		_play(&"door_thud")


func _play(key: StringName) -> void:
	if _sfx == null:
		return
	_sfx.stream = ProceduralAudio.get_stream(key)
	_sfx.play()
