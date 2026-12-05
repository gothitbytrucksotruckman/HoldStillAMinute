extends "res://characters/walker.gd"
## Duchess the goat (T-325): a walker in a pen. While the pen gate is open she heads out through it
## (gate_in -> gate_out -> roam), wanders outside for roam_time, then comes back to the gate; if it's
## closed she waits there until it opens. Back inside she stays stay_in_time before trying again, which
## is the player's moment to close the gate. Bait (lure, T-324) only works inside: a carrot she spots
## during her stay_in_time wins over the open gate (T-341); after eating, with the gate open, she's off again.
## Out in the yard, a carrot lying in the pen brings her straight back (the farm rework, 2026-12-04).

signal left_pen
signal back_in_pen

@export var gate: Node3D # levels/pen_gate.gd
@export var gate_in: Node3D # just inside the opening
@export var gate_out: Node3D # just outside it
@export var roam: Node3D # center of where she wanders outside
@export var roam_half := 2.5 # meters either side of roam, along x
@export var roam_time := 8.0
@export var stay_in_time := 6.0

enum Pen { INSIDE, LEAVING, OUTSIDE, RETURNING }
var pen := Pen.INSIDE
var _leg := 0
var _pen_t := 0.0
var _roam_dir := 1.0


func is_outside() -> bool:
	return pen != Pen.INSIDE


## Past the gateway on the yard side: shutting the gate now locks her out until it opens again.
func is_shut_out() -> bool:
	return pen == Pen.OUTSIDE or (pen == Pen.RETURNING and _leg == 0) or (pen == Pen.LEAVING and _leg >= 1)


func _process(delta: float) -> void:
	match pen:
		Pen.INSIDE:
			_pen_t -= delta
			if gate.open and _pen_t <= 0.0 and lure_state != Lure.EATING and lure_state != Lure.GOING:
				pen = Pen.LEAVING
				_leg = 0
			else:
				super._process(delta)
		Pen.LEAVING:
			if _leg == 0:
				if not gate.open: # closed before she got there: back to her path
					pen = Pen.INSIDE
					lure_state = Lure.RETURNING
				elif _step_to(gate_in.global_position, delta):
					_leg = 1
			elif _leg == 1:
				if _step_to(gate_out.global_position, delta):
					_leg = 2
					left_pen.emit()
			elif _step_to(roam.global_position, delta):
				pen = Pen.OUTSIDE
				_pen_t = roam_time
		Pen.OUTSIDE:
			_pen_t -= delta
			var end := roam.global_position + Vector3(roam_half * _roam_dir, 0.0, 0.0)
			if _step_to(end, delta * speed / lure_speed):
				_roam_dir = -_roam_dir
			if _pen_t <= 0.0 or _find_bait() != null:
				pen = Pen.RETURNING
				_leg = 0
		Pen.RETURNING:
			if _leg == 0:
				if _step_to(gate_out.global_position, delta) and gate.open:
					_leg = 1
			elif _step_to(gate_in.global_position, delta):
				pen = Pen.INSIDE
				lure_state = Lure.RETURNING # walk back to her path inside (walker.gd)
				_pen_t = stay_in_time
				back_in_pen.emit()
