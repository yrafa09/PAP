extends Node2D

var damage: = 0
var blocked: = false
var interrupted: = false
var still: = false
var footstep: = false
var age: = 0.0

func _ready() -> void :
	z_index = 0 if footstep else 3

func _process(dt: float) -> void :
	age += dt
	if age >= 0.55:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void :
	var opacity: = 1.0 - clampf(age / 0.55, 0.0, 1.0)
	var tint: = Color(0.65, 0.85, 0.94, opacity) if blocked else Color(1.0, 0.88, 0.63, opacity)
	if footstep:
		for i in range(3):
			var offset: = Vector2.RIGHT.rotated(i * TAU / 3.0) * (2.0 + age * 18.0)
			draw_circle(offset, 1.25, Color(0.77, 0.83, 0.72, opacity * 0.4))
		return
	for i in range(0 if still else 6):
		var direction: = Vector2.RIGHT.rotated(i * TAU / 6.0)
		var travel: = age * 55.0
		draw_line(direction * (4.0 + travel), direction * (11.0 + travel), tint, 1.6, true)
	if damage <= 0:
		return
	var text: = "Defendido · −%d" % damage if blocked else "Interrompido · −%d" % damage if interrupted else "−%d" % damage
	var width: = ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var at: = Vector2( - width * 0.5, -17 if still else -17 - age * 34.0)
	draw_string_outline(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 3, Color(0.06, 0.08, 0.09, opacity))
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tint)
