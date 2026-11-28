extends Control
## "Inside the box" overlay. Raising the camera puts the view inside the pinhole box: everything is
## pitch black except a soft-edged circle in the middle of the screen. The circle closes in from beyond
## the screen edges as raise_t goes 0 -> 1. Plate icons sit in the top-right corner on the black.

const INK := Color("#2F2F2F")
const PAPER := Color("#E7E7E7")
const HOLE_DIAMETER := 0.92 # of screen height, when fully raised
const SOFT_EDGE := 0.18 # share of the radius that fades from clear to black

var raise_t := 0.0: # 0 = lowered, 1 = raised
	set(v):
		raise_t = v
		queue_redraw()
var plates := 3:
	set(v):
		plates = v
		queue_redraw()
var max_plates := 3:
	set(v):
		max_plates = v
		queue_redraw()

var exposing := false: # shows the ticking dial
	set(v):
		exposing = v
		queue_redraw()
var open_time := 0.0:
	set(v):
		open_time = v
		queue_redraw()

var empty_flash := 0.0: # 1 -> 0 after trying to expose with no plates left
	set(v):
		empty_flash = v
		queue_redraw()

const TICKS_PER_SECOND := 4 # the dial hand jumps in steps, like a clock ticking
const WARN := Color("#A34A3B") # brick red, art/STYLE.md palette

var _hole: GradientTexture2D


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, 1))
	g.set_offset(0, 1.0 - SOFT_EDGE)
	_hole = GradientTexture2D.new()
	_hole.gradient = g
	_hole.fill = GradientTexture2D.FILL_RADIAL
	_hole.fill_from = Vector2(0.5, 0.5)
	_hole.fill_to = Vector2(1.0, 0.5) # radius = half the square, so the circle touches its sides
	_hole.width = 512
	_hole.height = 512


func _draw() -> void:
	var s := size
	var k := s.y / 1080.0

	# Circle drawn in a centered square so it stays round on any window shape.
	var full := s.length() * 1.2 # lowered: hole bigger than the screen diagonal = no darkening
	var d := lerpf(full, s.y * HOLE_DIAMETER, ease(raise_t, 0.4))
	var sq := Rect2(s / 2.0 - Vector2(d, d) / 2.0, Vector2(d, d))
	var fade := Color(1, 1, 1, clampf(raise_t * 2.0, 0.0, 1.0))
	draw_texture_rect(_hole, sq, false, fade)
	# Pure black everywhere outside the square
	var black := Color(0, 0, 0, fade.a)
	draw_rect(Rect2(0, 0, s.x, sq.position.y), black)
	draw_rect(Rect2(0, sq.end.y, s.x, s.y - sq.end.y), black)
	draw_rect(Rect2(0, sq.position.y, sq.position.x, d), black)
	draw_rect(Rect2(sq.end.x, sq.position.y, s.x - sq.end.x, d), black)

	# Plates left (bright) / used (faded), top right on the black
	var m := 40.0 * k
	var pw := 26.0 * k
	var ph := 34.0 * k
	for i in max_plates:
		var r := Rect2(s.x - m - (max_plates - i) * (pw + 12.0 * k), m, pw, ph)
		var fill := Color(PAPER, fade.a if i < plates else fade.a * 0.25)
		draw_rect(r, fill.lerp(Color(WARN, fade.a), empty_flash))
		draw_rect(r, Color(INK, fade.a), false, 2.0 * k)

	# Ticking dial (bottom right) while the shutter is open: one turn per second, in discrete ticks.
	# It shows that time is passing, not a target: the exposure meter comes with the peek (T-112).
	if exposing:
		var c := Vector2(s.x - m - 30.0 * k, s.y - m - 30.0 * k)
		var rad := 26.0 * k
		draw_arc(c, rad, 0.0, TAU, 32, PAPER, 3.0 * k)
		var ticks := floorf(open_time * TICKS_PER_SECOND)
		var angle := ticks / TICKS_PER_SECOND * TAU - PI / 2.0 # start at 12 o'clock
		draw_line(c, c + Vector2.from_angle(angle) * rad * 0.8, PAPER, 3.0 * k)
		draw_circle(c, 3.0 * k, PAPER)
