extends Node
## SaveSystem (autoload): auto-saves GameState to user:// whenever a client is satisfied or the album
## changes, and loads it on start (PRD section 7). user:// is always writable; on the web it lives in
## the browser's IndexedDB (Godot 4.7 docs, "File paths in Godot projects").
##
##   user://save/save.json         GameState.to_dict()
##   user://save/album_<id>.png    each album photo
##
## Register after GameState in the autoload list (it reads GameState in _ready).

signal saved
signal loaded

const DIR := "user://save"
const FILE := DIR + "/save.json"
## Settings (T-370) live outside the save folder: a new game keeps them.
const SETTINGS_FILE := "user://settings.json"
const BUSES := {"Master": "master_volume", "Music": "music_volume", "SFX": "sfx_volume"}

var _save_queued := false


func _ready() -> void:
	load_settings()
	load_game()
	GameState.client_satisfied.connect(func(_id): request_save())
	GameState.album_changed.connect(func(_id): request_save())


func has_save() -> bool:
	return FileAccess.file_exists(FILE)


## Saves once at the end of this frame, however many changes asked for it (satisfied + album arrive together).
func request_save() -> void:
	if not _save_queued:
		_save_queued = true
		save_game.call_deferred()


func save_game() -> bool:
	_save_queued = false
	DirAccess.make_dir_recursive_absolute(DIR)
	for id in GameState.album:
		var photo: ImageTexture = GameState.album[id].photo
		if photo:
			var err := photo.get_image().save_png(_photo_path(id))
			if err != OK:
				push_error("Save: album photo for %s failed (%s)" % [id, error_string(err)])
	# Write to a temp file first, then swap it in, so a crash mid-write can't leave a broken save.
	var tmp := FILE + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Save: can't write %s (%s)" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(JSON.stringify(GameState.to_dict(), "\t"))
	f.close()
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(FILE)
	var err := DirAccess.rename_absolute(tmp, FILE)
	if err != OK:
		push_error("Save: can't replace %s (%s)" % [FILE, error_string(err)])
		return false
	saved.emit()
	return true


## Loads the save into GameState. Missing or unreadable save → fresh state, game still starts.
func load_game() -> bool:
	if not has_save():
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not parsed is Dictionary:
		push_warning("Save file is unreadable; starting fresh (file left in place): %s" % FILE)
		return false
	GameState.from_dict(parsed)
	for id in GameState.album:
		var path := _photo_path(id)
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(path)
			if img:
				GameState.album[id].photo = ImageTexture.create_from_image(img)
	loaded.emit()
	return true


func load_settings() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_FILE)) if FileAccess.file_exists(SETTINGS_FILE) else null
	if parsed is Dictionary:
		for k in parsed:
			if GameState.settings.has(k):
				GameState.settings[k] = parsed[k]
	apply_settings()


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(GameState.settings, "	"))


## Bus volumes and anti-aliasing. Mouse sensitivity and exposure mode are read where they're used (player.gd, photo_camera.gd).
func apply_settings() -> void:
	get_tree().root.msaa_3d = Viewport.MSAA_4X if GameState.settings.anti_aliasing else Viewport.MSAA_DISABLED
	for bus in BUSES:
		var i := AudioServer.get_bus_index(bus)
		if i >= 0:
			var v: float = GameState.settings[BUSES[bus]]
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
			AudioServer.set_bus_mute(i, v <= 0.0)


## New game: wipes the save and GameState.
func delete_save() -> void:
	if DirAccess.dir_exists_absolute(DIR):
		for file in DirAccess.get_files_at(DIR):
			DirAccess.remove_absolute(DIR.path_join(file))
	GameState.reset()


func _photo_path(id: StringName) -> String:
	return DIR.path_join("album_%s.png" % String(id).validate_filename())
