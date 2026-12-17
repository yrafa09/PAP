extends CharacterBody2D

var jacket: = Color("#be8d57")
var skin: = Color("#c9a58c")
var face: = Vector2.RIGHT
var phase: = 0.0
var swing: = 0.0
var moving: = false
var infected: = false
var hp: = 2
var drive: = Vector2.ZERO
var impact_velocity: = Vector2.ZERO

func _ready() -> void :
	collision_layer = 2
	collision_mask = 1 | 2
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	var collision: = CollisionShape2D.new()
	var circle: = CircleShape2D.new()
	circle.radius = 10.0
	collision.shape = circle
	add_child(collision)

func step(direction: Vector2, speed: float, delta: float) -> void :
	if direction.length_squared() > 0.01:
		face = direction.normalized()
	var acceleration: = 900.0 if infected else 1850.0
	if direction.is_zero_approx() or drive.dot(direction) < 0:
		acceleration = 1200.0 if infected else 2500.0
	drive = drive.move_toward(direction.limit_length() * speed, acceleration * delta)
	velocity = drive + impact_velocity
	move_and_slide()
	for index in get_slide_collision_count():
		var normal: = get_slide_collision(index).get_normal()
		if drive.dot(normal) < 0.0:
			drive = drive.slide(normal)
		if impact_velocity.dot(normal) < 0.0:
			impact_velocity = impact_velocity.slide(normal)
	impact_velocity = impact_velocity.move_toward(Vector2.ZERO, 1050.0 * delta)
	var actual_speed: = get_position_delta().length() / delta
	moving = actual_speed > 3.0
	phase += actual_speed * delta * 0.1
	swing = maxf(0, swing - delta)
	queue_redraw()

func _draw() -> void :
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 18, Color(0.05, 0.08, 0.08, 0.68))
	draw_set_transform(Vector2.ZERO)
	var stride: = roundf(sin(phase) * 5) if moving else 0.0
	var lift: = - roundf(absf(stride) * 0.35)
	draw_rect(Rect2(-10, -12 + stride, 8, 15 - stride), Color("#252f33"))
	draw_rect(Rect2(2, -12 - stride, 8, 15 + stride), Color("#303b3c"))
	draw_rect(Rect2(-11, -1 + stride, 9, 5), Color("#151e22"))
	draw_rect(Rect2(2, -1 - stride, 9, 5), Color("#151e22"))
	draw_rect(Rect2(-13, -35 + lift, 26, 24), Color("#202a29"))
	draw_rect(Rect2(-10, -33 + lift, 20, 20), jacket)
	draw_rect(Rect2(-8, -31 + lift, 6, 16), jacket.lightened(0.14))
	for side in [-1, 1]:
		var arm: = Vector2(side * 12, -31 + lift)
		var hand: = arm + Vector2(side, 19 + stride * side)
		if infected:
			hand = arm + face * 14 + Vector2(0, 8)
		draw_line(arm, hand, jacket.darkened(0.25), 6)
		draw_rect(Rect2(hand - Vector2(2, 2), Vector2(5, 5)), skin)
	draw_rect(Rect2(-9, -50 + lift, 18, 17), Color("#222a2b"))
	draw_rect(Rect2(-7, -46 + lift, 14, 12), skin)
	draw_rect(Rect2(-8, -48 + lift, 16, 5), Color("#393a32"))
	if face.y < -0.5:
		draw_rect(Rect2(-7, -45 + lift, 14, 10), Color("#4a4337"))
	else:
		draw_rect(Rect2(face.x * 5 - 3, -42 + lift, 6, 2), Color("#312c2a"))
	if swing > 0:
		var angle: = face.angle()
		draw_arc(Vector2(0, -15), 42, angle - 0.75, angle + 0.75, 12, Color("#ded5ad"), 3, true)
