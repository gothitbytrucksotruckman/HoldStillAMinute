extends Node
## Test-only (T-314): plays the game from the main scene through the opening and all of Chapter 1 with the
## real systems, and prints "CH1 ..." lines. An autoload, because the run crosses three scenes.
## Does nothing unless asked:
##   desktop: godot --path . -- --check=chapter1
##   web:     index.html?check=chapter1
## Deletes the save at the start and at the end.

const FRAME_LIMIT := 3600 # ~60 s at 60 fps: any single wait longer than this is a FAIL

var _t0 := 0
var _player: Node3D
var _cam: Node
var _fails := 0


func _ready() -> void:
	if _mode() != "chapter1":
		return
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps driving while dialogue pauses the tree
	SaveSystem.delete_save()
	GameState.reset()
	_t0 = Time.get_ticks_msec()
	_run()


func _mode() -> String:
	if OS.has_feature("web"):
		var q: String = str(JavaScriptBridge.eval("window.location.search", true))
		return "chapter1" if q.contains("check=chapter1") else ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--check="):
			return a.trim_prefix("--check=")
	return ""


func _run() -> void:
	_say("start: main scene %s" % get_tree().current_scene.scene_file_path)

	# --- Wake-up cutscene → cabin
	if not await _arrive("res://levels/cabin.tscn"):
		_finish()
		return
	var scene := get_tree().current_scene
	_bind(scene)
	var dir: Node = scene.get_node("OpeningDirector")
	_say("cabin reached; box before pick-up: camera on=%s" % (_cam.process_mode != Node.PROCESS_MODE_DISABLED))
	await _wait_dialogue()
	await _through()
	_say("wake lines done; quest '%s' %s" % [QuestLog.title, QuestLog.lines.map(func(l): return l.text)])

	# Leaving before the box: stopped at the door
	var door: Node3D = scene.get_node("DoorTrigger")
	await _aim(Vector3(door.global_position.x, 0, door.global_position.z - 1.5), door.global_position + Vector3(0, 0.4, 3))
	Input.action_press("move_forward")
	for i in 120:
		await get_tree().physics_frame
		if DialogueManager.is_playing:
			break
	Input.action_release("move_forward")
	await _through()
	_check("door stops Gaston", _player.global_position.z < door.global_position.z, "z=%.2f" % _player.global_position.z)

	# The box
	var box: Node3D = scene.get_node("Decor/MagicBox")
	await _aim(box.global_position + Vector3(0, -box.global_position.y, 1.4), box.global_position)
	await _through(true) # box_found + plate_found
	await _cards() # T-318 tutorial pages
	_check("box picked up", not box.visible and _cam.process_mode != Node.PROCESS_MODE_DISABLED, "")

	# First photo: a miss (too dark), then a hit
	var cactus: Node3D = scene.get_node("Decor/Cactus")
	var spot := cactus.global_position + Vector3(0.2, -cactus.global_position.y, -1.6)
	var target := cactus.global_position + Vector3(0, 0.15, 0)
	await _aim(spot, target)
	await _photo(0.6)
	await _through()
	_check("miss keeps the tutorial going", not GameState.is_satisfied(&"first_photo") and _cam.kept_photo == null, "box emptied after the look")
	await _aim(spot, target)
	await _photo(4.0)
	_say("first photo scores %s" % _rounded(_cam.last_scores))
	# first_photo, then Margot: the box lowering and the turn to her sit between the blocks, so keep going
	# until the director's last hint is up
	for i in 10:
		if QuestLog.title == "Head to town":
			break
		await _wait_dialogue()
		await _through()
	await _frames(10)
	_check("opening done", GameState.is_satisfied(&"first_photo") and not get_tree().paused, "quest '%s'" % QuestLog.title)

	# --- Forest path → town: walk into the TownExit from just before it
	var exit: Node3D = scene.get_node("TownExit")
	await _aim(Vector3(exit.global_position.x, 0.1, exit.global_position.z - 2.5), exit.global_position + Vector3(0, 0, 5))
	Input.action_press("move_forward")
	var ok := await _arrive("res://levels/bernard_square.tscn")
	Input.action_release("move_forward")
	if not ok:
		_finish()
		return
	scene = get_tree().current_scene
	_bind(scene)
	# Gaston's arrival line comes first; the quest shows after it
	await _wait_dialogue()
	_check("arrival line", DialogueManager.is_playing and QuestLog.title == "", "quest '%s'" % QuestLog.title)
	await _through()
	_check("town quest", QuestLog.title.begins_with("Find three clients") and QuestLog.title.ends_with("(0/3)"), QuestLog.title)
	_check("town reached", GameState.current_chapter == 1 and GameState.current_area == &"square",
		"player at %s, unlocked %s" % [_player.global_position.snappedf(0.1), GameState.unlocked_chapters])

	# --- Bernard: 5 s
	var bernard: Node3D = scene.get_node("Bernard")
	await _client(bernard, bernard.global_position + Vector3(0, 0, 2.4), bernard.global_position + Vector3.UP * 0.9)
	var v := await _shoot_and_hand(bernard, bernard.global_position + Vector3(0, 0, 6), bernard.global_position + Vector3.UP * 0.9,
		bernard.global_position + Vector3(0, 0, 2.4), 5.0)
	_check("Bernard HAPPY", GameState.is_satisfied(&"bernard"), _verdict(v))

	# --- Babette: 5 s at her shop sign
	var babette: Node3D = scene.get_node("Babette")
	var shop_sign: Node3D = scene.get_node("BabetteShop/Body/ShopSign")
	var b_talk := babette.global_position + Vector3(1.6, 0, 0)
	await _client(babette, b_talk, babette.global_position + Vector3.UP * 0.85)
	v = await _shoot_and_hand(babette, Vector3(3.0, 0, 2.0), shop_sign.global_position + Vector3(0, -1.6, 0), b_talk, 5.0)
	_check("Babette HAPPY", GameState.is_satisfied(&"babette"), _verdict(v))

	# --- Jules & Amélie: the flower, then 3.5 s
	var nw: Node3D = scene.get_node("Newlyweds")
	var nw_talk := nw.global_position + Vector3(0, 0, 2.1)
	await _client(nw, nw_talk, nw.global_position + Vector3.UP * 0.85)
	var flower: Node3D = scene.get_node("Flower")
	await _aim(flower.global_position + Vector3(0, 0, -1.4), flower.global_position + Vector3.UP * 0.25)
	_press()
	await _frames(4)
	await _aim(nw_talk, nw.global_position + Vector3.UP * 0.85)
	await _through(true) # "Give Flower" + given lines
	_check("flower given", nw.given, "amelie calm=%s" % nw.get_node("Amelie").calm)
	v = await _shoot_and_hand(nw, nw.global_position + Vector3(0, 0, 5), nw.global_position + Vector3.UP * 0.9, nw_talk, 3.5)
	_check("Jules & Amélie HAPPY", GameState.is_satisfied(&"newlyweds"), _verdict(v))

	# --- Vermillon scene (starts after the last happy lines)
	var cd: Node = scene.get_node("ChapterDirector")
	var n := 0
	while not cd.is_completed() and n < FRAME_LIMIT:
		if DialogueManager.is_playing:
			_press()
			await _frames(6)
			n += 6
		else:
			await _frames(1)
			n += 1
	await _frames(10)
	_say("quest at the end: '%s' %s" % [QuestLog.title, QuestLog.lines.map(func(l): return ("[x] " if l.done else "[ ] ") + l.text)])
	_check("Chapter 1 complete", cd.is_completed() and GameState.unlocked_chapters.has(2) and not get_tree().paused,
		"unlocked %s, saved=%s" % [GameState.unlocked_chapters, SaveSystem.has_save()])

	# --- Day Two (T-321): fade with the card, then the market
	var card_seen := ""
	for i in FRAME_LIMIT:
		if SceneFlow._card.text != "":
			card_seen = SceneFlow._card.text
			break
		await get_tree().process_frame
	_check("Day Two card", card_seen == "Day Two", "card '%s'" % card_seen)
	if not await _arrive("res://levels/market.tscn"):
		_finish()
		return
	await _wait_dialogue()
	_check("Day Two arrival line", DialogueManager.is_playing and QuestLog.title == "", "quest '%s'" % QuestLog.title)
	await _through()
	_check("Day Two quest", QuestLog.title.ends_with("(0/3)") and GameState.current_chapter == 2
		and GameState.current_area == &"market", "'%s', chapter %d, area %s" % [QuestLog.title, GameState.current_chapter, GameState.current_area])
	_finish()


func _finish() -> void:
	Input.action_release("move_forward")
	SaveSystem.delete_save()
	_say("DONE: %s, %.1f s" % ["PASS" if _fails == 0 else "%d FAIL" % _fails, (Time.get_ticks_msec() - _t0) / 1000.0])


## Waits for SceneFlow to finish loading this scene; FAIL after FRAME_LIMIT frames.
func _arrive(path: String) -> bool:
	for i in FRAME_LIMIT:
		var s := get_tree().current_scene
		if s and s.scene_file_path == path and not SceneFlow.busy:
			await _frames(5)
			_say("arrived %s at %.1f s" % [path.get_file(), (Time.get_ticks_msec() - _t0) / 1000.0])
			return true
		await get_tree().process_frame
	_check("arrive " + path.get_file(), false, "still in %s" % get_tree().current_scene.scene_file_path)
	return false


func _bind(scene: Node) -> void:
	_player = scene.get_node("Player")
	_cam = _player.get_node("PhotoCamera")


## Walk up, talk (intro → job starts).
func _client(c: Node3D, stand: Vector3, look: Vector3) -> void:
	await _aim(stand, look)
	await _through(true)
	_say("%s: started=%s band %.1f-%.1f s" % [c.name, c.started, _cam.band.min_time, _cam.band.max_time])


func _shoot_and_hand(c: Node3D, spot: Vector3, look: Vector3, stand: Vector3, seconds: float) -> Dictionary:
	await _aim(spot, look)
	await _photo(seconds)
	await _aim(stand, c.global_position + Vector3.UP * 0.85)
	var got: Array = []
	var grab := func(verdict): got.append(verdict)
	c.photo_judged.connect(grab)
	await _through(true)
	c.photo_judged.disconnect(grab)
	return got[0] if not got.is_empty() else {"reaction": -1, "reasons": ["no hand-over"], "scores": {}}


## Raise, expose for `seconds` of open time, develop (the photo goes in the box), lower, peek, close the peek.
func _photo(seconds: float) -> void:
	_cam.set_raised(true)
	await _frames(25)
	_cam._open_shutter()
	while _cam.accumulator.open_time < seconds:
		await get_tree().process_frame
	_cam._close_shutter()
	await _frames(4)
	_cam.set_raised(false)
	await _frames(25)
	_cam.peek()
	await _frames(3)
	await _cards() # the first peek explains the meter
	_cam.get_node("HUD/Peek").close()
	await _frames(4)


## Stand at `pos`, face `at` like the mouse does (body yaw + head pitch).
func _aim(pos: Vector3, at: Vector3) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	await get_tree().physics_frame
	var head: Node3D = _player.get_node("Head")
	var to := at - head.global_position
	_player.rotation.y = atan2(-to.x, -to.z)
	head.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
	for i in 4:
		await get_tree().physics_frame


func _wait_dialogue() -> void:
	for i in FRAME_LIMIT:
		if DialogueManager.is_playing:
			return
		await get_tree().process_frame


## Presses F through whatever dialogue plays (optionally F once first), until 20 quiet frames.
func _through(press_first := false) -> void:
	if press_first:
		_press()
		await _frames(3)
	var quiet := 0
	var n := 0
	while quiet < 20 and n < FRAME_LIMIT:
		if DialogueManager.is_playing:
			quiet = 0
			_press()
			await _frames(5)
			n += 5
		else:
			quiet += 1
			await _frames(1)
			n += 1


## Clicks through any tutorial card (T-318) the way a player would: its button, page by page.
func _cards() -> void:
	await _frames(5)
	var pages := 0
	while TutorialCard.visible and pages < 10:
		TutorialCard.next()
		pages += 1
		await _frames(3)
	if pages > 0:
		_say("tutorial card: %d page(s)" % pages)

func _press() -> void:
	var e := InputEventAction.new()
	e.action = "interact"
	e.pressed = true
	Input.parse_input_event(e)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _verdict(v: Dictionary) -> String:
	var r: int = v.get("reaction", -1)
	return "%s %s %s" % [ClientJob.Reaction.keys()[r] if r >= 0 else "NONE", v.get("reasons", []), _rounded(v.get("scores", {}))]


func _rounded(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		var a: Array = d[k] if d[k] is Array else [d[k]]
		if a.any(func(x): return x is float and x > 0.0): # skip subjects not in this photo
			out[k] = a.map(func(x): return snappedf(x, 0.01) if x is float else x)
	return out


func _check(what: String, ok: bool, detail := "") -> void:
	if not ok:
		_fails += 1
	_say("%s %s: %s" % ["ok  " if ok else "FAIL", what, detail])


func _say(s: String) -> void:
	print("CH1 ", s)
