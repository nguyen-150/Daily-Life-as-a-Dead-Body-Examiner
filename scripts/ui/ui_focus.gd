class_name UiFocus
extends RefCounted
## Tracks which full-screen overlay (case file or computer) currently owns the input,
## so only one can be open at a time.

static var _owner: Node = null


static func acquire(node: Node) -> bool:
	if _owner != null and is_instance_valid(_owner) and _owner != node:
		return false
	_owner = node
	return true


static func release(node: Node) -> void:
	if _owner == node:
		_owner = null


static func is_active() -> bool:
	return _owner != null and is_instance_valid(_owner)
