extends Node3D
## Main menu (T-369, PRD section 5): the project's main scene. A live 3D backdrop (the cabin's forest
## clearing, with the magic box on a mossy log; the cabin scene is reused so the place is built once) and the
## menu on the right. The first time the menu shows after launch, the title intro (T-372, PRD section 5)
## plays: the camera comes down from above and settles, the box takes a real long exposure while Biscuit
## walks past on the log (she fades out of it), the developed photo fills the screen with the title, then it
## dissolves back to the live scene and the menu. Any click or key skips it. Then the view drifts toward the cursor.
## Items: Continue (only with a save past the opening), New game, Chapters (reached ones), Album, Settings
## (ui/settings_page.gd), Credits, Quit (not on the web). Album: ui/album_page.gd, a photo opens full size here. Plays the team's menu track on the Music bus.

const CABIN := preload("res://levels/cabin.tscn")
const BOX_MESH := preload("res://levels/magic_box.res")
const OPENING := "res://levels/opening_wake.tscn"
const SettingsPage := preload("res://ui/settings_page.gd")
const AlbumPage := preload("res://ui/album_page.gd")
const MUSIC := preload("res://audio/MenuAudioRealOne.mp3") # the team's menu track (Asher, T-370)
const PHOTO_CAMERA := preload("res://camera/photo_camera.tscn") # the game's own exposure renderer
const LOGO := preload("res://art/game-logo-title.png") # the team's logo (art/game-logo.png trimmed, 720 px wide)
const WALKER := preload("res://characters/walker.gd")
const BISCUIT := preload("res://characters/biscuit.png")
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
@export var exposure_time := 4.0 # inside the default band (2-6 s): a well-exposed photo
@export var photo_hold := 2.5 # seconds the developed photo and title stay before the live scene returns
static var _intro_played := false # the title intro plays once per launch

var _skipped := false
var _crane_tween: Tween
var _photo_cam: Node
var _overlay: TextureRect
var _title: Label

var _rest: Transform3D
var _drift := Vector2.ZERO
var _settling := false
var _panel: Control
var _pages := {} # page name -> VBoxContainer
var _logo: Control # shown over the main page only; the taller pages need the room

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
	_add_biscuit()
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
		_intro()
	else:
		_panel.modulate.a = 1.0


## Biscuit strolls back and forth along the log, right of the box: the long exposure's moving thing.
func _add_biscuit() -> void:
	var cat := Node3D.new()
	cat.set_script(WALKER)
	cat.half_width = 0.6
	cat.speed = 0.5
	cat.walk_min = 600.0 # never stops: she always leaves a trail in the photo
	cat.walk_max = 600.0
	cat.position = box_position + Vector3(0.94, 0.0, 0.34) * 1.1 + Vector3.UP * 0.01 # along the log's axis
	cat.rotation.y = deg_to_rad(-20.0) # her local x runs along the log
	var sprite := Sprite3D.new()
	sprite.name = "Sprite3D"
	sprite.texture = BISCUIT
	sprite.pixel_size = 0.0007497 # as in the cabin
	sprite.position.y = 0.246
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	cat.add_child(sprite)
	add_child(cat)


func _intro() -> void:
	_settling = true
	_panel.modulate.a = 0.0
	_panel.visible = false # see-through buttons would still take the click meant to skip
	_photo_cam = PHOTO_CAMERA.instantiate()
	_photo_cam.view_camera = camera
	add_child(_photo_cam)
	_photo_cam.get_node("HUD").visible = false # only its renderer is used
	# 1. From high above, looking down at the box, down to the rest spot.
	var start := Transform3D(Basis(), _rest.origin + Vector3.UP * crane_height)
	start = start.looking_at(box_position, Vector3.FORWARD) # straight down, "up" toward the forest
	_crane_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_crane_tween.tween_method(func(w: float): camera.transform = start.interpolate_with(_rest, w), 0.0, 1.0, crane_time)
	await _crane_tween.finished
	# 2. The long exposure.
	if not _skipped:
		_photo_cam._open_shutter() # the box ticks while open and clicks when it closes (photo_camera.gd)
		# The plate's own open time, not the clock: a slow frame rate (the web) would under-expose it.
		while not _skipped and _photo_cam.accumulator.open_time < exposure_time:
			await get_tree().process_frame
	if not _skipped:
		_photo_cam._close_shutter()
		if _photo_cam.waiting: # a Day Three save: the box keeps plates waiting (double exposure)
			_photo_cam.finish_plate()
		var got: Array = await _photo_cam.photo_kept
		# 3. The developed photo with the title in it.
		if not _skipped:
			_overlay.texture = got[0]
			var t := create_tween()
			t.tween_property(_overlay, "modulate:a", 1.0, 0.35)
			t.tween_property(_title, "modulate:a", 1.0, 0.9)
			await _wait(photo_hold + 1.25)
	# 4. Back to the live scene and the menu.
	if _photo_cam.exposing:
		_photo_cam._close_shutter()
	camera.transform = _rest
	_panel.visible = true
	var back := create_tween().set_parallel()
	back.tween_property(_overlay, "modulate:a", 0.0, 0.9)
	back.tween_property(_title, "modulate:a", 0.0, 0.6)
	back.tween_property(_panel, "modulate:a", 1.0, 0.9)
	_settling = false
	await back.finished
	_photo_cam.queue_free()


## Seconds of waiting that a skip cuts short.
func _wait(seconds: float) -> void:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not _skipped and Time.get_ticks_msec() < end:
		await get_tree().process_frame


func _process(delta: float) -> void:
	if _settling:
		return
	var vs := get_viewport().get_visible_rect().size
	var m := get_viewport().get_mouse_position() / vs * 2.0 - Vector2.ONE # -1..1 across the screen
	var target := Vector2(clampf(m.x, -1, 1) * drift_degrees.x, clampf(m.y, -1, 1) * drift_degrees.y)
	_drift = _drift.lerp(target, 1.0 - exp(-drift_speed * delta))
	camera.transform = _rest * Transform3D(Basis.from_euler(Vector3(deg_to_rad(-_drift.y), deg_to_rad(-_drift.x), 0)))


func _unhandled_input(event: InputEvent) -> void:
	# A click or key during the intro skips it.
	if _settling and not _skipped and event.is_pressed() and not event.is_echo():
		_skipped = true
		if _crane_tween and _crane_tween.is_running():
			_crane_tween.custom_step(crane_time)
		get_viewport().set_input_as_handled()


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


# --- UI

func _build_ui() -> void:
	var photo_layer := CanvasLayer.new() # the intro's developed photo, under the menu card
	add_child(photo_layer)
	_overlay = TextureRect.new()
	_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.modulate.a = 0.0
	photo_layer.add_child(_overlay)
	_title = Label.new()
	_title.text = "Hold Still A Minute!"
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.anchor_top = 0.78 # on the light ground below the log, clear of the box
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override("font_color", PauseMenu.INK)
	_title.add_theme_color_override("font_outline_color", PauseMenu.PAPER)
	_title.add_theme_constant_override("outline_size", 10)
	_title.add_theme_font_size_override("font_size", 64)
	_title.modulate.a = 0.0
	photo_layer.add_child(_title)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_panel = MarginContainer.new()
	_panel.anchor_left = 0.62
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	for side in ["left", "right", "top", "bottom"]:
		_panel.add_theme_constant_override("margin_" + side, {"left": 0, "right": 48}.get(side, 16))
	layer.add_child(_panel)
	# The team's logo right above the menu card, as wide as the card; it takes the height the card leaves free,
	# so it shrinks on the taller pages (Settings, Credits) and sits on the card's top edge.
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation", 10)
	column.alignment = BoxContainer.ALIGNMENT_CENTER # centres the card when the logo is hidden
	_panel.add_child(column)
	var logo_box := AspectRatioContainer.new()
	logo_box.ratio = float(LOGO.get_width()) / LOGO.get_height()
	logo_box.alignment_vertical = AspectRatioContainer.ALIGNMENT_END
	logo_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(logo_box)
	_logo = logo_box
	var logo := TextureRect.new()
	logo.texture = LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS # a big drawing shown small: keep lines smooth
	logo_box.add_child(logo)
	var center := CenterContainer.new()
	column.add_child(center)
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

	var main := _page(stack, "main", "", 34) # the logo above says the name
	main.get_child(0).hide()
	if can_continue():
		PauseMenu.make_button(main, "Continue", continue_game)
	PauseMenu.make_button(main, "New game", _show.bind("confirm") if SaveSystem.has_save() else new_game)
	if not reached_chapters().is_empty():
		PauseMenu.make_button(main, "Chapters", _show.bind("chapters"))
	if not GameState.album.is_empty():
		PauseMenu.make_button(main, "Album", _show.bind("album"))
	PauseMenu.make_button(main, "Settings", _show.bind("settings"))
	PauseMenu.make_button(main, "Credits", _show.bind("credits"))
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

	# The CREDITS.md text to read at leisure; the scrolling credits scene stays for the end of the game.
	var credits := _page(stack, "credits", "Credits", 28)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(330, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	credits.add_child(scroll)
	var text := Label.new()
	text.text = Credits.credits_text("CREDITS")
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 310
	text.add_theme_color_override("font_color", PauseMenu.INK)
	text.add_theme_font_size_override("font_size", 16)
	scroll.add_child(text)
	PauseMenu.make_button(credits, "Back", _show.bind("main"))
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
	_logo.visible = page == "main"
