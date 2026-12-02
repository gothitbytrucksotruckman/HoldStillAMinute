extends Node3D
## Imported models (Quaternius, Kenney) come without collision. At start, gives every direct child a
## static box collider around its meshes, so the player can't walk through buildings/props and
## ExposureScorer's blocked-ray sees them.
## shortcut: one box per child; use hand-made shapes if that bothers players.

@export var trunk_only := false # trees: a thin post at the base instead of a box around the whole crown


func _ready() -> void:
	for child in get_children():
		var box := _world_aabb(child)
		if box.size == Vector3.ZERO:
			continue
		if trunk_only:
			box = AABB(Vector3(child.global_position.x - 0.3, 0.0, child.global_position.z - 0.3), Vector3(0.6, 2.5, 0.6))
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = box.size
		body.add_child(shape)
		add_child(body)
		body.global_position = box.get_center()


func _world_aabb(n: Node) -> AABB:
	var out := AABB()
	var meshes := n.find_children("*", "VisualInstance3D", true, false)
	if n is VisualInstance3D:
		meshes.append(n) # a bare mesh child (farm Barn, Silo House) has no descendants to find
	for c in meshes:
		var vi: VisualInstance3D = c
		var b: AABB = vi.global_transform * vi.get_aabb()
		out = b if out.size == Vector3.ZERO else out.merge(b)
	return out
