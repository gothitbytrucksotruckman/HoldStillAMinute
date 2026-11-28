extends Sprite3D
## Test-only moving subject: walks back and forth along X, centered on its start position.

@export var half_width := 3.0
@export var speed := 1.2 # m/s

var _start: Vector3
var _t := 0.0


func _ready() -> void:
	_start = position


func _process(delta: float) -> void:
	_t += delta * speed
	var span := half_width * 2.0
	position.x = _start.x + pingpong(_t, span) - half_width
	flip_h = fmod(_t, span * 2.0) > span # face the walking direction
