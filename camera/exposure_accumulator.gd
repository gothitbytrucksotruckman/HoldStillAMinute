extends SubViewport
## Long-exposure buffer: a 2D viewport that never clears and draws each new photo frame on top
## with weight 1/n (shaders/accumulate.gdshader), giving A_n = A_{n-1}*(n-1)/n + F_n/n (PRD section 7).
## use_hdr_2d gives an RGBA16 buffer, so tiny 1/n contributions are not lost to 8-bit rounding.

@export var source: SubViewport

var frame_count := 0
var open_time := 0.0
var is_open := false

@onready var _frame: TextureRect = $Frame


func _ready() -> void:
	size = source.size
	_frame.texture = source.get_texture()
	render_target_update_mode = SubViewport.UPDATE_DISABLED


## Starts a new plate. resume() instead keeps adding to the same one (double exposure, T-355).
func open_shutter() -> void:
	frame_count = 0
	open_time = 0.0
	resume()


func resume() -> void:
	is_open = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS


func close_shutter() -> void:
	is_open = false
	render_target_update_mode = SubViewport.UPDATE_DISABLED


func _process(delta: float) -> void:
	if not is_open:
		return
	frame_count += 1
	open_time += delta
	# first frame (weight 1) fully replaces the old plate
	(_frame.material as ShaderMaterial).set_shader_parameter("weight", 1.0 / frame_count)
