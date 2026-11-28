extends Node
## Finds the Interactable the player is looking at (ray from the eye, physics frames) and shows
## "F  <prompt>" below the screen center; F ("interact") uses it. Dialogue, when playing, takes F first.

@export var camera: Camera3D
@export var reach := 3.0 # meters
@export var exclude: CollisionObject3D # the player's own body

var current: Interactable

@onready var _hint: Control = $HUD/Hint
@onready var _photo_camera: Node = get_parent().get_node_or_null("PhotoCamera")


func _physics_process(_delta: float) -> void:
	var found: Interactable = null
	# No talking (and no hint) while looking through the box: the view is from inside it.
	var aiming: bool = _photo_camera != null and _photo_camera.raised
	if camera and not aiming:
		var from := camera.global_position
		var to := from - camera.global_basis.z * reach
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.collide_with_areas = true
		if exclude:
			q.exclude = [exclude.get_rid()]
		var hit := camera.get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty() and hit.collider is Interactable and hit.collider.enabled:
			found = hit.collider
	current = found
	# Set every frame: a target's prompt can change while looked at ("Talk" -> "Hand over").
	_hint.text_prompt = current.prompt if current else ""


func _unhandled_input(event: InputEvent) -> void:
	if current and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		var target := current
		# Hide the hint now: interactions usually pause the game (dialogue), which would freeze it on screen.
		# The next physics frame after that finds the target again.
		current = null
		_hint.text_prompt = ""
		target.interact(get_parent())
