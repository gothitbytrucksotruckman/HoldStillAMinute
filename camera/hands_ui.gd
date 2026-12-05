extends Control
## Gaston's hands holding the box, bottom-right corner, while the camera is lowered.
## Slides down out of view as the box is raised (then the view is from inside the box).

@export var texture: Texture2D
@export var region := Rect2(142.0559716, 563.7221127, 753.7970043, 705.2778873) # the drawn part of the canvas (imported at half size); the rest is transparent
@export var height_share := 0.45 # drawn part's height as a share of the screen height

var hide_t := 0.0: # 0 = shown, 1 = slid fully below the screen
	set(v):
		hide_t = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS # big drawing shown small: keep lines smooth


func _draw() -> void:
	if texture == null or hide_t >= 1.0:
		return
	var s := size
	var h := s.y * height_share
	var w := h * region.size.x / region.size.y
	var rect := Rect2(s.x - w, s.y - h + hide_t * h * 1.05, w, h)
	draw_texture_rect_region(texture, rect, region)
