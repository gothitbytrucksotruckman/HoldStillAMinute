extends Control
## While a photo is still undecided: a steady "[E] Peek at the plate" prompt (bottom center).
## Pressing the shutter then shows Gaston's warning line above it for a moment.

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")
const WARNING := "The plate is still in the box, maybe I can take a look?"

@export var warn_hold := 1.8 # seconds the warning stays fully visible
@export var warn_fade := 0.7

var pending := false:
	set(v):
		pending = v
		if not v:
			warn_a = 0.0
		queue_redraw()
var warn_a := 0.0:
	set(v):
		warn_a = v
		queue_redraw()

var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func warn() -> void:
	if _tween:
		_tween.kill()
	warn_a = 1.0
	_tween = create_tween()
	_tween.tween_interval(warn_hold)
	_tween.tween_property(self, "warn_a", 0.0, warn_fade)


func _draw() -> void:
	if not pending:
		return
	var s := size
	var k := s.y / 1080.0
	var font := get_theme_default_font()
	var fs := int(30.0 * k)

	# "[E] Peek at the plate": a paper key cap, then the label
	var label := "Peek at the plate"
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cap := Vector2(46.0, 46.0) * k
	var gap := 14.0 * k
	var total := cap.x + gap + lw
	var y := s.y - 120.0 * k
	var cap_rect := Rect2(Vector2((s.x - total) / 2.0, y - cap.y / 2.0), cap)
	draw_rect(cap_rect, PAPER)
	draw_rect(cap_rect, INK, false, 3.0 * k)
	var ew := font.get_string_size("E", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, cap_rect.get_center() + Vector2(-ew / 2.0, fs * 0.35), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	_outlined_text(font, Vector2(cap_rect.end.x + gap, y + fs * 0.35), label, fs, PAPER, k)

	# Gaston's warning
	if warn_a > 0.0:
		var ww := font.get_string_size(WARNING, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_outlined_text(font, Vector2((s.x - ww) / 2.0, y - 60.0 * k), WARNING, fs, Color(PAPER, warn_a), k)


func _outlined_text(font: Font, pos: Vector2, text: String, fs: int, col: Color, k: float) -> void:
	# Ink outline so the text reads on any background (sky, black hole edge, ground)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(6.0 * k), Color(INK, col.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
