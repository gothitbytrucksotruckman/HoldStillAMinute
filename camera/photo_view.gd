extends SubViewport
## Renders what the player's camera sees into a small offscreen image (the "photo" source).
## Shares the scene's World3D: with world_3d unset, find_world_3d() falls back to the parent viewport.

@export var source_camera: Camera3D

@onready var _cam: Camera3D = $PhotoCamera


func _ready() -> void:
	# Run after cameras/players have moved this frame (lower priority values process first).
	process_priority = 100
	_cam.current = true


func _process(_delta: float) -> void:
	if source_camera == null:
		return
	_cam.global_transform = source_camera.global_transform
	_cam.fov = source_camera.fov
	_cam.near = source_camera.near
	_cam.far = source_camera.far
