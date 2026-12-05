extends Node3D
## Chapter 1 end beat (PRD: "Sir Vermillon mocks Gaston publicly; Margot vows the exhibition will happen").
## ChapterDirector calls play() once all three clients are happy. The game is paused for the whole scene;
## the camera turns to Vermillon, he leaves, then it turns to Margot.
## Chapter 2's end (market and farm) uses it without a Vermillon child: only Margot comes running up.

@export_file("*.json") var dialogue_file := "res://data/dialogue/chapter1.json"
@export var turn_time := 0.8
@export var grumpy_texture: Texture2D = preload("res://characters/sir-vermillon-grumpy.png") # while his portrait is grumpy

@onready var vermillon: Node3D = get_node_or_null("Vermillon")
@onready var margot: Node3D = $Margot


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # its tweens must run while the tree is paused
	if vermillon:
		vermillon.hide()
	margot.hide()


## file: another dialogue file with the same keys (Chapter 3's festival taunt, levels/finale.gd);
## with_margot false: Vermillon only.
func play(file := "", with_margot := true) -> void:
	var lines_file := file if file != "" else dialogue_file
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	get_tree().paused = true # freeze walking/looking during the camera moves
	# The last client can be anywhere in town, so the actors appear around the player: the first spot in
	# clear view (not behind or inside a wall), Vermillon on the right, Margot on the left.
	margot.global_position = _free_spot(player, [50, 80, 25, 120, -20, -150], [2.2, 1.6])
	if vermillon:
		vermillon.global_position = _free_spot(player, [-55, -30, -85, -120, 30, 85, 150, 180], [4.0, 3.0, 2.0])
		vermillon.show()
		await _look_at(player, vermillon.global_position + Vector3.UP * 1.1)
		await _play_with_face(DialogueData.lines(lines_file, "vermillon"))
		vermillon.hide() # he sweeps off
	if with_margot:
		margot.show()
		await _look_at(player, margot.global_position + Vector3.UP * 0.9)
		await DialogueManager.play(DialogueData.lines(lines_file, "end"))
		margot.hide()
	get_tree().paused = false


## Vermillon's lines; his world sprite wears the grumpy face whenever his portrait does.
func _play_with_face(lines: Array) -> void:
	var sprite: Sprite3D = vermillon.get_node("Sprite3D")
	var smug := sprite.texture
	var face := func(i: int) -> void:
		var portrait: Texture2D = lines[i].get("portrait")
		if lines[i].get("name") == "Sir Vermillon":
			sprite.texture = grumpy_texture if portrait and portrait.resource_path.contains("grumpy") else smug
	DialogueManager.line_started.connect(face)
	await DialogueManager.play(lines)
	DialogueManager.line_started.disconnect(face)
	sprite.texture = smug


## A point on the ground `dist` metres away, `angle` radians off the player's facing (positive = left).
func _beside(player: Node3D, angle: float, dist: float) -> Vector3:
	var fwd := -player.global_basis.z
	fwd.y = 0.0
	return player.global_position + fwd.normalized().rotated(Vector3.UP, angle) * dist


## First candidate (angles in degrees, then distances) with nothing between the player's eye and the
## spot, at knee and head height. Falls back to the first candidate.
func _free_spot(player: CollisionObject3D, angles: Array, dists: Array) -> Vector3:
	var space := player.get_world_3d().direct_space_state
	var eye: Vector3 = player.get_node("Head").global_position
	for d in dists:
		for a in angles:
			var p := _beside(player, deg_to_rad(a), d)
			var clear := true
			for h in [0.4, 1.6]:
				var q := PhysicsRayQueryParameters3D.create(eye, p + Vector3.UP * h + (p - player.global_position).normalized() * 0.4)
				q.exclude = [player.get_rid()]
				if not space.intersect_ray(q).is_empty():
					clear = false
			if clear:
				return p
	return _beside(player, deg_to_rad(angles[0]), dists[0])


## Turn body (yaw) and head (pitch) the way mouse look does, eased.
func _look_at(player: Node3D, target: Vector3) -> void:
	var head: Node3D = player.get_node("Head")
	var eye := head.global_position
	var to := target - eye
	var yaw := atan2(-to.x, -to.z)
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	var from_yaw := player.rotation.y
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(w: float): player.rotation.y = lerp_angle(from_yaw, yaw, w), 0.0, 1.0, turn_time)
	t.tween_property(head, "rotation:x", pitch, turn_time)
	await t.finished
