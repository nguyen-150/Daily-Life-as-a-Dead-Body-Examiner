class_name InputBindings
extends RefCounted
## Registers every gameplay input action in code, so project.godot needs no input map.
## Call InputBindings.register_all() once at startup.


static func register_all() -> void:
	_bind_keys(&"move_forward", [KEY_W, KEY_UP])
	_bind_keys(&"move_back", [KEY_S, KEY_DOWN])
	_bind_keys(&"move_left", [KEY_A, KEY_LEFT])
	_bind_keys(&"move_right", [KEY_D, KEY_RIGHT])
	_bind_keys(&"interact", [KEY_E])
	_bind_mouse(&"interact", MOUSE_BUTTON_LEFT)
	_bind_keys(&"case_file", [KEY_TAB])
	_bind_keys(&"pause", [KEY_ESCAPE])


static func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)


static func _bind_keys(action: StringName, keycodes: Array) -> void:
	_ensure_action(action)
	for keycode in keycodes:
		var event := InputEventKey.new()
		event.physical_keycode = keycode as Key
		InputMap.action_add_event(action, event)


static func _bind_mouse(action: StringName, button: MouseButton) -> void:
	_ensure_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
