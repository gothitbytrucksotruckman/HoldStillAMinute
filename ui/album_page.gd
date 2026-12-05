extends RefCounted
## Album (T-371, PRD section 5): the best accepted photo per client (GameState.album, saved as PNGs by
## SaveSystem), in story order; clients not photographed yet show an empty frame. A photo opens full size.
## Built into the main menu's card: preload this script, then AlbumPage.build(parent, on_back, on_view).
## The final crowd photo isn't judged or kept, so it isn't here.

## The opening's cactus photo isn't a hand-over, so it never reaches the album: not listed.
const ORDER := [&"bernard", &"babette", &"newlyweds", &"minou", &"bastien", &"twins", &"mayor", &"ondine"]
const THUMB := Vector2(150, 84)


static func build(parent: Control, on_back: Callable, on_view: Callable) -> VBoxContainer:
	var col: VBoxContainer = PauseMenu.make_column(parent, "Album")
	var taken := ORDER.filter(func(id): return GameState.album.has(id) and GameState.album[id].photo != null)
	var count := Label.new()
	count.text = "%d of %d photos" % [taken.size(), ORDER.size()]
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.add_theme_color_override("font_color", PauseMenu.INK)
	col.add_child(count)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(THUMB.x * 2 + 30, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	for id in ORDER:
		var cell := VBoxContainer.new()
		grid.add_child(cell)
		var photo: Texture2D = GameState.album[id].photo if id in taken else null
		if photo:
			var b := TextureButton.new()
			b.texture_normal = photo
			b.ignore_texture_size = true
			b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			b.custom_minimum_size = THUMB
			b.tooltip_text = "Click to look closer"
			b.pressed.connect(on_view.bind(photo))
			cell.add_child(b)
		else:
			var empty := Panel.new()
			var style := StyleBoxFlat.new()
			style.bg_color = PauseMenu.PAPER.darkened(0.15)
			style.border_color = PauseMenu.INK
			style.set_border_width_all(2)
			empty.add_theme_stylebox_override("panel", style)
			empty.custom_minimum_size = THUMB
			cell.add_child(empty)
		var job: ClientJob = load("res://jobs/%s.tres" % id)
		var name := Label.new()
		name.text = job.display_name if photo else "Not yet"
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.custom_minimum_size.x = THUMB.x
		name.add_theme_color_override("font_color", PauseMenu.INK if photo else PauseMenu.INK.lightened(0.45))
		name.add_theme_font_size_override("font_size", 14)
		cell.add_child(name)
	PauseMenu.make_button(col, "Back", on_back)
	return col
