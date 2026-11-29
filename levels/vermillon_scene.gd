extends Node3D
## Chapter 1 end beat (PRD: "Sir Vermillon mocks Gaston publicly; Margot vows the exhibition will happen").
## ChapterDirector calls play() once all three clients are happy. The game is paused for the whole scene;
## the camera turns to Vermillon, he leaves, then it turns to Margot.

@export_file("*.json") var dialogue_file := "res://data/dialogue/chapter1.json"
@export var turn_time := 0.8

@onready var vermillon: Node3D = $Vermillon
@onready var margot: Node3D = $Margot


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # its tweens must run while the tree is paused
	vermillon.hide()
	margot.hide()


func play() -> void:
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	get_tree().paused = true # freeze walking/looking during the camera moves
	# shortcut: actors spawn next to wherever the player stands (no wall check); place them by hand in T-306.
	vermillon.global_position = _beside(player, deg_to_rad(-55.0), 4.0)
	margot.global_position = _beside(player, deg_to_rad(50.0), 2.2)
	vermillon.show()
	await _look_at(player, vermillon.global_position + Vector3.UP * 1.1)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "vermillon"))
	vermillon.hide() # he sweeps off
	margot.show()
	await _look_at(player, margot.global_position + Vector3.UP * 0.9)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "end"))
	margot.hide()
	get_tree().paused = false


## A point on the ground `dist` metres away, `angle` radians off the player's facing (positive = left).
func _beside(player: Node3D, angle: float, dist: float) -> Vector3:
	var fwd := -player.global_basis.z
	fwd.y = 0.0
	return player.global_position + fwd.normalized().rotated(Vector3.UP, angle) * dist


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
