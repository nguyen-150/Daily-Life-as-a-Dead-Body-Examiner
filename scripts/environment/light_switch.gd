class_name LightSwitch
extends Interactable
## Wall switch or lamp toggle. Targets are FluorescentFixtures (anything with set_on()) or Light3D nodes.

var is_on: bool = true

var _targets: Array = []
var _click: AudioStreamPlayer3D


func setup(targets: Array, start_on: bool = true) -> void:
	_targets = targets
	is_on = start_on
	_apply()


func _ready() -> void:
	super()
	_click = AudioStreamPlayer3D.new()
	_click.name = "Click"
	_click.stream = ProceduralAudio.get_stream(&"switch_click")
	_click.volume_db = -8.0
	_click.max_distance = 12.0
	add_child(_click)


func get_prompt_text() -> String:
	return "%s (%s)" % [prompt_verb, "on" if is_on else "off"]


func _on_interact(_interactor: Node) -> void:
	is_on = not is_on
	_apply()
	if _click != null:
		_click.play()


func _apply() -> void:
	for target in _targets:
		if not is_instance_valid(target):
			continue
		if target.has_method("set_on"):
			target.call("set_on", is_on)
		elif target is Light3D:
			(target as Light3D).visible = is_on
