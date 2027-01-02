class_name MorgueAmbience
extends Node3D
## Global (non-positional) ambience: the distant hospital rumble and an occasional far-off thump.
## Room-specific sounds (vents, rain, fluorescent hum, refrigeration) live with their props.

var _rumble: AudioStreamPlayer
var _thump: AudioStreamPlayer3D
var _thump_timer: float = 25.0


func _ready() -> void:
	_rumble = AudioStreamPlayer.new()
	_rumble.name = "DistantHospitalRumble"
	_rumble.stream = ProceduralAudio.get_stream(&"rumble")
	_rumble.volume_db = -34.0
	_rumble.autoplay = true
	add_child(_rumble)

	_thump = AudioStreamPlayer3D.new()
	_thump.name = "DistantThump"
	_thump.stream = ProceduralAudio.get_stream(&"distant_thump")
	_thump.position = Vector3(0.0, 6.0, -12.0)
	_thump.volume_db = -20.0
	_thump.unit_size = 12.0
	_thump.max_distance = 80.0
	add_child(_thump)


func _process(delta: float) -> void:
	_thump_timer -= delta
	if _thump_timer <= 0.0:
		_thump_timer = randf_range(25.0, 60.0)
		_thump.play()
