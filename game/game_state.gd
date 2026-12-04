extends Node
## GameState (autoload): everything that outlives a scene (PRD section 7, "Global systems").
## SaveSystem (T-212) saves/loads it via to_dict() / from_dict().

signal client_changed(client_id: StringName)
signal client_satisfied(client_id: StringName)
signal album_changed(client_id: StringName)

var current_chapter := 0 # 0 = opening, 1–3 = chapters, 4 = finale
var current_area: StringName = &"" # SceneFlow area id; where Continue starts
var current_client: StringName = &""
var current_job: ClientJob # the active job (not saved: restored from current_client by the level)
var satisfied := {} # client id -> true; a dictionary used as a set
var unlocked_chapters: Array[int] = [0]
var reached_chapter := 0 # furthest chapter ever unlocked: the main menu's Chapters list (replaying one re-locks later ones)

## Best accepted photo per client (T-211 decides "best"):
## client id -> {photo: ImageTexture, rating: int (ExposureBand.Rating), open_time: float,
##   scores: Dictionary (subject id -> Array of visibilities, as ExposureScorer.results())}
var album := {}

## Saved on their own (SaveSystem.save_settings, user://settings.json), not with the game.
var settings := {
	"exposure_mode": "hold", # "hold" (hold to expose) or "toggle" (click to start, click to stop)
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"mouse_sensitivity": 0.002, # radians per pixel (player.gd's default)
}


func set_client(client_id: StringName, job: ClientJob = null) -> void:
	current_client = client_id
	current_job = job
	client_changed.emit(client_id)


func mark_satisfied(client_id: StringName) -> void:
	if satisfied.has(client_id):
		return
	satisfied[client_id] = true
	client_satisfied.emit(client_id)


func is_satisfied(client_id: StringName) -> bool:
	return satisfied.has(client_id)


func satisfied_count() -> int:
	return satisfied.size()


func set_album_entry(client_id: StringName, photo: ImageTexture, rating: int, open_time: float, scores: Dictionary) -> void:
	album[client_id] = {"photo": photo, "rating": rating, "open_time": open_time, "scores": scores}
	album_changed.emit(client_id)


func unlock_chapter(chapter: int) -> void:
	reached_chapter = maxi(reached_chapter, chapter)
	if chapter not in unlocked_chapters:
		unlocked_chapters.append(chapter)
		unlocked_chapters.sort()


## Plain data for saving. Album photos are left out here: SaveSystem writes them as PNG files.
func to_dict() -> Dictionary:
	var album_meta := {}
	for id in album:
		var e: Dictionary = album[id]
		album_meta[String(id)] = {"rating": e.rating, "open_time": e.open_time, "scores": _keys_to_strings(e.scores)}
	return {
		"version": 1,
		"current_chapter": current_chapter,
		"current_area": String(current_area),
		"current_client": String(current_client),
		"satisfied": satisfied.keys().map(func(k): return String(k)),
		"unlocked_chapters": unlocked_chapters,
		"reached_chapter": reached_chapter,
		"album": album_meta,
	}


## Restores from to_dict() data. Album photos are attached afterwards by SaveSystem.
func from_dict(d: Dictionary) -> void:
	current_chapter = int(d.get("current_chapter", 0))
	current_area = StringName(d.get("current_area", ""))
	current_client = StringName(d.get("current_client", ""))
	current_job = null
	satisfied.clear()
	for id in d.get("satisfied", []):
		satisfied[StringName(id)] = true
	unlocked_chapters.assign(d.get("unlocked_chapters", [0]).map(func(c): return int(c)))
	reached_chapter = maxi(int(d.get("reached_chapter", 0)), unlocked_chapters.max())
	album.clear()
	var meta: Dictionary = d.get("album", {})
	for id in meta:
		var e: Dictionary = meta[id]
		var scores := {}
		for k in e.get("scores", {}):
			scores[StringName(k)] = e.scores[k].map(func(v): return float(v)) # one visibility per subject
		album[StringName(id)] = {"photo": null, "rating": int(e.get("rating", 0)),
			"open_time": float(e.get("open_time", 0.0)), "scores": scores}


func reset() -> void:
	from_dict({})


func _keys_to_strings(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		out[String(k)] = d[k]
	return out
