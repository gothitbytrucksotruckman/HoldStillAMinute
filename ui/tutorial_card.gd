extends CanvasLayer
## Tutorial pop-up cards (autoload "TutorialCard", T-318): a paper card with an optional picture and one
## or two lines, page by page. `await TutorialCard.show_pages(pages)` pauses the game, frees the mouse, and
## returns when the last page is closed (button, or Enter / Space / F). Each page: {text: String, image:
## Texture2D (optional)}. While a card is up it swallows key presses, so E / Esc can't close what's behind.

signal closed

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")

var _pages: Array = []
var _index := 0
var _was_paused := false
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _image: TextureRect
var _dim: ColorRect
var _center: CenterContainer
var _text: Label
var _count: Label
var _button: Button
var _page_sound: AudioStreamPlayer


func _ready() -> void:
	layer = 25 # above the dialogue box (20) and the peek screen, under the pause card (30)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_page_sound = AudioStreamPlayer.new()
	_page_sound.stream = preload("res://audio/Page turning.mp3")
	_page_sound.volume_db = -6.0
	_page_sound.bus = &"SFX"
	add_child(_page_sound)
	hide()


## over_ui: the card sits in the upper part of the screen without dimming, so what it explains (e.g. the
## peek screen's meter) stays readable below it.
func show_pages(pages: Array, over_ui := false) -> void:
	if pages.is_empty():
		return
	_dim.color.a = 0.0 if over_ui else 0.55
	_center.anchor_bottom = 0.72 if over_ui else 1.0
	_pages = pages
	_index = 0
	_was_paused = get_tree().paused
	_mouse_before = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_page()
	show()
	await closed


func _show_page() -> void:
	_page_sound.play() # every page, the first one included
	var page: Dictionary = _pages[_index]
	_image.texture = page.get("image")
	_image.visible = _image.texture != null
	if _image.texture: # each picture at its own shape, 620 px wide
		var t: Texture2D = _image.texture
		_image.custom_minimum_size = Vector2(620, 620.0 * t.get_height() / t.get_width())
	_text.text = page.get("text", "")
	_count.text = "%d / %d" % [_index + 1, _pages.size()] if _pages.size() > 1 else ""
	_button.text = "Next" if _index < _pages.size() - 1 else "Got it"


func next() -> void:
	if not visible:
		return
	_index += 1
	if _index < _pages.size():
		_show_page()
		return
	hide()
	get_tree().paused = _was_paused
	Input.mouse_mode = _mouse_before
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible or PauseMenu.visible:
		return
	if event is InputEventKey or event is InputEventAction:
		get_viewport().set_input_as_handled() # keys must not reach the peek screen / camera behind
		if event.is_pressed() and not event.is_echo() and (event.is_action("interact") \
				or (event is InputEventKey and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE])):
			next()


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.55)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_center = CenterContainer.new()
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.add_child(_center)
	var center := _center

	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = INK
	style.set_border_width_all(4)
	style.set_content_margin_all(24)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	card.add_child(col)

	_image = TextureRect.new()
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	col.add_child(_image)

	_text = Label.new()
	_text.custom_minimum_size = Vector2(620, 0)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.add_theme_color_override("font_color", INK)
	_text.add_theme_font_size_override("font_size", 22)
	col.add_child(_text)

	var row := HBoxContainer.new()
	col.add_child(row)
	_count = Label.new()
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.add_theme_color_override("font_color", Color(INK, 0.6))
	_count.add_theme_font_size_override("font_size", 18)
	row.add_child(_count)

	_button = Button.new()
	_button.custom_minimum_size = Vector2(150, 0)
	_button.add_theme_font_size_override("font_size", 20)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_button.add_theme_color_override(state, INK)
	for state in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = PAPER.darkened(0.12 if state == "hover" else 0.2 if state == "pressed" else 0.06)
		s.border_color = INK
		s.set_border_width_all(3 if state == "focus" else 2)
		s.set_content_margin_all(10)
		_button.add_theme_stylebox_override(state, s)
	_button.pressed.connect(next)
	row.add_child(_button)
