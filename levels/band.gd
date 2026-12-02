extends Node3D
## The Tambourines (T-357, T-358), Festival/Band on Day Three.
##
## Backstage (north of the stage): the player meets each member (characters/band_member.gd, lines in
## data/dialogue/band.json) and stages them:
## - a croissant on Tito's snack spot: he stops drumming to eat for tito_eat_time, then it's gone;
## - the stool on the stool spot: Noël stands on it in the open instead of hiding behind Lucien;
## - a cupcake for Mimi or Momo: both sit side by side for twins_sit_time (the Chapter 2 trick).
## Quest line "meet the band (n/4)"; once all four are met the band's photo job starts (job_client, a
## hidden client.tscn holding jobs/band.tres, so hand-over, album and quest work like any client).
##
## Live show (T-358): talking to Lucien when ready starts it. The whole band node (members, spots, what's
## on them) moves onto the stage, the Mayor steps aside, and a silent beat clock runs at BPM for
## show_cycles cycles of CYCLE_BARS bars: Lucien bobs on the beat, the cymbal hits at cymbal_at, and he
## holds a long note (still) from note_at to the end of the cycle. No talking during the show; staging
## timers pause. Then the band goes back. Lucien takes the photo (hand-over) backstage.
## Sound slots (T-361): band_loop, cymbal, long_note; empty until the team adds them, then they just play.
## Until then a "CRASH!" / "Laaa!" label marks the cue.

signal show_started
signal show_finished
signal cymbal_hit
signal long_note_started

const MEMBERS := ["lucien", "tito", "noel", "twins"]

@export_file("*.json") var dialogue_file := "res://data/dialogue/band.json"
@export var lucien: Node3D
@export var tito_spot: PlaceSpot
@export var stool_spot: PlaceSpot
@export var job_client: Node3D # hidden client.tscn with jobs/band.tres
@export var twin_center := Vector3(0, 0, 0.4) # local; the twins run round it
@export var twin_radius := 1.1
@export var twin_speed := 1.6 # radians per second
@export var tito_eat_time := 20.0
@export var twins_sit_time := 20.0
@export var noel_shy_range := 2.5 # closer than this, Noël is caught and stays put (so he can be talked to)

@export_group("Show")
@export var stage_position := Vector3(-6.9, 1.34, 35.0) # world; the band node's place on the stage deck
@export var mayor: Node3D
@export var mayor_aside := Vector3(-2.6, 0, 31.0) # world; where the Mayor watches from during the show
@export var bpm := 120.0
@export var show_cycles := 4
@export var cymbal_at := 11.5 # seconds into each 16 s cycle: the last beat of bar 6
@export var note_at := 12.0 # Lucien's long note: bars 7–8, still until the cycle ends
@export var band_loop: AudioStream
@export var cymbal: AudioStream
@export var long_note: AudioStream

const CYCLE_BARS := 8

var met := {}
var show_running := false
var show_played := false # at least one show seen: Lucien takes photos from then on
var show_t := 0.0 # seconds since the show started

var _twins: Array[Node] = []
var _tito: Node
var _noel: Node
var _angle := 0.0
var _twins_sit_left := 0.0
var _tito_eat_left := 0.0
var _home: Transform3D
var _mayor_home: Transform3D
var _cue: Label3D
var _loop_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer


func _ready() -> void:
	_home = global_transform
	for c in get_children():
		if c.has_method(&"_noel_goal"): # a band member
			match c.role:
				c.Role.TWIN: _twins.append(c)
				c.Role.TITO: _tito = c
				c.Role.NOEL: _noel = c
	tito_spot.placed.connect(func(_id): _tito_eats())
	stool_spot.placed.connect(func(_id): _noel.seated = true)
	stool_spot.removed.connect(func(_id): _noel.seated = false)
	job_client.get_node("Interactable/CollisionShape3D").disabled = true # the band is talked to via its members
	_cue = Label3D.new()
	_cue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_cue.font_size = 96
	_cue.outline_size = 24
	_cue.pixel_size = 0.004
	_cue.hide()
	add_child(_cue)
	_loop_player = AudioStreamPlayer.new()
	_sfx_player = AudioStreamPlayer.new()
	add_child(_loop_player)
	add_child(_sfx_player)
	if job_client.satisfied:
		for k in MEMBERS:
			met[k] = true
		show_played = true


func _process(delta: float) -> void:
	_angle += twin_speed * delta
	if show_running:
		_show_step(delta)
		return # staging timers wait while the band plays
	if _twins_sit_left > 0.0:
		_twins_sit_left -= delta
		if _twins_sit_left <= 0.0:
			for t in _twins:
				t.sitting = false
	if _tito_eat_left > 0.0:
		_tito_eat_left -= delta
		if _tito_eat_left <= 0.0: # snack finished: back to drumming, the spot is free for another
			_tito.eating = false
			var snack: Node = tito_spot.item
			tito_spot.item = null
			if snack:
				snack.queue_free()


func _tito_eats() -> void:
	_tito.eating = true
	_tito_eat_left = tito_eat_time


func twins_sit() -> void:
	_twins_sit_left = twins_sit_time
	for t in _twins:
		t.sitting = true


## Local position a twin heads for: its seat beside the other, or a point on the running circle.
func twin_goal(twin: Node) -> Vector3:
	var i := _twins.find(twin)
	if twin.sitting:
		return twin_center + Vector3(-0.35 + 0.7 * i, 0, 0)
	var a := _angle + PI * i
	return twin_center + Vector3(cos(a), 0, sin(a)) * twin_radius


## Local position Noël heads for while not on the stool: behind Lucien, seen from the player. Caught up
## close (noel_shy_range), he stays where he is.
func noel_hiding_spot(current: Vector3) -> Vector3:
	var player := get_tree().get_first_node_in_group(&"player") as Node3D
	if player == null:
		return current
	var p := to_local(player.global_position)
	if Vector2(p.x - current.x, p.z - current.z).length() < noel_shy_range:
		return current
	var away := lucien.position - p
	away.y = 0.0
	return lucien.position + away.normalized() * 0.7


func stool_seat() -> Vector3:
	return to_local(stool_spot.global_position) + Vector3(0, 0.45, 0) # standing on it, out in the open


func has_met(key: String) -> bool:
	return met.has(key)


func all_met() -> bool:
	return met.size() == MEMBERS.size()


## Records a meeting. The fourth one starts the band's photo job.
func meet(key: String) -> void:
	if job_client.started:
		return
	met[key] = true
	if not all_met():
		QuestLog.set_line(&"band", "The Tambourines: meet the band (%d/%d)" % [met.size(), MEMBERS.size()])


## After a member's lines: once everyone's met, the band is ready and its job starts.
func after_meeting() -> void:
	if all_met() and not job_client.started:
		await say("ready")
		var player := get_tree().get_first_node_in_group(&"player")
		job_client.start_job(player.get_node("PhotoCamera")) # quest line becomes the photo request


func say(key: String) -> void:
	await DialogueManager.play(DialogueData.lines(dialogue_file, key))


## Lucien's prompt: hand over a photo, start the show, or just talk.
func lucien_action() -> String:
	if show_played and job_client._can_hand_over():
		return "Hand over"
	if job_client.started and not show_running:
		return "Start the show"
	return "Talk"


## Lucien was talked to (backstage). Returns true if the band handled it.
func lucien_talked() -> bool:
	match lucien_action():
		"Hand over":
			await job_client.hand_over()
			return true
		"Start the show":
			await say("show_start")
			start_show()
			return true
	return false


func start_show() -> void:
	show_running = true
	show_played = true
	show_t = 0.0
	global_position = stage_position
	if mayor:
		_mayor_home = mayor.global_transform
		mayor.global_position = mayor_aside
	for m in _members():
		m.interactable.enabled = false # no talking during the show
	if band_loop:
		_loop_player.stream = band_loop
		_loop_player.play()
	show_started.emit()


func _end_show() -> void:
	show_running = false
	_cue.hide()
	_loop_player.stop()
	global_transform = _home
	if mayor:
		mayor.global_transform = _mayor_home
	for m in _members():
		m.interactable.enabled = true
	show_finished.emit()
	await say("show_end")


func _show_step(delta: float) -> void:
	var before := fmod(show_t, cycle_length())
	show_t += delta
	if show_t >= cycle_length() * show_cycles:
		_end_show()
		return
	var now := fmod(show_t, cycle_length())
	if before < cymbal_at and now >= cymbal_at:
		_cue_label("CRASH!", _tito.position + Vector3(0, 2.3, 0), cymbal)
		cymbal_hit.emit()
	if before < note_at and now >= note_at:
		_cue_label("Laaa!", lucien.position + Vector3(0, 2.4, 0), long_note)
		long_note_started.emit()
	if now < cymbal_at and _cue.visible:
		_cue.hide()


func _cue_label(text: String, at: Vector3, sound: AudioStream) -> void:
	if sound:
		_sfx_player.stream = sound
		_sfx_player.play()
		return
	# shortcut: a world label stands in for the missing sound, and shows in photos; it goes once T-361's sounds are set
	_cue.text = text
	_cue.position = at
	_cue.show()


func cycle_length() -> float:
	return CYCLE_BARS * 4.0 * 60.0 / bpm


## 0..1 through the current beat (Lucien's bob follows it while the show runs).
func beat_phase() -> float:
	return fmod(show_t * bpm / 60.0, 1.0)


## Lucien holds his long note: from note_at to the end of the cycle, while the show runs.
func long_note_now() -> bool:
	return show_running and fmod(show_t, cycle_length()) >= note_at


func _members() -> Array:
	return get_children().filter(func(c): return c.has_method(&"_noel_goal"))
