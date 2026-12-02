extends Control
## While the newest photo hasn't been looked at yet: a steady "[E] Peek at the photo" prompt (bottom center).
## While a double-exposure plate waits (T-355) the label says so instead.

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")

var pending := false:
	set(v):
		pending = v
		queue_redraw()
var label := "Peek at the photo":
	set(v):
		label = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE




func _draw() -> void:
	if not pending:
		return
	var s := size
	var k := s.y / 1080.0
	var font := get_theme_default_font()
	var fs := int(30.0 * k)

	# "[E] Peek at the photo": a paper key cap, then the label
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



func _outlined_text(font: Font, pos: Vector2, text: String, fs: int, col: Color, k: float) -> void:
	# Ink outline so the text reads on any background (sky, black hole edge, ground)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(6.0 * k), Color(INK, col.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
