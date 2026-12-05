extends Node3D
## Day Three's festival in the town (T-351, T-352). The town scene serves two areas: "square" (Day One)
## and "festival" (Day Three, game/scene_flow.gd). This node and its children stay only when the town is
## entered as "festival"; otherwise it removes itself, so Day One looks as before (also when the scene is
## loaded directly: editor F6, tests). On Day Three:
## - the day_one_only props (benches and a tree where the stage and stalls stand) are removed, with the
##   colliders levels/box_colliders.gd made for them;
## - Day One people with a festival job move to a Marker3D under "Spots" named like them (Babette runs
##   the food stall);
## - the town turns to evening: a low warm sun, a dusk sky and ambient light, warm lights in the lamps
##   listed in `lamps`, and the (unshaded) character sprites tinted so they don't glow white.

@export var area: StringName = &"festival"
@export var day_one_only: Array[NodePath] = []

@export_group("Evening")
@export var sun: DirectionalLight3D
@export var world_environment: WorldEnvironment
@export var sun_color := Color(1.0, 0.62, 0.38)
@export var sun_energy := 0.6
@export var sun_rotation_degrees := Vector3(-14.0, -105.0, 0.0) # low in the west, shining east
@export var sky_color := Color(0.42, 0.38, 0.52)
@export var ambient_color := Color(0.58, 0.58, 0.78)
@export var ambient_energy := 0.38
@export var sprite_tint := Color(0.8, 0.75, 0.82)
@export var lamps: Array[NodePath] = []
@export var lamp_color := Color(1.0, 0.76, 0.45)
@export var lamp_energy := 2.6
@export var lamp_range := 7.0
@export var lamp_glow := 10.0 # emission of the lamps' bulbs (material "Light"), so the glow blooms on them
@export var item_lamps: Array[NodePath] = [] # lamps by the stalls' item crates: brighter, so the items are easy to find
@export var item_lamp_energy := 10.0
@export var item_lamp_range := 6.0
@export_group("Look") # the cozy pass (Asher, 2026-12-05): warm tone mapping, glow on the lamps, soft haze
@export var exposure := 1.0
@export var glow_intensity := 1.0
@export var glow_threshold := 0.8
@export var saturation := 1.1
@export var haze_color := Color(0.5, 0.38, 0.36)
@export var haze_density := 0.004


func _ready() -> void:
	var info: Dictionary = SceneFlow.AREAS.get(SceneFlow.arriving, {})
	if SceneFlow.arriving != area or info.get("path", "") != owner.scene_file_path:
		queue_free()
		return
	for p in day_one_only:
		var n := get_node_or_null(p)
		if n == null:
			continue
		var body: Node = n.get_meta(&"collider", null)
		if is_instance_valid(body):
			body.queue_free()
		n.queue_free()
	for spot in get_node("Spots").get_children():
		var who := owner.get_node_or_null(NodePath(spot.name)) as Node3D
		if who:
			who.global_transform = (spot as Node3D).global_transform
	_evening()


func _evening() -> void:
	if sun:
		sun.light_color = sun_color
		sun.light_energy = sun_energy
		sun.rotation_degrees = sun_rotation_degrees
	if world_environment and world_environment.environment:
		var env: Environment = world_environment.environment.duplicate() # leave Day One's resource alone
		env.background_color = sky_color
		env.ambient_light_color = ambient_color
		env.ambient_light_energy = ambient_energy
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = exposure
		env.glow_enabled = true
		env.glow_intensity = glow_intensity
		env.glow_bloom = 0.05
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
		env.glow_hdr_threshold = glow_threshold
		env.adjustment_enabled = true
		env.adjustment_saturation = saturation
		env.adjustment_contrast = 1.08
		env.fog_enabled = true
		env.fog_light_color = haze_color
		env.fog_density = haze_density
		world_environment.environment = env
	for p in lamps + item_lamps.filter(func(q): return q not in lamps):
		var lamp := get_node_or_null(p) as Node3D
		if lamp == null:
			continue
		var energy := item_lamp_energy if p in item_lamps else lamp_energy
		var range_m := item_lamp_range if p in item_lamps else lamp_range
		if GlowParts.light_up(lamp, PackedStringArray(["Light"]), lamp_color, lamp_glow, energy, range_m):
			continue # a streetlight: its bulb glows and the light sits under it
		var light := OmniLight3D.new() # no shadows: they'd double the draw calls (LOG, T-335)
		light.light_color = lamp_color
		light.light_energy = energy
		light.omni_range = range_m
		add_child(light)
		light.global_position = _lamp_head(lamp)
	for s in owner.find_children("*", "SpriteBase3D", true, false):
		(s as SpriteBase3D).modulate *= sprite_tint


## Just under the top of the lamp's meshes, where its glass is.
func _lamp_head(lamp: Node3D) -> Vector3:
	var box := AABB()
	for c in lamp.find_children("*", "VisualInstance3D", true, false):
		var vi: VisualInstance3D = c
		var b: AABB = vi.global_transform * vi.get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	return Vector3(box.get_center().x, box.end.y - 0.4, box.get_center().z)
