extends Node2D

const BOUNDS: = Rect2(52, 75, 2096, 1100)
const WALLS: = [
	Rect2(1200, 278, 420, 32), Rect2(1200, 310, 30, 205), 
	Rect2(1590, 310, 30, 205), Rect2(1230, 482, 150, 33), 
	Rect2(1450, 482, 140, 33), Rect2(500, 585, 112, 52), 
	Rect2(112, 532, 111, 55), Rect2(1870, 1025, 278, 150)
]

func _ready() -> void :
	for wall in WALLS:
		var body: = StaticBody2D.new()
		body.position = wall.get_center()
		var collision: = CollisionShape2D.new()
		var shape: = RectangleShape2D.new()
		shape.size = wall.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		if wall.position.y < 515:
			var shadow: = LightOccluder2D.new()
			var outline: = OccluderPolygon2D.new()
			var h: Vector2 = wall.size / 2.0
			outline.polygon = PackedVector2Array([ - h, Vector2(h.x, - h.y), h, Vector2( - h.x, h.y)])
			shadow.occluder = outline
			body.add_child(shadow)

func _draw() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = 612
	draw_rect(Rect2(0, 0, 2200, 1250), Color("#283d38"))
	for index in range(430):
		var p: = Vector2(rng.randi_range(0, 2199), rng.randi_range(0, 1249))
		var color: = Color("#30473e") if index % 2 == 0 else Color("#253934")
		draw_set_transform(p, 0.0, Vector2(1, 0.42))
		draw_circle(Vector2.ZERO, rng.randi_range(12, 66), color)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 501, 2200, 210), Color("#635e4b"))
	draw_rect(Rect2(0, 524, 2200, 166), Color("#444d4c"))
	for y in [535, 676]:
		draw_rect(Rect2(0, y, 2200, 2), Color("#7b8174"))
	for x in range(10, 2200, 104):
		draw_rect(Rect2(x, 603, 56, 3), Color("#a09164"))
	draw_rect(Rect2(1140, 250, 545, 275), Color("#5b6055"))
	draw_rect(Rect2(1230, 310, 360, 172), Color("#6d6b60"))
	for x in range(1230, 1590, 24):
		draw_line(Vector2(x, 310), Vector2(x, 482), Color("#575c53"))
	for y in range(310, 482, 24):
		draw_line(Vector2(1230, y), Vector2(1590, y), Color("#575c53"))
	for index in range(4100):
		var p: = Vector2(rng.randi_range(0, 2199), rng.randi_range(0, 1249))
		if p.y > 500 and p.y < 713:
			draw_line(p, p + Vector2(rng.randi_range(1, 6), 0), Color("#505552"))
		elif not Rect2(1140, 250, 545, 275).has_point(p):
			draw_line(p, p + Vector2(2, - rng.randi_range(0, 4)), Color("#52654e"), 1.0)
	for wall in WALLS.slice(0, 5):
		draw_rect(Rect2(wall.position + Vector2(6, 9), wall.size), Color("#303e39"))
		draw_rect(wall, Color("#898476"))
		draw_rect(Rect2(wall.position + Vector2(0, 6), wall.size - Vector2(0, 6)), Color("#555751"))
		for x in range(8, int(wall.size.x), 24):
			draw_line(wall.position + Vector2(x, 11), wall.position + Vector2(x, wall.size.y), Color("#6d6b61"))
	for index in range(42):
		var x: = rng.randi_range(17, 2170)
		var y: = rng.randi_range(539, 672)
		var a: = Vector2(x, y)
		var b: = a + Vector2(rng.randi_range(6, 30), rng.randi_range(-8, 8))
		draw_line(a, b, Color("#333d3c"))
		draw_line(b, b + Vector2(rng.randi_range(2, 15), rng.randi_range(-6, 8)), Color("#373f3f"))
	for y in [559, 570]:
		draw_polyline(PackedVector2Array([Vector2(205, y), Vector2(226, y + 4), Vector2(247, y + 14), Vector2(262, y + 29)]), Color("#303938"), 2)
	for index in range(38):
		var x: = rng.randi_range(78, 240)
		var y: = rng.randi_range(530, 608)
		draw_rect(Rect2(x, y, 2, 2), Color("#808d82") if index % 3 == 0 else Color("#595c53"))
	for x in range(55, 400, 46):
		draw_rect(Rect2(x, 511, 5, 17), Color("#334141"))
	draw_line(Vector2(51, 516), Vector2(376, 516), Color("#909489"), 4)
	draw_line(Vector2(51, 514), Vector2(376, 514), Color("#b0ac94"))
	vehicle(Vector2(112, 532), Color("#9a6b4f"))
	vehicle(Vector2(500, 585), Color("#586c69"))
	for index in range(14):
		pine(Vector2(95 + index * 141, 150 + rng.randi_range(-43, 60)), rng.randf_range(0.72, 1.35))
		pine(Vector2(110 + index * 135, 940 + rng.randi_range(-58, 62)), rng.randf_range(0.75, 1.2))
	for index in range(8):
		pine(Vector2(110 + index * 125, 387 + rng.randi_range(-48, 35)), rng.randf_range(0.7, 1.1))
	draw_rect(Rect2(1850, 1025, 350, 225), Color("#26444f"))
	for index in range(160):
		var p: = Vector2(rng.randi_range(1850, 2180), rng.randi_range(1028, 1248))
		draw_line(p, p + Vector2(rng.randi_range(4, 20), 0), Color("#345b64"))
	draw_rect(Rect2(1770, 959, 325, 65), Color("#84715a"))
	for x in range(1775, 2095, 11):
		draw_line(Vector2(x, 961), Vector2(x, 1022), Color("#514938"), 2)
	draw_rect(Rect2(1840, 1050, 32, 96), Color("#a4916c"))
	draw_string(ThemeDB.fallback_font, Vector2(1198, 252), "POSTO FLORESTAL  /  07", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#c6b998"))

	draw_rect(Rect2(1396, 327, 89, 27), Color("#343e3c"))
	draw_rect(Rect2(1399, 329, 83, 18), Color("#96816a"))
	draw_rect(Rect2(1443, 332, 19, 8), Color("#344749"))
	draw_rect(Rect2(1455, 332, 5, 2), Color("#b5ba76"))
	draw_rect(Rect2(1470, 376, 52, 19), Color("#8f816f"))
	draw_rect(Rect2(1475, 377, 33, 12), Color("#303b3b"))
	draw_line(Vector2(1497, 378), Vector2(1509, 357), Color("#b6ac91"), 2)
	draw_rect(Rect2(1030, 386, 62, 27), Color("#394541"))
	draw_rect(Rect2(1032, 386, 58, 21), Color("#897c54"))
	draw_line(Vector2(1032, 387), Vector2(1090, 387), Color("#b3a275"), 2)
	for x in range(1190, 1640, 39):
		draw_line(Vector2(x, 543), Vector2(x + 14, 530), Color("#9c926f"), 3)
	for x in range(1810, 2090, 92):
		draw_rect(Rect2(x, 950, 9, 28), Color("#443f34"))
		draw_rect(Rect2(x - 1, 948, 11, 6), Color("#aa9370"))
		draw_line(Vector2(x - 1, 963), Vector2(x + 91, 963), Color("#a18f6c"), 2)
	draw_rect(Rect2(427, 536, 6, 46), Color("#342e29"))
	draw_rect(Rect2(413, 527, 68, 25), Color("#29393a"))
	draw_rect(Rect2(416, 529, 63, 20), Color("#737d64"))
	draw_string(ThemeDB.fallback_font, Vector2(422, 544), "POSTO  →", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#edddb1"))
	draw_rect(Rect2(1725, 894, 5, 32), Color("#433f33"))
	draw_rect(Rect2(1720, 891, 69, 22), Color("#92846a"))
	draw_string(ThemeDB.fallback_font, Vector2(1725, 907), "CAIS  ↘", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#251f19"))

func pine(p: Vector2, size: float) -> void :
	draw_set_transform(p, 0, Vector2.ONE * size)
	draw_colored_polygon(PackedVector2Array([Vector2(-34, 0), Vector2(44, -5), Vector2(75, 13), Vector2(-15, 19)]), Color("#233731"))
	draw_rect(Rect2(-5, -38, 10, 42), Color("#695a45"))
	for i in range(4):
		var y: = -18 - i * 18
		var w: = 45 - i * 8
		draw_colored_polygon(PackedVector2Array([Vector2( - w, y), Vector2(1, y - 66), Vector2(w, y), Vector2(5, y + 10)]), Color("#243f35"))
		draw_colored_polygon(PackedVector2Array([Vector2( - w + 4, y - 3), Vector2(0, y - 62), Vector2(10, y + 2)]), Color("#496451"))
		draw_line(Vector2( - w / 2, y - 11), Vector2(-6, y - 25), Color("#61725a"), 2)
	draw_set_transform(Vector2.ZERO)

func vehicle(p: Vector2, paint: Color) -> void :
	draw_set_transform(p)
	draw_rect(Rect2(4, 9, 114, 52), Color("#303b39"))
	for x in [13, 81]:
		draw_rect(Rect2(x, 43, 22, 13), Color("#1b2325"))
	draw_rect(Rect2(2, 6, 108, 44), paint.darkened(0.3))
	draw_rect(Rect2(4, 1, 104, 38), paint)
	draw_rect(Rect2(25, 4, 51, 32), Color("#2e4249"))
	draw_rect(Rect2(34, 7, 32, 26), paint.lightened(0.13))
	draw_line(Vector2(73, 7), Vector2(73, 33), Color("#84958b"), 2)
	draw_rect(Rect2(102, 7, 6, 7), Color("#caba83"))
	draw_rect(Rect2(102, 27, 6, 7), Color("#caba83"))
	draw_rect(Rect2(4, 29, 5, 6), Color("#753c3a"))
	draw_set_transform(Vector2.ZERO)
