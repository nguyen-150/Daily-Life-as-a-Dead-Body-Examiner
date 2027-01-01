class_name GameSettings
extends RefCounted
## Static, persistent player settings (saved to user://settings.cfg).

const SETTINGS_PATH := "user://settings.cfg"
const BASE_RADIANS_PER_PIXEL := 0.0022
const MIN_SENSITIVITY := 0.2
const MAX_SENSITIVITY := 3.0

static var mouse_sensitivity: float = 1.0


static func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	var value: float = config.get_value("controls", "mouse_sensitivity", 1.0)
	set_mouse_sensitivity(value)


static func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("GameSettings: could not save settings (error %d)." % error)


static func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, MIN_SENSITIVITY, MAX_SENSITIVITY)


static func get_radians_per_pixel() -> float:
	return BASE_RADIANS_PER_PIXEL * mouse_sensitivity
