class_name ChapterDirector
extends Node
## Tracks one chapter's clients (PRD section 3: three clients per chapter). When every listed client is
## satisfied: plays the chapter's end beat, unlocks the next chapter and saves. Put one in each chapter area.
## The end beat is dialogue for now; T-310 turns Chapter 1's into the Vermillon scene.

signal progress_changed(done: int, total: int)
signal chapter_completed(chapter: int)

@export var chapter := 1
@export var clients: Array[StringName] = [] # client job ids, e.g. [&"bernard", &"babette", &"newlyweds"]
@export_file("*.json") var dialogue_file := ""
@export var end_key := "end" # dialogue key played when the chapter is complete


func _ready() -> void:
	GameState.unlock_chapter(chapter) # being here means it's reached, even if loaded directly (tests, editor F6)
	GameState.client_satisfied.connect(_on_client_satisfied)


func done_count() -> int:
	return clients.filter(func(id): return GameState.is_satisfied(id)).size()


## Completed = the next chapter is unlocked (that's what's saved).
func is_completed() -> bool:
	return (chapter + 1) in GameState.unlocked_chapters


func _on_client_satisfied(id: StringName) -> void:
	if id not in clients:
		return
	progress_changed.emit(done_count(), clients.size())
	if done_count() == clients.size() and not is_completed():
		await _complete()


func _complete() -> void:
	# Let the client's own happy lines finish first (they start right after client_satisfied).
	while DialogueManager.is_playing:
		await get_tree().process_frame
	if dialogue_file != "" and DialogueData.has_key(dialogue_file, end_key):
		await DialogueManager.play(DialogueData.lines(dialogue_file, end_key))
	GameState.unlock_chapter(chapter + 1)
	SaveSystem.save_game()
	chapter_completed.emit(chapter)
