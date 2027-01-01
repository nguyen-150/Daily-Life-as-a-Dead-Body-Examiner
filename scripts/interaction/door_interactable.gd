class_name DoorInteractable
extends Interactable
## A hinged door. Place this node AT THE HINGE; put the door panel (mesh + collision)
## as children offset from the hinge. Opening rotates the node around its Y axis.

@export var open_angle_degrees: float = -95.0
@export var swing_time: float = 0.7
@export var locked: bool = false
@export_multiline var locked_message: String = "The door is locked."

var is_open: bool = false

var _closed_angle: float = 0.0
var _tween: Tween


func _ready() -> void:
	super()
	_closed_angle = rotation_degrees.y


func get_prompt_text() -> String:
	if locked:
		return "Try door"
	return "Close door" if is_open else "Open door"


func get_feedback_text() -> String:
	return locked_message if locked else ""


func _on_interact(_interactor: Node) -> void:
	if locked:
		return
	if _tween != null and _tween.is_running():
		return
	is_open = not is_open
	var target_angle := _closed_angle + (open_angle_degrees if is_open else 0.0)
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "rotation_degrees:y", target_angle, swing_time)
