extends Node3D
## Makes its children fidget in place (sway side to side, bob a little) until calm() is called.
## A PhotoSubject child in auto mode then reads "moving" while fidgeting and "still" once calm, so a
## fidgeting person comes out as a smear in photos (PRD: every subject has a readable moving/still state).

@export var calm_at_start := false
@export var sway := 0.14 # meters side to side
@export var bob := 0.03 # meters up and down
@export var speed := 1.4 # sways per second

var calm := false

var _t := 0.0
var _base: Vector3


func _ready() -> void:
	_base = position
	calm = calm_at_start


func calm_down() -> void:
	calm = true
	position = _base


func _process(delta: float) -> void:
	if calm:
		return
	_t += delta
	position = _base + Vector3(sin(_t * TAU * speed) * sway, absf(sin(_t * TAU * speed * 2.0)) * bob, 0.0)
