extends Node2D

const LIFETIME: = 0.23
var heading: = Vector2.RIGHT
var reach: = 65.0
var half_angle: = 0.95
var thrust: = false
var age: = 0.0

func _ready() -> void :
	rotation = heading.angle()
	z_index = 2

func _process(dt: float) -> void :
	age += dt
	if age >= LIFETIME:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void :
	var progress: = clampf(age / LIFETIME, 0.0, 1.0)
	var opacity: = 1.0 - progress
	var colour: = Color(1.0, 0.83, 0.53, opacity)
	if thrust:
		var tip: = Vector2(reach * lerpf(0.55, 1.0, minf(progress * 3.5, 1.0)), 0.0)
		draw_colored_polygon(PackedVector2Array([Vector2(12, 0), tip * 0.81 + Vector2(0, -6), tip, tip * 0.81 + Vector2(0, 6)]), 
			Color(1.0, 0.7, 0.34, opacity * 0.58))
		draw_line(Vector2(13, 0), tip, colour, 2.0, true)
		return
	var leading: = lerpf( - half_angle, half_angle, minf(progress * 2.5, 1.0))
	var trailing: = maxf( - half_angle, leading - 1.23)
	var band: = PackedVector2Array()
	for i in range(17):
		band.append(Vector2.RIGHT.rotated(lerpf(trailing, leading, i / 16.0)) * reach)
	for i in range(16, -1, -1):
		var thickness: = 3.0 + 10.0 * i / 16.0
		band.append(Vector2.RIGHT.rotated(lerpf(trailing, leading, i / 16.0)) * (reach - thickness))
	if leading > trailing:
		draw_colored_polygon(band, Color(1.0, 0.69, 0.34, opacity * 0.64))
		draw_arc(Vector2.ZERO, reach, trailing, leading, 24, colour, 2.0, true)
