extends Node
## Test-only: plays Bernard's job by itself through the real systems and prints "PHASE2 ..." lines.
## Does nothing unless asked:
##   desktop: godot --path . -- --check=phase2   (or --check=reload to read the save back)
##   web:     index.html?check=phase2             (then index.html?check=reload after a page reload)

var _player: Node3D
var _cam: Node
var _bernard: Node3D


func _ready() -> void:
	var mode := _mode()
	if mode == "":
		return
	_player = owner.get_node("Player")
	_cam = _player.get_node("PhotoCamera")
	_bernard = owner.get_node("Bernard")
	await get_tree().create_timer(0.5).timeout
	if mode == "phase2":
		await _run()
	elif mode == "reload":
		_report_reload()


func _mode() -> String:
	if OS.has_feature("web"):
		var q: String = str(JavaScriptBridge.eval("window.location.search", true))
		for m in ["phase2", "reload"]:
			if q.contains("check=" + m):
				return m
		return ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--check="):
			return a.trim_prefix("--check=")
	return ""


func _run() -> void:
	# Fresh start even if a save existed: Bernard already read GameState in his _ready, so reset him too.
	SaveSystem.delete_save()
	_bernard.satisfied = false
	_bernard.started = false
	# Gaston's arrival line (ChapterDirector intro) plays first: click through it
	for i in 200:
		if not DialogueManager.is_playing:
			break
		_press_f()
		await _frames(3)
	_say("start: dialogue file loaded=%s" % DialogueData.has_key(_bernard.job.dialogue_file, "intro"))
	# Walk up and talk: intro, job starts
	_player.position = _bernard.global_position + Vector3(0, 0, 2.4)
	_player.look_at(_bernard.global_position)
	await _frames(5)
	await _press_f_until_quiet()
	_say("intro done: started=%s band=%.0f-%.0f" % [_bernard.started, _cam.band.min_time, _cam.band.max_time])

	# FAIL: three 1 s photos (too dark), hand each over (no plate limit since T-317: nothing restarts)
	for n in 3:
		await _take_photo(1.0)
		var v: Dictionary = await _hand_over()
		_say("fail %d: %s %s" % [n + 1, ClientJob.Reaction.keys()[v.reaction], v.reasons])
	_say("after fails: satisfied=%s, job still on=%s" % [_bernard.satisfied, _bernard.started])

	# WIN: a 5 s photo
	await _take_photo(5.0)
	var win: Dictionary = await _hand_over()
	_say("win: %s %s scores=%s" % [ClientJob.Reaction.keys()[win.reaction], win.reasons, win.scores])
	await _frames(5)
	_say("saved: has_save=%s satisfied=%s album=%s" % [SaveSystem.has_save(), GameState.is_satisfied(&"bernard"), GameState.album.has(&"bernard")])
	_say("DONE")


func _report_reload() -> void:
	var e: Dictionary = GameState.album.get(&"bernard", {})
	_say("reload: satisfied=%s album photo=%s open_time=%s bernard done=%s" % [
		GameState.is_satisfied(&"bernard"), e.get("photo") != null, e.get("open_time"), _bernard.satisfied])
	SaveSystem.delete_save() # leave no test save behind


func _take_photo(seconds: float) -> void:
	_player.position = _bernard.global_position + Vector3(0, 0, 6)
	_player.look_at(_bernard.global_position)
	_cam.set_raised(true)
	await get_tree().create_timer(0.4).timeout
	_cam._open_shutter()
	while _cam.accumulator.open_time < seconds:
		await get_tree().process_frame
	_cam._close_shutter()
	await _frames(3)
	_cam.set_raised(false)
	await get_tree().create_timer(0.4).timeout
	_cam.peek()
	await _frames(2)
	_cam.get_node("HUD/Peek").close()
	await _frames(2)


func _hand_over() -> Dictionary:
	_player.position = _bernard.global_position + Vector3(0, 0, 2.4)
	_player.look_at(_bernard.global_position)
	await _frames(5)
	var got: Array = []
	var grab := func(v): got.append(v)
	_bernard.photo_judged.connect(grab)
	await _press_f_until_quiet()
	_bernard.photo_judged.disconnect(grab)
	return got[0] if not got.is_empty() else {"reaction": -1, "reasons": ["no hand-over"]}


## Presses F, then keeps pressing while dialogue plays (the reaction lines).
func _press_f_until_quiet() -> void:
	_press_f()
	await _frames(3)
	var quiet := 0
	while quiet < 10:
		if DialogueManager.is_playing:
			quiet = 0
			_press_f()
		else:
			quiet += 1
		await _frames(2)


func _press_f() -> void:
	var e := InputEventAction.new()
	e.action = "interact"
	e.pressed = true
	Input.parse_input_event(e)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _say(s: String) -> void:
	print("PHASE2 ", s)
