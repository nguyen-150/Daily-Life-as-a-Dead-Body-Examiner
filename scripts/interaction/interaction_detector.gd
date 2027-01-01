class_name InteractionDetector
extends Node3D
## Casts a ray forward from its own transform (parent it to the Camera3D) and tracks
## the Interactable the player is looking at.

signal focus_changed(target: Interactable)
signal interaction_performed(target: Interactable, feedback: String)

@export var reach: float = 2.4
@export_flags_3d_physics var ray_collision_mask: int = 1

var enabled: bool = true
var excluded_bodies: Array[RID] = []
var current_target: Interactable = null


func _physics_process(_delta: float) -> void:
	var target: Interactable = null
	if enabled:
		target = _raycast_for_interactable()
	_set_target(target)


func try_interact(interactor: Node) -> void:
	if not enabled or current_target == null:
		return
	var target := current_target
	target.interact(interactor)
	interaction_performed.emit(target, target.get_feedback_text())
	# The prompt may have changed (e.g. "Open door" -> "Close door").
	focus_changed.emit(target)


func clear_target() -> void:
	_set_target(null)


func _raycast_for_interactable() -> Interactable:
	var from := global_position
	var to := from + (-global_basis.z) * reach
	var query := PhysicsRayQueryParameters3D.create(from, to, ray_collision_mask, excluded_bodies)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return _find_interactable(hit.get("collider") as Node)


func _find_interactable(node: Node) -> Interactable:
	var candidate := node
	while candidate != null:
		if candidate is Interactable:
			var interactable := candidate as Interactable
			return interactable if interactable.can_interact() else null
		candidate = candidate.get_parent()
	return null


func _set_target(target: Interactable) -> void:
	if target == current_target:
		return
	if current_target != null and is_instance_valid(current_target):
		current_target.set_focused(false)
	current_target = target
	if current_target != null:
		current_target.set_focused(true)
	focus_changed.emit(current_target)
