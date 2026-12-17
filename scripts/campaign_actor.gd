extends CharacterBody2D

const Tuning = preload("res://scripts/physics_tuning.gd")
const Prop = preload("res://scripts/physics_prop.gd")
const RADIUS: = 10.0
const ALLY_SHEET: = preload("res://assets/bruma/aliados-realistas.png")
var tuning: Tuning
var controlled: = false
var drive: = Vector2.ZERO
var impact_velocity: = Vector2.ZERO
var stroll_origin := Vector2.INF
var stroll_destination := Vector2.INF
var stroll_to_destination := true
var stroll_wait := 0.0
var impact_direction := Vector2.ZERO
var attack_release := 0.0
var attack_is_thrust := false
var motion_mass: = 1.0
var path: = PackedVector2Array()
var path_index: = 0
var path_timer: = 0.0
var gesture_left: = 0.0
var stride_scale: = 1.0
var shoulder_sway: = 1.0
var gait: = 0.0
var gait_phase: = 0.0
var foot_planted: = false
var body_lean: = Vector2.ZERO

static var atlas: Dictionary = {}
static var stride_shader: Shader
var stride_material: ShaderMaterial
const DIRS: = ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"]
var id: String
var encounter_id: = ""
var encounter_strikes: = 0
var counter_until: = 0.0
var sweep_preparation: = false
var title: String
var role: String
var hp: int
var max_hp: int
var face: = Vector2.DOWN
var phase: = 0.0
var cooldown: = 0.0
var guard_direction: = Vector2.ZERO
var dodge_effect: = 0.0
var dodge_vector: = Vector2.ZERO
var patrol_home: = Vector2.ZERO
var patrol_offset: = Vector2(70, 0)
var phase_announced: = false
var patrol_side: = -1
var patrol_pause: = 0.0
var windup_duration: = 0.0
var windup: = 0.0
var recovery: = 0.0
var last_contact: = Vector2.ZERO
var investigate_until: = 0.0
var path_destination: = Vector2.INF
var awareness: = 0.0
var awareness_visible: = false
var hit_flash: = 0.0
var target: = Vector2.ZERO
var image: Sprite2D
var frames: Array
var player_legs: Array[Sprite2D] = []
var player_pose_parts: Array = []
var player_step_blend: = 0.0
const TROUSER_LINE: = 37

func _ready() -> void :
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	motion_mode = MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	motion_mass = tuning.player_mass if controlled else tuning.boss_mass if boss() else tuning.heavy_mass if role == "Armoured" else 1.0
	var collider: = CollisionShape2D.new()
	var disc: = CircleShape2D.new()
	disc.radius = RADIUS
	collider.shape = disc
	add_child(collider)
	image = Sprite2D.new()
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(image)
	var ally_column: = -1
	if title == "Inês Carvalho":
		ally_column = 0
	elif friendly() and (title.begins_with("Leonor") or title.begins_with("Rosa")):
		ally_column = 3
	if ally_column >= 0:
		image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	match role:
		"Armoured", "BossShield":
			stride_scale = 1.2
			shoulder_sway = 1.32
		"Stalker", "Rusher":
			stride_scale = 0.81
			shoulder_sway = 0.65
		"Routine":
			stride_scale = 0.76
			shoulder_sway = 1.24
	if title == "Tomé Ferreira":
		stride_scale = 1.12
		shoulder_sway = 1.15
	elif title == "Inês Carvalho":
		stride_scale = 0.92
		shoulder_sway = 0.76
	var atlas_key: = "bruma_ally_%d" % ally_column if ally_column >= 0 else id
	if not atlas.has(atlas_key):
		var loaded: = []
		var sheet: Image
		if ally_column >= 0:
			sheet = ALLY_SHEET.get_image()
		for i in range(DIRS.size()):
			var texture: Texture2D
			if ally_column >= 0:
				texture = ally_frame(sheet, ally_column, i)
			else:
				var file: = "res://assets/Cast/%s/%s.png" % [id, DIRS[i]]
				if not ResourceLoader.exists(file) and id == "O_Infectado_Lamacento" and DIRS[i] == "north":
					file = "res://assets/Cast/%s/north-east.png" % id
				texture = load(file)
				if id == "O_sobrevivente":
					texture = normalize_frame(texture.get_image(), 56, Image.INTERPOLATE_NEAREST)
			var bounds: = texture.get_image().get_used_rect()
			var lower: = float(bounds.position.y) + float(bounds.size.y) * 0.61
			var leg_band: = Vector3(float(bounds.get_center().x) / texture.get_width(), lower / texture.get_height(), float(bounds.end.y) / texture.get_height())
			loaded.append([texture, Vector2(0, texture.get_height() * 0.5 - bounds.end.y), leg_band])
		atlas[atlas_key] = loaded
	frames = atlas[atlas_key]
	if controlled and id == "O_sobrevivente":
		setup_player_legs()
	setup_stride()
	pose(0.0, false)

func ally_frame(sheet: Image, column: int, index: int) -> ImageTexture:
	var cell: = Vector2i(sheet.get_width() / 4, sheet.get_height() / 2)
	var row: = int(index in [0, 5, 6, 7])
	var frame: = sheet.get_region(Rect2i(Vector2i(column, row) * cell, cell))
	if index in [0, 1, 7]:
		frame.flip_x()
	return normalize_frame(frame, 46, Image.INTERPOLATE_LANCZOS)

func normalize_frame(frame: Image, height: int, interpolation: Image.Interpolation) -> ImageTexture:
	var bounds: = frame.get_used_rect()
	if bounds.has_area():
		frame = frame.get_region(bounds)
	var width: = maxi(1, roundi(float(frame.get_width()) * height / frame.get_height()))
	frame.resize(width, height, interpolation)
	frame.convert(Image.FORMAT_RGBA8)
	var canvas_width: = maxi(width, height)
	var canvas: = Image.create_empty(canvas_width, height + 6, false, Image.FORMAT_RGBA8)
	canvas.blit_rect(frame, Rect2i(Vector2i.ZERO, frame.get_size()), Vector2i((canvas_width - width) / 2, 3))
	return ImageTexture.create_from_image(canvas)

func setup_player_legs() -> void :
	for frame in frames:
		var texture: Texture2D = frame[0]
		var art: = texture.get_image()
		var pivot: = Vector2(0.0, TROUSER_LINE - art.get_height() * 0.5) + Vector2(frame[1])
		var body: = art.get_region(Rect2i(0, 0, art.get_width(), TROUSER_LINE + 2))
		var split: = art.get_width() / 2
		var legs: Array[ImageTexture] = []
		var profile: = player_pose_parts.size() in [0, 4]
		for side in range(2):
			var leg: = art.get_region(Rect2i(0, TROUSER_LINE, art.get_width(), art.get_height() - TROUSER_LINE))
			if not profile:

				for y in range(leg.get_height()):
					var overlap: = maxi(0, 2 - y)
					var left: = split + overlap if side == 0 else 0
					var right: = leg.get_width() if side == 0 else split - overlap
					for x in range(left, right):
						leg.set_pixel(x, y, Color.TRANSPARENT)
			legs.append(ImageTexture.create_from_image(leg))
		player_pose_parts.append([ImageTexture.create_from_image(body), legs, pivot, profile])
	for side in range(2):
		var leg: = Sprite2D.new()
		leg.centered = false
		leg.show_behind_parent = true
		leg.hide()
		image.add_child(leg)
		player_legs.append(leg)

func animate_player_legs(index: int, step_strength: float, running: float) -> void :
	var parts: Array = player_pose_parts[index]
	var in_motion: = step_strength > 0.025
	for leg in player_legs:
		leg.visible = in_motion
	if not in_motion:
		return
	var body: Texture2D = parts[0]
	var leg_textures: Array = parts[1]
	var pivot: Vector2 = parts[2]
	var profile: bool = parts[3]
	image.texture = body
	image.offset.y = pivot.y - TROUSER_LINE + body.get_height() * 0.5
	var heading: String = DIRS[index]
	var direction: = Vector2.from_angle(index * PI / 4.0)
	for side in range(2):
		var leg: = player_legs[side]
		var cycle: = gait_phase + float(side) * PI
		var reach: = cos(cycle)
		var lifting: = pow(maxf(0.0, sin(cycle)), 1.5)
		var hip_x: = 0.0 if profile else (-4.2 if side == 0 else 4.2)
		leg.texture = leg_textures[side]
		leg.offset = Vector2( - leg.texture.get_width() * 0.5 - hip_x, 0.0)
		leg.position = pivot + Vector2(hip_x, 0.0)
		leg.position.x += reach * direction.x * lerpf(1.0, 3.1, running) * step_strength
		leg.position.y += (reach * direction.y * lerpf(3.2, 5.0, running) - lifting * lerpf(2.4, 4.2, running)) * step_strength
		leg.rotation = - reach * direction.x * lerpf(0.30, 0.49, running) * step_strength
		leg.scale.y = 1.0 - lifting * lerpf(0.09, 0.18, running) * step_strength
		var far: = side == 0 if heading != "west" else side == 1
		leg.modulate = Color(0.7, 0.74, 0.78) if far else Color.WHITE
		if profile:
			leg.position.x += direction.x * (-1.25 if far else 0.6) * step_strength
		if far and leg.get_index() != 0:
			image.move_child(leg, 0)

func setup_stride() -> void :
	if stride_shader == null:
		stride_shader = Shader.new()
		stride_shader.code = "\r\nshader_type canvas_item;\r\nuniform vec3 legs;\r\nuniform vec3 rim = vec3(0.84,0.84,0.73);\r\nuniform float stride = 0.0;\r\nuniform float heading = 0.0;\r\nuniform float reach = 1.0;\r\nvarying vec4 tint;\r\nvoid vertex() { tint = COLOR; }\r\nvoid fragment() {\r\n\tvec2 sample_at = UV;\r\n\tfloat lower_weight = smoothstep(legs.y, max(legs.z, legs.y + 0.001), UV.y);\r\n\tfloat side = UV.x < legs.x ? -1.0 : 1.0;\r\n\tfloat swing = stride * side;\r\n\tfloat torso = smoothstep(legs.y - 0.34, legs.y - 0.12, UV.y) * (1.0 - lower_weight);\r\n\tsample_at.x += stride * torso * TEXTURE_PIXEL_SIZE.x * 0.55;\r\n\tsample_at.x -= swing * lower_weight * TEXTURE_PIXEL_SIZE.x * mix(2.6, 5.2, heading) * reach;\r\n\tsample_at.y += max(0.0, swing) * lower_weight * TEXTURE_PIXEL_SIZE.y * mix(3.9, 2.1, heading) * reach;\r\n\tvec4 pixel = texture(TEXTURE, sample_at);\r\n\t// Lift the upper silhouette while keeping the feet grounded in shadow.\r\n\tfloat upper = 1.0 - lower_weight;\r\n\tfloat edge = 1.0 - texture(TEXTURE, sample_at - TEXTURE_PIXEL_SIZE * vec2(1.0, 1.0)).a;\r\n\tfloat luminance = dot(pixel.rgb, vec3(0.2126, 0.7152, 0.0722));\r\n\tpixel.rgb = mix(pixel.rgb * vec3(0.72, 0.80, 0.87), pixel.rgb, upper);\r\n\tpixel.rgb += vec3(0.07, 0.081, 0.092) * upper * (1.0 - luminance);\r\n\tpixel.rgb = mix(pixel.rgb, rim, edge * upper * 0.25);\r\n\tCOLOR = pixel * tint;\r\n}\r\n"




























	stride_material = ShaderMaterial.new()
	stride_material.shader = stride_shader
	stride_material.set_shader_parameter("rim", Vector3(0.72, 0.88, 0.94) if controlled else Vector3(1.0, 0.86, 0.62) if friendly() else Vector3(0.83, 0.61, 0.56))
	image.material = stride_material

func friendly() -> bool:
	return role in ["Civilian", "Trader", "Routine"]

func boss() -> bool:
	return role.begins_with("Boss")

func step(direction: Vector2, speed: float, dt: float, grip: float = 1.0) -> void :
	if direction.length_squared() > 0.01:
		face = direction.normalized()
	var desired: = direction.limit_length() * speed
	var previous_drive: = drive
	var acceleration: = tuning.acceleration if controlled else tuning.enemy_acceleration
	if desired.is_zero_approx() or (drive.dot(desired) > 0.0 and drive.length_squared() > desired.length_squared()):
		acceleration = tuning.braking if controlled else tuning.enemy_braking
	elif controlled and drive.dot(desired) < 0.0:
		acceleration = tuning.turning
	drive = drive.move_toward(desired, acceleration * grip * dt)
	if controlled:
		var impulse: = ((drive - previous_drive) / (dt * tuning.acceleration)).limit_length()
		body_lean = body_lean.lerp(impulse, 1.0 - exp( - dt * 14.0))
	var before: = position
	var requested: = drive + impact_velocity
	velocity = requested
	move_and_slide()
	for index in get_slide_collision_count():
		var contact: = get_slide_collision(index)
		var normal: = contact.get_normal()
		if drive.dot(normal) < 0.0:
			drive = drive.slide(normal)
		if impact_velocity.dot(normal) < 0.0:
			impact_velocity = impact_velocity.slide(normal)
		var prop: = contact.get_collider() as Prop
		if controlled and prop != null:
			var approach: = maxf(0.0, - desired.dot(normal))
			prop.apply_impulse( - normal * approach * tuning.prop_push * dt / tuning.walk_speed, 
				(contact.get_position() - prop.global_position).limit_length(prop.size.x * 0.5))
	impact_velocity = impact_velocity.move_toward(Vector2.ZERO, tuning.impact_braking * dt)
	var moved: = before.distance_to(position)
	var actual_speed: = moved / dt
	gait = move_toward(gait, clampf(actual_speed / tuning.walk_speed, 0.0, 1.55), dt * 12.0)
	if moved > 0.0 or foot_planted:
		var before_plant: = floori(gait_phase / PI)
		var running_stride: = smoothstep(0.92, 1.5, gait)
		var stride_length: = lerpf(47.0, 67.0, running_stride)
		if not player_legs.is_empty():
			stride_length = lerpf(40.0, 48.0, running_stride)
		if desired.length_squared() > 0.01 or drive.length_squared() > 0.01:
			gait_phase += moved * PI / (stride_length * stride_scale)
		foot_planted = floori(gait_phase / PI) != before_plant
		gait_phase = fposmod(gait_phase, TAU)
	pose(dt, gait > 0.04)

func receive_impact(heading: Vector2, strength: float) -> void :
	impact_direction = heading
	impact_velocity = (impact_velocity + heading * strength * tuning.knockback / motion_mass).limit_length(440.0)

func pose(dt: float, moving: bool) -> void :
	hit_flash = maxf(0, hit_flash - dt)
	attack_release = maxf(0.0, attack_release - dt)
	phase += dt * (2.8 + gait * 12.2 if moving else 2.8)
	var index: = posmod(roundi(face.angle() / (PI / 4.0)), 8)
	var size_factor: = 1.55 if boss() else 1.03 if controlled else 1.15
	var stride: = sin(gait_phase)
	var wave: = stride * lerpf(0.015, 0.055, minf(gait, 1.0)) if moving else sin(phase) * 0.015
	var articulated: = not player_legs.is_empty()
	if articulated:
		var strength: = minf(1.0, gait) if moving and drive.length_squared() > 25.0 else 0.0
		player_step_blend = move_toward(player_step_blend, strength, dt * 13.0)
		wave = sin(phase) * 0.008 * (1.0 - player_step_blend)
	image.texture = frames[index][0]
	image.offset = frames[index][1]
	var running: = clampf((gait - 0.85) * 2.0, 0.0, 1.0)
	image.position = Vector2(face.x * running * 2.3, - absf(wave) * (34.0 + running * 20.0))
	image.position += Vector2(body_lean.x * 2.8, body_lean.y)
	image.scale = Vector2(1 + wave, 1 - wave) * size_factor
	if articulated:
		animate_player_legs(index, player_step_blend, running)
		image.position.y -= absf(sin(gait_phase)) * lerpf(1.0, 2.4, running) * player_step_blend
	image.rotation = - face.x * 0.16 if windup > 0 else face.x * 0.08 if recovery > 0 else wave * shoulder_sway + face.x * running * 0.09
	if articulated and moving and windup <= 0.0 and recovery <= 0.0:
		image.rotation += face.x * running * 0.07 + stride * running * 0.045
	gesture_left = maxf(0.0, gesture_left - dt)
	if gesture_left > 0.0 and not moving:
		var beat: = sin(PI * gesture_left / 1.4)
		if controlled:
			image.rotation += beat * 0.085
			image.position += Vector2(face.x * beat * 2.0, - beat * 1.4)
		elif title == "Inês Carvalho":
			image.position += face * beat * 2.4
			image.rotation += beat * face.x * 0.065
		elif title == "Tomé Ferreira":
			image.rotation -= beat * 0.09
			image.position.y -= beat * 1.7
	if not controlled and windup > 0.0:
		image.position -= face * 3.0
		if sweep_preparation:
			image.position.y += 3.0
			image.scale *= Vector2(1.09, 0.91)
			image.rotation += face.x * 0.24
	elif not controlled and recovery > 0.0:
		image.position += face * minf(recovery * 9.0, 3.0)
	if hit_flash > 0.0:
		var recoil: = clampf(hit_flash / 0.17, 0.0, 1.0)
		image.position += impact_direction * recoil * 4.0
		image.rotation += impact_direction.x * recoil * 0.12
		image.scale *= Vector2(1.0 + recoil * 0.06, 1.0 - recoil * 0.07)
	if controlled:
		if attack_release > 0.0:
			var duration := 0.24 if attack_is_thrust else 0.18
			var follow_through := sin(PI * (1.0 - attack_release / duration) * 0.88)
			image.position += face * follow_through * (7.0 if attack_is_thrust else 4.5)
			image.rotation += face.x * follow_through * (0.10 if attack_is_thrust else 0.24)
			image.scale *= Vector2(1.0 + follow_through * 0.05, 1.0 - follow_through * 0.04)
		elif windup <= 0.0:
			image.rotation += body_lean.x * 0.11
		if windup > 0:
			image.position -= face * 3.2
			image.scale *= Vector2(1.05, 0.95)
		if dodge_effect > 0.0:
			image.rotation += dodge_vector.x * dodge_effect * 0.2
			image.position += dodge_vector * dodge_effect * 5.0
			image.scale *= Vector2(1.0 + dodge_effect * 0.05, 1.0 - dodge_effect * 0.13)
	if stride_material != null:
		stride_material.set_shader_parameter("legs", Vector3(0.5, 0.8, 1.0) if articulated and player_step_blend > 0.025 else frames[index][2])
		stride_material.set_shader_parameter("stride", stride * minf(gait, 1.25) if moving and not articulated else 0.0)
		stride_material.set_shader_parameter("heading", absf(face.x))
		stride_material.set_shader_parameter("reach", 1.0 + running * 0.21)
	image.modulate = Color("#ff8270") if hit_flash > 0 else Color("#ffca9b") if windup > 0 else Color.WHITE
	if controlled: queue_redraw()
	if awareness > 0.0 or awareness_visible or windup_duration > 0.0:
		if windup <= 0: windup_duration = 0.0
		awareness_visible = awareness > 0.0
		queue_redraw()

func _draw() -> void :
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.31))
	var radius: = 16.0 if boss() else 11.0
	draw_circle(Vector2(2.0, 4.0), radius + 5.0, Color(0.03, 0.05, 0.06, 0.21), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius, Color(0.03, 0.05, 0.06, 0.5), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	if controlled and dodge_effect > 0.0:
		var right: = dodge_vector.orthogonal()
		for index in range(3):
			var start: = - dodge_vector * (15.0 + index * 6.0) + right * float(index - 1) * 7.0
			draw_line(start, start - dodge_vector * 12.0, Color(0.68, 0.81, 0.79, 0.4 * dodge_effect), 1.5, true)
	if controlled and not guard_direction.is_zero_approx():
		var angle: = guard_direction.angle()
		draw_arc(Vector2.ZERO, 20, angle - PI / 3, angle + PI / 3, 18, Color("#a8dae0"), 2, true)
	if not controlled and windup > 0 and windup_duration > 0:
		var progress: = clampf(1.0 - windup / windup_duration, 0, 1)
		var center_at: = Vector2(0, -62 if not boss() else -81)
		draw_arc(center_at, 8, 0, TAU, 24, Color("#263234"), 3)
		draw_arc(center_at, 8, - PI / 2, - PI / 2 + maxf(0.01, progress) * TAU, 24, Color("#ffce88"), 3)
	if awareness_visible:
		if windup > 0.0:
			var heading: = face.normalized()
			var normal: = heading.orthogonal()
			var tip: = heading * 29.0
			draw_polyline(PackedVector2Array([tip - heading * 7.0 + normal * 5.0, tip, tip - heading * 7.0 - normal * 5.0]), Color("#ffd299"), 2.0)
		var tint: = Color("#ffd18b") if awareness < 1.0 else Color("#f58e75")
		var at: = Vector2(0, -72.0 if boss() else -57.0)
		var shape: = PackedVector2Array([at + Vector2.UP * 8, at + Vector2.RIGHT * 8, 
			at + Vector2.DOWN * 8, at + Vector2.LEFT * 8])
		draw_colored_polygon(shape, Color("#1c2929"))
		draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2], shape[3], shape[0]]), tint, 1.0)
		draw_line(at + Vector2(0, -4), at + Vector2(0, 1), tint, 2.0)
		if awareness >= 1.0:
			draw_circle(at + Vector2(0, 4), 1.15, tint)
		else:
			draw_line(at + Vector2(-6, 12), at + Vector2(-6 + 12.0 * awareness, 12), tint, 2.0)
