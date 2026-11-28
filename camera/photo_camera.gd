extends Node
## Gaston's box camera: raise/lower (right click), plates, and hold-to-expose (left click).
## Owns the renderer: PhotoView (what the box sees) feeds Accumulator (the plate being exposed).
## Peek and hand-over come in T-112+.

signal raised_changed(raised: bool)
signal plates_changed(plates: int)
signal exposure_started
signal exposure_finished(open_time: float) # the plate is ready to develop (T-111)
signal out_of_plates
signal developed(rating: ExposureBand.Rating, open_time: float) # Developer's texture holds the photo

@export var band: ExposureBand # the current job's ideal exposure; a default 2–6 s band is used if empty
@export var view_camera: Camera3D # the player's eye; zooms in slightly while raised
@export var max_plates := 3
@export var raise_time := 0.2 # seconds for the hole to close in/open out
@export var raised_fov_scale := 0.87 # looking from inside the box sits a little further back: ~75° -> ~65°

var raised := false
var plates := 0
var exposing := false
var last_rating := ExposureBand.Rating.GOOD

@onready var photo_view: SubViewport = $PhotoView
@onready var accumulator: SubViewport = $Accumulator
@onready var developer: SubViewport = $Developer
@onready var _plate: TextureRect = $Developer/Plate
@onready var _viewfinder: Control = $HUD/Viewfinder

var _normal_fov := 75.0
var _tween: Tween


func _ready() -> void:
	photo_view.source_camera = view_camera
	_plate.texture = accumulator.get_texture()
	if band == null:
		band = ExposureBand.new()
	plates = max_plates
	_normal_fov = view_camera.fov
	_viewfinder.visible = false
	_viewfinder.raise_t = 0.0
	_sync_plates()


func _unhandled_input(event: InputEvent) -> void:
	# Ignore while the mouse is free: that click belongs to the player (it recaptures the mouse).
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("camera_raise"):
		set_raised(not raised)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("shutter") and raised:
		_open_shutter()
		get_viewport().set_input_as_handled()
	elif event.is_action_released("shutter") and exposing:
		_close_shutter()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if exposing:
		_viewfinder.open_time = accumulator.open_time


func set_raised(value: bool) -> void:
	if value == raised:
		return
	if not value and exposing:
		_close_shutter() # lowering the box ends the exposure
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


func _open_shutter() -> void:
	if exposing:
		return
	if not use_plate():
		# Visible cue: plate icons flash brick red. (Margot's line / a sound can hook into out_of_plates later.)
		_viewfinder.empty_flash = 1.0
		create_tween().tween_property(_viewfinder, "empty_flash", 0.0, 0.5)
		out_of_plates.emit()
		return
	exposing = true
	accumulator.open_shutter()
	_viewfinder.exposing = true
	_viewfinder.open_time = 0.0
	exposure_started.emit()


func _close_shutter() -> void:
	exposing = false
	accumulator.close_shutter()
	_viewfinder.exposing = false
	exposure_finished.emit(accumulator.open_time)
	develop(accumulator.open_time)


## Renders the plate once through the photo shader with the band's exposure for this open time.
## (Double exposure later: call this only when the player confirms "Develop".)
func develop(open_time: float) -> void:
	var mat := _plate.material as ShaderMaterial
	mat.set_shader_parameter("brightness", band.brightness(open_time))
	mat.set_shader_parameter("wash", band.wash(open_time))
	mat.set_shader_parameter("seed", randf() * 100.0) # each photo gets its own grain
	last_rating = band.rate(open_time)
	developer.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	developed.emit(last_rating, open_time)


func _sync_plates() -> void:
	_viewfinder.plates = plates
	_viewfinder.max_plates = max_plates
	plates_changed.emit(plates)
