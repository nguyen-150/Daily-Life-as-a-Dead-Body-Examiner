class_name OfficeBuilder
extends MorgueKit
## Employee office: desk with computer, telephone, radio, paperwork, lamp and handgun, plus
## filing cabinets, wall clock and security monitor.

const DESK_TOP_Y := 0.76


func build() -> void:
	var fixture := add_fixture(Vector3(-1.0, WALL_HEIGHT, 3.65), Color(0.85, 1.0, 0.95), 1.5, 7.0, 1.2)
	add_light_switch(Vector3(-0.2, 1.3, 1.4), Vector3(0, 0, 1), [fixture])

	# Worn rug (visual only).
	solid_box(Vector3(-0.6, 0.0, 3.9), Vector3(1.4, 0.01, 5.0), mats.make(Color(0.17, 0.22, 0.2), 1.0), false)

	_build_desk()
	_build_desk_items()
	_build_chair_and_bin()
	_build_filing_cabinets()
	_build_wall_items()


func _build_desk() -> void:
	var desk := make_static_prop("desk", MorgueLayout.DESK_POSITION)
	add_box(desk, Vector3(0.0, 0.74, 0.0), Vector3(2.0, 0.04, 0.8), mats.wood)
	add_box(desk, Vector3(-0.96, 0.36, 0.0), Vector3(0.04, 0.72, 0.78), mats.wood)
	add_box(desk, Vector3(0.96, 0.36, 0.0), Vector3(0.04, 0.72, 0.78), mats.wood)
	add_box(desk, Vector3(0.0, 0.45, 0.38), Vector3(1.92, 0.5, 0.03), mats.wood)
	add_box(desk, Vector3(0.7, 0.33, 0.0), Vector3(0.5, 0.66, 0.7), mats.wood)


func _build_desk_items() -> void:
	# Old computer: CRT monitor, keyboard and beige tower. The screen faces north, towards the player.
	var computer := make_interactable("computer", "Computer", "Inspect",
			"An old hospital records terminal. The screen reads: MORTUARY RECORDS SYSTEM. No cases are queued yet.",
			Vector3(0.35, 0.0, 5.6))
	add_box(computer, Vector3(0.0, 0.79, 0.0), Vector3(0.25, 0.06, 0.2), mats.beige)
	add_box(computer, Vector3(0.0, DESK_TOP_Y + 0.2, 0.0), Vector3(0.42, 0.36, 0.34), mats.beige)
	add_box(computer, Vector3(0.0, DESK_TOP_Y + 0.18, 0.2), Vector3(0.28, 0.26, 0.08), mats.beige, false)
	add_box(computer, Vector3(0.0, DESK_TOP_Y + 0.21, -0.175), Vector3(0.32, 0.26, 0.01), mats.screen, false)
	add_label(computer, "MORTUARY RECORDS SYSTEM\nVersion 3.1 - Basement Unit B1\n\nLogged in: NIGHT ATTENDANT\nCases waiting: 0",
			Vector3(0.0, DESK_TOP_Y + 0.21, -0.182), Vector3(0, 0, -1), 0.02, Color(0.55, 1.0, 0.65))
	add_box(computer, Vector3(0.0, 0.7725, -0.32), Vector3(0.44, 0.025, 0.15), mats.beige)
	add_box(computer, Vector3(-0.55, 0.21, -0.05), Vector3(0.2, 0.42, 0.45), mats.beige)

	var phone := make_interactable("telephone", "Telephone", "Inspect",
			"A landline telephone with a worn handset. A label on the base reads: MANAGER - EXT. 100.",
			Vector3(1.1, DESK_TOP_Y, 5.3))
	add_box(phone, Vector3(0.0, 0.025, 0.0), Vector3(0.2, 0.05, 0.24), mats.beige)
	add_box(phone, Vector3(0.0, 0.07, 0.0), Vector3(0.06, 0.035, 0.22), mats.beige)
	add_box(phone, Vector3(0.0, 0.056, 0.05), Vector3(0.09, 0.01, 0.09), mats.dark_plastic, false)

	var radio := make_interactable("two_way_radio", "Two-way radio", "Inspect",
			"A two-way radio in its charging cradle. Faint static hisses from the speaker.",
			Vector3(-0.4, DESK_TOP_Y, 5.45))
	add_box(radio, Vector3(0.0, 0.015, 0.0), Vector3(0.1, 0.03, 0.08), mats.dark_plastic)
	add_box(radio, Vector3(0.0, 0.115, 0.0), Vector3(0.065, 0.17, 0.035), mats.dark_plastic)
	add_box(radio, Vector3(0.02, 0.26, 0.0), Vector3(0.01, 0.12, 0.01), mats.dark_plastic, false)
	add_box(radio, Vector3(0.0, 0.13, -0.0195), Vector3(0.04, 0.05, 0.004), mats.steel_dark, false)
	add_box(radio, Vector3(0.02, 0.18, -0.0195), Vector3(0.008, 0.008, 0.004), mats.sign_green, false)
	add_sound(radio, &"radio_static", Vector3(0.0, 0.12, 0.0), -30.0, 4.0, 1.0)

	var note := make_interactable("note", "Note", "Read note",
			"A handwritten note: \"Night shift reminder: if anything does not match, stop the process and contact the manager.\"",
			Vector3(-0.05, DESK_TOP_Y, 5.3), 12.0)
	add_box(note, Vector3(0.0, 0.003, 0.0), Vector3(0.21, 0.006, 0.3), mats.paper)

	var paperwork := make_interactable("paperwork", "Paperwork", "Look at paperwork",
			"A stack of blank intake forms, the staff rota and a laminated procedure sheet. Nothing needs your attention yet.",
			Vector3(0.95, DESK_TOP_Y, 5.68))
	add_box(paperwork, Vector3(0.0, 0.01, 0.0), Vector3(0.24, 0.02, 0.32), mats.paper)
	add_box(paperwork, Vector3(0.0, 0.03, 0.0), Vector3(0.23, 0.02, 0.31), mats.paper, true, Vector3(0.0, 6.0, 0.0))
	add_box(paperwork, Vector3(0.0, 0.05, 0.0), Vector3(0.22, 0.02, 0.3), mats.make(Color(0.6, 0.5, 0.3), 0.9), true,
			Vector3(0.0, -5.0, 0.0))

	var lamp := LightSwitch.new()
	lamp.name = "DeskLamp"
	lamp.display_name = "Desk lamp"
	lamp.prompt_verb = "Toggle desk lamp"
	lamp.position = Vector3(1.3, DESK_TOP_Y, 5.7)
	add_cylinder(lamp, Vector3(0.0, 0.015, 0.0), 0.07, 0.03, mats.dark_plastic)
	add_box(lamp, Vector3(0.0, 0.15, 0.0), Vector3(0.02, 0.25, 0.02), mats.dark_plastic, false)
	add_box(lamp, Vector3(0.0, 0.3, -0.06), Vector3(0.16, 0.07, 0.12), mats.make(Color(0.2, 0.3, 0.22), 0.6))
	var bulb := OmniLight3D.new()
	bulb.name = "LampLight"
	bulb.position = Vector3(0.0, 0.26, -0.08)
	bulb.light_color = Color(1.0, 0.85, 0.6)
	bulb.light_energy = 0.8
	bulb.omni_range = 3.2
	lamp.add_child(bulb)
	lamp.setup([bulb], true)
	root.add_child(lamp)

	# The old handgun: an environmental prop only. It stays on the desk all shift.
	var handgun := make_interactable("handgun", "Handgun", "Inspect",
			"An old handgun. Its presence in the office feels strangely out of place.",
			Vector3(0.75, DESK_TOP_Y, 5.2), 15.0)
	add_box(handgun, Vector3(0.0, 0.016, 0.0), Vector3(0.2, 0.032, 0.035), mats.dark_plastic)
	add_box(handgun, Vector3(0.105, 0.012, 0.0), Vector3(0.03, 0.02, 0.02), mats.black, false)
	add_box(handgun, Vector3(-0.07, 0.016, 0.065), Vector3(0.04, 0.032, 0.1), mats.wood, true, Vector3(0.0, -15.0, 0.0))


func _build_chair_and_bin() -> void:
	var chair := make_static_prop("office_chair", Vector3(0.4, 0.0, 4.55))
	add_box(chair, Vector3(0.0, 0.47, 0.0), Vector3(0.45, 0.06, 0.45), mats.dark_plastic)
	add_box(chair, Vector3(0.0, 0.78, -0.22), Vector3(0.42, 0.5, 0.05), mats.dark_plastic)
	add_cylinder(chair, Vector3(0.0, 0.25, 0.0), 0.03, 0.4, mats.steel_dark, false)
	add_cylinder(chair, Vector3(0.0, 0.03, 0.0), 0.28, 0.03, mats.steel_dark, false)
	var bin := make_static_prop("waste_bin", Vector3(-1.0, 0.0, 5.65))
	add_cylinder(bin, Vector3(0.0, 0.16, 0.0), 0.14, 0.32, mats.steel_dark)


func _build_filing_cabinets() -> void:
	var labels := ["ARCHIVE A", "ARCHIVE B"]
	var texts := [
		"A filing cabinet. The drawers are labelled DISCHARGES, TRANSFERS and CREMATION AUTHORIZATIONS. All three are locked.",
		"A second filing cabinet labelled ARCHIVE 2019 TO 2024. It is locked.",
	]
	var z_positions := [2.2, 2.8]
	for i in 2:
		var cabinet := make_interactable("filing_cabinet_%s" % ["a", "b"][i], "Filing cabinet", "Inspect",
				texts[i], Vector3(-3.6, 0.0, z_positions[i]), 90.0)
		add_box(cabinet, Vector3(0.0, 0.675, 0.0), Vector3(0.55, 1.35, 0.6), mats.steel_dark)
		for drawer in 3:
			add_box(cabinet, Vector3(0.0, 0.25 + 0.42 * float(drawer), 0.305), Vector3(0.5, 0.38, 0.012), mats.steel, false)
			add_box(cabinet, Vector3(0.0, 0.32 + 0.42 * float(drawer), 0.32), Vector3(0.14, 0.025, 0.02), mats.dark_plastic, false)
		add_label(cabinet, labels[i], Vector3(0.0, 1.05, 0.313), Vector3(0, 0, 1), 0.04, Color(0.12, 0.14, 0.15))


func _build_wall_items() -> void:
	var clock := WallClock.new()
	clock.name = "WallClock"
	clock.display_name = "Wall clock"
	clock.prompt_verb = "Check the time"
	clock.position = Vector3(-3.9, 2.0, 3.6)
	clock.rotation_degrees.y = 90.0
	root.add_child(clock)

	var monitor := make_interactable("security_monitor", "Security monitor", "Inspect",
			"The screen lists four camera feeds: intake, hallway, examination room and cold storage. The picture is too dark to make out.",
			Vector3(1.9, 1.55, 2.2), yaw_deg_for(Vector3(-1, 0, 0)))
	add_box(monitor, Vector3(0.0, 0.0, 0.03), Vector3(0.44, 0.32, 0.06), mats.dark_plastic)
	add_box(monitor, Vector3(0.0, 0.0, 0.0615), Vector3(0.38, 0.26, 0.004), mats.make(Color(0.02, 0.05, 0.04), 0.3), false)
	add_label(monitor, "CAM 1  INTAKE\nCAM 2  HALLWAY\nCAM 3  EXAM\nCAM 4  COLD STORE", Vector3(0.0, 0.0, 0.065),
			Vector3(0, 0, 1), 0.028, Color(0.35, 0.6, 0.45))
