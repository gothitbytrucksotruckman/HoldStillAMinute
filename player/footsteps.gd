extends AudioStreamPlayer
## Footsteps for the player (a child of player.tscn): one step every `stride` metres walked on the
## floor, a random take for the ground under him (LevelAudio.surface_at; stone if the level has none),
## never the same take twice in a row. On wood a floorboard creaks now and then.

const STEPS := {
	&"grass": [
		preload("res://audio/Walking on grass 1.mp3"), preload("res://audio/Walking on grass 2.mp3"),
		preload("res://audio/Walking on grass 3.mp3"), preload("res://audio/Walking on grass 4.mp3"),
		preload("res://audio/Walking on grass 5.mp3"), preload("res://audio/Walking on grass 6.mp3"),
	],
	&"stone": [
		preload("res://audio/Walking on stone 1.mp3"), preload("res://audio/Walking stone 2.mp3"),
		preload("res://audio/Walking stone 3.mp3"), preload("res://audio/Walking stone 4.mp3"),
		preload("res://audio/Walking stone 5.mp3"), preload("res://audio/Walking stone 6.mp3"),
	],
	&"wood": [
		preload("res://audio/Walking wood 1.mp3"), preload("res://audio/Walking wood 2.mp3"),
		preload("res://audio/Walking wood 3.mp3"), preload("res://audio/Walking wood 4.mp3"),
		preload("res://audio/Walking wood 5.mp3"), preload("res://audio/Walking wood 6.mp3"),
	],
}
const CREAKS := [
	preload("res://audio/Creaking wood 1.mp3"), preload("res://audio/Creaking wood 2.mp3"),
	preload("res://audio/Creaking wood 3.mp3"), preload("res://audio/Creaking wood 4.mp3"),
]

@export var stride := 1.4 # metres per step (2.5 m/s walk: about 1.8 steps a second)
@export var creak_chance := 0.1
@export var creak_volume_db := -22.0

var steps_taken := 0 # read by tests
var last_surface := &""

var _dist := 0.0
var _last := -1
var _creak: AudioStreamPlayer
var _body: CharacterBody3D


func _ready() -> void:
	_body = get_parent()
	bus = &"SFX"
	_creak = AudioStreamPlayer.new()
	_creak.volume_db = creak_volume_db
	_creak.bus = &"SFX"
	add_child(_creak)


func _physics_process(delta: float) -> void:
	var speed := Vector2(_body.velocity.x, _body.velocity.z).length()
	if not _body.is_on_floor() or speed < 0.1:
		_dist = stride * 0.7 # the first step comes soon after starting to walk
		return
	_dist += speed * delta
	if _dist >= stride:
		_dist -= stride
		_step()


func _step() -> void:
	var level := get_tree().get_first_node_in_group(&"level_audio")
	last_surface = level.surface_at(_body.global_position) if level else &"stone"
	var takes: Array = STEPS.get(last_surface, STEPS[&"stone"])
	var i := randi() % takes.size()
	if i == _last:
		i = (i + 1) % takes.size()
	_last = i
	stream = takes[i]
	pitch_scale = randf_range(0.93, 1.07)
	play()
	steps_taken += 1
	if last_surface == &"wood" and randf() < creak_chance and not _creak.playing:
		_creak.stream = CREAKS.pick_random()
		_creak.play()
