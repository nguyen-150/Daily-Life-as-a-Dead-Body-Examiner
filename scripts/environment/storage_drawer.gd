class_name StorageDrawer
extends Interactable
## A cold-storage drawer. The node sits on the drawer front; local +Z points out into the room.
## Opening slides the whole node (front plate, handle and tray) along local +Z.

@export var drawer_id: String = "A-01"
@export var slide_distance: float = 0.8
@export var slide_time: float = 0.9

var is_open: bool = false

var _closed_position: Vector3
var _tween: Tween
var _sfx: AudioStreamPlayer3D


func _ready() -> void:
	super()
	_closed_position = position
	_sfx = AudioStreamPlayer3D.new()
	_sfx.name = "SlideSound"
	_sfx.stream = ProceduralAudio.get_stream(&"drawer_slide")
	_sfx.volume_db = -8.0
	_sfx.unit_size = 3.0
	_sfx.max_distance = 15.0
	add_child(_sfx)


func get_prompt_text() -> String:
	return "%s drawer %s" % ["Close" if is_open else "Open", drawer_id]


func get_feedback_text() -> String:
	return description if is_open else ""


func _on_interact(_interactor: Node) -> void:
	if _tween != null and _tween.is_running():
		return
	is_open = not is_open
	var target := _closed_position + basis.z * slide_distance if is_open else _closed_position
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "position", target, slide_time)
	if _sfx != null:
		_sfx.play()
