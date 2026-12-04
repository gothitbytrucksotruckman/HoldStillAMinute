class_name ChapterDirector
extends Node
## Tracks one chapter's clients (PRD section 3: three clients per chapter). When every listed client is
## satisfied: plays the chapter's end beat, unlocks the next chapter and saves. Put one in each chapter area.
## The end beat is either plain dialogue or an end_scene (Chapter 1: levels/vermillon_scene.gd).

signal progress_changed(done: int, total: int)
signal chapter_completed(chapter: int)

@export var chapter := 1
@export var clients: Array[StringName] = [] # client job ids, e.g. [&"bernard", &"babette", &"newlyweds"]
@export_file("*.json") var dialogue_file := ""
@export var end_key := "end" # dialogue key played when the chapter is complete
@export var end_scene: Node # optional: a node with a play() coroutine that replaces the end dialogue
## Quest list (T-319): the chapter's goal, shown with a done/total counter; done_title once completed.
@export var quest_title := ""
@export var done_title := ""
## Dialogue key played on arrival, before the quest shows (Chapter 1: Gaston's "test photos" line).
@export var intro_key := ""
## Where the story goes once the chapter is complete (Chapter 1: "market", with a "Day Two" card).
@export var next_area: StringName = &""
@export var next_card := ""
## A scene can hold one director per chapter it serves (the town: Day One and Day Three). A director
## only runs when the scene is entered as an area of its chapter; loaded directly (tests, editor F6),
## only the ones without only_via_scene_flow run.
@export var only_via_scene_flow := false
## Chapter 3: a client listed in `clients` whose quest line reads "???" until every other client is
## satisfied, then `hidden_text` (the finale crowd photo).
@export var hidden_client: StringName = &""
@export var hidden_text := ""


func _ready() -> void:
	var arrived_chapter: int = SceneFlow.AREAS.get(SceneFlow.arriving, {}).get("chapter", -1)
	var serves: Array = SceneFlow.AREAS.values().filter(func(a): return a.path == owner.scene_file_path).map(func(a): return a.chapter) if owner else []
	if arrived_chapter in serves and arrived_chapter != chapter:
		return # this scene was entered as another chapter's area
	if arrived_chapter not in serves and only_via_scene_flow:
		return
	GameState.unlock_chapter(chapter) # being here means it's reached, even if loaded directly (tests, editor F6)
	GameState.client_satisfied.connect(_on_client_satisfied)
	# Arriving from another chapter's area = the chapter starts here. GameState.current_area still names the
	# area we came from (SceneFlow updates it after this _ready), so market <-> farm doesn't replay the line.
	var came_from: int = SceneFlow.AREAS.get(GameState.current_area, {}).get("chapter", -1)
	var fresh := came_from != chapter and not is_completed()
	if fresh and intro_key != "" and DialogueData.has_key(dialogue_file, intro_key):
		QuestLog.clear() # the opening's "Head to town" is done
		while SceneFlow.busy: # let the fade in finish first
			await get_tree().process_frame
		await DialogueManager.play(DialogueData.lines(dialogue_file, intro_key))
	if quest_title == "":
		return
	if is_completed() and done_title != "":
		QuestLog.set_goal(done_title)
	elif QuestLog.title.begins_with(quest_title):
		QuestLog.set_title(_quest_title()) # same chapter, another of its areas: keep the met clients' lines
	else:
		QuestLog.set_goal(_quest_title())
	if not is_completed():
		_show_hidden()


func _show_hidden() -> void:
	if hidden_client == &"":
		return
	var revealed := clients.all(func(id): return id == hidden_client or GameState.is_satisfied(id))
	QuestLog.set_line(hidden_client, hidden_text if revealed else "???", GameState.is_satisfied(hidden_client), true)


func _quest_title() -> String:
	return "%s (%d/%d)" % [quest_title, done_count(), clients.size()]


func done_count() -> int:
	return clients.filter(func(id): return GameState.is_satisfied(id)).size()


## Completed = the next chapter is unlocked (that's what's saved).
func is_completed() -> bool:
	return (chapter + 1) in GameState.unlocked_chapters


func _on_client_satisfied(id: StringName) -> void:
	if id not in clients:
		return
	progress_changed.emit(done_count(), clients.size())
	if quest_title != "" and not is_completed():
		QuestLog.set_title(_quest_title())
		_show_hidden()
	if done_count() == clients.size() and not is_completed():
		await _complete()


func _complete() -> void:
	# Let the client's own happy lines finish first. They start right after client_satisfied, in the same
	# frame, so wait one frame or is_playing is still false here.
	await get_tree().process_frame
	while DialogueManager.is_playing:
		await get_tree().process_frame
	if end_scene:
		await end_scene.play()
	elif dialogue_file != "" and DialogueData.has_key(dialogue_file, end_key):
		await DialogueManager.play(DialogueData.lines(dialogue_file, end_key))
	GameState.unlock_chapter(chapter + 1)
	SaveSystem.save_game()
	if done_title != "":
		QuestLog.set_title(done_title)
	chapter_completed.emit(chapter)
	if next_area != &"":
		await get_tree().create_timer(1.5).timeout # let "Day One done!" show for a moment
		SceneFlow.go_to(next_area, next_card)
