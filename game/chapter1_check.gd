extends Node
## Test-only (T-314, T-332): plays the game with the real systems and prints "CH1 ..." / "CH2 ..." lines.
## An autoload, because the run crosses scenes. Does nothing unless asked:
##   chapter1: the opening and all of Chapter 1, on into the Day Two arrival
##   chapter2: from the Day Two fade through Minou, Bastien (with the sabotage), the twins and the end beat,
##             plus FPS samples on the market and the farm
##   chapter3: from the Day Three fade through the Mayor, Ondine, the finale (gather, Vermillon, calming all
##             12 guests), the 3 s final photo and Margot, to the end of the credits (T-362)
##   desktop: godot --path . -- --check=chapter1   (quits by itself when done)
##   web:     index.html?check=chapter1
## Deletes the save at the start and at the end.

const FRAME_LIMIT := 3600 # ~60 s at 60 fps: any single wait longer than this is a FAIL

var _t0 := 0
var _player: Node3D
var _cam: Node
var _fails := 0
var _tag := "CH1"
var _sounds_checked := false


func _ready() -> void:
	var mode := _mode()
	if mode not in ["chapter1", "chapter2", "chapter3"]:
		return
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps driving while dialogue pauses the tree
	SaveSystem.delete_save()
	GameState.reset()
	_t0 = Time.get_ticks_msec()
	if mode == "chapter2":
		_tag = "CH2"
		_run2()
	elif mode == "chapter3":
		_tag = "CH3"
		_run3()
	else:
		_run()


func _mode() -> String:
	if OS.has_feature("web"):
		var q: String = str(JavaScriptBridge.eval("window.location.search", true))
		return q.get_slice("check=", 1).get_slice("&", 0) if q.contains("check=") else ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--check="):
			return a.trim_prefix("--check=")
	return ""


func _run() -> void:
	_say("start: main scene %s" % get_tree().current_scene.scene_file_path)
	await _frames(2)
	var menu := get_tree().current_scene
	if menu.has_method("new_game"): # Settings' anti-aliasing button (on by default) switches MSAA 4x
		var aa: Array = menu._pages["settings"].find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with("Smooth edges"))
		var was: int = get_tree().root.msaa_3d
		if aa.size() == 1:
			aa[0].pressed.emit()
		var off: int = get_tree().root.msaa_3d
		if aa.size() == 1:
			aa[0].pressed.emit()
		_check("anti-aliasing toggle", aa.size() == 1 and was == Viewport.MSAA_4X and off == Viewport.MSAA_DISABLED
			and get_tree().root.msaa_3d == Viewport.MSAA_4X and GameState.settings.anti_aliasing, "msaa %d -> %d" % [was, off])
	if get_tree().current_scene.has_method("new_game"): # the main menu (T-369): New game plays the opening
		get_tree().current_scene.new_game()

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
	# first_photo, then Margot: the box lowering and the turn to him sit between the blocks, so keep going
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
	_check("town quest", QuestLog.title.begins_with("Find three locals who want") and QuestLog.title.ends_with("(0/3)"), QuestLog.title)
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


## T-332: Chapter 2, as a player plays it after Chapter 1's end beat.
func _run2() -> void:
	await _frames(2) # the main scene (the opening) is up; leave it the way Chapter 1's end beat does
	GameState.current_chapter = 1
	GameState.unlock_chapter(1)
	GameState.current_area = &"square" # coming from Chapter 1: the arrival line plays
	SceneFlow.go_to(&"market", "Day Two")
	if not await _arrive("res://levels/market.tscn"):
		_finish()
		return
	var scene := get_tree().current_scene
	_bind(scene)
	var cd: Node = scene.get_node("ChapterDirector")
	await _wait_dialogue()
	_check("arrival line", DialogueManager.is_playing and QuestLog.title == "", "quest '%s'" % QuestLog.title)
	await _through()
	_check("quest (0/3)", QuestLog.title.begins_with("Find three more locals") and QuestLog.title.ends_with("(0/3)")
		and GameState.current_chapter == 2, "'%s', chapter %d" % [QuestLog.title, GameState.current_chapter])
	await _fps_at("market street", Vector3(0, 0, 27), Vector3(0, 1.6, 0))
	await _fps_at("market green", Vector3(0, 0, -30), Vector3(0, 1.6, -45))

	# --- Auntie Minou: fish from the stall, placed by her; Biscuit eats; 5 s (band 4-7)
	var minou: Node3D = scene.get_node("Minou")
	var biscuit: Node3D = scene.get_node("Biscuit")
	var m_talk := minou.global_position + Vector3(-1.6, 0, 0)
	await _client(minou, m_talk, minou.global_position + Vector3.UP * 0.85)
	var fish: Node3D = scene.get_node("FishItem")
	_check("fish taken", await _take(fish, [Vector3(1.5, 0, 3.6), Vector3(2.9, 0, 5.0)], &"fish"), "")
	_check("fish placed", await _place(scene.get_node("FishSpot"), [Vector3(0.0, 0, 6.6), Vector3(1.6, 0, 5.0)]), "")
	var v := {}
	for t in 3:
		if not await _until(func(): return biscuit.is_eating() and biscuit._lure_t > 6.5):
			break
		v = await _shoot_and_hand(minou, Vector3(1.6, 0, 11.5), biscuit.global_position + Vector3.UP * 0.25, m_talk, 5.0)
		_try("Minou", t, minou, v)
		if minou.satisfied:
			break
	_check("Minou HAPPY", minou.satisfied, _verdict(v))

	# --- To the farm
	if not await _walk_into(scene.get_node("FarmExit"), Vector3(0, 0, -59.5), "res://levels/farm.tscn"):
		_finish()
		return
	scene = get_tree().current_scene
	_bind(scene)
	await _frames(60)
	_check("farm: no arrival line, quest kept", not DialogueManager.is_playing and QuestLog.title.ends_with("(1/3)")
		and QuestLog.lines.any(func(l): return l.done), "'%s' %s" % [QuestLog.title, QuestLog.lines.map(func(l): return l.text)])
	await _fps_at("farm entry", Vector3(0, 0, 32), Vector3(0, 1.6, 0))
	await _fps_at("farm pen", Vector3(9, 0, 16), Vector3(9, 1, 4))

	# --- Farmer Bastien (farm rework 2026-12-04): gate shut and locked; carrot to the gate, "Throw carrot"
	# starts Vermillon's scene (gate opens, Duchess out, carrot kept); carrot over the gate calls her back in;
	# close the gate; 4.5 s while she eats
	var bastien: Node3D = scene.get_node("Bastien")
	var duchess: Node3D = scene.get_node("Duchess")
	var gate: Node3D = scene.get_node("PenGate")
	var sab: Node3D = scene.get_node("GateSabotage")
	var hands: Node = _player.get_node("Hands")
	_check("gate starts shut and locked, Duchess in", not gate.open and gate.locked and duchess.pen == 0, "")
	var b_talk := bastien.global_position + Vector3(0, 0, 1.8)
	await _client(bastien, b_talk, bastien.global_position + Vector3.UP * 0.85)
	await _frames(5)
	_check("no gate prompt without a carrot", not gate.interactable.enabled, "")
	var carrot: Node3D = scene.get_node("CarrotItem")
	_check("carrot taken", await _take(carrot, [Vector3(18, 0, -4.4), Vector3(18, 0, -8.0), Vector3(16.3, 0, -6.2),
		Vector3(19.7, 0, -6.2)], &"carrot"), "")
	await _frames(5)
	_check("gate prompt: Throw carrot", gate.interactable.enabled and gate.interactable.prompt == "Throw carrot",
		gate.interactable.prompt)
	await _toggle_gate(gate)
	await _wait_dialogue()
	_check("sabotage: Vermillon, game paused", sab.vermillon.visible and get_tree().paused and DialogueManager.is_playing, "")
	await _through()
	_check("sabotage: gate open, Duchess leaving, carrot kept", gate.open and duchess.pen != 0 and hands.has_item(&"carrot"),
		"pen %d" % duchess.pen)
	await _wait_dialogue()
	await _through() # Gaston: lay the carrot inside the fence
	_check("sabotage over, gate unlocked", not sab.vermillon.visible and not get_tree().paused and not gate.locked
		and gate.interactable.prompt == "Close gate", gate.interactable.prompt)
	_check("carrot placed over the gate", await _place(scene.get_node("CarrotSpot"), [Vector3(9, 0, 9.7)]), "")
	var back_in := func(): return duchess.pen == 0 and duchess.global_position.z < 8.0 # Pen.INSIDE, past the gate
	_check("Duchess back in for the carrot", await _until(back_in), "pen %d" % duchess.pen)
	await _toggle_gate(gate)
	await _frames(90)
	_check("gate closed behind her: no more scenes", not gate.open and not DialogueManager.is_playing, "")
	v = {}
	for t in 3:
		if not await _until(func(): return duchess.is_eating() and duchess._lure_t > 6.5):
			break
		# from right at the fence: from further back the 1 m gate hides her (scoring ray to her centre)
		v = await _shoot_and_hand(bastien, Vector3(9, 0, 9.6), duchess.global_position + Vector3.UP * 0.4, b_talk, 4.5)
		_try("Bastien", t, bastien, v)
		if bastien.satisfied:
			break
	_check("Bastien HAPPY", bastien.satisfied, _verdict(v))

	# --- Back to the market
	if not await _walk_into(scene.get_node("MarketExit"), Vector3(0, 0, 33.5), "res://levels/market.tscn"):
		_finish()
		return
	scene = get_tree().current_scene
	_bind(scene)
	cd = scene.get_node("ChapterDirector")
	await _frames(60)
	_check("market again: no arrival line, (2/3)", not DialogueManager.is_playing and QuestLog.title.ends_with("(2/3)"),
		QuestLog.title)

	# --- Mimi & Momo: talk (catch Mimi), cupcake, they sit; 4 s (band 3-6)
	var twins: Node3D = scene.get_node("Twins")
	var mimi: Node3D = twins.get_node("Mimi")
	await _client(twins, _beside(twins, mimi), mimi.global_position + Vector3.UP * 0.6)
	_check("twins job started", twins.started, "")
	v = {}
	for t in 3:
		if not twins.given: # first time, or they got up again: fetch a cupcake and give it
			var cupcake: Node3D = scene.get_node("CupcakeItem")
			_check("cupcake taken", await _take(cupcake, [Vector3(-1.1, 0, -14.05), Vector3(-2.55, 0, -12.6)], &"cupcake"), "")
			await _aim(_beside(twins, mimi), mimi.global_position + Vector3.UP * 0.6)
			await _through(true)
			_check("cupcake given", twins.given, "")
		if not await _until(func(): return twins.is_settled() and twins._sit_left > 6.5):
			break
		var seat := mimi.global_position
		v = await _shoot_and_hand(twins, twins.global_position + Vector3(0, 0, 4.5), twins.global_position + Vector3.UP * 0.55,
			seat + Vector3(0, 0, 1.5), 4.0, seat + Vector3.UP * 0.6)
		_try("Twins", t, twins, v)
		if twins.satisfied:
			break
	_check("Twins HAPPY", twins.satisfied, _verdict(v))

	# --- End beat (Margot's news), wherever the last client was
	var n := 0
	while not cd.is_completed() and n < FRAME_LIMIT:
		if DialogueManager.is_playing:
			_press()
			await _frames(6)
			n += 6
		else:
			await _frames(1)
			n += 1
	await _through()
	_check("Chapter 2 complete", cd.is_completed() and GameState.unlocked_chapters.has(3) and SaveSystem.has_save()
		and not get_tree().paused, "unlocked %s, saved=%s" % [GameState.unlocked_chapters, SaveSystem.has_save()])
	_check("done title", QuestLog.title == cd.done_title, QuestLog.title)

	# --- Day Three: fade with the card, then the town as the festival area (Chapter 3)
	var card_seen := ""
	for i in FRAME_LIMIT:
		if SceneFlow._card.text != "":
			card_seen = SceneFlow._card.text
			break
		await get_tree().process_frame
	_check("Day Three card", card_seen == "Day Three", "card '%s'" % card_seen)
	if not await _arrive("res://levels/bernard_square.tscn"):
		_finish()
		return
	await _wait_dialogue()
	_check("Day Three arrival line", DialogueManager.is_playing and QuestLog.title == "", "quest '%s'" % QuestLog.title)
	await _through()
	_check("Day Three quest", QuestLog.title == "Find the last three pictures at the festival (0/3)" and GameState.current_chapter == 3
		and GameState.current_area == &"festival", "'%s', chapter %d, area %s" % [QuestLog.title, GameState.current_chapter, GameState.current_area])
	_finish()


func _run3() -> void:
	await _frames(2) # leave the opening the way Chapter 2's end beat does
	GameState.current_chapter = 2
	GameState.unlock_chapter(2)
	GameState.unlock_chapter(3)
	GameState.current_area = &"market"
	SceneFlow.go_to(&"festival", "Day Three")
	if not await _arrive("res://levels/bernard_square.tscn"):
		_finish()
		return
	var scene := get_tree().current_scene
	_bind(scene)
	var heard: Array = []
	DialogueManager.line_started.connect(func(i): heard.append(str(DialogueManager._lines[i].get("text", ""))))
	await _wait_dialogue()
	await _through()
	_check("quest (0/3) with ???", QuestLog.title == "Find the last three pictures at the festival (0/3)"
		and QuestLog.lines.size() == 1 and QuestLog.lines[0].text == "???", "'%s' %s" % [QuestLog.title, QuestLog.lines.map(func(l): return l.text)])
	await _fps_at("festival stage", Vector3(6, 0, 35), Vector3(-5, 1.6, 35))

	# --- Mayor Bouffant: talk from the plaza floor, 8 s from across the plaza (the crowd walks off), hand over
	var mayor: Node3D = scene.get_node("Festival/Mayor")
	var m_talk := Vector3(-3.5, 0, 35)
	await _client(mayor, m_talk, mayor.global_position + Vector3.UP * 1.2)
	_check("Mayor's job started", mayor.started, "")
	var v := {}
	for t in 3:
		await _aim(Vector3(8, 0, 35), mayor.global_position + Vector3.UP * 1.0)
		await _plate([9.0])
		v = await _hand(mayor, m_talk, mayor.global_position + Vector3.UP * 1.2)
		_try("Mayor", t, mayor, v)
		if mayor.satisfied:
			break
	_check("Mayor HAPPY", mayor.satisfied, _verdict(v))

	# --- Ondine: talk in pose one; 3 s in pose one + 3 s in pose two on one plate
	var o: Node3D = scene.get_node("Festival/Ondine")
	var home: Vector3 = o.get_parent().to_global(o._home) # pose one's spot (she may be mid-twirl now)
	await _until(func(): return o.step == 0)
	await _aim(home + Vector3(-2, 0, 0), home + Vector3.UP * 1.2)
	await _client(o, home + Vector3(-2, 0, 0), home + Vector3.UP * 1.2)
	_check("Ondine's job started", o.started, "")
	await _frames(5)
	_check("double exposure tutorial after her intro: 5 pages with pictures", TutorialCard.visible
		and TutorialCard._pages.size() == 5 and TutorialCard._pages.all(func(pg): return pg.image != null),
		"%s, %d pages" % [TutorialCard.visible, TutorialCard._pages.size()])
	await _cards()
	for t in 3:
		await _aim(Vector3(2, 0, 34.5), Vector3(9, 1, 34.5))
		_cam.set_raised(true)
		await _frames(25)
		await _until(func(): return o.step == 0)
		await _expose(3.0)
		await _until(func(): return o.step == 2)
		await _expose(3.0)
		await _develop()
		await _until(func(): return o.step == 0)
		v = await _hand(o, home + Vector3(-2, 0, 0), home + Vector3.UP * 1.2)
		var happy := GameState.is_satisfied(&"ondine") # she may be gone already (the reveal)
		_say("Ondine try %d: %s" % [t + 1, _verdict(v)])
		if t == 0:
			_check("Ondine happy on the first try", happy, "")
		if happy:
			break
	_check("Ondine HAPPY", GameState.is_satisfied(&"ondine"), _verdict(v))

	# --- The reveal: Ondine's lines, the Mayor gathers everyone, the guests appear, Vermillon's taunt
	var fin: Node = scene.get_node("Festival/Finale")
	var n := 0
	while (DialogueManager.is_playing or get_tree().paused or not fin.is_revealed) and n < FRAME_LIMIT:
		if DialogueManager.is_playing:
			_press()
		await _frames(5)
		n += 5
	await _through()
	_check("reveal", fin.is_revealed and fin.guests.get_child_count() == 12 and not scene.has_node("Festival/Crowd"), "")
	_check("gather + Vermillon's taunt", heard.has("Citizens! Friends! Voters! Everyone, to the stage!")
		and heard.any(func(t): return t.begins_with("The whole town in one picture?")), "%d lines" % heard.size())
	_check("quest (2/3), the town revealed", QuestLog.title.ends_with("(2/3)") and QuestLog.lines[-1].text.begins_with("The whole town"), QuestLog.title)
	await _fps_at("finale crowd", Vector3(6, 0, 35), Vector3(-4, 1.4, 35))

	# --- Calm everyone, the way a player does: walk up, F; fetch items from the stalls
	var g := {}
	for c in fin.guests.get_children():
		g[c.name] = c
	var hands: Node = _player.get_node("Hands")
	for who in ["Bernard", "Mayor", "Ondine"]:
		await _talk_to(g[who])
	await _fetch(&"croissant")
	await _talk_to(g.Babette)
	await _fetch(&"fish")
	await _talk_to(g.Minou)
	await _fetch(&"flower")
	await _talk_to(g.Amelie)
	await _fetch(&"cupcake")
	await _talk_to(g.Mimi)
	await _fetch(&"cupcake")
	await _talk_to(g.Momo)
	await _talk_to(g.Bastien)
	_check("Bastien hands over the ribbon", hands.has_item(&"ribbon"), "")
	await _talk_to(g.Duchess)
	var restless: Array = g.values().filter(func(x): return not x.calm).map(func(x): return x.name)
	_check("all 12 calm", fin.all_calm(), "still fidgeting: %s" % [restless])
	_check("Hold still a minute!", heard.any(func(t): return t.contains("HOLD STILL A MINUTE")), "")

	# --- The final photo: 3 s of shutter, Margot, the credits
	await _aim(Vector3(6, 0, 35), Vector3(-4, 1.3, 35))
	_cam.set_raised(true)
	await _frames(25)
	var shot: Array = []
	fin.final_photo_taken.connect(func(p): shot.append(p))
	_cam._open_shutter()
	await _until(func(): return not shot.is_empty(), 600)
	_check("3 s hold takes the final photo", shot.size() == 1 and shot[0] is Texture2D, "open %.1f s" % _cam.accumulator.open_time)
	await _through()
	_check("Margot after the photo", heard.has(DialogueData.lines("res://data/dialogue/chapter3.json", "after_photo")[0].text), "")
	if not await _arrive("res://ui/credits.tscn"):
		_finish()
		return
	var cr := get_tree().current_scene
	_check("credits show the final photo", cr._photo.texture == shot[0], "")
	_check("credits scroll to the end", await _until(func(): return cr.done, FRAME_LIMIT * 2), "")
	var music: Array = cr.get_children().filter(func(c): return c is AudioStreamPlayer)
	_check("credits track plays", music.size() == 1 and music[0].playing and music[0].bus == &"Music" and (music[0].stream as AudioStreamMP3).loop, "")
	_check("ends on thanks", cr._text.text.ends_with("Thanks for playing!"), "")
	_finish()


## Stand 1.5 m in front of a finale guest (toward the plaza) and press F through their lines.
func _talk_to(guest: Node3D) -> void:
	var at := guest.global_position + Vector3.UP * (0.85 if guest.global_position.y > 0.5 or guest.sprite_center_y > 0.5 else 0.3)
	await _aim(Vector3(guest.global_position.x + 1.6, 0, guest.global_position.z), at)
	await _through(true)


## Picks up an item from its stall or crate (a restocked copy has another node name).
func _fetch(id: StringName) -> void:
	var item: Node3D = null
	for n in get_tree().current_scene.get_node("Festival").find_children("*", "Node3D", true, false):
		if n.get("item_id") == id and n.is_inside_tree() and n.has_node("Interactable"):
			item = n
			break
	var p := item.global_position
	_check("took the %s" % id, await _take(item, [Vector3(p.x - 1.3, 0, p.z), Vector3(p.x - 1.3, 0, p.z + 0.8)], id), "")


## Chapter 3's plates wait after the shutter closes (T-355): exposures, then develop.
func _plate(seconds: Array) -> void:
	_cam.set_raised(true)
	await _frames(25)
	for t in seconds:
		await _expose(t)
	await _develop()


func _expose(seconds: float) -> void:
	var start: float = _cam.accumulator.open_time if _cam.waiting else 0.0
	_cam._open_shutter()
	while _cam.accumulator.open_time - start < seconds:
		await get_tree().process_frame
	_cam._close_shutter()
	await _cards()


func _develop() -> void:
	await _cam.finish_plate()
	_cam.set_raised(false)
	await _frames(25)


## Hand the photo in the box over (F) and return the verdict.
func _hand(c: Node3D, stand: Vector3, look: Vector3) -> Dictionary:
	await _aim(stand, look)
	var got: Array = []
	var grab := func(verdict): got.append(verdict)
	c.photo_judged.connect(grab)
	await _through(true)
	if is_instance_valid(c): # the finale's reveal removes the day's clients once Ondine is happy
		c.photo_judged.disconnect(grab)
	return got[0] if not got.is_empty() else {"reaction": -1, "reasons": ["no hand-over"], "scores": {}}


## The first try is its own check: a job that only passes on a retry is the kind of luck T-332 looks for.
func _try(who: String, t: int, c: Node3D, v: Dictionary) -> void:
	_say("%s try %d: %s" % [who, t + 1, _verdict(v)])
	if t == 0:
		_check("%s happy on the first try" % who, c.satisfied, "")


func _until(cond: Callable, frames := FRAME_LIMIT) -> bool:
	for i in frames:
		if cond.call():
			return true
		await get_tree().process_frame
	return false


## Tries each standing spot until F picks the item up.
func _take(item: Node3D, stands: Array, id: StringName) -> bool:
	var hands: Node = _player.get_node("Hands")
	for s in stands:
		await _aim(s, item.global_position + Vector3.UP * 0.05)
		_press()
		await _frames(4)
		if hands.has_item(id):
			_say("took %s standing at %s" % [id, s])
			return true
	return false


func _place(spot: Node3D, stands: Array) -> bool:
	for s in stands:
		await _aim(s, spot.global_position + Vector3.UP * 0.2) # the spot's F sphere centre (game/place_spot.tscn)
		_press()
		await _frames(4)
		if spot.item != null:
			_say("placed on %s standing at %s" % [spot.name, s])
			return true
	return false


## Faces the gate's F target (its leaf, open or shut) from 1.8 m and presses F.
func _toggle_gate(gate: Node3D) -> void:
	var leaf: Vector3 = gate.global_transform.basis.x.normalized()
	var mid: Vector3 = gate.global_position + leaf * gate.length / 2.0 + Vector3.UP * 0.5
	var side := leaf.cross(Vector3.UP) * 1.8
	await _aim(Vector3(mid.x + side.x, 0, mid.z + side.z), mid)
	_press()
	await _frames(45) # the swing


## Just outside the twins' circle, next to Mimi.
func _beside(twins: Node3D, mimi: Node3D) -> Vector3:
	var out := (mimi.global_position - twins.global_position) * Vector3(1, 0, 1)
	return mimi.global_position + out.normalized() * 1.6


func _walk_into(exit: Node3D, from: Vector3, path: String) -> bool:
	await _aim(from, Vector3(exit.global_position.x, 1.6, exit.global_position.z))
	Input.action_press("move_forward")
	var ok := await _arrive(path)
	Input.action_release("move_forward")
	if not ok: # already a FAIL; go through anyway so the rest of the chapter still gets checked
		_say("stuck at %s, paused=%s, dialogue=%s; going on via SceneFlow" % [_player.global_position.snappedf(0.1),
			get_tree().paused, DialogueManager.is_playing])
		SceneFlow.go_to(exit.to_area)
		ok = await _arrive(path)
	return ok


## Stands still at a view for 2 s and reports frames per second and draw calls.
func _fps_at(label: String, pos: Vector3, at: Vector3) -> void:
	await _aim(pos, at)
	await _frames(30)
	var f := Engine.get_process_frames()
	var t := Time.get_ticks_msec()
	await get_tree().create_timer(2.0).timeout
	var fps := (Engine.get_process_frames() - f) * 1000.0 / (Time.get_ticks_msec() - t)
	_say("fps %s: %.0f, draw calls %d" % [label, fps,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	# 2 s of gravity have passed: a floor collider out of place shows up here (market Ground was at y -1.3)
	_check("standing on the floor at %s" % label, absf(_player.global_position.y) < 0.1, "y %.2f" % _player.global_position.y)


func _finish() -> void:
	Input.action_release("move_forward")
	SaveSystem.delete_save()
	_say("DONE: %s, %.1f s" % ["PASS" if _fails == 0 else "%d FAIL" % _fails, (Time.get_ticks_msec() - _t0) / 1000.0])
	if not OS.has_feature("web"):
		get_tree().quit() # flushes the output; a timeout kill would lose it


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
	var it: Node = _player.get_node("Interactor").current
	if it == null or it.get_parent() != c:
		_say("%s: facing %s (paused %s, dialogue %s, card %s)" % [c.name, it.get_parent().name if it else "nothing",
			get_tree().paused, DialogueManager.is_playing, TutorialCard.visible])
	await _through(true)
	_say("%s: started=%s band %.1f-%.1f s" % [c.name, c.started, _cam.band.min_time, _cam.band.max_time])


func _shoot_and_hand(c: Node3D, spot: Vector3, look: Vector3, stand: Vector3, seconds: float, hand_at := Vector3.INF) -> Dictionary:
	await _aim(spot, look)
	await _photo(seconds)
	await _aim(stand, c.global_position + Vector3.UP * 0.85 if hand_at == Vector3.INF else hand_at)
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
	var ticking: bool = _cam._tick.playing
	while _cam.accumulator.open_time < seconds:
		await get_tree().process_frame
	_cam._close_shutter()
	if not _sounds_checked: # the oven timer ticks (looping) while open; the shutter clicks on close
		_sounds_checked = true
		_check("box sounds", ticking and not _cam._tick.playing and _cam._shutter.playing and (_cam._tick.stream as AudioStreamMP3).loop, "")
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
	print(_tag, " ", s)
