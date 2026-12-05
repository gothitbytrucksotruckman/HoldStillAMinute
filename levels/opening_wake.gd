extends Node3D
## Opening shot: Gaston wakes up. 2D hand-drawn frames over a live 3D bedroom (bed behind him).
## The artist's 158 frames (colored, 2026-12-05) are 7 drawings on holds: only those 7 are kept and loaded,
## each with its hold length.

const FRAME := "res://art/cutscenes/opening/gaston_wake/new-rendered/Timeline 1_%04d.png"
## [first frame number, hold in frames] for each distinct drawing.
const KEYS := [[1, 41], [42, 13], [55, 16], [71, 62], [133, 12], [145, 4], [149, 10]]

@export var fps := 24.0
@export var next_area: StringName = &"cabin"
@export var birds: AudioStream = preload("res://audio/Bird Ambient audio.mp3")
@export var rustle: AudioStream = preload("res://audio/Clothes audio.mp3")
@export var rustle_key := 4 # the drawing (index into KEYS) where Gaston starts getting up: frame 133
@export var birds_db := -14.0
@export var rustle_db := -6.0

@onready var _gaston: AnimatedSprite2D = $Overlay/Gaston


func _ready() -> void:
	var sf := SpriteFrames.new()
	sf.set_animation_loop(&"default", false)
	sf.set_animation_speed(&"default", fps)
	for k in KEYS:
		sf.add_frame(&"default", load(FRAME % k[0]), k[1])
	_gaston.sprite_frames = sf
	get_viewport().size_changed.connect(_fit)
	_fit()
	_play(birds, birds_db)
	_gaston.frame_changed.connect(func(): if _gaston.frame == rustle_key: _play(rustle, rustle_db))
	_gaston.play()
	await _gaston.animation_finished
	SceneFlow.go_to(next_area)


func _play(stream: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.bus = &"Music" if stream == birds else &"SFX"
	add_child(p)
	p.play()


## Frames are drawn on a 1920x1080 canvas: fill the screen height, centred.
func _fit() -> void:
	var s := get_viewport().get_visible_rect().size
	_gaston.position = s / 2.0
	_gaston.scale = Vector2.ONE * s.y / 1080.0
