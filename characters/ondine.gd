extends "res://characters/client.gd"
## Ondine (T-356): dances between two spots. She holds pose one at her start for pose_time, twirls over to
## start + pose_two_offset (twirl_time, moving and spinning), holds pose two, twirls back, and so on.
## "Dancing twice in one picture": two manual PhotoSubjects, PoseOne and PoseTwo, count as still only while
## she holds that pose. Her job wants both; one long exposure across a twirl is too long (washed out) or
## too thin (see-through), so the player exposes one pose, lets go during the twirl, and adds the other
## (double exposure, T-355).
## Double exposure tutorial (2026-12-04, Asher: new players got stuck here): after her intro, and again
## after Gaston's hint each time she's asked, a 5-page card with in-game screenshots (art/tutorial/double_*.png).

const TUTORIAL := [
	["res://art/tutorial/double_1.png", "Ondine wants to be in one picture twice. The box can do it: two moments on the same plate."],
	["res://art/tutorial/double_2.png", "Raise the box and hold left-click while she holds her first pose. Let go as soon as she starts to twirl."],
	["res://art/tutorial/double_3.png", "Now the plate waits for more (\"E  Develop  (left-click adds more)\"). Don't press E yet, and keep the box raised: lowering it develops the plate too."],
	["res://art/tutorial/double_4.png", "When she stops in her second pose, hold left-click again. Both holds add up on one plate, so aim for \"good\" in total."],
	["res://art/tutorial/double_5.png", "Then press E to develop and peek. Two Ondines, one plate: hand it to her with F."],
]

enum Step { POSE_ONE, TO_TWO, POSE_TWO, TO_ONE }

@export var pose_two_offset := Vector3(0, 0, 6)
@export var pose_time := 3.5
@export var twirl_time := 4.5
@export var spin_flips := 0.12 # seconds between sprite flips while twirling

var step := Step.POSE_ONE

var _home: Vector3
var _t := 0.0

@onready var _pose_one: PhotoSubject = $PoseOne
@onready var _pose_two: PhotoSubject = $PoseTwo
@onready var _sprite: Sprite3D = $Sprite3D


func _ready() -> void:
	super()
	_home = position
	_t = pose_time
	_set_step(Step.POSE_ONE)


func _process(delta: float) -> void:
	super(delta)
	_t -= delta
	if _t <= 0.0:
		_set_step((step + 1) % 4 as Step)
	if step == Step.TO_TWO or step == Step.TO_ONE:
		var k := 1.0 - _t / twirl_time
		var from := _home if step == Step.TO_TWO else _home + pose_two_offset
		var to := _home + pose_two_offset if step == Step.TO_TWO else _home
		position = from.lerp(to, k)
		_sprite.flip_h = int(_t / spin_flips) % 2 == 0


## The intro or the hint, then the tutorial card (not after a hand-over).
func _on_interacted(by: Node) -> void:
	var explain := not satisfied and not _can_give() and not _can_hand_over()
	await super(by)
	if explain:
		await TutorialCard.show_pages(tutorial_pages())


static func tutorial_pages() -> Array:
	var pages := []
	for p in TUTORIAL:
		pages.append({"image": load(p[0]) if ResourceLoader.exists(p[0]) else null, "text": p[1]})
	return pages


func _set_step(s: Step) -> void:
	step = s
	_t = pose_time if s == Step.POSE_ONE or s == Step.POSE_TWO else twirl_time
	_pose_one.still = s == Step.POSE_ONE
	_pose_two.still = s == Step.POSE_TWO
	if s == Step.POSE_ONE:
		position = _home
		_sprite.flip_h = false
	elif s == Step.POSE_TWO:
		position = _home + pose_two_offset
		_sprite.flip_h = true # placeholder "second pose" until T-360's art
