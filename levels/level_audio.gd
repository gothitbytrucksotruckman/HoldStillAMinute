class_name LevelAudio
extends Node3D
## One per level: the looping ambience bed and the ground surface for footsteps (player/footsteps.gd).
## Child SoundZones (levels/sound_zone.gd) override both inside their rectangle, e.g. the town's park:
## grass and birds instead of cobbles and crowd. The bed crossfades when the player crosses a zone edge.
## Children of stepping_stones (path stones in the grass) count as stone within stone_radius.

@export var ambience: AudioStream
@export var surface := &"stone" # grass, stone or wood
@export var stepping_stones: Node3D
@export var stone_radius := 0.8
@export var volume_db := -14.0
@export var fade_time := 1.5

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _current: AudioStream


func _enter_tree() -> void:
	add_to_group(&"level_audio")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # the bed keeps playing through dialogue and tutorial cards
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		p.bus = &"Music" # ambience counts as music (Asher, T-370)
		add_child(p)
		_players.append(p)
	_fade_to(ambience, 0.0)


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node3D
	if player == null:
		return
	var zone := _zone_at(player.global_position)
	var bed: AudioStream = zone.ambience if zone and zone.ambience else ambience
	if bed != _current:
		_fade_to(bed, fade_time)


## Footstep surface at a world position: a stepping stone, else a zone's surface, else the level's.
func surface_at(pos: Vector3) -> StringName:
	if stepping_stones:
		for s in stepping_stones.get_children():
			var d := (s as Node3D).global_position - pos
			if Vector2(d.x, d.z).length() < stone_radius:
				return &"stone"
	var zone := _zone_at(pos)
	if zone and zone.surface != &"":
		return zone.surface
	return surface


func _zone_at(pos: Vector3) -> SoundZone:
	for c in get_children():
		if c is SoundZone and c.contains(pos):
			return c
	return null


func _fade_to(stream: AudioStream, time: float) -> void:
	_current = stream
	var old := _players[_active]
	_active = 1 - _active
	var new := _players[_active]
	new.stream = stream
	if stream:
		new.play()
	var t := create_tween().set_parallel()
	t.tween_property(old, "volume_db", -80.0, time)
	t.tween_property(new, "volume_db", volume_db if stream else -80.0, time)
	t.chain().tween_callback(old.stop)
