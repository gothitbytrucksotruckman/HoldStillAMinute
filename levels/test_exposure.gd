extends Node3D
## Test-only driver for the exposure spike (desktop and web):
## - On start: waits 2 s, runs a 3 s exposure, prints FPS and image checks to the console.
## - Hold left mouse button: manual exposure. The right preview shows the plate.

const AUTO_DELAY := 2.0
const AUTO_LENGTH := 3.0

@onready var _acc: SubViewport = $Accumulator
@onready var _label: Label = $Info

var _t := 0.0
var _auto_done := false


func _process(delta: float) -> void:
	_t += delta
	if not _auto_done:
		if _t >= AUTO_DELAY and not _acc.is_open:
			_acc.open_shutter()
		elif _acc.is_open and _acc.open_time >= AUTO_LENGTH:
			_acc.close_shutter()
			_auto_done = true
			_report()
	_label.text = "FPS %d | frame %.1f ms | shutter %s | n=%d  t=%.2fs" % [
		Engine.get_frames_per_second(), delta * 1000.0,
		"OPEN" if _acc.is_open else "closed", _acc.frame_count, _acc.open_time]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and _auto_done:
		if event.pressed:
			_acc.open_shutter()
		else:
			_acc.close_shutter()


func _report() -> void:
	await RenderingServer.frame_post_draw
	var img := _acc.get_texture().get_image()
	var fmt := img.get_format()
	img.convert(Image.FORMAT_RGBA8)
	var sum := 0.0
	var n := 0
	for y in range(0, img.get_height(), 8):
		for x in range(0, img.get_width(), 8):
			sum += img.get_pixel(x, y).get_luminance()
			n += 1
	print("EXPOSURE TEST: frames=%d open_time=%.2fs avg_fps=%.1f format=%d mean_lum=%.3f center=%s" % [
		_acc.frame_count, _acc.open_time, _acc.frame_count / _acc.open_time, fmt, sum / n,
		img.get_pixel(img.get_width() / 2, img.get_height() / 2)])
