extends Node
## Gaston's box camera: raise/lower (right click) and hold-to-expose (left click). No plate limit (T-317):
## every finished photo goes straight "into the box", replacing the one before. E looks at it (peek) any
## time; F hands it to a client. Until the newest photo has been looked at, a prompt says "E Peek".
## Owns the renderer: PhotoView (what the box sees) feeds Accumulator (the photo being exposed).
## Double exposure (T-355, from Chapter 3 on): letting go of the shutter doesn't develop yet; the plate
## waits. Left-click again adds more light to the same plate; E develops it (and opens the peek), and so
## does lowering the box. Open time and scoring add up over all the open periods.
## The tutorial for it is Ondine's (characters/ondine.gd), the client who needs it.

signal raised_changed(raised: bool)
signal exposure_started
signal exposure_finished(open_time: float)
signal developed(photo: ImageTexture, rating: ExposureBand.Rating, open_time: float)
## The newest photo is now the one in the box.
signal photo_kept(photo: ImageTexture, rating: ExposureBand.Rating, open_time: float)
## The player looked at the newest photo for the first time (peek screen closed).
signal photo_seen(scores: Dictionary, open_time: float)
## The peek screen just opened (the game is paused).
signal peek_opened

@export var band: ExposureBand # the current job's ideal exposure; a default 2–6 s band is used if empty
@export var view_camera: Camera3D # the player's eye; zooms in slightly while raised
@export var raise_time := 0.2 # seconds for the hole to close in/open out
@export var raised_fov_scale := 0.87 # looking from inside the box sits a little further back: ~75° -> ~65°
@export var tick_db := 6.0 # the oven timer is quiet (RMS -50 dB): this puts it level with the footsteps
@export var shutter_db := -8.0 # the click, a bit above the footsteps (player.tscn plays those at -16 dB)

var raised := false
var exposing := false
var last_rating := ExposureBand.Rating.GOOD
var last_photo: ImageTexture # copy of the latest developed photo; survives the next exposure
var last_open_time := 0.0
var last_scores := {} # PhotoSubject id -> visibilities 0..1 (one per subject) for the latest photo
var kept_photo: ImageTexture # the photo in the box (to hand over, F); null after a hand-over
var kept_rating := ExposureBand.Rating.GOOD
var kept_open_time := 0.0
var kept_scores := {}
var unseen := false # the photo in the box hasn't been looked at yet
var waiting := false # double exposure: a plate exposed but not developed yet

const DOUBLE_EXPOSURE_CHAPTER := 3
const PEEK_LABEL := "Peek at the photo"
const WAIT_LABEL := "Develop  (left-click adds more)"
const TICK := preload("res://audio/Oven Timer.mp3") # the team's sounds: ticks while the shutter is open (loops on import)
const SHUTTER := preload("res://audio/Shutter Camera.mp3") # and clicks when it closes, the picture taken
const SHUTTER_START := 0.27 # the file has ~0.28 s of silence before the click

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
var _tick: AudioStreamPlayer
var _shutter: AudioStreamPlayer


func _ready() -> void:
	photo_view.source_camera = view_camera
	_plate.texture = accumulator.get_texture()
	scorer.camera = photo_view.get_node("PhotoCamera")
	if get_parent() is CollisionObject3D: # the player's own body must not block the view
		scorer.exclude = [get_parent()]
	if band == null:
		band = ExposureBand.new()
	_peek.closed.connect(_on_peek_closed)
	_tick = _sfx(TICK, tick_db)
	_shutter = _sfx(SHUTTER, shutter_db)
	_normal_fov = view_camera.fov
	_viewfinder.visible = false
	_viewfinder.raise_t = 0.0


func _unhandled_input(event: InputEvent) -> void:
	# Ignore while the mouse is free: that click belongs to the player (it recaptures the mouse).
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("camera_raise"):
		set_raised(not raised)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("shutter") and exposing and GameState.settings.exposure_mode == "toggle":
		_close_shutter() # Settings: click to start, click to stop
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("shutter") and raised:
		_open_shutter()
		get_viewport().set_input_as_handled()
	elif event.is_action_released("shutter") and exposing and GameState.settings.exposure_mode != "toggle":
		_close_shutter()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("peek") and not exposing:
		get_viewport().set_input_as_handled()
		if waiting:
			await finish_plate()
		peek()


## Opens the peek screen on the photo in the box (nothing happens if the box is empty).
func peek() -> void:
	if _developing or kept_photo == null:
		return
	_prompt.hide() # it showed through the peek screen's backdrop
	_peek.open(kept_photo, band, kept_open_time)
	peek_opened.emit()


func _on_peek_closed() -> void:
	_prompt.show()
	if unseen:
		unseen = false
		_prompt.pending = false
		photo_seen.emit(kept_scores, kept_open_time)


## Gives the photo in the box away (hand-over, F) and empties the box. Empty dictionary if there is none.
## {photo: ImageTexture, rating: ExposureBand.Rating, open_time: float, scores: Dictionary}
func take_kept_photo() -> Dictionary:
	if kept_photo == null:
		return {}
	var out := {"photo": kept_photo, "rating": kept_rating, "open_time": kept_open_time, "scores": kept_scores}
	kept_photo = null
	kept_scores = {}
	unseen = false
	_prompt.pending = false
	return out


func _process(_delta: float) -> void:
	if exposing:
		_viewfinder.open_time = accumulator.open_time


func set_raised(value: bool) -> void:
	if value == raised:
		return
	if not value and exposing:
		_close_shutter() # lowering the box ends the exposure
	if not value and waiting:
		finish_plate() # ...and develops a waiting plate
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


func _open_shutter() -> void:
	if exposing or _developing:
		return
	exposing = true
	if waiting: # double exposure: keep adding to the same plate
		accumulator.resume()
		scorer.resume()
	else:
		accumulator.open_shutter()
		scorer.begin()
	_viewfinder.exposing = true
	_viewfinder.open_time = accumulator.open_time
	_tick.play()
	exposure_started.emit()


func _close_shutter() -> void:
	exposing = false
	accumulator.close_shutter()
	scorer.stop()
	last_scores = scorer.results()
	_viewfinder.exposing = false
	_tick.stop()
	_shutter.play(SHUTTER_START)
	exposure_finished.emit(accumulator.open_time)
	if GameState.current_chapter >= DOUBLE_EXPOSURE_CHAPTER:
		waiting = true
		_prompt.label = WAIT_LABEL
		_prompt.pending = true
		return
	develop(accumulator.open_time)


func _sfx(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.bus = &"SFX"
	add_child(p)
	return p


## Develops a waiting double-exposure plate (E, or lowering the box).
func finish_plate() -> void:
	if not waiting:
		return
	waiting = false
	_prompt.label = PEEK_LABEL
	await develop(accumulator.open_time)


## Renders the photo once through the photo shader with the band's exposure for this open time, then puts
## it in the box. With double exposure, called only once the player develops the plate (finish_plate).
func develop(open_time: float) -> void:
	var mat := _plate.material as ShaderMaterial
	mat.set_shader_parameter("brightness", band.brightness(open_time))
	mat.set_shader_parameter("wash", band.wash(open_time))
	mat.set_shader_parameter("seed", randf() * 100.0) # each photo gets its own grain
	last_rating = band.rate(open_time)
	last_open_time = open_time
	var scores := last_scores
	_developing = true
	developer.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	_developing = false
	# Copy out of the viewport (one GPU readback per photo), so later exposures can't overwrite it.
	last_photo = ImageTexture.create_from_image(developer.get_texture().get_image())
	developed.emit(last_photo, last_rating, open_time)
	kept_photo = last_photo
	kept_rating = last_rating
	kept_open_time = open_time
	kept_scores = scores
	unseen = true
	_prompt.pending = true
	photo_kept.emit(kept_photo, kept_rating, kept_open_time)
