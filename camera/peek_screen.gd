extends Control
## Peek (E): the photo in the box, large, with an exposure meter (too dark / good / washed out).
## No buttons (T-317: the newest photo is always the one in the box). Pauses the game while open (this node
## keeps running: process_mode = WHEN_PAUSED); E or Esc closes it. Client satisfaction is NOT shown here; it is revealed on hand-over (PRD section 5).

signal closed

const INK := Color("#2F2F2F")
const PAPER := Color(0.95, 0.9, 0.81)
const DARK_ZONE := Color("#5C3F2A") # palette: dark brown
const GOOD_ZONE := Color("#77A15A") # palette: fresh green
const WASH_ZONE := Color("#E7E7E7") # palette: paper

## Dev-only numbers (top left): open time, band, exposure values, per-subject visibility.
## On in the editor and debug exports, off in release exports (OS.is_debug_build).
@export var debug_readout := OS.is_debug_build()

var _scores := {}
var _photo: Texture2D
var _band: ExposureBand
var _open_time := 0.0
var _mouse_before := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	hide()


func open(photo: Texture2D, band: ExposureBand, open_time: float, scores := {}) -> void:
	_photo = photo
	_scores = scores
	_band = band
	_open_time = open_time
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	show()
	queue_redraw()


func close() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = _mouse_before
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# E again or Esc closes without deciding (the photo stays pending).
	if event.is_action_pressed("peek") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()




func _draw() -> void:
	if _photo == null:
		return
	var s := size
	var k := s.y / 1080.0
	draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, 0.85))

	# Photo, large
	var w := s.x * 0.62
	var photo := Rect2((s.x - w) / 2.0, s.y * 0.08, w, w * 9.0 / 16.0)
	var card := photo.grow(24.0 * k)
	draw_rect(card, PAPER)
	draw_texture_rect(_photo, photo, false)
	draw_rect(card, INK, false, 4.0 * k)

	# Exposure meter: three zones, scaled so the whole range up to fully washed fits
	var full := _band.max_time + _band.wash_span
	var bar := Rect2(photo.position.x, card.end.y + 50.0 * k, photo.size.x, 22.0 * k)
	var x_min := bar.position.x + bar.size.x * (_band.min_time / full)
	var x_max := bar.position.x + bar.size.x * (_band.max_time / full)
	draw_rect(Rect2(bar.position, Vector2(x_min - bar.position.x, bar.size.y)), DARK_ZONE)
	draw_rect(Rect2(x_min, bar.position.y, x_max - x_min, bar.size.y), GOOD_ZONE)
	draw_rect(Rect2(x_max, bar.position.y, bar.end.x - x_max, bar.size.y), WASH_ZONE)
	draw_rect(bar, INK, false, 3.0 * k)
	var mx := bar.position.x + bar.size.x * clampf(_open_time / full, 0.0, 1.0)
	# A pointer above the bar (a gauge reading, not a slider handle: playtesters tried to drag/click it)
	var tip := Vector2(mx, bar.position.y - 2.0 * k)
	var tri := PackedVector2Array([tip, tip + Vector2(-11.0, -16.0) * k, tip + Vector2(11.0, -16.0) * k])
	draw_colored_polygon(tri, PAPER)
	draw_polyline(tri + PackedVector2Array([tip]), INK, 2.0 * k)
	draw_line(Vector2(mx, bar.position.y), Vector2(mx, bar.end.y), INK, 3.0 * k)

	var font := get_theme_default_font()
	var fs := int(26.0 * k)
	var labels := ["too dark", "good", "washed out"]
	var xs := [(bar.position.x + x_min) / 2.0, (x_min + x_max) / 2.0, (x_max + bar.end.x) / 2.0]
	var rating := _band.rate(_open_time)
	for i in 3:
		var col := PAPER if i == rating else Color(PAPER, 0.45)
		var tw := font.get_string_size(labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, Vector2(xs[i] - tw / 2.0, bar.end.y + 50.0 * k), labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	var t := "%.1f s" % _open_time
	var ttw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2(mx - ttw / 2.0, bar.position.y - 26.0 * k), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PAPER)
	var cap := "exposure: how long you held the shutter"
	var cfs := int(20.0 * k)
	var cw := font.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, cfs).x
	draw_string(font, Vector2(bar.get_center().x - cw / 2.0, bar.end.y + 90.0 * k), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, cfs, Color(PAPER, 0.6))

	if debug_readout:
		_draw_debug(font, int(20.0 * k), k)


func _draw_debug(font: Font, fs: int, k: float) -> void:
	var lines: Array[String] = [
		"DEBUG",
		"open %.2f s   band %.1f-%.1f s   %s" % [_open_time, _band.min_time, _band.max_time,
			ExposureBand.Rating.keys()[_band.rate(_open_time)]],
		"brightness %.2f   wash %.2f" % [_band.brightness(_open_time), _band.wash(_open_time)],
		"visibility (still + in frame + unblocked):",
	]
	var ids := _scores.keys()
	ids.sort()
	for id in ids:
		lines.append("  %s  %s" % [id, ", ".join(_scores[id].map(func(v): return "%.2f" % v))])
	if ids.is_empty():
		lines.append("  (no subjects)")
	var y := 30.0 * k
	for line in lines:
		draw_string(font, Vector2(16.0 * k, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.85, 0.3))
		y += fs * 1.3
