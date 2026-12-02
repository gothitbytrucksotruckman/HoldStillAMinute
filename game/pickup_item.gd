extends Node3D
## A staging item lying in the world (a flower, a fish, a carrot...). F picks it up into the player's
## Hands if they're empty; the item leaves the world until placed on a PlaceSpot. Add the visible model as a child.

@export var item_id: StringName = &"flower"
@export var display_name := "Flower"
@export var icon: Texture2D # optional picture on the "Holding" card
@export var restock := false # a stall's goods: picking one up leaves another in its place
@export var gone_when_happy: StringName = &"" # client id: once they're satisfied, this item leaves the world (cupcake → twins)

var _hands: Node # set while a player is looking, for the prompt

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	if gone_when_happy != &"":
		if GameState.is_satisfied(gone_when_happy):
			queue_free()
		else:
			GameState.client_satisfied.connect(_on_client_satisfied)


func _on_client_satisfied(id: StringName) -> void:
	if id == gone_when_happy and is_inside_tree(): # one carried in hands is out of the tree: leave it to the hands
		queue_free()


func _process(_delta: float) -> void:
	if _hands == null:
		var player := get_tree().get_first_node_in_group(&"player")
		_hands = player.get_node_or_null("Hands") if player else null
	var full: bool = _hands != null and _hands.has_item()
	if full and restock and _hands.has_item(item_id):
		interactable.prompt = "Put back %s" % display_name
	else:
		interactable.prompt = "Hands full" if full else "Pick up %s" % display_name


func _on_interacted(by: Node) -> void:
	var hands: Node = by.get_node_or_null("Hands")
	if hands == null:
		return
	if restock and hands.has_item(item_id): # a stall takes its goods back, so an unwanted cupcake never traps the hands
		hands.take()
		return
	if hands.has_item():
		return # one item at a time
	if restock: # copy without signal connections: the copy's _ready connects its own
		get_parent().add_child(duplicate(DUPLICATE_GROUPS | DUPLICATE_SCRIPTS | DUPLICATE_USE_INSTANTIATION))
		restock = false # the one in hands (and wherever it's placed) doesn't multiply
	get_parent().remove_child(self) # kept (not freed) so it can be placed again: game/place_spot.gd
	hands.hold(item_id, display_name, icon, self)
