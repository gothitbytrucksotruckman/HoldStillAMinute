extends Node3D
## Opening shot: Gaston wakes up. 2D hand-drawn frames over a live 3D bedroom (bed behind him).
## The artist's 158 frames are 8 drawings on holds, so only those 8 are loaded, each with its hold length.

const FRAME := "res://art/cutscenes/opening/gaston_wake/scene_1/gaston_wake_%04d.png"
## [first frame number, hold in frames] for each distinct drawing.
const KEYS := [[1, 38], [39, 3], [42, 13], [55, 16], [71, 62], [133, 12], [145, 4], [149, 10]]

@export var fps := 24.0
@export var next_area: StringName = &"workshop"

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
	_gaston.play()
	await _gaston.animation_finished
	SceneFlow.go_to(next_area)


## Frames are drawn on a 1920x1080 canvas: fill the screen height, centred.
func _fit() -> void:
	var s := get_viewport().get_visible_rect().size
	_gaston.position = s / 2.0
	_gaston.scale = Vector2.ONE * s.y / 1080.0
