class_name ExamRoomBuilder
extends MorgueKit
## Main examination room: table, overhead lamp, transport trolley, cabinets, sink and wall equipment.


func build() -> void:
	var front := add_fixture(Vector3(-2.0, WALL_HEIGHT, -4.2), Color(0.85, 1.0, 0.95), 1.2, 6.5, 1.2)
	var back := add_fixture(Vector3(1.4, WALL_HEIGHT, -4.2), Color(0.85, 1.0, 0.95), 1.2, 6.5, 1.2)
	add_light_switch(Vector3(2.5, 1.3, -1.4), Vector3(0, 0, -1), [front, back])
	add_vent(Vector3(-2.0, WALL_HEIGHT, -5.8))
	add_wall_sign(Vector3(-0.6, 2.4, -6.9), Vector3(0, 0, 1),
			"EXAMINATION ROOM\nGloves and apron must be worn", Vector2(1.7, 0.3), 0.06)

	_build_table()
	_build_exam_lamp()
	build_trolley(MorgueLayout.TROLLEY_PARK_POSITION, 0.0)
	_build_cabinet("supply_cabinet", "Supply cabinet",
			"A supply cabinet stocked with gloves, body bags, labels and cleaning supplies.", -3.0)
	_build_cabinet("tag_cabinet", "Tag cabinet",
			"A second cabinet for identification tags, spare wristbands and blank forms.", -1.5)
	_build_sink_counter()
	_build_wall_equipment()

	# Rolling stool, waste bin and floor drain.
	var stool := make_static_prop("rolling_stool", Vector3(-2.2, 0.0, -3.0))
	add_cylinder(stool, Vector3(0.0, 0.5, 0.0), 0.17, 0.05, mats.dark_plastic)
	add_cylinder(stool, Vector3(0.0, 0.27, 0.0), 0.03, 0.4, mats.steel_dark, false)
	add_cylinder(stool, Vector3(0.0, 0.03, 0.0), 0.22, 0.03, mats.steel_dark, false)
	var bin := make_static_prop("biohazard_bin", Vector3(2.6, 0.0, -2.0))
	add_cylinder(bin, Vector3(0.0, 0.3, 0.0), 0.2, 0.6, mats.red)
	var drain_position := MorgueLayout.EXAM_TABLE_POSITION
	add_cylinder(root, drain_position + Vector3(0.0, 0.003, 0.0), 0.12, 0.006, mats.black, false)


func _build_table() -> void:
	var table := make_interactable("exam_table", "Examination table", "Inspect",
			"A stainless steel examination table. The surface is cold and spotless. Nothing is on it yet.",
			MorgueLayout.EXAM_TABLE_POSITION)
	add_box(table, Vector3(0.0, 0.9, 0.0), Vector3(2.0, 0.05, 0.72), mats.steel)
	add_box(table, Vector3(0.0, 0.94, 0.345), Vector3(2.0, 0.03, 0.03), mats.steel, false)
	add_box(table, Vector3(0.0, 0.94, -0.345), Vector3(2.0, 0.03, 0.03), mats.steel, false)
	add_box(table, Vector3(0.0, 0.9275, 0.0), Vector3(1.8, 0.004, 0.06), mats.steel_dark, false)  # Drain channel.
	add_box(table, Vector3(0.0, 0.425, 0.0), Vector3(0.35, 0.85, 0.3), mats.steel_dark)
	add_box(table, Vector3(0.0, 0.03, 0.0), Vector3(1.3, 0.06, 0.5), mats.steel_dark)


func _build_exam_lamp() -> void:
	var table_position := MorgueLayout.EXAM_TABLE_POSITION
	solid_box(Vector3(table_position.x - 0.025, 2.05, table_position.z - 0.025),
			Vector3(table_position.x + 0.025, WALL_HEIGHT, table_position.z + 0.025), mats.steel_dark, false)
	var lamp := LightSwitch.new()
	lamp.name = "ExaminationLamp"
	lamp.display_name = "Examination lamp"
	lamp.prompt_verb = "Toggle examination lamp"
	lamp.position = Vector3(table_position.x, 2.0, table_position.z)
	add_box(lamp, Vector3.ZERO, Vector3(0.55, 0.08, 0.55), mats.steel)
	add_box(lamp, Vector3(0.0, -0.045, 0.0), Vector3(0.4, 0.01, 0.4), mats.plastic_white, false)
	var spot := SpotLight3D.new()
	spot.name = "LampLight"
	spot.position = Vector3(0.0, -0.06, 0.0)
	spot.rotation_degrees.x = -90.0
	spot.light_color = Color(0.95, 1.0, 0.98)
	spot.light_energy = 3.0
	spot.spot_range = 4.0
	spot.spot_angle = 45.0
	spot.shadow_enabled = true
	lamp.add_child(spot)
	lamp.setup([spot], false)
	root.add_child(lamp)


## Reusable by later milestones: a body transport trolley. Its long axis is local Z.
func build_trolley(position: Vector3, yaw_deg: float) -> Interactable:
	var trolley := make_interactable("transport_trolley", "Transport trolley", "Inspect",
			"A stainless steel body transport trolley. Its wheels roll smoothly.", position, yaw_deg)
	add_box(trolley, Vector3(0.0, 0.82, 0.0), Vector3(0.62, 0.04, 1.9), mats.steel)
	add_box(trolley, Vector3(0.0, 0.865, 0.0), Vector3(0.56, 0.05, 1.8), mats.mattress)
	add_box(trolley, Vector3(0.0, 0.3, 0.0), Vector3(0.5, 0.04, 1.7), mats.steel_dark)
	for side in [-1.0, 1.0]:
		add_box(trolley, Vector3(0.31 * side, 0.87, 0.0), Vector3(0.03, 0.08, 1.7), mats.steel, false)
		for end in [-1.0, 1.0]:
			add_box(trolley, Vector3(0.23 * side, 0.55, 0.78 * end), Vector3(0.04, 0.5, 0.04), mats.steel_dark, false)
			add_cylinder(trolley, Vector3(0.25 * side, 0.06, 0.75 * end), 0.06, 0.035, mats.rubber, false,
					Vector3(0.0, 0.0, 90.0))
		add_box(trolley, Vector3(0.23 * side, 1.0, 0.92), Vector3(0.03, 0.3, 0.03), mats.steel, false)
	add_box(trolley, Vector3(0.0, 1.15, 0.92), Vector3(0.5, 0.03, 0.03), mats.steel, false)
	return trolley


func _build_cabinet(prop_id: String, display_name: String, text: String, x: float) -> void:
	var cabinet := make_interactable(prop_id, display_name, "Inspect", text, Vector3(x, 0.0, -6.65))
	add_box(cabinet, Vector3(0.0, 0.95, 0.0), Vector3(1.4, 1.9, 0.5), mats.cabinet_paint)
	add_box(cabinet, Vector3(-0.35, 1.35, 0.256), Vector3(0.62, 1.25, 0.012), mats.glass, false)
	add_box(cabinet, Vector3(0.35, 1.35, 0.256), Vector3(0.62, 1.25, 0.012), mats.glass, false)
	add_box(cabinet, Vector3(0.0, 0.3, 0.256), Vector3(1.3, 0.5, 0.012), mats.steel, false)
	add_box(cabinet, Vector3(-0.05, 1.0, 0.27), Vector3(0.02, 0.2, 0.02), mats.steel_dark, false)
	add_box(cabinet, Vector3(0.05, 1.0, 0.27), Vector3(0.02, 0.2, 0.02), mats.steel_dark, false)


func _build_sink_counter() -> void:
	var station := make_interactable("hand_wash_station", "Hand-wash station", "Inspect",
			"A hand-wash station with a soap dispenser and paper towels. The taps are stiff from years of use.",
			Vector3(0.4, 0.0, -6.6))
	add_box(station, Vector3(0.0, 0.44, 0.0), Vector3(1.8, 0.88, 0.6), mats.steel)
	add_box(station, Vector3(0.0, 0.9, 0.0), Vector3(1.82, 0.04, 0.62), mats.steel)
	add_box(station, Vector3(0.0, 0.921, 0.0), Vector3(0.5, 0.004, 0.4), mats.black, false)
	add_cylinder(station, Vector3(0.0, 1.05, -0.2), 0.015, 0.25, mats.steel_dark, false)
	add_box(station, Vector3(0.0, 1.17, -0.12), Vector3(0.02, 0.02, 0.17), mats.steel_dark, false)
	add_box(station, Vector3(-0.4, 1.35, -0.2), Vector3(0.07, 0.16, 0.07), mats.plastic_white)
	add_box(station, Vector3(0.5, 1.35, -0.16), Vector3(0.3, 0.35, 0.15), mats.plastic_white)


func _build_wall_equipment() -> void:
	# X-ray viewer on the west wall. Local +Z faces east.
	var viewer := make_interactable("xray_viewer", "X-ray viewer", "Inspect",
			"A wall-mounted light box for viewing X-ray films. It is switched off.",
			Vector3(-3.9, 1.5, -4.2), 90.0)
	add_box(viewer, Vector3(0.0, 0.0, 0.025), Vector3(0.7, 0.5, 0.05), mats.steel_dark)
	add_box(viewer, Vector3(0.0, 0.0, 0.052), Vector3(0.62, 0.42, 0.004), mats.plastic_white, false)

	var shelf := make_interactable("instrument_shelf", "Instrument shelf", "Inspect",
			"Clean instruments sit in sealed trays. Each one is labelled with the date it was sterilized.",
			Vector3(-3.9, 1.15, -5.6), 90.0)
	add_box(shelf, Vector3(0.0, 0.0, 0.14), Vector3(1.0, 0.04, 0.28), mats.steel)
	add_box(shelf, Vector3(-0.4, -0.08, 0.02), Vector3(0.04, 0.14, 0.04), mats.steel_dark, false)
	add_box(shelf, Vector3(0.4, -0.08, 0.02), Vector3(0.04, 0.14, 0.04), mats.steel_dark, false)
	add_box(shelf, Vector3(-0.2, 0.03, 0.14), Vector3(0.3, 0.02, 0.2), mats.plastic_white, false)
	add_box(shelf, Vector3(0.2, 0.03, 0.14), Vector3(0.3, 0.02, 0.2), mats.plastic_white, false)
