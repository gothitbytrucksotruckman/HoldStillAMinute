class_name PlaceSpot
extends Node3D
## A marked spot where a carried item can be put down (PRD section 4, "Staging": place bait). While the
## player holds an accepted item and the spot is empty, looking at it shows "F  Place <item>"; F moves the
## item's PickupItem here, where it can be picked up again. Lures (T-324) listen to `placed`.

const GROUP := &"place_spots"

signal placed(item_id: StringName)
signal removed(item_id: StringName)

@export var accepts: Array[StringName] = [] # item ids allowed here; empty = any item

var item: Node3D = null # the PickupItem lying here, or null
var _hands: Node

@onready var interactable: Interactable = $Interactable
@onready var _shape: CollisionShape3D = $Interactable/CollisionShape3D


func _ready() -> void:
	add_to_group(GROUP)
	interactable.interacted.connect(_on_interacted)
	_shape.disabled = true


func has_item(id: StringName = &"") -> bool:
	return item != null and (id == &"" or item.item_id == id)


func _process(_delta: float) -> void:
	if item and item.get_parent() != self: # picked up again
		var id: StringName = item.item_id
		item = null
		removed.emit(id)
	if _hands == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_hands = player.get_node_or_null("Hands") if player else null
	var can := _can_place()
	if can:
		interactable.prompt = "Place %s" % _hands.display_name
	# Only there to be looked at while it can take the item, so it never hides the item lying on it.
	if _shape.disabled == can:
		_shape.set_deferred(&"disabled", not can)


func _can_place() -> bool:
	return item == null and _hands != null and _hands.has_item() and _hands.item_node != null \
		and (accepts.is_empty() or _hands.item_id in accepts)


func _on_interacted(_by: Node) -> void:
	if not _can_place():
		return
	var got: Dictionary = _hands.take(true)
	item = got.node
	add_child(item)
	item.transform = Transform3D.IDENTITY
	placed.emit(got.item_id)
