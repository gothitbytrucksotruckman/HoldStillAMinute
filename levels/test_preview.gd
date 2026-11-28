extends TextureRect
## Test-only: shows a SubViewport's live image in a screen corner.

@export var viewport: SubViewport


func _ready() -> void:
	texture = viewport.get_texture()
