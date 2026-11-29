extends "res://characters/client.gd"
## Jules & Amélie: one client job, two people. Amélie fidgets (her Fidget node) until she's given the
## flower; then she calms down and both can hold still for the wedding portrait. PRD Chapter 1: "First
## light staging: find something in the square to calm the fidgety one."

@onready var _amelie: Node3D = $Amelie


func _ready() -> void:
	super()
	item_given.connect(func(_id): _amelie.calm_down())
	if satisfied: # loaded from a save
		_amelie.calm_down()
