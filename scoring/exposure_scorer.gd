class_name ExposureScorer
extends Node
## Judges a photo from numbers, not pixels (PRD section 7, "Scoring"). While the shutter is open, each
## physics frame every PhotoSubject earns the frame's time if it is in the photo frame, not blocked, and
## still. visibility = visible_still_time / open_time, per subject id.

@export var camera: Camera3D # the photo camera: its frustum is exactly the photo's frame
@export var exclude: Array[CollisionObject3D] = [] # e.g. the player's own body

var active := false
var open_time := 0.0
var still_time := {} # id -> seconds visible and still

## Last frame's per-subject result, for the debug readout: id -> {in_frame, blocked, still}
var last_frame := {}


func begin() -> void:
	open_time = 0.0
	still_time.clear()
	resume()


## Keep adding to the same plate (double exposure, Chapter 3).
func resume() -> void:
	active = true


func stop() -> void:
	active = false


## visibility per subject id, 0..1. Subjects never seen count as 0.
func results() -> Dictionary:
	var out := {}
	for s: PhotoSubject in get_tree().get_nodes_in_group(PhotoSubject.GROUP):
		out[s.id] = still_time.get(s.id, 0.0) / open_time if open_time > 0.0 else 0.0
	return out


func _physics_process(delta: float) -> void:
	if not active or camera == null:
		return
	open_time += delta
	last_frame.clear()
	# shortcut: one ray to each subject's center; a subject half-hidden counts as fully visible or fully
	# blocked. Upgrade to a few sample points (head/feet) if playtests find it unfair.
	var space := camera.get_world_3d().direct_space_state
	var from := camera.global_position
	var rids: Array[RID] = []
	for body in exclude:
		rids.append(body.get_rid())
	for s: PhotoSubject in get_tree().get_nodes_in_group(PhotoSubject.GROUP):
		var target := s.global_position
		var in_frame := camera.is_position_in_frustum(target)
		var blocked := false
		if in_frame:
			var q := PhysicsRayQueryParameters3D.create(from, target)
			q.exclude = rids
			var hit := space.intersect_ray(q)
			# Hitting the subject's own body (an ancestor of the marker) doesn't count as blocked.
			blocked = not hit.is_empty() and not (hit.collider is Node and (hit.collider as Node).is_ancestor_of(s))
		var still := s.is_still()
		last_frame[s.id] = {"in_frame": in_frame, "blocked": blocked, "still": still}
		if in_frame and not blocked and still:
			still_time[s.id] = still_time.get(s.id, 0.0) + delta
