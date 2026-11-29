extends Node3D
## A passerby: walks back and forth along its local X axis and stops now and then to look around.
## The stops matter for the puzzle: a short exposure can catch a passerby standing still (they show up),
## a long one averages them out (they fade). Put a PhotoSubject child on it to be scored.

@export var half_width := 3.0 # walks from -half_width to +half_width around its start
@export var speed := 1.1 # m/s
@export var pause_min := 0.5 # seconds standing still
@export var pause_max := 1.2
@export var walk_min := 3.5 # seconds walking between stops
@export var walk_max := 7.0
@export var start_offset := 0.0 # 0..1 along the path, so several walkers don't move in step
## Customer mode: the -half_width end is a shop door. Reaching it, the walker goes inside (hidden, so
## photos don't see them) for a while, then comes back out.
@export var enters_at_start := false
@export var inside_min := 1.5 # seconds inside
@export var inside_max := 4.0

var _start: Vector3
var _x := 0.0
var _dir := 1.0
var _timer := 0.0
var _paused := false
var _inside := 0.0 # seconds left inside the shop

@onready var _sprite: Sprite3D = get_node_or_null("Sprite3D")


func _ready() -> void:
	_start = position
	_x = lerpf(-half_width, half_width, start_offset)
	_timer = randf_range(walk_min, walk_max)


func _process(delta: float) -> void:
	if _inside > 0.0:
		_inside -= delta
		if _inside <= 0.0:
			show() # back out the door
		return
	_timer -= delta
	if _timer <= 0.0:
		_paused = not _paused
		_timer = randf_range(pause_min, pause_max) if _paused else randf_range(walk_min, walk_max)
	if _paused:
		return
	_x += _dir * speed * delta
	if absf(_x) >= half_width:
		if enters_at_start and _dir < 0.0:
			_inside = randf_range(inside_min, inside_max)
			hide()
		_x = clampf(_x, -half_width, half_width)
		_dir = -_dir
	position = _start + transform.basis.x.normalized() * _x
	if _sprite:
		_sprite.flip_h = _dir < 0.0
