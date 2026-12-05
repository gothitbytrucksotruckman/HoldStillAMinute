class_name GlowParts
extends Node
## Lights up a model's lamp: the material slots named in `materials` (e.g. a bulb) glow (emission, so the
## environment's glow blooms on them), and a warm OmniLight3D sits at the glowing part.
## As a node: set `target` (the cabin's desk lamp). From code: GlowParts.light_up(...) (festival lamps).

@export var target: Node3D
@export var materials := PackedStringArray()
@export var color := Color(1.0, 0.78, 0.5)
@export var emission_energy := 3.0
@export var light_energy := 1.0
@export var light_range := 2.5


func _ready() -> void:
	if target:
		light_up(target, materials, color, emission_energy, light_energy, light_range)


## Returns the light it added (null if no slot matched). No shadows: they'd double the draw calls (T-335).
static func light_up(model: Node3D, names: PackedStringArray, col: Color, emission: float,
		energy: float, range_m: float) -> OmniLight3D:
	var glow_box := AABB()
	var found := false
	for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i)
			if not (mat is BaseMaterial3D and mat.resource_name in names):
				continue
			var lit := mat.duplicate() as BaseMaterial3D
			lit.emission_enabled = true
			lit.emission = col
			lit.emission_energy_multiplier = emission
			m.set_surface_override_material(i, lit)
			var verts: PackedVector3Array = m.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var p := m.global_transform * v
				glow_box = glow_box.expand(p) if found else AABB(p, Vector3.ZERO)
				found = true
	if not found:
		return null
	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = energy
	light.omni_range = range_m
	model.add_child(light)
	light.global_position = glow_box.get_center() - Vector3(0, glow_box.size.y * 0.6, 0) # just under the bulb
	return light
