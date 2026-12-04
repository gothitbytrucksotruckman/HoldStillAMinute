extends CanvasLayer
## Quest list, top left (autoload "QuestLog", T-319): the current goal in plain words and a few lines under
## it, each with a box that gets ticked. Set by the area's directors (opening, chapter) and the clients.
## Hidden while there is no goal (e.g. the wake-up cutscene).

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")
const WIDTH := 0.21 # of screen width

var title := ""
var lines: Array = [] # [{id: StringName, text: String, done: bool}], in the order they were added

var _view: Control


func _ready() -> void:
	layer = 1 # with the game HUD; the peek screen, dialogue, tutorial and pause cards all cover it
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_card)
	_view.resized.connect(_view.queue_redraw)
	add_child(_view)


## New goal; replaces the old one and its lines.
func set_goal(new_title: String, new_lines: Array = []) -> void:
	title = new_title
	lines = []
	for l in new_lines:
		lines.append({"id": StringName(l.id), "text": l.text, "done": l.get("done", false)})
	_view.queue_redraw()


## Just the title (e.g. a counter changed); lines stay.
func set_title(new_title: String) -> void:
	title = new_title
	_view.queue_redraw()


## Adds a line, or updates it if `id` is already there. A `last` line stays below the lines added after it
## (Chapter 3's "???" slot under the clients met later).
func set_line(id: StringName, text: String, done := false, last := false) -> void:
	for l in lines:
		if l.id == id:
			l.text = text
			l.done = done
			_view.queue_redraw()
			return
	var at := lines.size() if last else lines.find_custom(func(l): return l.get("last", false))
	lines.insert(at if at >= 0 else lines.size(), {"id": id, "text": text, "done": done, "last": last})
	_view.queue_redraw()


func tick(id: StringName, done := true) -> void:
	for l in lines:
		if l.id == id:
			l.done = done
	_view.queue_redraw()


func is_done(id: StringName) -> bool:
	for l in lines:
		if l.id == id:
			return l.done
	return false


func clear() -> void:
	set_goal("")


func _draw_card() -> void:
	if title == "":
		return
	var s := _view.size
	var k := s.y / 1080.0
	var font := _view.get_theme_default_font()
	var fs_title := int(20.0 * k)
	var fs := int(17.0 * k)
	var pad := 12.0 * k
	var w := s.x * WIDTH
	var text_w := w - pad * 2.0
	var box := 14.0 * k # tick box size
	var line_w := text_w - box - 9.0 * k

	# Measure first so the card fits its text
	var th := font.get_multiline_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, text_w, fs_title).y
	var heights := []
	for l in lines:
		heights.append(font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, line_w, fs).y)
	var h := pad + th + (7.0 * k if lines.size() > 0 else 0.0)
	for lh in heights:
		h += lh + 5.0 * k
	h += pad - (5.0 * k if lines.size() > 0 else 0.0)

	var card := Rect2(Vector2(18.0, 18.0) * k, Vector2(w, h))
	_view.draw_rect(card, Color(PAPER, 0.94))
	_view.draw_rect(card, INK, false, 2.0 * k)
	var y := card.position.y + pad
	_view.draw_multiline_string(font, Vector2(card.position.x + pad, y + fs_title * 0.8), title,
		HORIZONTAL_ALIGNMENT_LEFT, text_w, fs_title, -1, INK)
	y += th + 7.0 * k
	for i in lines.size():
		var l: Dictionary = lines[i]
		var bx := Rect2(Vector2(card.position.x + pad, y + fs * 0.15), Vector2(box, box))
		_view.draw_rect(bx, INK, false, maxf(1.5, 2.0 * k)) # at least 1.5 px, or thin edges drop out at small windows
		if l.done:
			_view.draw_polyline(PackedVector2Array([bx.position + Vector2(0.2, 0.5) * box,
				bx.position + Vector2(0.45, 0.78) * box, bx.position + Vector2(0.85, 0.2) * box]), INK, 2.5 * k)
		var col := Color(INK, 0.5) if l.done else INK
		_view.draw_multiline_string(font, Vector2(bx.end.x + 9.0 * k, y + fs * 0.85), l.text,
			HORIZONTAL_ALIGNMENT_LEFT, line_w, fs, -1, col)
		y += heights[i] + 5.0 * k
