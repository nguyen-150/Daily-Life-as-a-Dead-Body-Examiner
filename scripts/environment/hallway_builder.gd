class_name HallwayBuilder
extends MorgueKit
## The connecting hallway: lighting, door plates, vents, fire extinguisher and restricted-door signage.

var fixtures: Array[FluorescentFixture] = []


func build() -> void:
	for x in [0.5, 5.5, 10.0]:
		fixtures.append(add_fixture(Vector3(x, WALL_HEIGHT, 0.0), Color(0.8, 0.95, 1.0), 1.3, 5.5, 1.2))
	add_vent(Vector3(2.5, WALL_HEIGHT, 0.0))
	add_vent(Vector3(8.0, WALL_HEIGHT, 0.0))

	# Door plates (hallway side of each wall).
	add_wall_sign(Vector3(1.5, 2.45, -1.2), Vector3(0, 0, 1), "EXAMINATION ROOM", Vector2(1.2, 0.22), 0.075)
	add_wall_sign(Vector3(6.0, 2.45, -1.2), Vector3(0, 0, 1), "COLD STORAGE", Vector2(1.2, 0.22), 0.075)
	add_wall_sign(Vector3(-1.0, 2.45, 1.2), Vector3(0, 0, -1), "OFFICE", Vector2(0.9, 0.22), 0.075)
	add_wall_sign(Vector3(5.0, 2.45, 1.2), Vector3(0, 0, -1), "ADMINISTRATION", Vector2(1.3, 0.22), 0.075)
	add_wall_sign(Vector3(-3.9, 2.45, 0.0), Vector3(1, 0, 0), "RECEPTION / INTAKE", Vector2(1.4, 0.22), 0.07)
	add_wall_sign(Vector3(10.9, 2.45, 0.0), Vector3(-1, 0, 0), "SERVICE ACCESS\nAUTHORIZED STAFF ONLY",
			Vector2(0.95, 0.32), 0.05, mats.plate_red)

	var extinguisher := make_interactable("fire_extinguisher", "Fire extinguisher", "Inspect",
			"A fire extinguisher. The inspection tag is up to date.", Vector3(9.3, 0.0, 1.1),
			yaw_deg_for(Vector3(0, 0, -1)))
	add_cylinder(extinguisher, Vector3(0.0, 0.95, 0.0), 0.075, 0.42, mats.red)
	add_cylinder(extinguisher, Vector3(0.0, 1.2, 0.0), 0.03, 0.08, mats.dark_plastic, false)
	add_box(extinguisher, Vector3(0.0, 0.95, -0.085), Vector3(0.12, 0.05, 0.03), mats.steel_dark, false)
	add_wall_sign(Vector3(9.3, 1.55, 1.2), Vector3(0, 0, -1), "FIRE\nEXTINGUISHER", Vector2(0.4, 0.28), 0.05, mats.plate_red)
