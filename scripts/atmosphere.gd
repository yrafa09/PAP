extends Control

var storm: = 0.0
var fog: = 0.0
var sheltered: = false
var elapsed: = 0.0
var exposure: = 1.0
var reduced_motion: = false
var wind: = 1.0
var exposure_pressure: = 0.0
var camera_origin: = Vector2.ZERO
var fx: ShaderMaterial
var rain_visible: = false

func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx = ShaderMaterial.new()
	var shader: = Shader.new()
	shader.code = "\r\nshader_type canvas_item;\r\nrender_mode unshaded;\r\nuniform float storm = 0.0;\r\nuniform float fog = 0.0;\r\nuniform float motion = 1.0;\r\nuniform float pressure = 0.0;\r\nuniform vec2 camera_origin = vec2(0.0);\r\nfloat hash_at(vec2 cell) {\r\n\treturn fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);\r\n}\r\nfloat cloud(vec2 p) {\r\n\tvec2 cell = floor(p);\r\n\tvec2 uv = fract(p);\r\n\tuv = uv * uv * (3.0 - 2.0 * uv);\r\n\treturn mix(mix(hash_at(cell), hash_at(cell + vec2(1.0, 0.0)), uv.x),\r\n\t\tmix(hash_at(cell + vec2(0.0, 1.0)), hash_at(cell + vec2(1.0, 1.0)), uv.x), uv.y);\r\n}\r\nvoid fragment() {\r\n\tvec2 p = UV;\r\n\tvec2 delta = (p - 0.5) * vec2(1.08, 0.84);\r\n\tfloat vignette = smoothstep(0.29, 0.68, length(delta));\r\n\tfloat clock = TIME * motion;\r\n\tfloat broad = cloud(p * vec2(4.0, 8.0) + camera_origin / 290.0 + vec2(clock * 0.13, -clock * 0.035));\r\n\tfloat fine = cloud(p * vec2(9.0, 18.0) + camera_origin / 150.0 - vec2(clock * 0.09, 0.0) + 4.0);\r\n\tfloat haze = smoothstep(0.32, 0.84, broad * 0.77 + fine * 0.23) * (storm * 0.05 + fog * 0.50);\r\n\tfloat edge = vignette * (0.37 + pressure * 0.16);\r\n\tfloat alpha = clamp(edge + haze, 0.0, 0.82);\r\n\tvec3 tint = mix(vec3(0.030, 0.058, 0.078), vec3(0.48, 0.59, 0.63), haze / max(alpha, 0.001));\r\n\tCOLOR = vec4(tint, alpha);\r\n}\r\n"
































	fx.shader = shader
	var panel: = ColorRect.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.material = fx

func _process(delta: float) -> void :
	elapsed += delta
	exposure = move_toward(exposure, 0.0 if sheltered else 1.0, delta * 4.0)
	fx.set_shader_parameter("storm", storm * exposure)
	fx.set_shader_parameter("fog", fog * exposure)
	fx.set_shader_parameter("motion", 0.0 if reduced_motion else 1.0)
	fx.set_shader_parameter("pressure", exposure_pressure)
	fx.set_shader_parameter("camera_origin", camera_origin)
	var rain_active: = storm * exposure >= 0.12 and not reduced_motion
	if rain_active or rain_visible:
		queue_redraw()
	rain_visible = rain_active

func _draw() -> void :
	var intensity: = storm * exposure
	if intensity < 0.12 or reduced_motion:
		return
	var extent: = size
	for layer in range(2):
		var streaks: = PackedVector2Array()
		var speed: = 0.65 if layer == 0 else 1.12
		var count: = roundi((57.0 if layer == 0 else 34.0) * intensity)
		for i in range(count):
			var seed: = i + layer * 89
			var x: = fposmod(seed * 163.61 - elapsed * 115.0 * wind * speed, extent.x + 55.0)
			var y: = fposmod(seed * 83.93 + elapsed * (515.0 + (seed % 7) * 16.0) * speed, extent.y + 42.0)
			var length: = (14.0 + seed % 9) * speed
			streaks.append(Vector2(x, y))
			streaks.append(Vector2(x - length * 0.27 * wind, y + length))
		if not streaks.is_empty():
			draw_multiline(streaks, Color(0.71, 0.86, 0.92, intensity * (0.19 if layer == 0 else 0.37)), 1.0, true)
