extends Node
## Gaston's box camera: raise/lower (right click), plates, and hold-to-expose (left click).
## Owns the renderer: PhotoView (what the box sees) feeds Accumulator (the plate being exposed).
## After a photo, the plate stays "in the box" until the player peeks (E) and keeps or discards it;
## until then the shutter is blocked and a prompt says so. Hand-over (F) comes in Phase 2.

signal raised_changed(raised: bool)
signal plates_changed(plates: int)
signal exposure_started
signal exposure_finished(open_time: float)
signal out_of_plates
signal plate_in_box # shutter pressed while the last photo is still undecided
signal developed(photo: ImageTexture, rating: ExposureBand.Rating, open_time: float)
signal photo_kept(photo: ImageTexture, rating: ExposureBand.Rating, open_time: float)
signal photo_discarded

@export var band: ExposureBand # the current job's ideal exposure; a default 2–6 s band is used if empty
@export var view_camera: Camera3D # the player's eye; zooms in slightly while raised
@export var max_plates := 3
@export var raise_time := 0.2 # seconds for the hole to close in/open out
@export var raised_fov_scale := 0.87 # looking from inside the box sits a little further back: ~75° -> ~65°

var raised := false
var plates := 0
var exposing := false
var last_rating := ExposureBand.Rating.GOOD
var last_photo: ImageTexture # copy of the latest developed photo; survives the next exposure
var last_open_time := 0.0
var has_pending := false # a developed photo waiting for Keep / Discard
var kept_photo: ImageTexture # the photo to hand over (F, Phase 2); discarding never refunds the plate
var kept_rating := ExposureBand.Rating.GOOD
var kept_open_time := 0.0
var last_scores := {} # PhotoSubject id -> visibilities 0..1 (one per subject) for the latest photo
var kept_scores := {}

@onready var photo_view: SubViewport = $PhotoView
@onready var accumulator: SubViewport = $Accumulator
@onready var developer: SubViewport = $Developer
@onready var scorer: ExposureScorer = $Scorer
@onready var _plate: TextureRect = $Developer/Plate
@onready var _viewfinder: Control = $HUD/Viewfinder
@onready var _peek: Control = $HUD/Peek
@onready var _prompt: Control = $HUD/PlatePrompt
@onready var _hands: Control = $HUD/Hands

var _developing := false # the one frame between closing the shutter and the photo being copied out
var _normal_fov := 75.0
var _tween: Tween


func _ready() -> void:
	photo_view.source_camera = view_camera
	_plate.texture = accumulator.get_texture()
	scorer.camera = photo_view.get_node("PhotoCamera")
	if get_parent() is CollisionObject3D: # the player's own body must not block the view
		scorer.exclude = [get_parent()]
	if band == null:
		band = ExposureBand.new()
	_peek.decided.connect(_on_peek_decided)
	_peek.closed.connect(_prompt.show) # the prompt hides while peeking (it showed through the backdrop)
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
	elif event.is_action_pressed("peek") and not exposing:
		peek()
		get_viewport().set_input_as_handled()


## Opens the peek screen: the pending photo with Keep / Discard, else the kept photo to look at.
func peek() -> void:
	if _developing:
		return
	if has_pending or kept_photo:
		_prompt.hide()
	if has_pending:
		_peek.open(last_photo, band, last_open_time, true, last_scores)
	elif kept_photo:
		_peek.open(kept_photo, band, kept_open_time, false, kept_scores)


## Gives the kept photo away (hand-over, F) and clears it. Empty dictionary if there is none.
## {photo: ImageTexture, rating: ExposureBand.Rating, open_time: float, scores: Dictionary}
func take_kept_photo() -> Dictionary:
	if kept_photo == null:
		return {}
	var out := {"photo": kept_photo, "rating": kept_rating, "open_time": kept_open_time, "scores": kept_scores}
	kept_photo = null
	kept_scores = {}
	return out


func _on_peek_decided(keep: bool) -> void:
	has_pending = false
	_prompt.pending = false
	if keep:
		kept_photo = last_photo
		kept_rating = last_rating
		kept_open_time = last_open_time
		kept_scores = last_scores
		photo_kept.emit(kept_photo, kept_rating, kept_open_time)
	else:
		photo_discarded.emit()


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
		_tween.parallel().tween_property(_hands, "hide_t", 1.0, raise_time) # inside the box: no hands
	else:
		_tween.tween_property(_viewfinder, "raise_t", 0.0, raise_time)
		_tween.parallel().tween_property(view_camera, "fov", fov, raise_time)
		_tween.parallel().tween_property(_hands, "hide_t", 0.0, raise_time)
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
	if has_pending:
		_prompt.warn() # "The plate is still in the box..." (no plate spent)
		plate_in_box.emit()
		return
	if not use_plate():
		# Visible cue: plate icons flash brick red. (Margot's line / a sound can hook into out_of_plates later.)
		_viewfinder.empty_flash = 1.0
		create_tween().tween_property(_viewfinder, "empty_flash", 0.0, 0.5)
		out_of_plates.emit()
		return
	exposing = true
	accumulator.open_shutter()
	scorer.begin()
	_viewfinder.exposing = true
	_viewfinder.open_time = 0.0
	exposure_started.emit()


func _close_shutter() -> void:
	exposing = false
	accumulator.close_shutter()
	scorer.stop()
	last_scores = scorer.results()
	_viewfinder.exposing = false
	has_pending = true # set now, not after develop's await, so no new exposure can slip in
	_prompt.pending = true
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
	last_open_time = open_time
	_developing = true
	developer.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	_developing = false
	# Copy out of the viewport (one GPU readback per photo), so later exposures can't overwrite it.
	last_photo = ImageTexture.create_from_image(developer.get_texture().get_image())
	developed.emit(last_photo, last_rating, open_time)


func _sync_plates() -> void:
	_viewfinder.plates = plates
	_viewfinder.max_plates = max_plates
	plates_changed.emit(plates)
