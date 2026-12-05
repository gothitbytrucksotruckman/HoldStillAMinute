extends "res://characters/client.gd"
## Mimi & Momo (T-328): one client job, two chaotic twins who run circles round this node. Given the
## cupcake (job.wants_item) they run to the middle, sit side by side and eat for sit_time, still enough
## for the family photo; then they're off again and will take another cupcake (the stall restocks).
## The talk target follows Mimi, so the player can catch them.

signal sat_down
signal got_up

@export var run_radius := 2.2
@export var run_speed := 0.55 # radians per second around the middle
@export var sit_time := 20.0
@export var settle_speed := 2.5 # m/s running in to sit down

## [running, with the cupcake] per twin; same canvas and scale, so only the texture changes.
const POSES := {
	&"Mimi": [preload("res://characters/mimi-running.png"), preload("res://characters/mimi-looking-at-cupcake.png")],
	&"Momo": [preload("res://characters/momo-running.png"), preload("res://characters/momo-holding-cupcake.png")],
}

var sitting := false

var _angle := 0.0
var _sit_left := 0.0
var _seat := {} # twin -> local seat position

@onready var _twins: Array[Node3D] = [$Mimi, $Momo]


func _ready() -> void:
	super()
	_seat = {_twins[0]: Vector3(0.35, 0, 0), _twins[1]: Vector3(-0.35, 0, 0)} # seen from the market path: Momo left, Mimi right
	item_given.connect(func(_id): _sit())
	if satisfied: # loaded from a save: they're calm, the job is done
		sitting = true
		_sit_left = INF
		for t in _twins:
			t.position = _seat[t]


func _sit() -> void:
	sitting = true
	_sit_left = sit_time


func is_settled() -> bool:
	return sitting and _twins.all(func(t): return t.position.is_equal_approx(_seat[t]))


func _process(delta: float) -> void:
	super(delta)
	if sitting:
		var was := is_settled()
		for t in _twins:
			t.position = t.position.move_toward(_seat[t], settle_speed * delta)
		if not was and is_settled():
			sat_down.emit()
		if is_settled():
			_sit_left -= delta
			if _sit_left <= 0.0 and not satisfied:
				sitting = false
				given = false # hungry again: another cupcake works
				got_up.emit()
	else:
		_angle += run_speed * delta
		for i in _twins.size():
			var a := _angle + PI * i
			var r := run_radius * (1.0 + 0.18 * sin(_angle * 2.3 + i)) # not a perfect circle
			var goal := Vector3(cos(a) * r, 0, sin(a) * r)
			_twins[i].position = _twins[i].position.move_toward(goal, settle_speed * delta)
	interactable.position = _twins[0].position # talk to whoever you catch first: Mimi
	for t in _twins:
		t.get_node("Sprite3D").texture = POSES[t.name][1 if sitting else 0]
