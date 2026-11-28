extends Node
## Gaston's box camera: raise/lower (right click) and plates. Exposure, peek and hand-over come in T-108+.

signal raised_changed(raised: bool)
signal plates_changed(plates: int)

@export var view_camera: Camera3D # the player's eye; zooms in slightly while raised
@export var max_plates := 3
@export var raise_time := 0.2 # seconds for the hole to close in/open out
@export var raised_fov_scale := 0.87 # looking from inside the box sits a little further back: ~75° -> ~65°

var _normal_fov := 75.0

var raised := false
var plates := 0

@onready var _viewfinder: Control = $HUD/Viewfinder

var _tween: Tween


func _ready() -> void:
	plates = max_plates
	_normal_fov = view_camera.fov
	_viewfinder.visible = false
	_viewfinder.raise_t = 0.0
	_sync_plates()


func _unhandled_input(event: InputEvent) -> void:
	# Ignore while the mouse is free: that click belongs to the player (it recaptures the mouse).
	if event.is_action_pressed("camera_raise") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		set_raised(not raised)
		get_viewport().set_input_as_handled()


func set_raised(value: bool) -> void:
	if value == raised:
		return
	raised = value
	if _tween:
		_tween.kill()
	_tween = create_tween()
	# The photo camera copies view_camera.fov each frame, so the photo zooms too.
	var fov := _normal_fov * raised_fov_scale if raised else _normal_fov
	if raised:
		_viewfinder.visible = true
		_tween.tween_property(_viewfinder, "raise_t", 1.0, raise_time)
		_tween.parallel().tween_property(view_camera, "fov", fov, raise_time)
	else:
		_tween.tween_property(_viewfinder, "raise_t", 0.0, raise_time)
		_tween.parallel().tween_property(view_camera, "fov", fov, raise_time)
		_tween.tween_callback(_viewfinder.hide)
	raised_changed.emit(raised)


## Spends one plate. Returns false when none are left.
func use_plate() -> bool:
	if plates <= 0:
		return false
	plates -= 1
	_sync_plates()
	return true


## Refills plates (a client's job restarts).
func reset_plates() -> void:
	plates = max_plates
	_sync_plates()


func _sync_plates() -> void:
	_viewfinder.plates = plates
	_viewfinder.max_plates = max_plates
	plates_changed.emit(plates)
