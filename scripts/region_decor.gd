extends Node2D

const HOUSE_YARD: = Rect2(60, 75, 530, 325)
const GARDEN: = Rect2(47, 611, 520, 155)
const Landscape = preload("res://scripts/bruma_landscape.gd")
const FOREST = Landscape.POND_REGIONS
const FACILITY: = [2, 5, 6, 9, 10, 12, 13, 14]
var region: = 0
var detailed_trees: = false

func _draw() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = 49531 + region * 481
	if region == 0:
		neighbourhood(rng)
	elif region in FOREST:
		woodland(rng)
	elif region in FACILITY:
		service_yard(rng)
	else:
		city_street(rng)

func neighbourhood(rng: RandomNumberGenerator) -> void :
	for i in range(300):
		var p: = Vector2(rng.randi_range(39, 1853), rng.randi_range(87, 902))
		if p.y > 365 and p.y < 600:
			continue
		if Rect2(151, 208, 370, 180).has_point(p) or Rect2(818, 190, 514, 200).has_point(p):
			continue
		if i % 9 == 0:
			flowers(p, Color("#f2bf63") if i % 2 == 0 else Color("#e5a4a0"))
		else:
			grass(p, Color("#6b9851") if i % 3 == 0 else Color("#4f803f"))
	for x in range(85, 553, 20):
		var p: = Vector2(x, 181)
		draw_rect(Rect2(p + Vector2(3, 8), Vector2(23, 8)), Color("#577d49"))
		fence_post(p)
	draw_rect(Rect2(78, 184, 476, 4), Color("#b9986a"))
	draw_rect(Rect2(78, 185, 476, 1), Color("#e5cb90"))
	tree(Vector2(105, 324), false)
	tree(Vector2(558, 286), true)
	tree(Vector2(721, 337), false)
	tree(Vector2(1370, 306), true)
	tree(Vector2(1644, 280), false)
	for x in [69, 540, 772, 1409]:
		planter(Vector2(x, 351))
	for x in [634, 1500]:
		draw_rect(Rect2(x, 363, 5, 24), Color("#725742"))
		draw_rect(Rect2(x - 10, 359, 27, 18), Color("#493f35"))
		draw_rect(Rect2(x - 8, 360, 23, 13), Color("#a47155"))
		draw_rect(Rect2(x + 8, 365, 4, 4), Color("#d6bd8b"))
	var beds: = [Rect2(97, 632, 76, 35), Rect2(97, 689, 76, 35), Rect2(306, 650, 37, 47)]
	for i in range(beds.size()):
		crop_bed(beds[i], Color("#efb55c") if i != 1 else Color("#d8908a"))
	for p in [Vector2(65, 753), Vector2(272, 747), Vector2(482, 737), Vector2(616, 657)]:
		tree(p, true)
	draw_rect(Rect2(250, 582, 51, 35), Color("#a19772"))
	for y in range(588, 615, 8):
		draw_line(Vector2(252, y), Vector2(300, y), Color("#c9b986"), 2)
	for x in range(66, 565, 23):
		if x < 248 or x > 303: fence_post(Vector2(x, 608))
	draw_rect(Rect2(65, 613, 185, 4), Color("#bd9f6c"))
	draw_rect(Rect2(304, 613, 258, 4), Color("#bd9f6c"))

func woodland(rng: RandomNumberGenerator) -> void :
	for i in range(235):
		var p: = Vector2(rng.randi_range(46, 1845), rng.randi_range(85, 894))
		if (p.y > 390 and p.y < 575) or Landscape.is_pond_water(p, 4.0):
			continue
		if i % 6 == 0: flowers(p, Color("#cdc672"))
		else: grass(p, Color("#6f9360"))
	for x in range(80, 1870, 127):
		tree(Vector2(x, 181 + rng.randi_range(-22, 14)), x % 2 == 0)
	for x in range(83, 1190, 149):
		tree(Vector2(x, 779 + rng.randi_range(-42, 60)), x % 2 == 1)
	for index in [2, 4, 6, 8, 10]:
		var bank: Vector2 = Landscape.POND_OUTLINE[index]
		var h := rng.randi_range(7, 17)
		draw_line(bank - Vector2(0, 2), bank - Vector2(3, h), Color("#75905e"), 2.0)
		draw_line(bank + Vector2(4, 0), bank + Vector2(7, -h * 0.72), Color("#8d9871"), 2.0)

func service_yard(rng: RandomNumberGenerator) -> void :
	var slate: = Color("#657981") if region in [2, 9, 10, 13] else Color("#9a8062")
	for x in [219, 415, 1071, 1563, 1721]:
		if region == 2 and x > 800 and x < 1520: continue
		crate(Vector2(x, 686), slate)
		crate(Vector2(x + 30, 700), slate.darkened(0.13))
	for i in range(130):
		var p: = Vector2(rng.randi_range(51, 1840), rng.randi_range(587, 886))
		if region == 2 and Rect2(820, 570, 715, 315).has_point(p): continue
		draw_rect(Rect2(p, Vector2(rng.randi_range(3, 12), 2)), slate.darkened(0.3))

func city_street(rng: RandomNumberGenerator) -> void :
	for x in [147, 411, 704, 1368, 1670]:
		planter(Vector2(x, 597))
	for i in range(150):
		var p: = Vector2(rng.randi_range(52, 1830), rng.randi_range(627, 898))
		grass(p, Color("#758863"))

func grass(p: Vector2, tint: Color) -> void :
	var base := p + Vector2(4, 5)
	var shade := tint.lerp(Color("#788364"), 0.55).darkened(0.23)
	draw_line(base, p + Vector2(0, 1), shade, 0.85, true)
	draw_line(base, p + Vector2(4, -2), shade.lightened(0.12), 0.95, true)
	draw_line(base, p + Vector2(8, 0), shade, 0.7, true)

func flowers(p: Vector2, tint: Color) -> void :
	var blossom := p + Vector2(3, 3)
	var stem := p + Vector2(4, 13)
	draw_line(stem, blossom, Color("#62754c"), 1.0, true)
	draw_line(stem.lerp(blossom, 0.4), p + Vector2(8, 7), Color("#6a7b51"), 1.0, true)
	var petal := tint.lerp(Color("#a99b83"), 0.35)
	for direction in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT]:
		draw_circle(blossom + direction * 1.35, 1.55, petal, true, -1.0, true)
	draw_circle(blossom, 0.9, Color("#d9c090"), true, -1.0, true)

func fence_post(p: Vector2) -> void :
	draw_rect(Rect2(p + Vector2(2, 2), Vector2(7, 16)), Color("#6e634a"))
	draw_rect(Rect2(p, Vector2(7, 16)), Color("#ad8b5f"))
	draw_rect(Rect2(p + Vector2(1, 0), Vector2(5, 3)), Color("#dfba82"))

func planter(p: Vector2) -> void :
	draw_rect(Rect2(p + Vector2(3, 5), Vector2(49, 19)), Color("#425743"))
	draw_rect(Rect2(p, Vector2(47, 17)), Color("#8f5b46"))
	draw_rect(Rect2(p + Vector2(0, 1), Vector2(47, 3)), Color("#cc8a65"))
	draw_rect(Rect2(p + Vector2(4, 4), Vector2(39, 9)), Color("#65513d"))
	for i in range(4):
		flowers(p + Vector2(7 + i * 10, -2), Color("#df957d") if i % 2 == 0 else Color("#edc673"))

func crop_bed(rect: Rect2, flower: Color) -> void :
	draw_rect(Rect2(rect.position + Vector2(4, 5), rect.size), Color("#5d7546"))
	draw_rect(rect, Color("#8e6c46"))
	draw_rect(rect.grow(-4), Color("#745436"))
	for y in range(int(rect.position.y) + 10, int(rect.end.y) - 7, 12):
		draw_line(Vector2(rect.position.x + 5, y + 7), Vector2(rect.end.x - 5, y + 7), Color("#a17b50"), 2)
		for x in range(int(rect.position.x) + 7, int(rect.end.x) - 9, 14):
			flowers(Vector2(x, y - 4), flower)

func crate(p: Vector2, tint: Color) -> void :
	draw_rect(Rect2(p + Vector2(4, 4), Vector2(29, 20)), Color("#434c45"))
	draw_rect(Rect2(p, Vector2(28, 20)), tint)
	draw_rect(Rect2(p + Vector2(2, 2), Vector2(24, 3)), tint.lightened(0.28))
	draw_line(p + Vector2(3, 16), p + Vector2(25, 5), tint.darkened(0.3), 2)

func tree(p: Vector2, fruit: bool) -> void :
	if detailed_trees:
		return
	draw_rect(Rect2(p + Vector2(-20, -2), Vector2(57, 13)), Color("#457447"))
	draw_rect(Rect2(p + Vector2(-6, -25), Vector2(12, 29)), Color("#6d513a"))
	draw_rect(Rect2(p + Vector2(-2, -19), Vector2(4, 23)), Color("#9a724b"))
	var canopy: = PackedVector2Array([Vector2(-34, -32), Vector2(-34, -52), Vector2(-27, -52), Vector2(-27, -64), 
		Vector2(-17, -64), Vector2(-17, -72), Vector2(13, -72), Vector2(13, -67), Vector2(25, -67), Vector2(25, -58), 
		Vector2(34, -58), Vector2(34, -34), Vector2(27, -34), Vector2(27, -25), Vector2(13, -25), Vector2(13, -20), 
		Vector2(-16, -20), Vector2(-16, -25), Vector2(-29, -25), Vector2(-29, -32)])
	draw_set_transform(p)
	draw_colored_polygon(canopy, Color("#396849"))
	for cluster in [Rect2(-29, -52, 26, 16), Rect2(-22, -62, 30, 15), Rect2(-13, -68, 23, 13), 
		Rect2(4, -54, 25, 17), Rect2(-18, -44, 29, 17), Rect2(11, -43, 16, 12)]:
		draw_rect(cluster, Color("#588747"))
	for cluster in [Rect2(-15, -65, 17, 6), Rect2(-25, -54, 16, 7), Rect2(-5, -56, 18, 8), Rect2(-17, -43, 13, 7)]:
		draw_rect(cluster, Color("#79a558"))
	for point in [Vector2(-18, -49), Vector2(16, -47), Vector2(-5, -29), Vector2(8, -59)]:
		if fruit:
			draw_rect(Rect2(point, Vector2(5, 5)), Color("#d79a56"))
			draw_rect(Rect2(point, Vector2(2, 2)), Color("#f3c386"))
		else:
			draw_rect(Rect2(point, Vector2(4, 3)), Color("#86a861"))
	draw_set_transform(Vector2.ZERO)
