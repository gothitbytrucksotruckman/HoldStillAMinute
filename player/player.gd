extends CharacterBody3D
## First-person controller: WASD to walk, hold Shift to hurry, mouse to look.
## Mouse is captured on click (browsers only allow pointer lock after a user gesture); "pause" (Esc) releases it.

@export var walk_speed := 2.5 # m/s; Gaston is old
@export var sprint_speed := 4.5 # m/s while "sprint" (Shift) is held: playtesters found walking too slow
@export var max_pitch := deg_to_rad(85.0)

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D


func _enter_tree() -> void:
	add_to_group(&"player") # before any _ready, so other nodes can find the player


func _ready() -> void:
	# Browsers refuse pointer lock without a user gesture (console error); on web the first click captures.
	if not OS.has_feature("web"):
		_capture_mouse()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# screen_relative, not relative: relative is scaled by the stretch mode, so look speed would change with window size
		var d: Vector2 = event.screen_relative * float(GameState.settings.mouse_sensitivity) # radians per pixel (Settings)
		rotate_y(-d.x)
		head.rotation.x = clampf(head.rotation.x - d.y, -max_pitch, max_pitch)
	elif event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_capture_mouse()
		get_viewport().set_input_as_handled() # the click that grabs the mouse must not also fire the shutter


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	move_and_slide()


func _capture_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
