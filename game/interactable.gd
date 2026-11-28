class_name Interactable
extends Area3D
## Something the player can use with F when looking at it (PRD section 4, Controls).
## Give it a CollisionShape3D child; the player's Interactor finds it with a ray (areas included).

signal interacted(by: Node)

@export var prompt := "Talk" # shown as "F  Talk"
@export var enabled := true


func interact(by: Node) -> void:
	if enabled:
		interacted.emit(by)
