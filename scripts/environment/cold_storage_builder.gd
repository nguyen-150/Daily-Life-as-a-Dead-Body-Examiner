class_name ColdStorageBuilder
extends MorgueKit
## Cold storage room: two banks of metal drawers, labelling, refrigeration unit and industrial lighting.

const PITCH := 0.95
const BANK_DEPTH := 1.0
const BANK_HEIGHT := 1.85
const ROW_Y0 := 0.42
const ROW_PITCH := 0.56


func build() -> void:
	var fixture := add_fixture(Vector3(6.0, WALL_HEIGHT, -4.2), Color(0.72, 0.88, 1.0), 1.5, 7.5, 1.5)
	add_light_switch(Vector3(3.5, 1.3, -1.4), Vector3(0, 0, -1), [fixture])
	add_vent(Vector3(4.0, WALL_HEIGHT, -3.0))

	# Bank A on the north wall (A-01 to A-12), bank B on the east wall (B-01 to B-06).
	_build_bank("A", Vector3(3.975, 0.0, -5.9), Vector3(0, 0, 1), 4, 3)
	_build_bank("B", Vector3(7.9, 0.0, -5.45), Vector3(-1, 0, 0), 2, 3)
	add_wall_sign(Vector3(5.4, 2.35, -6.9), Vector3(0, 0, 1), "COLD STORAGE BANK A\nDRAWERS A-01 TO A-12",
			Vector2(2.4, 0.38), 0.07)
	add_wall_sign(Vector3(8.9, 2.35, -4.975), Vector3(-1, 0, 0), "BANK B\nB-01 TO B-06",
			Vector2(1.5, 0.35), 0.07)

	_build_temperature_panel()
	_build_refrigeration_unit()

	# Floor drain channel.
	solid_box(Vector3(5.95, 0.0, -5.0), Vector3(6.05, 0.004, -1.6), mats.black, false)


## `first_center` is the leftmost column centre on the bank face at floor level, as seen from
## the room. `normal` points from the bank into the room.
func _build_bank(prefix: String, first_center: Vector3, normal: Vector3, columns: int, rows: int) -> void:
	var yaw := yaw_deg_for(normal)
	var across := Vector3.UP.cross(normal)   # Left to right as seen from the room.
	var body_center_y := BANK_HEIGHT * 0.5

	var body := StaticBody3D.new()
	body.name = "DrawerBank" + prefix
	body.position = first_center + across * (PITCH * float(columns - 1) * 0.5) - normal * (BANK_DEPTH * 0.5) \
			+ Vector3(0.0, body_center_y, 0.0)
	body.rotation_degrees.y = yaw
	add_box(body, Vector3.ZERO, Vector3(PITCH * float(columns) + 0.1, BANK_HEIGHT, BANK_DEPTH), mats.steel_dark)
	root.add_child(body)

	var index := 1
	for row in range(rows - 1, -1, -1):
		var row_y := ROW_Y0 + ROW_PITCH * float(row)
		for column in columns:
			var drawer_id := "%s-%02d" % [prefix, index]
			index += 1
			var local_x := (float(column) - float(columns - 1) * 0.5) * PITCH
			# Dark recess that shows when the drawer is pulled out.
			add_box(body, Vector3(local_x, row_y - body_center_y, BANK_DEPTH * 0.5 + 0.002),
					Vector3(0.8, 0.45, 0.012), mats.black, false)

			var drawer := StorageDrawer.new()
			drawer.name = "Drawer" + drawer_id.replace("-", "")
			drawer.drawer_id = drawer_id
			drawer.display_name = "Drawer " + drawer_id
			drawer.description = "Drawer %s is empty. The steel tray is clean and very cold." % drawer_id
			drawer.position = first_center + across * (PITCH * float(column)) + Vector3(0.0, row_y, 0.0)
			drawer.rotation_degrees.y = yaw
			add_box(drawer, Vector3(0.0, 0.0, 0.025), Vector3(0.85, 0.5, 0.05), mats.steel)
			add_box(drawer, Vector3(0.0, -0.1, 0.07), Vector3(0.3, 0.03, 0.04), mats.steel_dark, false)
			add_box(drawer, Vector3(0.0, -0.12, -0.45), Vector3(0.78, 0.03, 0.95), mats.steel_dark, false)
			add_label(drawer, drawer_id, Vector3(0.0, 0.15, 0.0515), Vector3(0, 0, 1), 0.07, Color(0.12, 0.14, 0.15))
			root.add_child(drawer)


func _build_temperature_panel() -> void:
	var panel := make_interactable("temperature_panel", "Temperature panel", "Read display",
			"The cold storage display reads 3.8 degrees Celsius. All drawers are within the normal range.",
			Vector3(7.6, 1.5, -1.4), yaw_deg_for(Vector3(0, 0, -1)))
	add_box(panel, Vector3(0.0, 0.0, 0.02), Vector3(0.3, 0.22, 0.04), mats.dark_plastic)
	add_box(panel, Vector3(0.0, 0.0, 0.041), Vector3(0.24, 0.12, 0.004), mats.screen, false)
	add_label(panel, "3.8 C", Vector3(0.0, 0.0, 0.044), Vector3(0, 0, 1), 0.07, Color(0.6, 1.0, 0.7))


func _build_refrigeration_unit() -> void:
	var unit := make_interactable("refrigeration_unit", "Refrigeration unit", "Inspect",
			"The refrigeration unit hums steadily. A gauge shows normal operating pressure.",
			Vector3(8.45, 0.0, -2.5))
	add_box(unit, Vector3(0.0, 0.8, 0.0), Vector3(0.8, 1.6, 0.9), mats.steel_dark)
	for i in 5:
		add_box(unit, Vector3(-0.405, 0.4 + 0.2 * float(i), 0.0), Vector3(0.01, 0.04, 0.7), mats.black, false)
	add_box(unit, Vector3(-0.405, 1.4, 0.0), Vector3(0.01, 0.14, 0.14), mats.plastic_white, false)
	add_sound(unit, &"compressor", Vector3(0.0, 1.0, 0.0), -20.0, 10.0, 2.5)
