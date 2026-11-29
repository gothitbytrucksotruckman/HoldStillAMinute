extends Control
## "F  Talk" just below the screen center while an Interactable is in reach. Same key-cap look as the
## plate prompt (camera/plate_prompt.gd).

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")

var text_prompt := "":
	set(v):
		text_prompt = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS # dialogue pauses the interactor, so the hint hides itself
	DialogueManager.line_started.connect(func(_i: int): hide()) # at once, not a frame later


func _process(_delta: float) -> void:
	visible = not DialogueManager.is_playing # no "F" prompt during any dialogue


func _draw() -> void:
	if text_prompt == "":
		return
	var s := size
	var k := s.y / 1080.0
	var font := get_theme_default_font()
	var fs := int(28.0 * k)
	var lw := font.get_string_size(text_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var cap := Vector2(42.0, 42.0) * k
	var gap := 12.0 * k
	var y := s.y / 2.0 + 90.0 * k
	var cap_rect := Rect2(Vector2((s.x - cap.x - gap - lw) / 2.0, y - cap.y / 2.0), cap)
	draw_rect(cap_rect, PAPER)
	draw_rect(cap_rect, INK, false, 3.0 * k)
	var fw := font.get_string_size("F", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, cap_rect.get_center() + Vector2(-fw / 2.0, fs * 0.35), "F", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var pos := Vector2(cap_rect.end.x + gap, y + fs * 0.35)
	draw_string_outline(font, pos, text_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(6.0 * k), INK)
	draw_string(font, pos, text_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PAPER)
