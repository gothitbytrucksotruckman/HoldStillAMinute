extends SceneTree
# Renders the opening tutorial's pictures (art/tutorial/raise.png, photo.png, peek.png, shown by
# levels/opening_director.gd): real in-game screenshots of the cabin, no drawn art. photo.png keeps its
# frame and arrow; only the two pictures inside are replaced (the raised view, and the photo it made).
# Re-run when the cabin's art changes. Picks up the box on a fresh run: move the save folder's files out first.
#   Godot_console.exe --path . -s res://tools/render_opening_tutorial.gd
const OUT := "res://art/tutorial/"
const EYE := Vector3(-2.1, 0, 1.9) # in front of the dresser, Biscuit and the cactus on it
const AT := Vector3(-2.1, 0.95, 3.6)
const LEFT := Rect2i(16, 17, 456, 256) # photo.png: inside the left frame (the raised view)
const RIGHT := Rect2i(488, 17, 456, 256) # inside the right frame (the photo)

var ok := true
var tc: CanvasLayer


func check(what: String, cond: bool, detail = "") -> void:
	print(("PASS " if cond else "FAIL ") + what + " " + str(detail))
	ok = ok and cond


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


func _screen() -> Image:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(960, int(960.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_LANCZOS)
	return img


func _fit(img: Image, r: Rect2i) -> Image:
	var c := img.duplicate() as Image
	c.convert(Image.FORMAT_RGBA8)
	c.resize(r.size.x, r.size.y, Image.INTERPOLATE_LANCZOS)
	return c


func _init() -> void:
	await process_frame
	tc = root.get_node("TutorialCard")
	change_scene_to_file("res://levels/cabin.tscn")
	while current_scene == null or current_scene.scene_file_path != "res://levels/cabin.tscn":
		await process_frame
	var s := current_scene
	while root.get_node("SceneFlow").busy:
		await process_frame
	await _skip()
	var player: Node3D = s.get_node("Player")
	var director: Node = s.get_node("OpeningDirector")
	director.box_interactable.interact(player)
	await _skip()
	var cam: Node = player.get_node("PhotoCamera")
	check("box picked up", cam.process_mode != Node.PROCESS_MODE_DISABLED)
	root.get_node("QuestLog").hide() # keep the pictures about the box
	cam.get_node("HUD/Peek").debug_readout = false
	await _aim(player, EYE, AT)
	cam.set_raised(true)
	for i in 30:
		await process_frame
	var biscuit: Node3D = s.get_node("Biscuit")
	var cactus: Node3D = s.get_node("Decor/Cactus")
	while absf(biscuit.global_position.x - cactus.global_position.x - 0.35) > 0.03: # Biscuit just beside the cactus
		await process_frame
	var raised := await _screen()
	raised.save_png(OUT + "raise.png")
	print("shot raise")
	cam._open_shutter()
	while cam.accumulator.open_time < 4.0:
		await process_frame
	cam._close_shutter()
	for i in 5:
		await process_frame
	var photo: Image = cam.last_photo.get_image()
	var verdict: Dictionary = director.job.judge(cam.last_scores, cam.last_open_time)
	check("the cactus photo is good", verdict.reaction == ClientJob.Reaction.HAPPY, verdict.reasons)
	var pair := Image.load_from_file(ProjectSettings.globalize_path(OUT + "photo.png")) # the frame and arrow stay
	pair.convert(Image.FORMAT_RGBA8)
	var l := _fit(raised, LEFT)
	pair.blit_rect(l, Rect2i(Vector2i.ZERO, l.get_size()), LEFT.position)
	var r := _fit(photo, RIGHT)
	pair.blit_rect(r, Rect2i(Vector2i.ZERO, r.get_size()), RIGHT.position)
	pair.save_png(OUT + "photo.png")
	print("shot photo")
	cam.set_raised(false) # the peek is looked at with the box lowered, the hands in view
	for i in 30:
		await process_frame
	cam.peek()
	for i in 30:
		await process_frame
	while tc.visible: # the meter card on the first peek
		tc.next()
		for i in 10:
			await process_frame
	(await _screen()).save_png(OUT + "peek.png")
	print("shot peek")
	print("SHOTS " + ("PASS" if ok else "FAIL"))
	quit()
