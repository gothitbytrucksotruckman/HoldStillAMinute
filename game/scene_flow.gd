extends CanvasLayer
## SceneFlow (autoload): moves between areas with a fade to black.
##   await SceneFlow.go_to(&"square")
## Each area belongs to a chapter; entering a later chapter sets GameState.current_chapter, unlocks it and
## saves. Every move also records GameState.current_area, so Continue knows where to start.

signal area_changed(area: StringName)

## Area id -> scene and chapter (0 opening, 1–3 chapters, 4 finale). Add areas here as they're built.
const AREAS := {
	&"workshop": {"path": "res://levels/workshop.tscn", "chapter": 0},
	&"square": {"path": "res://levels/bernard_square.tscn", "chapter": 1},
}

@export var fade_time := 0.5

var busy := false

var _black: ColorRect


func _ready() -> void:
	layer = 50 # above everything, dialogue included
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.modulate.a = 0.0
	add_child(_black)


## Fades out, swaps the scene, updates GameState (and saves on a new chapter), fades in.
## Returns false (and stays put) for an unknown area or a scene that fails to load.
func go_to(area: StringName) -> bool:
	if busy:
		return false
	if not AREAS.has(area):
		push_error("SceneFlow: unknown area '%s'" % area)
		return false
	busy = true
	_black.mouse_filter = Control.MOUSE_FILTER_STOP # no clicks during the fade
	await _fade(1.0)
	var info: Dictionary = AREAS[area]
	var err := get_tree().change_scene_to_file(info.path)
	if err != OK:
		push_error("SceneFlow: can't load %s (%s)" % [info.path, error_string(err)])
		await _fade(0.0)
		_finish()
		return false
	await get_tree().scene_changed
	get_tree().paused = false # never carry a pause (dialogue/peek) into the next area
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


func _fade(to: float) -> void:
	var t := create_tween()
	t.tween_property(_black, "modulate:a", to, fade_time)
	await t.finished


func _finish() -> void:
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
