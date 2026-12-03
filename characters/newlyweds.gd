extends "res://characters/client.gd"
## Jules & Amélie: one client job, two people. Amélie fidgets (her Fidget node) until she's given the
## flower; then she calms down and both can hold still for the wedding portrait. PRD Chapter 1: "First
## light staging: find something in the square to calm the fidgety one."

const AMELIE_WITH_FLOWER := preload("res://characters/amelie-holding-flower.png") # same canvas and scale as amelie.png

@onready var _amelie: Node3D = $Amelie


func _ready() -> void:
	super()
	item_given.connect(func(_id): _calm_amelie())
	if satisfied: # loaded from a save
		_calm_amelie()


func _calm_amelie() -> void:
	_amelie.calm_down()
	_amelie.get_node("Sprite3D").texture = AMELIE_WITH_FLOWER
