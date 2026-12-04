extends Node3D
## Main menu (T-369, PRD section 5): the project's main scene. A live 3D backdrop (the cabin's forest
## clearing, with the magic box on a mossy log; the cabin scene is reused so the place is built once) and the
## menu on the right. The first time the menu shows after launch, the camera comes down from above and
## settles; after that it drifts gently toward the cursor.
## Items: Continue (only with a save past the opening), New game, Chapters (reached ones), Album, Settings
## (ui/settings_page.gd), Credits, Quit (not on the web). Album: ui/album_page.gd, a photo opens full size here. Plays the team's menu track on the Music bus.

const CABIN := preload("res://levels/cabin.tscn")
const BOX_MESH := preload("res://levels/magic_box.res")
const OPENING := "res://levels/opening_wake.tscn"
const CREDITS := "res://ui/credits.tscn"
const SettingsPage := preload("res://ui/settings_page.gd")
const AlbumPage := preload("res://ui/album_page.gd")
const MUSIC := preload("res://audio/MenuAudioRealOne.mp3") # the team's menu track (Asher, T-370)
## The cabin's playable parts, left out of the backdrop.
const STRIP := ["Player", "OpeningDirector", "Margot", "TownExit", "DoorTrigger"]
## Jumping to chapter n: arrive from the area the story comes from, so its arrival line and quest start
## fresh; the clients of that chapter and later ones are reset (the album keeps its photos).
const CHAPTERS := [
	{"n": 1, "name": "Day One: the town", "area": &"square", "from": &"cabin", "card": "",
		"clients": [&"bernard", &"babette", &"newlyweds"]},
	{"n": 2, "name": "Day Two: market and farm", "area": &"market", "from": &"square", "card": "Day Two",
		"clients": [&"minou", &"bastien", &"twins"]},
	{"n": 3, "name": "Day Three: festival night", "area": &"festival", "from": &"market", "card": "Day Three",
		"clients": [&"mayor", &"ondine", &"town"]},
]

@export var box_position := Vector3(7.6, 0.74, 5.38) # on top of the cabin's Props/Prop_0 log
@export var camera_position := Vector3(7.6, 1.49, 7.98) # in front of the log, the forest behind
@export var look_at_point := Vector3(8.5, 1.19, 5.38) # right of the box: it sits left, the menu covers the right
@export var crane_height := 14.0 # how far above the rest spot the first shot starts
@export var crane_time := 3.5
@export var drift_degrees := Vector2(4.0, 2.5) # yaw, pitch at the screen's edges
@export var drift_speed := 2.0

static var _intro_played := false # the crane-down plays once per launch

var _rest: Transform3D
var _drift := Vector2.ZERO
var _settling := false
var _panel: Control
var _pages := {} # page name -> VBoxContainer

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	add_to_group(&"no_pause") # Esc does nothing here
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	DialogueManager.stop()
	QuestLog.clear()
	if SaveSystem.has_save():
		SaveSystem.load_game() # fresh from disk: the credits or a finished run may have changed memory
	var world := CABIN.instantiate()
	for n in STRIP:
		world.get_node(n).free() # before it enters the tree: no director, no player
	add_child(world)
	var box := MeshInstance3D.new()
	box.mesh = BOX_MESH
	box.position = box_position
	box.rotation.y = deg_to_rad(-20.0)
	box.scale = Vector3.ONE * 1.2
	add_child(box)
	camera.position = camera_position
	camera.look_at(look_at_point)
	_rest = camera.transform
	camera.current = true
	var music := AudioStreamPlayer.new()
	var track: AudioStreamMP3 = MUSIC.duplicate()
	track.loop = true
	music.stream = track
	music.bus = &"Music"
	add_child(music)
	music.play()
	_build_ui()
	if not _intro_played:
		_intro_played = true
		_crane()
	else:
		_panel.modulate.a = 1.0


## From high above, looking down at the box, down to the rest spot.
func _crane() -> void:
	_settling = true
	_panel.modulate.a = 0.0
	var start := Transform3D(Basis(), _rest.origin + Vector3.UP * crane_height)
	start = start.looking_at(box_position, Vector3.FORWARD) # straight down, "up" toward the forest
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_method(func(w: float): camera.transform = start.interpolate_with(_rest, w), 0.0, 1.0, crane_time)
	t.tween_property(_panel, "modulate:a", 1.0, 0.6)
	await t.finished
	_settling = false


func _process(delta: float) -> void:
	if _settling:
		return
	var vs := get_viewport().get_visible_rect().size
	var m := get_viewport().get_mouse_position() / vs * 2.0 - Vector2.ONE # -1..1 across the screen
	var target := Vector2(clampf(m.x, -1, 1) * drift_degrees.x, clampf(m.y, -1, 1) * drift_degrees.y)
	_drift = _drift.lerp(target, 1.0 - exp(-drift_speed * delta))
	camera.transform = _rest * Transform3D(Basis.from_euler(Vector3(deg_to_rad(-_drift.y), deg_to_rad(-_drift.x), 0)))


func _unhandled_input(event: InputEvent) -> void:
	# A click or key during the crane skips to the end of it.
	if _settling and event.is_pressed() and not event.is_echo():
		for t in get_tree().get_processed_tweens():
			t.custom_step(crane_time)


func can_continue() -> bool:
	return SaveSystem.has_save() and GameState.current_area in SceneFlow.AREAS and GameState.current_area != &"cabin"


func reached_chapters() -> Array:
	return CHAPTERS.filter(func(ch): return ch.n <= GameState.reached_chapter)


# --- Actions

func continue_game() -> void:
	SceneFlow.go_to(GameState.current_area) # by area, so a Day Three save comes back as the festival


func new_game() -> void:
	SaveSystem.delete_save() # also resets GameState
	SceneFlow.go_to_scene(OPENING)


func play_chapter(n: int) -> void:
	var ch: Dictionary = CHAPTERS[n - 1]
	for later in CHAPTERS:
		if later.n >= n:
			for id in later.clients:
				GameState.satisfied.erase(id)
	GameState.unlocked_chapters.assign(range(n + 1))
	GameState.current_chapter = n - 1 # SceneFlow moves it forward to n on arrival, and saves
	GameState.current_area = ch.from
	SceneFlow.go_to(ch.area, ch.card)


func show_credits() -> void:
	Credits.photo = null # no final photo behind them from here
	SceneFlow.go_to_scene(CREDITS)


# --- UI

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel = MarginContainer.new()
	_panel.anchor_left = 0.62
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	for side in ["left", "right", "top", "bottom"]:
		_panel.add_theme_constant_override("margin_" + side, 48 if side != "left" else 0)
	layer.add_child(_panel)
	var center := CenterContainer.new()
	_panel.add_child(center)
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PauseMenu.PAPER
	style.border_color = PauseMenu.INK
	style.set_border_width_all(4)
	style.set_content_margin_all(28)
	card.add_theme_stylebox_override("panel", style)
	card.custom_minimum_size = Vector2(360, 0)
	center.add_child(card)
	var stack := VBoxContainer.new()
	card.add_child(stack)

	var main := _page(stack, "main", "Hold Still A Minute!", 34)
	if can_continue():
		PauseMenu.make_button(main, "Continue", continue_game)
	PauseMenu.make_button(main, "New game", _show.bind("confirm") if SaveSystem.has_save() else new_game)
	if not reached_chapters().is_empty():
		PauseMenu.make_button(main, "Chapters", _show.bind("chapters"))
	if not GameState.album.is_empty():
		PauseMenu.make_button(main, "Album", _show.bind("album"))
	PauseMenu.make_button(main, "Settings", _show.bind("settings"))
	PauseMenu.make_button(main, "Credits", show_credits)
	if not OS.has_feature("web"): # a browser tab can't be quit
		PauseMenu.make_button(main, "Quit", get_tree().quit)

	var confirm := _page(stack, "confirm", "Start a new game?\nYour saved progress will be lost.", 22)
	PauseMenu.make_button(confirm, "Yes, start over", new_game)
	PauseMenu.make_button(confirm, "No, go back", _show.bind("main"))

	var chapters := _page(stack, "chapters", "Chapters", 28)
	for ch in reached_chapters():
		PauseMenu.make_button(chapters, ch.name, play_chapter.bind(ch.n))
	PauseMenu.make_button(chapters, "Back", _show.bind("main"))

	_pages["settings"] = SettingsPage.build(stack, _show.bind("main"))
	_pages["album"] = AlbumPage.build(stack, _show.bind("main"), view_photo)
	_show("main")


## An album photo full size over everything; a click or key closes it.
func view_photo(photo: Texture2D) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.8)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var big := TextureRect.new()
	big.texture = photo
	big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	big.set_anchors_preset(Control.PRESET_FULL_RECT)
	big.offset_left = 60
	big.offset_top = 40
	big.offset_right = -60
	big.offset_bottom = -70
	dim.add_child(big)
	var hint := Label.new()
	hint.text = "Click to close"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -50
	hint.add_theme_color_override("font_color", PauseMenu.PAPER)
	dim.add_child(hint)
	dim.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			layer.queue_free())


func _page(parent: Control, page: String, title: String, size: int) -> VBoxContainer:
	var col: VBoxContainer = PauseMenu.make_column(parent, title)
	col.get_child(0).add_theme_font_size_override("font_size", size)
	_pages[page] = col
	return col


func _show(page: String) -> void:
	for p in _pages:
		_pages[p].visible = p == page
