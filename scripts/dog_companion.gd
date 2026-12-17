extends Node2D

var gait: = 0.0
var jump: = 0.0
var facing: = 1
var walking: = false
var reaction: = ""
var mood_time: = 0.0
var target: Node2D
var route: = PackedVector2Array()
var refresh: = 0.0

func react(action: String) -> void :
	reaction = action
	mood_time = 1.6
	if action == "Saltar": jump = 0.65
	queue_redraw()

func advance(dt: float, player: Node2D, terrain: Node2D) -> void :
	if not is_instance_valid(target) or not target.visible or target.hp <= 0 or target.position.distance_to(player.position) > 320:
		target = null
	var leader: = target if is_instance_valid(target) else player
	var distance: = position.distance_to(leader.position)
	if reaction == "Farejar" and mood_time > 0:
		mood_time = maxf(0, mood_time - dt)
		walking = false
		if mood_time < 0.6: facing = 1 if player.position.x > position.x else -1
		queue_redraw()
		return
	refresh -= dt
	walking = distance > (36 if leader == player else 28)
	if walking:
		if refresh <= 0:
			route = terrain.route(position, leader.position)
			refresh = 0.3
			if route.size() > 1: route.remove_at(0)
		if not route.is_empty():
			var next: = position.move_toward(route[0], dt * clampf(distance * 2.7, 85, 275))
			if absf(next.x - position.x) > 0.1: facing = 1 if next.x > position.x else -1
			position = next
			if position.distance_to(route[0]) < 1: route.remove_at(0)
	gait += dt * (12 if walking else 4)
	jump = maxf(0, jump - dt)
	mood_time = maxf(0, mood_time - dt)
	queue_redraw()

func _draw() -> void :
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 11, Color("#1a20239c"))
	var lift: = sin(PI * jump / 0.65) * 13
	draw_set_transform(Vector2(0, - lift), 0, Vector2(facing, 1))
	var step: = roundf(sin(gait) * 2) if walking else 0.0
	var fur: = Color("#b37e4f")
	var dark: = Color("#50392e")
	draw_line(Vector2(-8, -8), Vector2(-14, -13 + sin(gait) * 2), fur, 3)
	for x in [-7, -4, 4, 7]:
		var toe: = Vector2(x + (step if x in [-7, 4] else - step), 0)
		draw_line(Vector2(x, -7), toe, dark, 3)
		draw_rect(Rect2(toe - Vector2(1, 1), Vector2(4, 2)), Color("#cba781"))
	draw_rect(Rect2(-9, -12, 18, 8), fur)
	draw_rect(Rect2(-5, -12, 10, 4), dark)
	if reaction == "Farejar" and mood_time > 0.6: draw_set_transform(Vector2(0, 2), 0.18 * facing, Vector2(facing, 1))
	draw_rect(Rect2(4, -16, 9, 10), fur)
	draw_rect(Rect2(4, -17, 4, 8), dark)
	draw_rect(Rect2(10, -11, 6, 4), Color("#d5b894"))
	draw_rect(Rect2(14, -12, 3, 3), dark)
	draw_rect(Rect2(10, -14, 2, 2), Color("#171c1b"))
	draw_rect(Rect2(5, -8, 6, 2), Color("#86bab0"))
	if mood_time > 0 and reaction in ["Carinho", "Dar comida"]:
		draw_circle(Vector2(7, -22), 2, Color("#de998e"))
		draw_circle(Vector2(10, -22), 2, Color("#de998e"))
		draw_line(Vector2(7, -21), Vector2(9, -18), Color("#de998e"), 2)
	draw_set_transform(Vector2.ZERO)
