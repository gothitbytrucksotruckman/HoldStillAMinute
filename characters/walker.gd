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
## Lure (staging, T-324): an item in lure_items lying on a PlaceSpot within lure_range pulls the walker
## over; it stands still there eating for eat_time, then walks back to its path. The item stays (so the
## player can retry); the walker ignores it for lure_cooldown seconds after eating.
@export var lure_items: Array[StringName] = []
@export var lure_range := 14.0
@export var lure_speed := 1.4
@export var eat_time := 8.0
@export var lure_cooldown := 6.0

signal eating_started(item_id: StringName)
signal eating_finished(item_id: StringName)

enum Lure { NONE, GOING, EATING, RETURNING }
var lure_state := Lure.NONE
var _lure_spot: Node3D
var _lure_t := 0.0 # eating time left, or cooldown left while NONE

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
	if not lure_items.is_empty() and _process_lure(delta):
		return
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


func is_eating() -> bool:
	return lure_state == Lure.EATING


## Runs the lure; true while it is in charge (the normal walk is skipped that frame).
func _process_lure(delta: float) -> bool:
	match lure_state:
		Lure.NONE:
			_lure_t -= delta
			if _lure_t > 0.0 or _inside > 0.0:
				return false
			_lure_spot = _find_bait()
			if _lure_spot == null:
				return false
			lure_state = Lure.GOING
		Lure.GOING:
			if not _bait_here(_lure_spot):
				lure_state = Lure.RETURNING # the item was picked up again
			elif _step_to(_lure_spot.global_position, delta, 0.45): # beside it, not on it
				lure_state = Lure.EATING
				_lure_t = eat_time
				eating_started.emit(_lure_spot.item.item_id)
		Lure.EATING:
			_lure_t -= delta
			if _lure_t <= 0.0 or not _bait_here(_lure_spot):
				eating_finished.emit(_lure_spot.item.item_id if _bait_here(_lure_spot) else &"")
				lure_state = Lure.RETURNING
				_lure_t = lure_cooldown # only after eating: other returns (Duchess back from the yard) aren't blind to bait
		Lure.RETURNING:
			var home: Vector3 = get_parent().to_global(_start + transform.basis.x.normalized() * _x)
			if _step_to(home, delta):
				lure_state = Lure.NONE
				_paused = false
				_timer = randf_range(walk_min, walk_max)
	return true


func _find_bait() -> Node3D:
	var best: Node3D = null
	var best_d := lure_range
	for spot in get_tree().get_nodes_in_group(PlaceSpot.GROUP):
		var d := global_position.distance_to(spot.global_position)
		if d <= best_d and _bait_here(spot):
			best = spot
			best_d = d
	return best


func _bait_here(spot: Node3D) -> bool:
	return is_instance_valid(spot) and spot.item != null and spot.item.get_parent() == spot \
		and spot.item.item_id in lure_items


## Walks toward target on the ground plane; true once there.
func _step_to(target: Vector3, delta: float, stop := 0.0) -> bool:
	var to := target - global_position
	to.y = 0.0
	var step := lure_speed * delta
	if to.length() - stop <= step:
		global_position += to.normalized() * maxf(to.length() - stop, 0.0)
		return true
	global_position += to.normalized() * step
	if _sprite:
		_sprite.flip_h = to.dot(global_transform.basis.x) < 0.0
	return false
