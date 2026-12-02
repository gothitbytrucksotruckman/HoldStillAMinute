extends Node3D
## Chapter 2 story beat (T-329, PRD: "Sir Vermillon sabotages a job, lets Duchess out"). The first time
## the player closes the pen gate during Bastien's job, Vermillon appears by the gate, mocks Gaston and
## opens it again; Duchess runs out. Not a fail: she comes back as usual and the gate can be shut again.
## Happens once per play session (shortcut: not saved, so it replays once after Continue; save a flag
## in GameState if testers mind).

@export var gate: Node3D # levels/pen_gate.gd
@export var duchess: Node3D # characters/duchess.gd
@export var client: Node3D # Bastien: only during his job
@export_file("*.json") var dialogue_file := "res://data/dialogue/chapter2.json"
@export var turn_time := 0.8

static var done := false

var _playing := false

@onready var vermillon: Node3D = $Vermillon


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # camera turn tweens run while the tree is paused
	vermillon.hide()
	gate.toggled.connect(_on_gate_toggled)


func _on_gate_toggled(is_open: bool) -> void:
	if is_open or _playing:
		return
	if not done and client.started and not client.satisfied:
		play()
	elif duchess.is_shut_out(): # T-341: shut with Duchess in the yard; tell the player she needs letting back in
		await get_tree().create_timer(0.6).timeout # let the gate swing shut first
		DialogueManager.play(DialogueData.lines(dialogue_file, "shut_out"))


func play() -> void:
	_playing = true
	done = true
	await get_tree().create_timer(0.7).timeout # let the gate shut first
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	get_tree().paused = true
	vermillon.show()
	await _look_at(player, vermillon.global_position + Vector3.UP * 1.1)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "sabotage"))
	get_tree().paused = false
	duchess._pen_t = 0.0 # out she goes, even if she only just came back in
	gate.set_open(true)
	await get_tree().create_timer(0.8).timeout
	vermillon.hide() # he sweeps off
	await get_tree().create_timer(1.2).timeout
	await DialogueManager.play(DialogueData.lines(dialogue_file, "sabotage_after"))
	_playing = false


## Turn body (yaw) and head (pitch) the way mouse look does, eased (as in levels/vermillon_scene.gd).
func _look_at(player: Node3D, target: Vector3) -> void:
	var head: Node3D = player.get_node("Head")
	var to := target - head.global_position
	var yaw := atan2(-to.x, -to.z)
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	var from_yaw := player.rotation.y
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(w: float): player.rotation.y = lerp_angle(from_yaw, yaw, w), 0.0, 1.0, turn_time)
	t.tween_property(head, "rotation:x", pitch, turn_time)
	await t.finished
