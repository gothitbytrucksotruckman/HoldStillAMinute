class_name Credits
extends Control
## The end of the game (ui/credits.tscn; levels/finale.gd fades here after the final photo).
## The final photo fills the screen, dims, then the credits scroll up over it: the text of CREDITS.md
## (exported with the game, export_presets.cfg include_filter), so the team's edits there show up here.
## Ends on "Thanks for playing!"; a click or key then goes back to the main menu (the main scene: still the
## opening until Phase 4's menu replaces it).

const SOURCE := "res://CREDITS.md"
const PAPER := Color("#E7E7E7")
const MUSIC := preload("res://audio/GameplayProbsAudio.mp3") # the team's credits track (Asher)

static var photo: Texture2D # set by the finale before the fade

@export var photo_time := 4.0 # seconds the photo shows alone
@export var dim_to := 0.3
@export var scroll_speed := 70.0 # pixels a second at 1080p
@export var music_db := -2.0 # measured 2.2 dB louder (RMS) than the menu track, which plays at 0 dB
@export var music_fade := 2.0

var done := false # read by tests

var _photo: TextureRect
var _text: Label
var _again: Label


func _ready() -> void:
	add_to_group(&"no_pause")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	QuestLog.clear() # the quest card would sit on top of the credits
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_photo = TextureRect.new()
	_photo.texture = photo
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_photo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_photo)
	var vs := get_viewport_rect().size # this Control isn't laid out yet in _ready
	var k := vs.y / 1080.0
	_text = Label.new()
	_text.text = credits_text("Thank You For Playing!")
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_color_override("font_color", PAPER)
	_text.add_theme_color_override("font_outline_color", Color.BLACK)
	_text.add_theme_constant_override("outline_size", int(6 * k))
	_text.add_theme_font_size_override("font_size", int(26 * k))
	_text.size = Vector2(vs.x * 0.7, 0)
	_text.position = Vector2(vs.x * 0.15, vs.y)
	add_child(_text)
	_again = Label.new()
	_again.text = "Click to return to the main menu"
	_again.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_again.add_theme_color_override("font_color", Color(PAPER, 0.7))
	_again.add_theme_font_size_override("font_size", int(18 * k))
	_again.position = Vector2(0, vs.y - 70 * k)
	_again.size = Vector2(vs.x, 40 * k)
	_again.hide()
	add_child(_again)
	_play()


func _play() -> void:
	await get_tree().create_timer(photo_time).timeout
	await create_tween().tween_property(_photo, "modulate:a", dim_to, 1.5).finished
	await get_tree().process_frame # the label's wrapped height is known after a layout pass
	var vs := get_viewport_rect().size
	var k := vs.y / 1080.0
	var line := _text.get_line_height()
	var end_y := vs.y * 0.5 - _text.size.y + line # "Thanks for playing!" stops in the middle
	_start_music()
	var t := create_tween()
	t.tween_property(_text, "position:y", end_y, (_text.position.y - end_y) / (scroll_speed * k))
	await t.finished
	done = true
	_again.show()


## The credits track fades in as the text starts to roll, on the Music bus like the menu track.
func _start_music() -> void:
	var track: AudioStreamMP3 = MUSIC.duplicate()
	track.loop = true # in case the credits outlast it
	var music := AudioStreamPlayer.new()
	music.stream = track
	music.bus = &"Music"
	music.volume_db = -80.0
	add_child(music)
	music.play()
	create_tween().tween_property(music, "volume_db", music_db, music_fade)


func _input(event: InputEvent) -> void:
	if not done:
		return
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		done = false
		GameState.reset() # a fresh run in memory; the save file stays until the next autosave
		QuestLog.clear()
		SceneFlow.go_to_scene(ProjectSettings.get_setting("application/run/main_scene"))


## CREDITS.md as plain lines: "# " becomes `title`, "## " a heading, "### " a name; ends with the thanks.
static func credits_text(title: String) -> String:
	var out := PackedStringArray()
	var f := FileAccess.open(SOURCE, FileAccess.READ)
	if f:
		for raw in f.get_as_text().split("\n"):
			var l := raw.strip_edges()
			if l.begins_with("# "):
				out.append(title)
				out.append("")
			elif l.begins_with("## "):
				out.append("")
				out.append(l.substr(3).to_upper())
			elif l.begins_with("### "):
				out.append(l.substr(4))
			else:
				out.append(l)
	out.append_array(["", "", "", "Thanks for playing!"])
	return "\n".join(out).strip_edges()
