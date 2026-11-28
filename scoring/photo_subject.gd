class_name PhotoSubject
extends Node3D
## Marks something a photo can be judged on (PRD section 7, "Scoring"). Add as a child of the subject,
## positioned at the subject's visual center (scoring raycasts aim here, T-114).
##
## Still or moving:
## - Auto (default): measured from how fast this node moves. Fine for walkers, props, pets on paths.
## - Manual: the owner sets `still` itself, for subjects that move in place (a drummer drumming,
##   a head bobbing) where position alone can't tell.

const GROUP := &"photo_subjects"

@export var id: StringName # matches the job's rules, e.g. &"biscuit"
@export var manual := false
@export var still_speed := 0.05 # m/s; slower than this counts as still (auto mode)

var still := true # set by the owner in manual mode
var speed := 0.0 # measured each physics frame (auto mode)

var _last := Vector3.ZERO


func _ready() -> void:
	add_to_group(GROUP)
	_last = global_position


func _physics_process(delta: float) -> void:
	var p := global_position
	speed = p.distance_to(_last) / delta
	_last = p


func is_still() -> bool:
	return still if manual else speed < still_speed
