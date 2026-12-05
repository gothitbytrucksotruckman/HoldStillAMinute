extends Node3D
## The finale gathering (T-366), under Festival (Day Three only). Hidden until every client in
## `reveal_after` is satisfied (the Mayor and Ondine: Chapter 3's quest shows "???" until then), then the
## nodes in `replaces` leave (the day's clients and the walking crowd) and the guests under Guests appear
## in front of the stage, each fidgeting until given their old trick (characters/finale_guest.gd).
## Items for the tricks (fish, flower) sit under Items; the croissant and cupcake are at the food stalls.
## Once everyone is calm, Gaston shouts "Hold still a minute!"; then holding the shutter for final_hold
## seconds takes the last photo (not judged, Asher 2026-12-04) and the game fades to the credits.
## shortcut: calmed guests aren't saved; leaving and coming back resets them (a save mid-finale is rare).

signal revealed
signal final_photo_taken(photo: Texture2D)

@export var reveal_after: Array[StringName] = [&"mayor", &"ondine"]
@export var replaces: Array[NodePath] = []
@export var final_hold := 3.0 # seconds of shutter held, everyone calm
@export_file("*.tscn") var credits_scene := "res://ui/credits.tscn"
## T-359: the Mayor's "gather" lines before the guests appear, Vermillon's taunt after (his Chapter 1 scene,
## Vermillon only), Margot's "after_photo" lines before the credits. Only when the reveal happens live.
@export_file("*.json") var dialogue_file := "res://data/dialogue/chapter3.json"
@export var vermillon_scene: Node

var is_revealed := false

var _held := 0.0
var _ending := false
var _camera: Node

@onready var guests: Node3D = $Guests


func _ready() -> void:
	for g in guests.get_children():
		g.calmed.connect(_on_guest_calmed)
	_set_shown(false)
	if _ready_to_reveal():
		_reveal.call_deferred()
	else:
		GameState.client_satisfied.connect(_on_client_satisfied)


func _ready_to_reveal() -> bool:
	return reveal_after.all(func(id): return GameState.is_satisfied(id))


func _on_client_satisfied(_id: StringName) -> void:
	if not is_revealed and _ready_to_reveal():
		# The client's happy lines start right after client_satisfied: let them finish first.
		await get_tree().process_frame
		while DialogueManager.is_playing:
			await get_tree().process_frame
		await DialogueManager.play(DialogueData.lines(dialogue_file, "gather"))
		_reveal()
		if vermillon_scene:
			await vermillon_scene.play(dialogue_file, false)


func _reveal() -> void:
	if is_revealed:
		return
	is_revealed = true
	for p in replaces:
		var n := get_node_or_null(p)
		if n:
			n.queue_free()
	_set_shown(true)
	revealed.emit()


func _set_shown(on: bool) -> void:
	visible = on
	process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED # also takes the talk areas out of physics
	# Hidden guests must not be judged: the guest Mayor would count as a missing "mayor" in his own job's photo.
	for g in guests.get_children():
		if on:
			g.subject.add_to_group(PhotoSubject.GROUP)
		else:
			g.subject.remove_from_group(PhotoSubject.GROUP)


## Everyone calm: the final photo can be taken.
func all_calm() -> bool:
	return guests.get_children().all(func(g): return g.calm)


func _on_guest_calmed() -> void:
	if not all_calm():
		return
	QuestLog.set_line(&"town", "Everyone's holding still: hold the shutter on them for a few seconds")
	# After the last guest's own lines (they start in the same frame as calmed).
	await get_tree().process_frame
	while DialogueManager.is_playing:
		await get_tree().process_frame
	await DialogueManager.play(DialogueData.lines("res://data/dialogue/finale.json", "all_calm"))


func _process(delta: float) -> void:
	if _ending or not all_calm():
		return
	if _camera == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_camera = player.get_node_or_null("PhotoCamera") if player else null
		if _camera == null:
			return
	_held = _held + delta if _camera.exposing else 0.0
	if _held >= final_hold:
		_take_final_photo()


func _take_final_photo() -> void:
	_ending = true
	_camera.band = ExposureBand.new() # 2–6 s: the 3 s photo comes out well exposed
	_camera.set_raised(false) # closes the shutter and develops the plate
	var got: Array = await _camera.photo_kept # [photo, rating, open_time]
	var photo: Texture2D = got[0]
	Credits.photo = photo
	final_photo_taken.emit(photo)
	await DialogueManager.play(DialogueData.lines(dialogue_file, "after_photo"))
	SceneFlow.go_to_scene(credits_scene)
