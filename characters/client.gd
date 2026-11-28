extends Node3D
## A client: billboard sprite, PhotoSubject (id = job.id) and an Interactable.
## First F: intro dialogue, then the job starts (camera gets the job's band and fresh plates).
## With a kept photo: F hands it over → judged → happy / unhappy / funny dialogue; the photo is used up.
## Otherwise F: hint dialogue (or the happy lines again once satisfied).

signal job_started(job: ClientJob)
## verdict = ClientJob.judge() result plus the photo: {reaction, reasons, photo, rating, open_time, scores}
signal photo_judged(verdict: Dictionary)
## All plates used and no photo left to give: the "retry" lines played and the plates refilled.
signal job_restarted

@export var job: ClientJob
@export var texture: Texture2D:
	set(v):
		texture = v
		if is_node_ready():
			$Sprite3D.texture = v
@export var pixel_size := 0.000789 # crowd.png: 2154 px figure = 1.7 m (art/STYLE.md: one value for all)
@export var sprite_center_y := 0.849 # lifts the sprite so its feet touch the ground

var started := false
var satisfied := false

var _camera: Node # the player's PhotoCamera, known once the job starts

@onready var subject: PhotoSubject = $PhotoSubject
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	$Sprite3D.texture = texture
	$Sprite3D.pixel_size = pixel_size
	$Sprite3D.position.y = sprite_center_y
	subject.id = job.id
	interactable.interacted.connect(_on_interacted)
	# Loaded from a save: a client already satisfied stays done (no intro, no new job).
	satisfied = GameState.is_satisfied(job.id)
	started = satisfied


func _process(_delta: float) -> void:
	interactable.prompt = "Hand over" if _can_hand_over() else "Talk"


func _on_interacted(by: Node) -> void:
	if not started:
		await DialogueManager.play(DialogueData.lines(job.dialogue_file, "intro"))
		start_job(by.get_node("PhotoCamera"))
	elif _can_hand_over():
		await hand_over()
	else:
		await DialogueManager.play(DialogueData.lines(job.dialogue_file, "happy" if satisfied else "hint"))


## Points the player's camera at this job: its exposure band and a fresh set of plates.
func start_job(camera: Node) -> void:
	started = true
	if _camera != camera:
		_camera = camera
		# Discarding the last plate can end the attempt too. Deferred: the signal fires while the peek screen
		# is still closing (it unpauses after), so the retry dialogue must start after that.
		camera.photo_discarded.connect(_check_failed, CONNECT_DEFERRED)
	GameState.set_client(job.id, job)
	camera.band = job.band
	camera.max_plates = job.plates
	camera.reset_plates()
	job_started.emit(job)


## Takes the kept photo, judges it, plays the matching reaction.
func hand_over() -> Dictionary:
	var photo: Dictionary = _camera.take_kept_photo()
	var verdict: Dictionary = job.judge(photo.scores, photo.open_time)
	verdict.merge(photo)
	var key := "unhappy"
	match verdict.reaction:
		ClientJob.Reaction.HAPPY:
			key = "happy"
			satisfied = true
			GameState.mark_satisfied(job.id)
			_store_in_album(verdict)
		ClientJob.Reaction.FUNNY:
			key = "funny"
	# Most specific line first: e.g. "unhappy_too_dark", then plain "unhappy".
	var keys: Array = [key]
	if key == "unhappy" and not verdict.reasons.is_empty():
		keys.push_front("unhappy_%s" % verdict.reasons[0])
	photo_judged.emit(verdict)
	await DialogueManager.play(DialogueData.first_lines(job.dialogue_file, keys))
	await _check_failed()
	return verdict


## Fail and retry (PRD section 4, Plates): running out restarts this client's job only, no game over.
## Failed = not satisfied, no plates left, and no photo waiting to be judged or handed over.
func _check_failed() -> void:
	if not started or satisfied or _camera == null:
		return
	if _camera.plates > 0 or _camera.has_pending or _camera.kept_photo != null:
		return
	await DialogueManager.play(DialogueData.lines(job.dialogue_file, "retry"))
	_camera.reset_plates()
	job_restarted.emit()


## Album (PRD section 4, step 6): the best accepted photo per client. Only replaces an existing entry
## (e.g. a chapter played again) when the new photo is better by ClientJob.quality().
func _store_in_album(v: Dictionary) -> void:
	var old: Dictionary = GameState.album.get(job.id, {})
	if not old.is_empty() and old.photo != null \
			and job.quality(old.scores, old.open_time) >= job.quality(v.scores, v.open_time):
		return
	GameState.set_album_entry(job.id, v.photo, v.rating, v.open_time, v.scores)


func _can_hand_over() -> bool:
	return started and not satisfied and _camera != null and _camera.kept_photo != null
