extends SceneTree
# Renders the double exposure tutorial's pictures (art/tutorial/double_1..5.png, shown by characters/ondine.gd):
# real in-game screenshots of Ondine's job, no drawn art. Re-run once Ondine's art is in (T-360).
# The run autosaves: move the save folder's files out first and back after.
#   Godot_console.exe --path . -s res://tools/render_double_exposure_tutorial.gd
const OUT := "res://art/tutorial/"

var ok := true
var sf: Node
var tc: CanvasLayer

func check(what: String, cond: bool, detail = "") -> void:
	print(("PASS " if cond else "FAIL ") + what + " " + str(detail))
	ok = ok and cond

func _go(area: StringName) -> Node:
	sf.go_to(area)
	while sf.busy or current_scene == null or current_scene.scene_file_path != "res://levels/bernard_square.tscn":
		await process_frame
	await _skip()
	return current_scene

func _skip() -> void:
	var dm := root.get_node("DialogueManager")
	var quiet := 0
	var n := 0
	while quiet < 20 and n < 3000:
		if tc.visible:
			tc.next()
			await process_frame
			quiet = 0
		elif dm.is_playing:
			quiet = 0
			var e := InputEventAction.new()
			e.action = "interact"
			e.pressed = true
			Input.parse_input_event(e)
			for i in 5:
				await process_frame
			n += 5
		else:
			quiet += 1
			n += 1
			await process_frame

func _aim(player: Node3D, pos: Vector3, at: Vector3) -> void:
	player.global_position = pos
	await physics_frame
	var head: Node3D = player.get_node("Head")
	var to := at - head.global_position
	player.rotation.y = atan2(-to.x, -to.z)
	head.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())
	for i in 4:
		await physics_frame

func _wait_step(o: Node, s: int) -> void:
	while o.step == s:
		await process_frame
	while o.step != s:
		await process_frame

func _expose(cam: Node, secs: float) -> void:
	var start: float = cam.accumulator.open_time if cam.waiting else 0.0
	cam._open_shutter()
	while cam.accumulator.open_time - start < secs:
		await process_frame
	cam._close_shutter()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(960, int(960.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_LANCZOS)
	img.save_png(OUT + name + ".png")
	print("shot ", name)

func _open_for(cam: Node, secs: float, shot_at: float, name: String) -> void:
	var start: float = cam.accumulator.open_time if cam.waiting else 0.0
	cam._open_shutter()
	while cam.accumulator.open_time - start < shot_at:
		await process_frame
	await _shot(name)
	while cam.accumulator.open_time - start < secs:
		await process_frame
	cam._close_shutter()

func _init() -> void:
	await process_frame
	sf = root.get_node("SceneFlow")
	tc = root.get_node("TutorialCard")
	root.get_node("GameState").current_area = &"market"
	var s: Node = await _go(&"festival")
	var o: Node3D = s.get_node("Festival/Ondine")
	var player: Node3D = s.get_node("Player")
	var home := o.global_position
	await _wait_step(o, 0)
	await _aim(player, home + Vector3(-2, 0, 0), home + Vector3.UP * 1.2)
	o.interactable.interact(player)
	await _skip()
	check("job started", o.started)
	var cam: Node = player.get_node("PhotoCamera")
	# from here Bernard's statue is out of the circle and both poses are in it
	await _aim(player, Vector3(1, 0, 36.5), Vector3(9, 1, 34.5))
	root.get_node("QuestLog").hide() # keep the pictures about the box
	player.get_node("PhotoCamera/HUD/Peek").debug_readout = false
	cam.set_raised(true)
	for i in 30:
		await process_frame
	await _wait_step(o, 0)
	await _open_for(cam, 3.0, 1.6, "double_2")
	while o.step != 1 or o._t > o.twirl_time - 1.6: # mid-twirl, the plate waiting
		await process_frame
	await _shot("double_3")
	await _wait_step(o, 2)
	await _open_for(cam, 3.0, 1.6, "double_4")
	await cam.finish_plate()
	var job: ClientJob = o.job
	var v: Dictionary = job.judge(cam.kept_scores, cam.kept_open_time)
	check("the plate pleases her", v.reaction == ClientJob.Reaction.HAPPY, v.reasons)
	var photo: Image = cam.kept_photo.get_image()
	photo.save_png(OUT + "double_1.png")
	print("shot double_1 ", photo.get_size())
	cam.set_raised(false)
	for i in 30:
		await process_frame
	cam.peek()
	for i in 30:
		await process_frame
	await _shot("double_5")
	print("SHOTS " + ("PASS" if ok else "FAIL"))
	quit()
