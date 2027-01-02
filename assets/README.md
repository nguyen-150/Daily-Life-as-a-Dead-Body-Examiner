# Asset replacement workflow

All visuals and sounds are generated in code, so the game runs with this folder empty.
To replace a placeholder, add a file here. No gameplay script needs to change.

## 3D models: `assets/models/<prop_id>.tscn`

Any prop created through `make_interactable()` or `make_static_prop()` (see `scripts/environment/morgue_kit.gd`)
or through `CaseProps.apply_override()` (see `scripts/cases/case_props.gd`) checks for
`res://assets/models/<prop_id>.tscn`. If the file exists it is instanced as the prop's visual and the
placeholder boxes are skipped. Collision, prompts and interaction text stay in code.

Rules for a replacement scene:
- The root must be a `Node3D` (no physics body, no collision: those stay in code).
- Its origin must match the placeholder's origin (see the position passed to `make_interactable` in the builder).
- Face local +Z forward, the same as the placeholder. Units are metres.

Prop ids: `exam_table`, `transport_trolley`, `computer`, `telephone`, `two_way_radio`, `handgun`, `note`,
`paperwork`, `security_monitor`, `filing_cabinet_a`, `filing_cabinet_b`, `supply_cabinet`, `tag_cabinet`,
`hand_wash_station`, `xray_viewer`, `instrument_shelf`, `temperature_panel`, `refrigeration_unit`,
`fire_extinguisher`, `notice_board`, `visitor_log`, `intake_register`, `forms_rack`, `archive_shelves`,
`coffee_machine`, `photocopier`, `records_desk`, `desk`, `office_chair`, `waste_bin`, `reception_counter`,
`waiting_bench`, `intake_desk`, `rolling_stool`, `biohazard_bin`, `wet_floor_sign`, `side_table`.

Case props (Milestone 3): `case_file` (the folder on the intake desk), and the body parts
`body_head`, `body_torso`, `body_arms`, `body_wristband`, `body_toe_tag`, `body_sheet`.
The case trolley copies the look of `transport_trolley`, so replacing that prop replaces both.
Body part origins: the body origin is on the surface under the body, local -Z is the head, +Z the feet.

Not yet replaceable (built with their own scripts): doors, storage drawers, wall clock, light switches,
desk lamp, examination lamp and the ceiling fixtures.

## Audio: `assets/audio/<key>.ogg` or `.wav`

`ProceduralAudio.get_stream(key)` uses a file with the matching name before generating a placeholder.
Keys: `fluorescent_hum`, `ventilation`, `rain`, `rumble`, `radio_static`, `compressor`, `door_thud`,
`door_rattle`, `drawer_slide`, `switch_click`, `distant_thump`, `radio_chirp`, `phone_ring`,
`computer_beep`, `paper_rustle`, `trolley_roll`.
Looping sounds (hum, ventilation, rain, rumble, radio_static, compressor, trolley_roll) need Loop enabled in the import settings.
