extends Node3D
## One person (or pet) in the finale crowd photo (T-366), a child of levels/finale.gd's Guests node.
## Fidgets (characters/fidget.gd on Body, PhotoSubject in auto mode reads it as moving) until calmed by
## the trick that worked on them before (PRD section 3, Finale; ClientJob.finale_trick):
## - wants_item set: give it from the hands (croissant, flower, fish, cupcake, ribbon);
## - gives_item set: talking hands the player that item for another guest (Bastien: Duchess's ribbon);
## - calm_with set: calms when that guest does (Jules with Amélie, Biscuit with Minou, Bastien with Duchess);
## - none of these: talking calms them (Bernard's statue pose, the Mayor's speech, Ondine's pose).
## Lines come from data/dialogue/finale.json: "<key>" (fidgeting), "<key>_calm" (just calmed), "<key>_still".

signal calmed

@export var subject_id: StringName # PhotoSubject id, e.g. &"babette" (T-367's rules)
@export var key := "" # dialogue key
@export var texture: Texture2D
@export var calm_texture: Texture2D # optional pose once calm (Amélie with the flower, twins with cupcakes)
@export var pixel_size := 0.0015774
@export var sprite_center_y := 0.849
@export var tint := Color.WHITE
@export var wants_item: StringName = &""
@export var gives_item: StringName = &""
@export var gives_name := ""
@export var calm_with: NodePath
@export var lap_offset := Vector3.ZERO # with calm_with: move next to that guest once calm (Biscuit on Minou's lap)

var calm := false

var _hands: Node

@onready var body: Node3D = $Body
@onready var sprite: Sprite3D = $Body/Sprite3D
@onready var subject: PhotoSubject = $Body/PhotoSubject
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	sprite.texture = texture
	sprite.pixel_size = pixel_size
	sprite.position.y = sprite_center_y
	sprite.modulate *= tint
	subject.id = subject_id
	subject.position.y = sprite_center_y
	interactable.interacted.connect(_on_interacted)
	if not calm_with.is_empty():
		get_node(calm_with).calmed.connect(_calm)


func _process(_delta: float) -> void:
	if _hands == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_hands = player.get_node_or_null("Hands") if player else null
	interactable.prompt = "Give " + _hands.display_name if _can_give() else "Talk"


func _can_give() -> bool:
	return not calm and wants_item != &"" and _hands != null and _hands.has_item(wants_item)


func _calm() -> void:
	if calm:
		return
	calm = true
	body.calm_down()
	if calm_texture:
		sprite.texture = calm_texture
	if lap_offset != Vector3.ZERO and not calm_with.is_empty():
		global_position = get_node(calm_with).global_position + lap_offset
	calmed.emit()


func _on_interacted(_by: Node) -> void:
	if calm:
		await _say(key + "_still")
	elif _can_give():
		_hands.take()
		_calm()
		await _say(key + "_calm")
	elif gives_item != &"" and _hands != null and not _hands.has_item():
		_hands.hold(gives_item, gives_name)
		await _say(key)
	elif gives_item != &"":
		await _say(key + "_busy") # hands full (or already holding the item)
	elif wants_item == &"" and gives_item == &"" and calm_with.is_empty():
		_calm()
		await _say(key + "_calm")
	else:
		await _say(key)


func _say(k: String) -> void:
	const FILE := "res://data/dialogue/finale.json"
	if DialogueData.has_key(FILE, k):
		await DialogueManager.play(DialogueData.lines(FILE, k))
