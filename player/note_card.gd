extends Control
## Request note card (PRD section 5, In-game HUD): the current client's name, request line and optional
## sketch, top-right. Opens when a job starts; Tab ("note") toggles it. When closed, a small "Tab Note"
## chip remains. Hidden while the box is raised (the view is from inside the box), with no job, and once
## the job is done (client satisfied).

const INK := Color("#2F2F2F")
const PAPER := Color(0.95, 0.9, 0.81)

var open := false:
	set(v):
		open = v
		queue_redraw()

var _photo_camera: Node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photo_camera = owner.get_node_or_null("PhotoCamera") if owner else null
	GameState.client_changed.connect(func(_id): open = GameState.current_job != null)


func _unhandled_input(event: InputEvent) -> void:
	if _active() and event.is_action_pressed("note"):
		open = not open
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var show_it: bool = _active() and not (_photo_camera and _photo_camera.raised)
	if visible != show_it:
		visible = show_it


func _active() -> bool:
	return GameState.current_job != null and not GameState.is_satisfied(GameState.current_job.id)


func _draw() -> void:
	var job: ClientJob = GameState.current_job
	if job == null:
		return
	var s := size
	var k := s.y / 1080.0
	var font := get_theme_default_font()
	var m := 32.0 * k

	if not open:
		_chip(font, k, m)
		return

	var w := 380.0 * k
	var pad := 20.0 * k
	var sketch_w := 110.0 * k if job.sketch else 0.0
	var text_x := pad + (sketch_w + 14.0 * k if job.sketch else 0.0)
	var text_w := w - text_x - pad
	var fs_title := int(26.0 * k)
	var fs_body := int(21.0 * k)
	var body_h := font.get_multiline_string_size(job.request_text, HORIZONTAL_ALIGNMENT_LEFT, text_w, fs_body).y
	var h := maxf(pad + fs_title * 1.4 + body_h + pad + 22.0 * k, sketch_w + 2.0 * pad)
	var card := Rect2(s.x - m - w, m, w, h)
	draw_rect(card, PAPER)
	draw_rect(card, INK, false, 3.0 * k)
	if job.sketch:
		draw_texture_rect(job.sketch, Rect2(card.position + Vector2(pad, pad), Vector2(sketch_w, sketch_w)), false)
	var p := card.position + Vector2(text_x, pad + fs_title)
	draw_string(font, p, job.display_name, HORIZONTAL_ALIGNMENT_LEFT, text_w, fs_title, INK)
	draw_multiline_string(font, p + Vector2(0, fs_title * 0.4 + fs_body), job.request_text,
		HORIZONTAL_ALIGNMENT_LEFT, text_w, fs_body, -1, INK)
	var hint := "Tab to hide"
	var fs_hint := int(15.0 * k)
	var hw := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_hint).x
	draw_string(font, card.end - Vector2(hw + 10.0 * k, 8.0 * k), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_hint, Color(INK, 0.6))


## Closed state: a small "[Tab] Note" chip so the player knows the card is there.
func _chip(font: Font, k: float, m: float) -> void:
	var fs := int(20.0 * k)
	var label := "Note"
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var kw := font.get_string_size("Tab", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cap := Rect2(0, 0, kw + 16.0 * k, 34.0 * k)
	var total := cap.size.x + 10.0 * k + lw
	cap.position = Vector2(size.x - m - total, m)
	draw_rect(cap, PAPER)
	draw_rect(cap, INK, false, 2.0 * k)
	draw_string(font, cap.position + Vector2(8.0 * k, cap.size.y / 2.0 + fs * 0.35), "Tab", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var pos := Vector2(cap.end.x + 10.0 * k, cap.position.y + cap.size.y / 2.0 + fs * 0.35)
	draw_string_outline(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(5.0 * k), INK)
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PAPER)
