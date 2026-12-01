extends CanvasLayer
## Esc pause card (autoload "PauseMenu"): Resume, or Restart from the beginning (asks once, then wipes the save
## and plays the opening again). Stand-in until Phase 4's settings menu.
## Opens on Esc, or when the browser lets go of the mouse (on web the first Esc usually goes to the browser).

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")

var _was_paused := false
var _last_mouse := Input.MOUSE_MODE_VISIBLE
var _main: VBoxContainer
var _confirm: VBoxContainer


func _ready() -> void:
	layer = 30 # above the dialogue box (20)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if visible:
		_resume()
	else:
		open()


func _process(_delta: float) -> void:
	# The browser dropped pointer lock (Esc) while playing: treat it like Esc. Dialogue and the peek screen
	# free the mouse too, but they pause the game first.
	var mode := Input.mouse_mode
	if _last_mouse == Input.MOUSE_MODE_CAPTURED and mode == Input.MOUSE_MODE_VISIBLE \
			and not visible and not get_tree().paused and not DialogueManager.is_playing:
		open()
	_last_mouse = mode


func open() -> void:
	if visible or SceneFlow.busy:
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_confirm(false)
	show()


func _resume() -> void:
	hide()
	get_tree().paused = _was_paused # dialogue keeps its own pause
	# The mouse stays free; the next click in the game captures it again (player.gd).


func _restart() -> void:
	hide()
	DialogueManager.stop()
	QuestLog.clear()
	SaveSystem.delete_save()
	get_tree().paused = false
	get_tree().change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))


func _show_confirm(on: bool) -> void:
	_main.visible = not on
	_confirm.visible = on


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP # nothing behind the card gets clicks
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = INK
	style.set_border_width_all(4)
	style.set_content_margin_all(28)
	card.add_theme_stylebox_override("panel", style)
	card.custom_minimum_size = Vector2(380, 0)
	center.add_child(card)

	var stack := VBoxContainer.new()
	card.add_child(stack)

	_main = _column(stack, "Paused")
	_button(_main, "Resume", _resume)
	_button(_main, "Restart from the beginning", _show_confirm.bind(true))

	_confirm = _column(stack, "Start over from the beginning?\nYour progress will be lost.")
	_button(_confirm, "Yes, start over", _restart)
	_button(_confirm, "No, go back", _show_confirm.bind(false))


func _column(parent: Control, title: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	parent.add_child(col)
	var label := Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", INK)
	label.add_theme_font_size_override("font_size", 24)
	col.add_child(label)
	return col


func _button(parent: Control, text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 20)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, INK)
	for state in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = PAPER.darkened(0.12 if state == "hover" else 0.2 if state == "pressed" else 0.0)
		s.border_color = INK
		s.set_border_width_all(3 if state == "focus" else 2)
		s.set_content_margin_all(10)
		b.add_theme_stylebox_override(state, s)
	b.pressed.connect(action)
	parent.add_child(b)
