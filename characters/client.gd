extends Node3D
## A client: billboard sprite, PhotoSubject (id = job.id) and an Interactable.
## First F: intro dialogue, then the job starts (camera gets the job's band and fresh plates).
## Later F: hint dialogue. Hand-over (F with a kept photo) comes in T-209.

signal job_started(job: ClientJob)

@export var job: ClientJob
@export var texture: Texture2D:
	set(v):
		texture = v
		if is_node_ready():
			$Sprite3D.texture = v
@export var pixel_size := 0.000789 # crowd.png: 2154 px figure = 1.7 m (art/STYLE.md: one value for all)
@export var sprite_center_y := 0.849 # lifts the sprite so its feet touch the ground

var started := false

@onready var subject: PhotoSubject = $PhotoSubject
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	$Sprite3D.texture = texture
	$Sprite3D.pixel_size = pixel_size
	$Sprite3D.position.y = sprite_center_y
	subject.id = job.id
	interactable.interacted.connect(_on_interacted)


func _on_interacted(by: Node) -> void:
	if not started:
		await DialogueManager.play(DialogueData.lines(job.dialogue_file, "intro"))
		start_job(by.get_node("PhotoCamera"))
	else:
		await DialogueManager.play(DialogueData.lines(job.dialogue_file, "hint"))


## Points the player's camera at this job: its exposure band and a fresh set of plates.
func start_job(camera: Node) -> void:
	started = true
	GameState.set_client(job.id, job)
	camera.band = job.band
	camera.max_plates = job.plates
	camera.reset_plates()
	job_started.emit(job)
