extends Node3D
## Entry point: builds the morgue, spawns the player, HUD, pause menu and the case systems.

const MORGUE_SCENE := preload("res://scenes/morgue/morgue.tscn")

var _level: MorgueEnvironment
var _player: PlayerController
var _hud: InteractionHud
var _pause_menu: PauseMenu
var _manager: CaseManager
var _radio: RadioSystem
var _case_hud: CaseHud
var _computer_ui: ComputerUi
var _case_overlay: CaseFileOverlay
var _case_world: CaseWorld


func _ready() -> void:
	GameSettings.load_settings()
	InputBindings.register_all()

	_level = MORGUE_SCENE.instantiate() as MorgueEnvironment
	_level.name = "Morgue"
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

	_build_case_systems()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_hud.show_message("WASD to move, mouse to look, E or left click to interact. Tab opens the case file. Esc to pause.", 7.0)
	_manager.begin_shift()


func _build_case_systems() -> void:
	_manager = CaseManager.new()
	_manager.name = "CaseManager"
	add_child(_manager)
	_radio = RadioSystem.new()
	_radio.name = "RadioSystem"
	add_child(_radio)
	_manager.radio = _radio

	_case_hud = CaseHud.new()
	_case_hud.name = "CaseHud"
	add_child(_case_hud)
	_case_hud.bind(_manager, _radio)

	_computer_ui = ComputerUi.new()
	_computer_ui.name = "ComputerUi"
	add_child(_computer_ui)
	_computer_ui.setup(_manager)
	_case_overlay = CaseFileOverlay.new()
	_case_overlay.name = "CaseFileOverlay"
	add_child(_case_overlay)
	_case_overlay.setup(_manager)
	for overlay in [_computer_ui, _case_overlay]:
		overlay.opened.connect(_on_overlay_opened)
		overlay.closed.connect(_on_overlay_closed)

	_case_world = CaseWorld.new()
	_case_world.name = "CaseWorld"
	add_child(_case_world)
	_case_world.setup(_manager, _level, _player, _radio, _computer_ui, _case_overlay)


func _unhandled_input(event: InputEvent) -> void:
	# If the mouse was released (e.g. after alt-tab), a click captures it again.
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not _pause_menu.is_open and not UiFocus.is_active():
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()


func _on_interaction_performed(_target: Interactable, feedback: String) -> void:
	_hud.show_message(feedback)


func _on_overlay_opened() -> void:
	_player.set_input_enabled(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_overlay_closed() -> void:
	_player.set_input_enabled(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
