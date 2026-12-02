extends Node3D
## Imported models (Quaternius, Kenney) come without collision. At start, gives every direct child a
## static box collider around its meshes, so the player can't walk through buildings/props and
## ExposureScorer's blocked-ray sees them.
## shortcut: one box per child; use hand-made shapes if that bothers players.

@export var trunk_only := false # trees: a thin post at the base instead of a box around the whole crown


func _ready() -> void:
	for child in get_children():
		var box := _local_aabb(child)
		if box.size == Vector3.ZERO:
			continue
		if trunk_only:
			box = AABB(to_local(Vector3(child.global_position.x - 0.3, 0.0, child.global_position.z - 0.3)), Vector3(0.6, 2.5, 0.6)) # holder not rotated
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = box.size
		body.add_child(shape)
		add_child(body)
		body.position = box.get_center()
		child.set_meta(&"collider", body) # so a prop removed later (levels/festival_only.gd) can take its box along


## Box round n's meshes in this node's own frame, so a rotated holder (the festival stage) gets boxes that
## fit its children instead of sideways ones.
func _local_aabb(n: Node) -> AABB:
	var out := AABB()
	var inv := global_transform.affine_inverse()
	var meshes := n.find_children("*", "VisualInstance3D", true, false)
	if n is VisualInstance3D:
		meshes.append(n) # a bare mesh child (farm Barn, Silo House) has no descendants to find
	for c in meshes:
		var vi: VisualInstance3D = c
		var b: AABB = inv * vi.global_transform * vi.get_aabb()
		out = b if out.size == Vector3.ZERO else out.merge(b)
	return out
