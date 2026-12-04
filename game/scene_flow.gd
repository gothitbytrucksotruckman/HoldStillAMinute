extends CanvasLayer
## SceneFlow (autoload): moves between areas with a fade to black.
##   await SceneFlow.go_to(&"square")
## Each area belongs to a chapter; entering a later chapter sets GameState.current_chapter, unlocks it and
## saves. Every move also records GameState.current_area, so Continue knows where to start.

signal area_changed(area: StringName)

## Area id -> scene and chapter (0 opening, 1–3 chapters, 4 finale). Add areas here as they're built.
const AREAS := {
	&"cabin": {"path": "res://levels/cabin.tscn", "chapter": 0},
	&"square": {"path": "res://levels/bernard_square.tscn", "chapter": 1},
	&"market": {"path": "res://levels/market.tscn", "chapter": 2},
	&"farm": {"path": "res://levels/farm.tscn", "chapter": 2},
	&"festival": {"path": "res://levels/bernard_square.tscn", "chapter": 3}, # Day Three starts in the town (RaymonT, 2026-12-02)
}

@export var fade_time := 0.5
@export var card_time := 2.0 # how long a card ("Day Two") stays on the black screen

var busy := false
## The area being entered, set before its scene loads: one scene can serve two areas (the town is
## "square" on Day One and "festival" on Day Three), and its ChapterDirectors read this in _ready.
var arriving: StringName = &""

var _black: ColorRect
var _card: Label


func _ready() -> void:
	layer = 50 # above everything, dialogue included
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.modulate.a = 0.0
	add_child(_black)
	# A child of the black, so it fades in and out with it.
	_card = Label.new()
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_card.add_theme_color_override("font_color", Color("#E7E7E7")) # Paper (art/STYLE.md)
	_card.add_theme_font_size_override("font_size", 64)
	_black.add_child(_card)


## Fades out, swaps the scene, updates GameState (and saves on a new chapter), fades in.
## Returns false (and stays put) for an unknown area or a scene that fails to load.
## card: text shown on the black screen between the two areas (e.g. "Day Two").
func go_to(area: StringName, card := "") -> bool:
	if busy:
		return false
	if not AREAS.has(area):
		push_error("SceneFlow: unknown area '%s'" % area)
		return false
	busy = true
	_black.mouse_filter = Control.MOUSE_FILTER_STOP # no clicks during the fade
	_card.text = card
	await _fade(1.0)
	if card != "":
		await get_tree().create_timer(card_time, true).timeout
	var info: Dictionary = AREAS[area]
	arriving = area
	var err := get_tree().change_scene_to_file(info.path)
	if err != OK:
		push_error("SceneFlow: can't load %s (%s)" % [info.path, error_string(err)])
		await _fade(0.0)
		_finish()
		return false
	await get_tree().scene_changed
	get_tree().paused = false # never carry a pause (dialogue/peek) into the next area
	_place_player(GameState.current_area)
	var chapter: int = info.chapter
	GameState.current_area = area
	if chapter > GameState.current_chapter: # only forward: revisiting an earlier area doesn't rewind
		GameState.current_chapter = chapter
		GameState.unlock_chapter(chapter)
		SaveSystem.save_game() # chapter reached: save right away
	area_changed.emit(area)
	await _fade(0.0)
	_finish()
	return true


## Fades out to a scene that isn't an area (the credits, ui/credits.tscn) and fades in on it.
func go_to_scene(path: String) -> void:
	if busy:
		return
	busy = true
	_black.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade(1.0)
	get_tree().change_scene_to_file(path)
	await get_tree().scene_changed
	get_tree().paused = false
	await _fade(0.0)
	_finish()


## An area with several ways in has a Marker3D "Spawns/From_<area>" per way in (e.g. the farm's
## "From_market"); arriving from that area puts the player there. Otherwise the scene's own spot stands.
func _place_player(from_area: StringName) -> void:
	var scene := get_tree().current_scene
	var spawn := scene.get_node_or_null("Spawns/From_%s" % from_area) as Node3D
	var player := scene.get_node_or_null("Player") as Node3D
	if spawn and player:
		player.global_transform = spawn.global_transform


func _fade(to: float) -> void:
	var t := create_tween()
	t.tween_property(_black, "modulate:a", to, fade_time)
	await t.finished


func _finish() -> void:
	_card.text = ""
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
