extends Node3D
## Test-only driver for Phase 1 (desktop and web). On start it runs the real photo flow once:
## raise the box (2 s), expose for 3 s while the walker walks, develop, then open the peek screen and
## print one "PHASE 1 CHECK" line to the console (FPS, rating, per-subject visibility).
## Close the peek (Keep/Discard) to play normally: right click raises, hold left click to expose, E peeks.
## Top left: live photo view and the last developed photo (test overlays).
## Bernard (placeholder crowd sprite) stands left of the table: look at him and press F to talk.

const AUTO_RAISE := 2.0
const AUTO_OPEN := 2.4
const AUTO_LENGTH := 3.0

@onready var _cam: Node = $Player/PhotoCamera
@onready var _acc: SubViewport = $Player/PhotoCamera/Accumulator
@onready var _label: Label = $Info

var _t := 0.0
var _stage := 0 # 0 wait, 1 raised, 2 exposing, 3 done
var _frames_open := 0


func _ready() -> void:
	_cam.developed.connect(_on_developed, CONNECT_ONE_SHOT)


func _process(delta: float) -> void:
	_t += delta
	match _stage:
		0 when _t >= AUTO_RAISE:
			_cam.set_raised(true)
			_stage = 1
		1 when _t >= AUTO_OPEN:
			_cam._open_shutter()
			_stage = 2
		2:
			_frames_open += 1
			if _acc.open_time >= AUTO_LENGTH:
				_cam._close_shutter()
				_stage = 3
	_label.text = "FPS %d | frame %.1f ms | shutter %s | t=%.2fs | plates %d" % [
		Engine.get_frames_per_second(), delta * 1000.0,
		"OPEN" if _acc.is_open else "closed", _acc.open_time, _cam.plates]


func _on_developed(photo: ImageTexture, rating: ExposureBand.Rating, open_time: float) -> void:
	var img := photo.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var sum := 0.0
	var n := 0
	for y in range(0, img.get_height(), 8):
		for x in range(0, img.get_width(), 8):
			sum += img.get_pixel(x, y).get_luminance()
			n += 1
	print("PHASE 1 CHECK: open=%.2fs frames=%d avg_fps=%.1f rating=%s scores=%s photo_mean=%.3f build=%s" % [
		open_time, _frames_open, _frames_open / open_time, ExposureBand.Rating.keys()[rating],
		_cam.last_scores, sum / n, "debug" if OS.is_debug_build() else "release"])
	_cam.peek()
