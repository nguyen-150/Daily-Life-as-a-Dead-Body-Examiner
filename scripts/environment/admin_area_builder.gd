class_name AdminAreaBuilder
extends MorgueKit
## Small administrative area: records desk, photocopier, forms rack, archive shelves and a coffee machine.


func build() -> void:
	var fixture := add_fixture(Vector3(5.0, WALL_HEIGHT, 3.6), Color(0.85, 1.0, 0.95), 1.4, 6.5, 1.2)
	add_light_switch(Vector3(5.8, 1.3, 1.4), Vector3(0, 0, 1), [fixture])
	add_vent(Vector3(3.6, WALL_HEIGHT, 4.0))
	add_wall_sign(Vector3(6.0, 2.3, 5.9), Vector3(0, 0, -1), "ADMINISTRATION", Vector2(1.3, 0.22), 0.075)

	_build_records_desk()
	_build_photocopier()
	_build_forms_rack()
	_build_archive_shelves()
	_build_coffee_corner()


func _build_records_desk() -> void:
	var desk := make_interactable("records_desk", "Records desk", "Inspect",
			"A cluttered records desk. The drawers are full of blank forms and spare identification wristbands.",
			Vector3(4.2, 0.0, 5.5))
	add_box(desk, Vector3(0.0, 0.74, 0.0), Vector3(2.0, 0.04, 0.8), mats.wood)
	add_box(desk, Vector3(-0.96, 0.36, 0.0), Vector3(0.04, 0.72, 0.78), mats.wood)
	add_box(desk, Vector3(0.96, 0.36, 0.0), Vector3(0.04, 0.72, 0.78), mats.wood)
	add_box(desk, Vector3(0.0, 0.45, 0.38), Vector3(1.92, 0.5, 0.03), mats.wood)
	add_box(desk, Vector3(-0.3, 0.775, 0.0), Vector3(0.3, 0.03, 0.4), mats.paper, false)
	add_box(desk, Vector3(0.5, 0.8, 0.1), Vector3(0.08, 0.08, 0.08), mats.steel_dark, false)


func _build_photocopier() -> void:
	# Local +Z faces east (into the room).
	var copier := make_interactable("photocopier", "Photocopier", "Inspect",
			"A photocopier. The display reads READY and the tray is half full of hospital letterhead.",
			Vector3(2.5, 0.0, 4.6), 90.0)
	add_box(copier, Vector3(0.0, 0.475, 0.0), Vector3(0.9, 0.95, 0.6), mats.plastic_white)
	add_box(copier, Vector3(0.0, 0.97, 0.0), Vector3(0.85, 0.04, 0.55), mats.beige, false)
	add_box(copier, Vector3(0.0, 0.8, 0.301), Vector3(0.2, 0.06, 0.004), mats.screen, false)
	add_label(copier, "READY", Vector3(0.0, 0.8, 0.304), Vector3(0, 0, 1), 0.035, Color(0.55, 1.0, 0.65))


func _build_forms_rack() -> void:
	var rack := make_interactable("forms_rack", "Forms rack", "Inspect",
			"Blank forms sorted by type: transfers, cremation authorizations and inspection reports.",
			Vector3(3.3, 1.3, 1.4), yaw_deg_for(Vector3(0, 0, 1)))
	add_box(rack, Vector3.ZERO, Vector3(0.5, 0.7, 0.02), mats.plate_board)
	var pocket_colors := [Color(0.8, 0.8, 0.75), Color(0.75, 0.6, 0.25), Color(0.5, 0.65, 0.75), Color(0.8, 0.8, 0.75)]
	for i in 4:
		add_box(rack, Vector3(0.0, 0.24 - 0.16 * float(i), 0.04), Vector3(0.42, 0.12, 0.05), mats.make(pocket_colors[i], 0.9))


func _build_archive_shelves() -> void:
	# Steel shelving on the east wall; local +Z faces west (into the room).
	var shelves := make_interactable("archive_shelves", "Archive shelves", "Inspect",
			"Box files labelled by year. Older records are kept off-site.",
			Vector3(7.7, 0.0, 4.0), yaw_deg_for(Vector3(-1, 0, 0)))
	for side in [-1.0, 1.0]:
		add_box(shelves, Vector3(0.95 * side, 0.95, 0.0), Vector3(0.04, 1.9, 0.38), mats.steel_dark)
	for level in 5:
		var y := 0.2 + 0.4 * float(level)
		add_box(shelves, Vector3(0.0, y, 0.0), Vector3(1.9, 0.03, 0.38), mats.steel, false)
		if level < 4:
			for file in 6:
				add_box(shelves, Vector3(-0.75 + 0.3 * float(file), y + 0.14, 0.0), Vector3(0.22, 0.25, 0.3), mats.beige, false)


func _build_coffee_corner() -> void:
	var table := make_static_prop("side_table", Vector3(7.3, 0.0, 1.85))
	add_box(table, Vector3(0.0, 0.72, 0.0), Vector3(0.9, 0.04, 0.5), mats.wood)
	add_box(table, Vector3(-0.4, 0.35, 0.0), Vector3(0.04, 0.7, 0.46), mats.wood)
	add_box(table, Vector3(0.4, 0.35, 0.0), Vector3(0.04, 0.7, 0.46), mats.wood)
	var coffee := make_interactable("coffee_machine", "Coffee machine", "Inspect",
			"A small coffee machine. The glass pot is empty and the warming plate is cold.", Vector3(7.5, 0.74, 1.85))
	add_box(coffee, Vector3(0.0, 0.17, -0.05), Vector3(0.22, 0.34, 0.26), mats.dark_plastic)
	add_box(coffee, Vector3(0.0, 0.07, 0.1), Vector3(0.14, 0.14, 0.12), mats.glass, false)
	add_box(table, Vector3(-0.2, 0.775, 0.0), Vector3(0.08, 0.09, 0.08), mats.plastic_white, false)
