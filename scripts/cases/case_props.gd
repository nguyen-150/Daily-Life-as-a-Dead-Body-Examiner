class_name CaseProps
extends RefCounted
## Small helpers for props built by the case system, with the same asset-replacement rule as the
## morgue: if res://assets/models/<prop_id>.tscn exists it is used as the visual and the placeholder
## boxes are skipped. Collision and behaviour stay in code.

const MODEL_DIR := "res://assets/models/"
const OVERRIDE_META := &"visual_overridden"


static func make_material(color: Color, roughness: float = 0.8) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func apply_override(node: Node3D, prop_id: String) -> void:
	var path := "%s%s.tscn" % [MODEL_DIR, prop_id]
	if not ResourceLoader.exists(path):
		return
	var scene := load(path) as PackedScene
	var visual: Node3D = scene.instantiate() as Node3D if scene != null else null
	if visual == null:
		push_warning("CaseProps: '%s' is not a usable Node3D scene; using the placeholder." % path)
		return
	visual.name = "Visual"
	node.add_child(visual)
	node.set_meta(OVERRIDE_META, true)


## Box relative to `parent`. Adds collision when `parent` is a physics body and `collide` is true.
static func add_box(parent: Node3D, center: Vector3, size: Vector3, material: Material, collide: bool = true) -> void:
	if not parent.has_meta(OVERRIDE_META):
		var instance := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = size
		mesh.material = material
		instance.mesh = mesh
		instance.position = center
		parent.add_child(instance)
	if collide and parent is CollisionObject3D:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = center
		parent.add_child(collision)
