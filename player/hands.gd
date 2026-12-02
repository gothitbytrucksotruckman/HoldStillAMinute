extends Node
## What Gaston is carrying: one staging item at a time (PRD section 4, "Staging": place bait, give items).
## Shows a small "Holding: Flower" card bottom-left (hidden while the box is raised).
## Items are given to clients with F (characters/client.gd) or put down on a PlaceSpot (game/place_spot.gd).

signal changed(item_id: StringName)

const INK := Color("#2F2F2F")
const PAPER := Color(0.95, 0.9, 0.81)

var item_id: StringName = &""
var display_name := ""
var icon: Texture2D
## The picked-up PickupItem, out of the tree while carried, so a PlaceSpot can put it back in the world.
var item_node: Node3D

var _hud: Control
var _photo_camera: Node


func _ready() -> void:
	_photo_camera = get_parent().get_node_or_null("PhotoCamera")
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_draw_card)
	layer.add_child(_hud)


func has_item(id: StringName = &"") -> bool:
	return item_id != &"" and (id == &"" or id == item_id)


func hold(id: StringName, name: String, tex: Texture2D = null, node: Node3D = null) -> void:
	item_id = id
	display_name = name
	icon = tex
	item_node = node
	_hud.queue_redraw()
	changed.emit(item_id)


## Hands the item over and empties the hands. {} if empty. keep_node: the caller gets the world node in
## "node" and owns it (placing); otherwise it's freed (given to a client, used up).
func take(keep_node := false) -> Dictionary:
	if not has_item():
		return {}
	var out := {"item_id": item_id, "display_name": display_name, "icon": icon}
	if keep_node:
		out.node = item_node
	elif item_node:
		item_node.free()
	item_node = null
	hold(&"", "")
	return out


func _exit_tree() -> void:
	if item_node and not item_node.is_inside_tree(): # carried out of the area: not in any scene to free it
		item_node.free()
		item_node = null


func _process(_delta: float) -> void:
	var show_it: bool = has_item() and not (_photo_camera and _photo_camera.raised)
	if _hud.visible != show_it:
		_hud.visible = show_it


func _draw_card() -> void:
	if not has_item():
		return
	var s := _hud.size
	var k := s.y / 1080.0
	var font := _hud.get_theme_default_font()
	var m := 32.0 * k
	var fs_small := int(17.0 * k)
	var fs := int(24.0 * k)
	var icon_w := 56.0 * k if icon else 0.0
	var name_w := font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var w := 20.0 * k + icon_w + (12.0 * k if icon else 0.0) + maxf(name_w, 80.0 * k) + 20.0 * k
	var h := 76.0 * k
	var card := Rect2(m, s.y - m - h, w, h)
	_hud.draw_rect(card, PAPER)
	_hud.draw_rect(card, INK, false, 3.0 * k)
	var x := card.position.x + 20.0 * k
	if icon:
		_hud.draw_texture_rect(icon, Rect2(x, card.position.y + 10.0 * k, icon_w, icon_w), false)
		x += icon_w + 12.0 * k
	_hud.draw_string(font, Vector2(x, card.position.y + 28.0 * k), "Holding", HORIZONTAL_ALIGNMENT_LEFT, -1, fs_small, Color(INK, 0.6))
	_hud.draw_string(font, Vector2(x, card.position.y + 58.0 * k), display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
