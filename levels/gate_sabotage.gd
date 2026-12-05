extends Node3D
## Chapter 2 story beat (T-329, PRD: "Sir Vermillon sabotages a job, lets Duchess out"). Reworked
## 2026-12-04 (Asher): the pen gate starts shut and locked with Duchess inside. During Bastien's job,
## bringing a carrot to the gate shows "Throw carrot"; F there doesn't throw it (the player keeps it) but
## starts the scene: Vermillon appears, mocks Gaston and opens the gate; Duchess runs out. From then on
## the gate opens and closes by hand, and the pen's carrot spot works: a carrot laid inside calls her back.
## Once per play session (shortcut: not saved, so after Continue the gate is locked again and the scene
## replays; save a flag in GameState if testers mind).

@export var gate: Node3D # levels/pen_gate.gd
@export var duchess: Node3D # characters/duchess.gd
@export var client: Node3D # Bastien: only during his job
@export var carrot_spot: Node3D # the pen's PlaceSpot: off until Vermillon has opened the gate
@export_file("*.json") var dialogue_file := "res://data/dialogue/chapter2.json"
@export var turn_time := 0.8

static var done := false

var _playing := false
var _hands: Node

@onready var vermillon: Node3D = $Vermillon


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # camera turn tweens run while the tree is paused
	vermillon.hide()
	gate.toggled.connect(_on_gate_toggled)
	gate.locked_used.connect(play)
	gate.set_locked(true, "Throw carrot")
	carrot_spot.process_mode = Node.PROCESS_MODE_DISABLED # no laying the carrot over the shut gate first


func _process(_delta: float) -> void:
	if not gate.locked or _playing:
		return
	if done or client.satisfied:
		_unlock()
		return
	if _hands == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_hands = player.get_node_or_null("Hands") if player else null
	gate.interactable.enabled = client.started and _hands != null and _hands.has_item(&"carrot")


func _unlock() -> void:
	gate.set_locked(false)
	gate.interactable.enabled = true
	carrot_spot.process_mode = Node.PROCESS_MODE_INHERIT


func _on_gate_toggled(is_open: bool) -> void:
	if not is_open and not _playing and duchess.is_shut_out(): # T-341: tell the player she needs letting back in
		await get_tree().create_timer(0.6).timeout # let the gate swing shut first
		DialogueManager.play(DialogueData.lines(dialogue_file, "shut_out"))


func play() -> void:
	_playing = true
	done = true
	gate.interactable.enabled = false
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	get_tree().paused = true
	vermillon.show()
	await _look_at(player, vermillon.global_position + Vector3.UP * 1.1)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "sabotage"))
	get_tree().paused = false
	_unlock()
	duchess._pen_t = 0.0 # out she goes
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
