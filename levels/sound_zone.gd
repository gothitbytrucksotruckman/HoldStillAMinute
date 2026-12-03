class_name SoundZone
extends Node3D
## A rectangle on the ground (size in metres on local X/Z, centred here) under a LevelAudio: inside it,
## footsteps use `surface` and the ambience bed is `ambience` (either left empty keeps the level's).

@export var size := Vector2(10, 10)
@export var surface := &""
@export var ambience: AudioStream


func contains(pos: Vector3) -> bool:
	var p := to_local(pos)
	return absf(p.x) <= size.x / 2.0 and absf(p.z) <= size.y / 2.0
