extends Node
## T-305 Opening in the cabin (PRD section 3, "Opening"): Gaston wonders what to do → finds the box on the
## workbench → opens it: a plate with his fireplace already on it → "Try it": first photo of the cactus while
## Biscuit strolls past (cactus sharp, Biscuit a ghost) → Margot is suddenly there → out the door (T-316).
## The player has no box until they pick it up. Done once: GameState "first_photo" satisfied = skip it all.

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")
const CARD := Color(0.95, 0.9, 0.81)

@export_file("*.json") var dialogue_file := "res://data/dialogue/opening.json"
@export var job: ClientJob # jobs/first_photo.tres: cactus must show; Biscuit has no rule (she just blurs)
@export var plate_photo: Texture2D # the plate already in the box (art/plates/first_plate_fireplace.png)
@export var box: Node3D # on the workbench; hidden once picked up
@export var box_interactable: Interactable
@export var margot: Node3D
@export var door_trigger: Area3D # just inside the open front door: no leaving before the box is found
@export var turn_time := 0.8

## T-318 tutorial cards: in-engine screenshots (art/tutorial) + one line each, shown right after the box.
const INTRO_PAGES := [
	["res://art/tutorial/raise.png", "Right-click to raise the box. Now you're looking through its little hole."],
	["res://art/tutorial/photo.png", "Hold left-click to let the light in, and let go after about 3 seconds. Whatever stays still comes out sharp; whatever moves fades away. (The cactus stayed. Biscuit wandered off.)"],
	["res://art/tutorial/peek.png", "Press E to peek at your photo. Take as many as you like: the newest one stays in the box."],
]
const METER_TEXT := "That bar isn't a button: it shows how long you held. Too short comes out too dark, too long comes out washed out. Every client likes a different amount, so aim for \"good\"."

var _player: Node3D
var _camera: Node # the player's PhotoCamera
var _show_plate := false
var _done := false
var _has_box := false
var _hud: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # tweens and the HUD run while dialogue pauses the tree
	_player = get_tree().get_first_node_in_group(&"player")
	_camera = _player.get_node("PhotoCamera")
	_build_hud()
	margot.hide()
	door_trigger.body_entered.connect(_on_door)
	if GameState.is_satisfied(job.id): # opening already done (Continue): box in hand, nobody here
		box.hide()
		box_interactable.enabled = false
		_has_box = true
		_goal_town()
		return
	QuestLog.clear() # nothing to do until Gaston is up
	_give_box(false)
	box_interactable.interacted.connect(_on_box, CONNECT_ONE_SHOT)
	while SceneFlow.busy: # let the fade from the wake-up finish first
		await get_tree().process_frame
	await DialogueManager.play(DialogueData.lines(dialogue_file, "wake"))
	if not _has_box:
		QuestLog.set_goal("Find out what the box does", [
			{"id": "bench", "text": "Look around: something's on the workbench (WASD to walk, Shift to hurry, F to look)"}])


func _on_box(_by: Node) -> void:
	box_interactable.enabled = false
	QuestLog.tick(&"bench")
	await DialogueManager.play(DialogueData.lines(dialogue_file, "box_found"))
	_show_plate = true
	_hud.queue_redraw()
	await DialogueManager.play(DialogueData.lines(dialogue_file, "plate_found"))
	_show_plate = false
	_hud.queue_redraw()
	box.hide()
	_give_box(true)
	_camera.band = job.band
	GameState.set_client(job.id, job) # the note card (Tab) shows the "Try it" request
	_camera.raised_changed.connect(_on_raised)
	_camera.exposure_finished.connect(func(_t: float): QuestLog.tick(&"shoot"))
	# Gaston reacts when the player first looks at a new photo (E). Deferred: it fires as the peek screen closes.
	_camera.photo_seen.connect(_on_seen, CONNECT_DEFERRED)
	_camera.peek_opened.connect(_explain_meter, CONNECT_ONE_SHOT)
	QuestLog.set_line(&"raise", "Raise the box (right-click)")
	QuestLog.set_line(&"shoot", "Point at the cactus and hold left-click for about 3 seconds")
	QuestLog.set_line(&"peek", "Peek at the photo (E)")
	await TutorialCard.show_pages(_intro_pages())


func _intro_pages() -> Array:
	var pages := []
	for p in INTRO_PAGES:
		pages.append({"image": load(p[0]) if ResourceLoader.exists(p[0]) else null, "text": p[1]})
	return pages


## The first peek: what the exposure meter means (playtesters tried to click it).
func _explain_meter() -> void:
	await TutorialCard.show_pages([{"text": METER_TEXT}], true)


## Heading out before finding the box: Gaston stops, says so, and turns back into the room.
func _on_door(body: Node) -> void:
	if body != _player or _has_box or DialogueManager.is_playing:
		return
	await DialogueManager.play(DialogueData.lines(dialogue_file, "door_not_yet"))
	var p := _player.global_position
	_player.global_position = Vector3(p.x, p.y, door_trigger.global_position.z - 1.3)
	_player.rotation.y = 0.0 # facing back into the room
	_player.velocity = Vector3.ZERO


func _on_raised(raised: bool) -> void:
	if raised and not _done:
		QuestLog.tick(&"raise")


func _on_seen(scores: Dictionary, open_time: float) -> void:
	if _done:
		return
	var verdict := job.judge(scores, open_time)
	_camera.take_kept_photo() # the cactus photo stays with Gaston, not in the box for the town's clients
	QuestLog.tick(&"peek")
	if verdict.reaction != ClientJob.Reaction.HAPPY:
		await DialogueManager.play(DialogueData.lines(dialogue_file, "first_photo_miss"))
		QuestLog.set_line(&"shoot", "Try again: keep the cactus in view and hold left-click for about 3 seconds")
		QuestLog.tick(&"peek", false)
		return
	_done = true
	# Lower the box first: dialogue pauses the tree, which would freeze the lowering halfway.
	_camera.set_raised(false)
	await get_tree().create_timer(_camera.raise_time + 0.05).timeout
	await DialogueManager.play(DialogueData.lines(dialogue_file, "first_photo"))
	GameState.mark_satisfied(job.id)
	GameState.set_client(&"")
	await _margot_scene()
	SaveSystem.save_game()
	_goal_town()


## Margot is just there, behind him by the door, looking at the photo (no cutscene).
func _margot_scene() -> void:
	get_tree().paused = true
	margot.show()
	await _look_at(margot.global_position + Vector3.UP * 0.9)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "margot"))
	margot.hide() # off to tell the town
	get_tree().paused = false


## Turn body (yaw) and head (pitch), eased (as levels/vermillon_scene.gd).
func _look_at(target: Vector3) -> void:
	var head: Node3D = _player.get_node("Head")
	var to := target - head.global_position
	var yaw := atan2(-to.x, -to.z)
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	var from_yaw := _player.rotation.y
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(w: float): _player.rotation.y = lerp_angle(from_yaw, yaw, w), 0.0, 1.0, turn_time)
	t.tween_property(head, "rotation:x", pitch, turn_time)
	await t.finished


## No box before it's found: camera off, its HUD (hands, viewfinder) hidden.
func _give_box(has_it: bool) -> void:
	_has_box = has_it
	_camera.process_mode = Node.PROCESS_MODE_INHERIT if has_it else Node.PROCESS_MODE_DISABLED
	_camera.get_node("HUD").visible = has_it


func _goal_town() -> void:
	QuestLog.set_goal("Head to town", [{"id": "path", "text": "Go out the front door and follow the forest path"}])


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 15 # under the dialogue box (20)
	add_child(layer)
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_draw_hud)
	_hud.resized.connect(_hud.queue_redraw)
	layer.add_child(_hud)


func _draw_hud() -> void:
	var s := _hud.size
	var k := s.y / 1080.0
	if _show_plate and plate_photo:
		# The plate, held up above the dialogue box, right of the speaker's portrait
		var w := s.x * 0.42
		var photo := Rect2(s.x * 0.41, s.y * 0.08, w, w * 9.0 / 16.0)
		var card := photo.grow(20.0 * k)
		_hud.draw_rect(card, CARD)
		_hud.draw_texture_rect(plate_photo, photo, false)
		_hud.draw_rect(card, INK, false, 4.0 * k)
