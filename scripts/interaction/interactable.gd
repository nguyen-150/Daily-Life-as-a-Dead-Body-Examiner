class_name Interactable
extends StaticBody3D
## Base class for anything the player can target and interact with.
## Either connect to the `interacted` signal, or subclass and override
## _on_interact(), get_prompt_text() and get_feedback_text().

signal interacted(interactor: Node)

@export var display_name: String = "Object"
@export var prompt_verb: String = "Interact"
@export_multiline var description: String = ""
@export var enabled: bool = true

static var _highlight_material: StandardMaterial3D

var _meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	_collect_meshes(self)


## Text shown after the key hint, e.g. "Open door" -> "[E] Open door".
func get_prompt_text() -> String:
	return prompt_verb


## Text shown at the bottom of the screen after interacting. Empty = nothing shown.
func get_feedback_text() -> String:
	return description


func can_interact() -> bool:
	return enabled


func interact(interactor: Node) -> void:
	if not can_interact():
		return
	_on_interact(interactor)
	interacted.emit(interactor)


func set_focused(focused: bool) -> void:
	var overlay: Material = _get_highlight_material() if focused else null
	for mesh in _meshes:
		if is_instance_valid(mesh):
			mesh.material_overlay = overlay


## Override in subclasses.
func _on_interact(_interactor: Node) -> void:
	pass


func _collect_meshes(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			_meshes.append(child as MeshInstance3D)
		_collect_meshes(child)


static func _get_highlight_material() -> StandardMaterial3D:
	if _highlight_material == null:
		_highlight_material = StandardMaterial3D.new()
		_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_highlight_material.albedo_color = Color(0.6, 1.0, 0.85, 0.2)
	return _highlight_material
