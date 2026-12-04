extends Node3D
## Opening shot: Gaston wakes up. 2D hand-drawn frames over a live 3D bedroom (bed behind him).
## The artist's 158 frames are 8 drawings on holds, so only those 8 are loaded, each with its hold length.

const FRAME := "res://art/cutscenes/opening/gaston_wake/scene_1/gaston_wake_%04d.png"
## [first frame number, hold in frames] for each distinct drawing.
const KEYS := [[1, 38], [39, 3], [42, 13], [55, 16], [71, 62], [133, 12], [145, 4], [149, 10]]

@export var fps := 24.0
@export var next_area: StringName = &"cabin"
@export var birds: AudioStream = preload("res://audio/Bird Ambient audio.mp3")
@export var rustle: AudioStream = preload("res://audio/Clothes audio.mp3")
@export var rustle_key := 5 # the drawing (index into KEYS) where Gaston starts getting up: frame 133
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
