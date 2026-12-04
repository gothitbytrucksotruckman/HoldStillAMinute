extends StaticBody3D
## One of the Tambourines (T-357), a child of the band node (levels/band.gd). Not a client: the band is one
## client job (T-358). Talking plays this member's habit lines from the band's dialogue file. Each habit
## decides when the member's PhotoSubject (manual) counts as still. The root is the member's body (it blocks
## the photo ray to whoever stands behind; ExposureScorer ignores a subject's own ancestor body):
## - LUCIEN bobs his head to the beat; during the show (T-358) he's still only while holding a long note.
## - TITO drums non-stop: still only while eating a snack the band gives him.
## - NOEL hides behind Lucien, away from the player, unless the player is close; on a stool he sits still in the open.
## - TWIN (Mimi, Momo) runs circles round the band; a cupcake makes both sit still for a while.

enum Role { LUCIEN, TITO, NOEL, TWIN }

@export var role := Role.LUCIEN
@export var key := "" # dialogue key, e.g. "lucien" ("<key>" first time, "<key>_again" after)
@export var subject_id: StringName # PhotoSubject id, e.g. &"lucien" (the band photo's rules, T-358)
@export var texture: Texture2D
@export var pixel_size := 0.000789
@export var sprite_center_y := 0.849
@export var tint := Color.WHITE
@export var sitting_texture: Texture2D # twins: shown while sitting with the cupcake

var eating := false # Tito
var seated := false # Noël
var sitting := false # twins

var _band: Node
var _sprite_y := 0.0
var _t := randf() * 10.0
var _hands: Node

@onready var sprite: Sprite3D = $Sprite3D
@onready var subject: PhotoSubject = $PhotoSubject
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	_band = get_parent()
	subject.id = subject_id
	sprite.texture = texture
	sprite.pixel_size = pixel_size
	sprite.position.y = sprite_center_y
	sprite.modulate *= tint
	_sprite_y = sprite_center_y
	interactable.interacted.connect(_on_interacted)
	if role == Role.TWIN: # small and quick: no body, they'd shove the player around
		collision_layer = 0
		collision_mask = 0


func _process(delta: float) -> void:
	_t += delta
	if _hands == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_hands = player.get_node_or_null("Hands") if player else null
	if _can_give_cupcake():
		interactable.prompt = "Give Cupcake"
	elif role == Role.LUCIEN:
		interactable.prompt = _band.lucien_action()
	else:
		interactable.prompt = "Talk"
	match role:
		Role.LUCIEN:
			var holding: bool = _band.long_note_now()
			var phase: float = _band.beat_phase() if _band.show_running else fmod(_t, 1.0)
			sprite.position.y = _sprite_y + (0.0 if holding else sin(phase * PI) * 0.06) # bobbing to the beat
			subject.still = holding
		Role.TITO:
			sprite.position.y = _sprite_y + (0.0 if eating else absf(sin(_t * TAU * 4.0)) * 0.04) # drumming
			subject.still = eating
		Role.NOEL:
			subject.still = position.is_equal_approx(_noel_goal()) # hidden or not: Lucien's body blocks the photo ray
			position = position.move_toward(_noel_goal(), 1.6 * delta)
			sprite.flip_h = seated
		Role.TWIN:
			subject.still = sitting and position.is_equal_approx(_band.twin_goal(self))
			sprite.texture = sitting_texture if sitting and sitting_texture else texture
			position = position.move_toward(_band.twin_goal(self), (2.5 if sitting else 3.0) * delta)


## Where Noël wants to be: on the stool, or (player far away) tucked behind Lucien.
func _noel_goal() -> Vector3:
	if seated:
		return _band.stool_seat()
	return _band.noel_hiding_spot(position)


func _can_give_cupcake() -> bool:
	return role == Role.TWIN and not sitting and _hands != null and _hands.has_item(&"cupcake")


func _on_interacted(_by: Node) -> void:
	if _can_give_cupcake():
		_hands.take()
		_band.twins_sit()
		await _band.say("twins_cupcake")
		return
	if role == Role.LUCIEN and await _band.lucien_talked():
		return
	var k := key
	if role == Role.TITO and eating:
		k = "tito_eating"
	elif role == Role.NOEL and seated:
		k = "noel_seated"
	elif _band.has_met(key):
		k = key + "_again"
	_band.meet(key)
	await _band.say(k)
	await _band.after_meeting()
