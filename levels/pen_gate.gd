extends "res://levels/box_colliders.gd"
## A gate that swings on its pivot (this node's origin): F opens or closes it (staging, T-325).
## Children are the gate's model(s); box_colliders gives them colliders that swing along.
## Duchess (characters/duchess.gd) wanders out while it's open.
## Locked (the farm, levels/gate_sabotage.gd): F doesn't swing it but emits locked_used, with locked_prompt.

signal toggled(is_open: bool)
signal locked_used

@export var open := false
@export var open_angle := -100.0 # degrees around y; negative swings the leaf out of the pen (+z)
@export var swing_time := 0.6
@export var length := 3.333 # leaf length along local x, for the F target

var locked := false
var locked_prompt := ""
var _closed_y := 0.0
var _tween: Tween

@onready var interactable := Interactable.new()


func _ready() -> void:
	super._ready()
	_closed_y = rotation.y
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	# Just thicker than the leaf's collider (0.33) so F's ray finds it first, and no taller (1 m), so
	# looking over the gate into the pen (placing the carrot) isn't caught by it.
	shape.shape.size = Vector3(length, 1.0, 0.5)
	shape.position = Vector3(length / 2.0, 0.5, 0.0)
	interactable.add_child(shape)
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	rotation.y = _target_y()
	_update_prompt()


func set_open(value: bool) -> void:
	if value == open:
		return
	open = value
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "rotation:y", _target_y(), swing_time).set_trans(Tween.TRANS_SINE)
	_update_prompt()
	toggled.emit(open)


func _on_interacted(_by: Node) -> void:
	if locked:
		locked_used.emit()
	else:
		set_open(not open)


func set_locked(value: bool, prompt := "") -> void:
	locked = value
	locked_prompt = prompt
	_update_prompt()


func _target_y() -> float:
	return _closed_y + (deg_to_rad(open_angle) if open else 0.0)


func _update_prompt() -> void:
	interactable.prompt = locked_prompt if locked else ("Close gate" if open else "Open gate")
