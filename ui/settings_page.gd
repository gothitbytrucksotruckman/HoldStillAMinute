extends RefCounted
## Settings (T-370, PRD section 4): master / music / SFX volume, mouse sensitivity, exposure mode, anti-aliasing.
## Each change applies and saves at once (SaveSystem: user://settings.json, kept across new games).
## Built into the main menu's card and the pause card: preload this script, then SettingsPage.build(parent, on_back).
## Music = the menu's track and the ambience beds (birds, crowds); SFX = steps, page turns, dialogue blips.

const VOLUMES := [["Master volume", "master_volume"], ["Music and ambience", "music_volume"], ["Sound effects", "sfx_volume"]]
const HOLD_TEXT := "Exposure: hold left-click"
const TOGGLE_TEXT := "Exposure: click to start, click to stop"
const AA_TEXT := "Smooth edges (anti-aliasing): %s"


static func build(parent: Control, on_back: Callable) -> VBoxContainer:
	var col: VBoxContainer = PauseMenu.make_column(parent, "Settings")
	for v in VOLUMES:
		_slider(col, v[0], v[1], 0.0, 1.0, 0.05)
	_slider(col, "Mouse sensitivity", "mouse_sensitivity", 0.0005, 0.005, 0.0001)
	PauseMenu.make_button(col, "", func(): pass)
	var mode: Button = col.get_child(col.get_child_count() - 1)
	mode.text = TOGGLE_TEXT if GameState.settings.exposure_mode == "toggle" else HOLD_TEXT
	mode.pressed.connect(func():
		var toggle: bool = GameState.settings.exposure_mode != "toggle"
		_change("exposure_mode", "toggle" if toggle else "hold")
		mode.text = TOGGLE_TEXT if toggle else HOLD_TEXT)
	PauseMenu.make_button(col, "", func(): pass)
	var aa: Button = col.get_child(col.get_child_count() - 1)
	aa.text = AA_TEXT % ("on" if GameState.settings.anti_aliasing else "off")
	aa.pressed.connect(func():
		var on: bool = not GameState.settings.anti_aliasing
		_change("anti_aliasing", on)
		aa.text = AA_TEXT % ("on" if on else "off"))
	PauseMenu.make_button(col, "Back", on_back)
	return col


static func _slider(col: VBoxContainer, label: String, key: String, lo: float, hi: float, step: float) -> void:
	var l := Label.new()
	l.text = label
	l.add_theme_color_override("font_color", PauseMenu.INK)
	l.add_theme_font_size_override("font_size", 18)
	col.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = GameState.settings[key]
	s.custom_minimum_size = Vector2(280, 24)
	s.value_changed.connect(func(v: float): _change(key, v))
	col.add_child(s)


static func _change(key: String, value: Variant) -> void:
	GameState.settings[key] = value
	SaveSystem.apply_settings()
	SaveSystem.save_settings()
