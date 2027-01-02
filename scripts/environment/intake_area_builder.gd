class_name IntakeAreaBuilder
extends MorgueKit
## Main entrance lobby, reception and body intake area.


func build() -> void:
	_build_entrance_lobby()
	_build_reception()


func _build_entrance_lobby() -> void:
	add_fixture(Vector3(-7.0, WALL_HEIGHT, 4.0), Color(0.85, 1.0, 0.95), 1.3, 5.0, 0.9)
	add_sound(root, &"rain", Vector3(-7.0, 1.6, 5.3), -15.0, 16.0, 3.0)
	solid_box(Vector3(-7.6, 0.0, 4.5), Vector3(-6.4, 0.012, 5.3), mats.rubber, false)  # Door mat.

	# Wet-floor sign: it is raining outside.
	var wet_sign := make_static_prop("wet_floor_sign", Vector3(-6.0, 0.0, 4.6), 20.0)
	add_box(wet_sign, Vector3(0.0, 0.3, 0.09), Vector3(0.32, 0.6, 0.012), mats.yellow, true, Vector3(-14.0, 0.0, 0.0))
	add_box(wet_sign, Vector3(0.0, 0.3, -0.09), Vector3(0.32, 0.6, 0.012), mats.yellow, true, Vector3(14.0, 0.0, 0.0))

	var board := make_interactable("notice_board", "Notice board", "Read notices",
			"Notice board: a fire evacuation plan, a cleaning rota and a laminated card that reads: ALL STAFF MUST SIGN IN AT RECEPTION.",
			Vector3(-8.875, 1.55, 3.9))
	add_box(board, Vector3.ZERO, Vector3(0.05, 0.75, 1.1), mats.plate_board)
	add_box(board, Vector3(0.028, -0.1, -0.3), Vector3(0.006, 0.3, 0.22), mats.paper, false)
	add_box(board, Vector3(0.028, -0.05, 0.0), Vector3(0.006, 0.34, 0.24), mats.paper, false)
	add_box(board, Vector3(0.028, -0.12, 0.32), Vector3(0.006, 0.26, 0.2), mats.yellow, false)
	add_label(board, "STAFF NOTICES", Vector3(0.03, 0.3, 0.0), Vector3(1, 0, 0), 0.06)

	add_wall_sign(Vector3(-7.0, 2.45, 2.6), Vector3(0, 0, 1),
			"HOSPITAL MORTUARY\nBASEMENT LEVEL B1\nSTAFF ONLY", Vector2(1.5, 0.45), 0.08)
	add_wall_sign(Vector3(-7.0, 2.4, 5.4), Vector3(0, 0, -1), "EXIT", Vector2(0.5, 0.2), 0.11,
			mats.sign_green, Color.WHITE)


func _build_reception() -> void:
	var fixture := add_fixture(Vector3(-7.0, WALL_HEIGHT, 0.0), Color(0.85, 1.0, 0.95), 1.6, 8.0, 1.2)
	add_light_switch(Vector3(-4.1, 1.3, 1.0), Vector3(-1, 0, 0), [fixture])
	add_vent(Vector3(-8.5, WALL_HEIGHT, -1.0))
	add_sound(root, &"rain", Vector3(-9.6, 1.6, -0.5), -17.0, 14.0, 3.0)

	# Reception counter and visitor log.
	var counter := make_static_prop("reception_counter", Vector3(-9.0, 0.0, 2.05))
	add_box(counter, Vector3(0.0, 0.5, 0.0), Vector3(1.6, 1.0, 0.7), mats.cabinet_paint)
	add_box(counter, Vector3(0.0, 1.025, -0.02), Vector3(1.7, 0.05, 0.78), mats.wood)
	var visitor_log := make_interactable("visitor_log", "Visitor log", "Read log",
			"The visitor log. The last entry was made three days ago.", Vector3(-8.8, 1.05, 2.0))
	add_box(visitor_log, Vector3(0.0, 0.013, 0.0), Vector3(0.26, 0.025, 0.34), mats.make(Color(0.15, 0.2, 0.3), 0.8))
	add_wall_sign(Vector3(-9.0, 1.85, 2.4), Vector3(0, 0, -1), "RECEPTION", Vector2(1.0, 0.22), 0.1)

	# Waiting bench for visiting family.
	var bench := make_static_prop("waiting_bench", Vector3(-5.4, 0.0, 2.15))
	add_box(bench, Vector3(0.0, 0.45, 0.0), Vector3(1.5, 0.05, 0.4), mats.wood)
	add_box(bench, Vector3(-0.62, 0.22, 0.0), Vector3(0.05, 0.44, 0.36), mats.steel)
	add_box(bench, Vector3(0.62, 0.22, 0.0), Vector3(0.05, 0.44, 0.36), mats.steel)

	# Intake desk and register.
	var desk := make_static_prop("intake_desk", Vector3(-8.6, 0.0, -2.05))
	add_box(desk, Vector3(0.0, 0.46, 0.0), Vector3(2.0, 0.92, 0.7), mats.cabinet_paint)
	add_box(desk, Vector3(0.0, 0.94, 0.0), Vector3(2.08, 0.04, 0.78), mats.steel)
	var register := make_interactable("intake_register", "Intake register", "Read register",
			"The intake register. Every arrival is signed in here before the body goes through to the examination room.",
			Vector3(-8.6, 0.96, -2.0))
	add_box(register, Vector3(0.0, 0.015, 0.0), Vector3(0.28, 0.03, 0.36), mats.make(Color(0.45, 0.18, 0.15), 0.8))
	add_wall_sign(Vector3(-8.6, 1.75, -2.4), Vector3(0, 0, 1), "BODY INTAKE DESK", Vector2(1.3, 0.2), 0.08)
	add_wall_sign(Vector3(-6.2, 1.6, -2.4), Vector3(0, 0, 1),
			"INTAKE PROCEDURE\n1. Check the wristband and body tag\n2. Compare with the case file\n3. Sign the intake register\n4. Report any mismatch to the manager",
			Vector2(2.2, 0.85), 0.055, mats.plate_board)
	add_wall_sign(Vector3(-9.9, 2.4, -0.5), Vector3(1, 0, 0), "AMBULANCE BAY - INTAKE", Vector2(1.4, 0.22), 0.07)

	# Floor marking for the body intake zone.
	var center := MorgueLayout.INTAKE_ZONE_CENTER
	var strips: Array = [
		[Vector3(0.0, 0.0, -1.3), Vector3(2.8, 0.012, 0.08)],
		[Vector3(0.0, 0.0, 1.3), Vector3(2.8, 0.012, 0.08)],
		[Vector3(-1.4, 0.0, 0.0), Vector3(0.08, 0.012, 2.6)],
		[Vector3(1.4, 0.0, 0.0), Vector3(0.08, 0.012, 2.6)],
	]
	for strip in strips:
		var size: Vector3 = strip[1]
		var strip_center: Vector3 = center + (strip[0] as Vector3) + Vector3(0.0, 0.006, 0.0)
		solid_box(strip_center - size * 0.5, strip_center + size * 0.5, mats.yellow, false)
	var zone_label := add_label(root, "BODY INTAKE", center + Vector3(0.0, 0.014, 0.0), Vector3(0, 0, 1), 0.22,
			Color(0.9, 0.78, 0.15))
	zone_label.rotation_degrees.x = -90.0
