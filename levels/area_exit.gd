extends Area3D
## Walking into this area moves the player to another area (SceneFlow fade + load), e.g. the end of the
## forest path → town. Give it a CollisionShape3D child.

@export var to_area: StringName = &"square"


func _ready() -> void:
	body_entered.connect(func(body: Node):
		if body.is_in_group(&"player"):
			SceneFlow.go_to(to_area)) # SceneFlow ignores repeats while a move is running
