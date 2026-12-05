extends CanvasLayer
## DialogueManager (autoload): shows dialogue lines in a box with the speaker's portrait and name, types
## the text out letter by letter with a pitch-varied blip (PRD section 5, "Dialogue").
##
##   await DialogueManager.play([{"name": "Margot", "portrait": tex, "text": "Grandpa!"}, ...])
##
## F (interact) or a left click advances: the first press finishes the line being typed, the next one
## goes to the next line. The game is paused while a dialogue plays. Small custom system instead of a
## plugin (PRD section 7 allows either; this avoids a third-party download).

signal line_started(index: int)
signal finished

const INK := Color("#2F2F2F")
const PAPER := Color(0.95, 0.9, 0.81)

@export var chars_per_second := 45.0
@export var blip_every := 2 # letters per blip

var is_playing := false

var _lines: Array = []
var _index := 0
var _rest := "" # text of the current line that didn't fit; shown as the next page on F
var _shown := 0.0
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _was_paused := false
var _line_shown := false

var _panel: PanelContainer
var _portrait: TextureRect
var _name: Label
var _text: Label
var _more: Label
var _blip: AudioStreamPlayer


func _ready() -> void:
	layer = 20 # above the HUD and the peek screen
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps running while the game is paused
	_build_ui()
	_blip = AudioStreamPlayer.new()
	_blip.stream = _make_blip()
	_blip.volume_db = -8.0
	_blip.bus = &"SFX"
	add_child(_blip)
	_panel.hide()


## Plays the lines in order and returns when the last one is dismissed.
## Each line: {name: String, portrait: Texture2D (optional), text: String}.
func play(lines: Array) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_index = 0
	is_playing = true
	_was_paused = get_tree().paused
	get_tree().paused = true
	_mouse_before = Input.mouse_mode
	_panel.show()
	_line_shown = false
	await get_tree().process_frame # let the box lay out once, so the text area has its real size
	_show_line()
	await finished


func _show_line() -> void:
	var line: Dictionary = _lines[_index]
	_name.text = line.get("name", "")
	_portrait.texture = line.get("portrait")
	_portrait.visible = _portrait.texture != null
	_show_page(line.get("text", ""))
	_line_shown = true
	line_started.emit(_index)


## Shows as much of `text` as fits the fixed box; the rest waits in _rest for the next F press.
func _show_page(text: String) -> void:
	var fit := _fit(text)
	_rest = text.substr(fit.length()).strip_edges()
	_text.text = fit
	_text.visible_characters = 0
	_shown = 0.0
	_more.hide()


## Longest run of whole words from the start of `text` that fits the text area's size.
func _fit(text: String) -> String:
	var font := _text.get_theme_font("font")
	var fs := _text.get_theme_font_size("font_size")
	var w := _text.size.x
	var h := _text.size.y
	if w <= 0.0 or font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y <= h:
		return text
	var words := text.split(" ")
	var out := ""
	for word in words:
		var next := word if out == "" else out + " " + word
		if font.get_multiline_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y > h and out != "":
			break
		out = next
	return out


func _process(delta: float) -> void:
	if not is_playing:
		return
	var total := _text.get_total_character_count()
	if _text.visible_characters >= total:
		return
	var before := _text.visible_characters
	_shown += delta * chars_per_second
	_text.visible_characters = mini(int(_shown), total)
	for i in range(before, _text.visible_characters):
		if i % blip_every == 0 and _text.text[i] != " ":
			_blip.pitch_scale = randf_range(0.85, 1.25)
			_blip.play()
	if _text.visible_characters >= total:
		_more.show()


func _input(event: InputEvent) -> void:
	if not is_playing or PauseMenu.visible: # clicks on the pause card must not advance the line behind it
		return
	if not _line_shown: # the frame between play() and the first line: a press there would skip past the end
		return
	var advance: bool = event.is_action_pressed("interact") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if not advance:
		return
	get_viewport().set_input_as_handled() # the press must not also fire the shutter or talk again
	if _text.visible_characters < _text.get_total_character_count():
		_text.visible_characters = _text.get_total_character_count() # finish the line first
		_more.show()
		return
	if _rest != "": # same line continues on the next page
		_show_page(_rest)
		return
	_index += 1
	if _index < _lines.size():
		_show_line()
	else:
		_end()


## Drops the current dialogue without finishing it (restart from the pause menu). Whoever awaited play()
## belongs to the scene being thrown away, so `finished` is not emitted.
func stop() -> void:
	is_playing = false
	_panel.hide()


func _end() -> void:
	is_playing = false
	_panel.hide()
	get_tree().paused = _was_paused
	# Re-capture if it was captured, but never free the mouse: dialogue doesn't free it itself, and a stale
	# "visible" (dialogue started before the player captured it) would read as Esc to the pause card.
	if _mouse_before == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = _mouse_before
	finished.emit()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# The whole dialogue (portrait + box) shows and hides together
	_panel = PanelContainer.new() # invisible wrapper filling the screen
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_panel)
	var stage := Control.new()
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(stage)

	# Portrait: large, standing on the box's top-left corner; added first so the box covers its feet
	_portrait = TextureRect.new()
	_portrait.anchor_left = 0.14
	_portrait.anchor_right = 0.40
	_portrait.anchor_top = 0.30
	_portrait.anchor_bottom = 0.86 # a bit below the box's top edge: feet tucked behind the box
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_portrait)

	# Box: smaller, bottom center
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = INK
	style.set_border_width_all(4)
	style.content_margin_left = 22
	style.content_margin_right = 64 # keeps text clear of the "F ▸" indicator in the bottom-right corner
	style.content_margin_top = 12
	style.content_margin_bottom = 10
	box.add_theme_stylebox_override("panel", style)
	box.anchor_left = 0.18
	box.anchor_right = 0.82
	box.anchor_top = 0.77 # room for two rows of text; longer lines page (_fit)
	box.anchor_bottom = 0.96
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	box.add_child(col)

	_name = Label.new()
	_name.add_theme_color_override("font_color", INK)
	_name.add_theme_font_size_override("font_size", 22)
	col.add_child(_name)

	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.clip_text = true # a long line clips instead of growing the box (keep lines to ~2 rows)
	_text.add_theme_color_override("font_color", INK)
	_text.add_theme_font_size_override("font_size", 19)
	col.add_child(_text)

	_more = Label.new()
	_more.text = "F ▸"
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_more.add_theme_color_override("font_color", INK)
	_more.add_theme_font_size_override("font_size", 16)
	# Outside the box's column, pinned over its bottom-right corner: showing it must not resize the box.
	_more.anchor_left = 0.82
	_more.anchor_right = 0.82
	_more.anchor_top = 0.96
	_more.anchor_bottom = 0.96
	_more.offset_left = -70
	_more.offset_right = -18
	_more.offset_top = -34
	_more.offset_bottom = -8
	_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_more)


## A 35 ms soft tone made at startup (no audio file needed; a plain sample, so it also plays on web).
func _make_blip() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 0.035)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var env := sin(PI * float(i) / n) # fade in and out, no clicks
		var v := int(sin(TAU * 660.0 * t) * env * 0.35 * 32767.0)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
