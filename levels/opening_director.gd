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

var _player: Node3D
var _camera: Node # the player's PhotoCamera
var _hint := "" # one tutorial line, top centre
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
		_set_hint("Head out the door and follow the path to town.")
		return
	_give_box(false)
	box_interactable.interacted.connect(_on_box, CONNECT_ONE_SHOT)
	while SceneFlow.busy: # let the fade from the wake-up finish first
		await get_tree().process_frame
	await DialogueManager.play(DialogueData.lines(dialogue_file, "wake"))
	_set_hint("Look around. (WASD to walk, mouse to look)")


func _on_box(_by: Node) -> void:
	box_interactable.enabled = false
	_set_hint("")
	await DialogueManager.play(DialogueData.lines(dialogue_file, "box_found"))
	_show_plate = true
	_hud.queue_redraw()
	await DialogueManager.play(DialogueData.lines(dialogue_file, "plate_found"))
	_show_plate = false
	_hud.queue_redraw()
	box.hide()
	_give_box(true)
	_camera.band = job.band
	_camera.max_plates = job.plates
	_camera.reset_plates()
	GameState.set_client(job.id, job) # the note card (Tab) shows the "Try it" request
	_camera.raised_changed.connect(_on_raised)
	_camera.exposure_finished.connect(func(_t: float): _set_hint(""))
	# Deferred: these fire while the peek screen is still closing (it unpauses after).
	_camera.photo_kept.connect(_on_kept, CONNECT_DEFERRED)
	_camera.photo_discarded.connect(_refill_if_empty, CONNECT_DEFERRED)
	_set_hint("Try it! Right-click to raise the box.")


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
	if _done or _camera.has_pending:
		return
	_set_hint("Point at the cactus. Hold left-click and count to a few." if raised else "Right-click to raise the box.")


func _on_kept(_photo: ImageTexture, _rating: int, open_time: float) -> void:
	if _done:
		return
	var verdict := job.judge(_camera.kept_scores, open_time)
	_camera.take_kept_photo() # the plate is used up either way
	if verdict.reaction != ClientJob.Reaction.HAPPY:
		await DialogueManager.play(DialogueData.lines(dialogue_file, "first_photo_miss"))
		_refill_if_empty()
		_set_hint("Right-click to raise the box." if not _camera.raised else "Point at the cactus. Hold left-click and count to a few.")
		return
	_done = true
	_set_hint("")
	# Lower the box first: dialogue pauses the tree, which would freeze the lowering halfway.
	_camera.set_raised(false)
	await get_tree().create_timer(_camera.raise_time + 0.05).timeout
	await DialogueManager.play(DialogueData.lines(dialogue_file, "first_photo"))
	GameState.mark_satisfied(job.id)
	GameState.set_client(&"")
	await _margot_scene()
	SaveSystem.save_game()
	_set_hint("Head out the door and follow the path to town.")


## Out of plates with nothing to keep: a fresh set (no failing the tutorial).
func _refill_if_empty() -> void:
	if not _done and _camera.plates == 0 and not _camera.has_pending:
		_camera.reset_plates()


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


func _set_hint(text: String) -> void:
	_hint = text
	_hud.queue_redraw()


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
	var font := _hud.get_theme_default_font()
	if _show_plate and plate_photo:
		# The plate, held up above the dialogue box, right of the speaker's portrait
		var w := s.x * 0.42
		var photo := Rect2(s.x * 0.41, s.y * 0.08, w, w * 9.0 / 16.0)
		var card := photo.grow(20.0 * k)
		_hud.draw_rect(card, CARD)
		_hud.draw_texture_rect(plate_photo, photo, false)
		_hud.draw_rect(card, INK, false, 4.0 * k)
	if _hint != "" and not DialogueManager.is_playing:
		var fs := int(30.0 * k)
		var tw := font.get_string_size(_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2((s.x - tw) / 2.0, 70.0 * k)
		_hud.draw_string_outline(font, pos, _hint, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(6.0 * k), INK)
		_hud.draw_string(font, pos, _hint, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PAPER)


func _process(_delta: float) -> void:
	_hud.queue_redraw() # the hint hides while dialogue plays
