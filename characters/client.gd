extends Node3D
## A client: billboard sprite, PhotoSubject (id = job.id) and an Interactable.
## First F: intro dialogue, then the job starts (camera gets the job's band and fresh plates).
## With a kept photo: F hands it over → judged → happy / unhappy / funny dialogue; the photo is used up.
## Otherwise F: hint dialogue (or the happy lines again once satisfied).

signal job_started(job: ClientJob)
## verdict = ClientJob.judge() result plus the photo: {reaction, reasons, photo, rating, open_time, scores}
signal photo_judged(verdict: Dictionary)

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
	_camera = camera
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
		ClientJob.Reaction.FUNNY:
			key = "funny"
	# Most specific line first: e.g. "unhappy_too_dark", then plain "unhappy".
	var keys: Array = [key]
	if key == "unhappy" and not verdict.reasons.is_empty():
		keys.push_front("unhappy_%s" % verdict.reasons[0])
	photo_judged.emit(verdict)
	await DialogueManager.play(DialogueData.first_lines(job.dialogue_file, keys))
	return verdict


func _can_hand_over() -> bool:
	return started and not satisfied and _camera != null and _camera.kept_photo != null
