class_name BodyActor
extends Node3D
## A covered body, built from CaseData.inspection_points. The origin is on the surface under the body;
## local -Z is the head and +Z the feet. Every inspection point is an Interactable part.
## Covered: the sheet hides the body, only the wristband and body tag can be checked.
## Uncovered: every part can be examined.

signal part_interacted(point_id: String)

var covered: bool = true

var _parts: Dictionary = {}
var _needs_uncover: Dictionary = {}
var _sheet: Node3D
var _fold: Node3D
var _interactive: bool = true


func build(data: CaseData) -> void:
	var skin := CaseProps.make_material(Color(0.62, 0.58, 0.55), 0.7)
	var gown := CaseProps.make_material(Color(0.45, 0.6, 0.7), 0.9)
	var band := CaseProps.make_material(Color(0.88, 0.88, 0.82), 0.6)
	var tag := CaseProps.make_material(Color(0.8, 0.7, 0.35), 0.8)
	var linen := CaseProps.make_material(Color(0.85, 0.87, 0.85), 0.95)

	# Lower body (not inspectable on its own).
	CaseProps.add_box(self, Vector3(0.0, 0.07, 0.36), Vector3(0.3, 0.14, 0.72), gown, false)
	CaseProps.add_box(self, Vector3(0.0, 0.05, 0.795), Vector3(0.24, 0.1, 0.15), skin, false)

	_sheet = Node3D.new()
	_sheet.name = "Sheet"
	CaseProps.apply_override(_sheet, "body_sheet")
	CaseProps.add_box(_sheet, Vector3(0.0, 0.13, -0.43), Vector3(0.5, 0.26, 0.9), linen, false)
	CaseProps.add_box(_sheet, Vector3(0.0, 0.09, 0.37), Vector3(0.46, 0.18, 0.7), linen, false)
	add_child(_sheet)
	_fold = Node3D.new()
	_fold.name = "FoldedSheet"
	CaseProps.add_box(_fold, Vector3(0.0, 0.175, 0.5), Vector3(0.46, 0.07, 0.3), linen, false)
	add_child(_fold)

	for point in data.inspection_points:
		_make_part(point, skin, gown, band, tag)
	set_covered(true)


func _make_part(point: Dictionary, skin: Material, gown: Material, band: Material, tag: Material) -> void:
	var id: String = point["id"]
	var kind: String = point["part"]
	var part := Interactable.new()
	part.name = "Body" + id.to_pascal_case()
	part.display_name = String(point.get("display_name", "Body"))
	part.prompt_verb = String(point["prompt"])
	part.description = String(point["text"])
	CaseProps.apply_override(part, "body_" + kind)
	match kind:
		"head":
			CaseProps.add_box(part, Vector3(0.0, 0.1, -0.75), Vector3(0.2, 0.2, 0.24), skin)
		"torso":
			CaseProps.add_box(part, Vector3(0.0, 0.1, -0.31), Vector3(0.44, 0.2, 0.62), gown)
		"arms":
			for side in [-1.0, 1.0]:
				CaseProps.add_box(part, Vector3(0.29 * side, 0.06, -0.3), Vector3(0.1, 0.1, 0.34), skin)
		"wristband":
			CaseProps.add_box(part, Vector3(0.29, 0.06, -0.18), Vector3(0.115, 0.115, 0.05), band)
		"toe_tag":
			CaseProps.add_box(part, Vector3(0.0, 0.105, 0.8), Vector3(0.07, 0.012, 0.11), tag)
		_:
			push_warning("BodyActor: unknown part '%s'." % kind)
	add_child(part)
	_parts[id] = part
	_needs_uncover[id] = bool(point.get("needs_uncover", false))
	part.interacted.connect(_on_part_interacted.bind(id))


func get_part(point_id: String) -> Interactable:
	return _parts.get(point_id) as Interactable


func set_covered(value: bool) -> void:
	covered = value
	_sheet.visible = covered
	_fold.visible = not covered
	_update_parts()


## Turns every part on or off (off: no prompts and no collision, used once the body is stored).
func set_interaction_enabled(value: bool) -> void:
	_interactive = value
	_update_parts()


func _update_parts() -> void:
	for id in _parts:
		var part: Interactable = _parts[id]
		part.collision_layer = 1 if _interactive else 0
		part.enabled = _interactive and (not covered or not _needs_uncover[id])


func _on_part_interacted(_interactor: Node, point_id: String) -> void:
	part_interacted.emit(point_id)
