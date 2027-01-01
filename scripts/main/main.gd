extends Node3D
## Milestone 1 entry point: builds the test level, spawns the player, HUD and pause menu.

var _level: TestEnvironment
var _player: PlayerController
var _hud: InteractionHud
var _pause_menu: PauseMenu


func _ready() -> void:
	GameSettings.load_settings()
	InputBindings.register_all()

	_level = TestEnvironment.new()
	_level.name = "TestEnvironment"
	add_child(_level)

	_player = PlayerController.new()
	_player.name = "Player"
	_player.position = _level.get_spawn_position()
	add_child(_player)

	_hud = InteractionHud.new()
	_hud.name = "InteractionHud"
	add_child(_hud)

	_pause_menu = PauseMenu.new()
	_pause_menu.name = "PauseMenu"
	add_child(_pause_menu)

	_player.detector.focus_changed.connect(_hud.on_focus_changed)
	_player.detector.interaction_performed.connect(_on_interaction_performed)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_hud.show_message("WASD to move, mouse to look, E or left click to interact. Esc to pause.", 7.0)


func _unhandled_input(event: InputEvent) -> void:
	# If the mouse was released (e.g. after alt-tab), a click captures it again.
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not _pause_menu.is_open:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()


func _on_interaction_performed(_target: Interactable, feedback: String) -> void:
	_hud.show_message(feedback)
