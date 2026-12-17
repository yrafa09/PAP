extends Node2D

const ATLAS_PATH: = "res://assets/bruma/vegetacao.png"
const CROPS: = [
	Rect2(0, 0, 453, 458), Rect2(453, 0, 451, 458), Rect2(1022, 0, 183, 458), Rect2(1320, 0, 454, 458), 
	Rect2(0, 500, 443, 351), Rect2(446, 500, 452, 351), Rect2(899, 500, 415, 351), Rect2(1317, 500, 457, 351)
]
const WOODLAND: = [0, 3, 4, 7, 8]
const POND_REGIONS := [3, 4, 8]
const POND_OUTLINE := [
	Vector2(1255, 808), Vector2(1268, 778), Vector2(1299, 750), Vector2(1358, 732),
	Vector2(1411, 727), Vector2(1480, 734), Vector2(1558, 724), Vector2(1636, 720),
	Vector2(1729, 731), Vector2(1782, 753), Vector2(1816, 779), Vector2(1835, 819),
	Vector2(1823, 858), Vector2(1780, 886), Vector2(1712, 903), Vector2(1624, 908),
	Vector2(1534, 899), Vector2(1462, 903), Vector2(1384, 893), Vector2(1321, 871),
	Vector2(1278, 848)
]
const UNDERGROUND: = [6, 9, 10, 13]
var textures: Array[AtlasTexture] = []
var trees: Array[Sprite2D] = []
var tree_shadows: Array[Polygon2D] = []
var sun_sample: = Vector2i(-1, -1)
var player_at: = Vector2.ZERO
var reduced_motion: = false
var clock: = 0.0
var foliage_alpha: = 1.0

func populate(region: int, floor_index: int) -> void :
	for child in get_children():
		remove_child(child)
		child.queue_free()
	trees.clear()
	tree_shadows.clear()
	sun_sample = Vector2i(-1, -1)
	set_process(false)
	if floor_index > 0 or region in UNDERGROUND or not ResourceLoader.exists(ATLAS_PATH):
		return
	if textures.is_empty():
		var sheet: = load(ATLAS_PATH) as Texture2D
		for crop: Rect2 in CROPS:
			var tile: = AtlasTexture.new()
			tile.atlas = sheet
			tile.region = crop
			tile.filter_clip = true
			textures.append(tile)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 2041 + region * 97
	var wooded: = region in WOODLAND
	if region == 0:
		var garden_trees: = [Vector2(105, 324), Vector2(558, 286), Vector2(721, 337), Vector2(1370, 306), 
			Vector2(1644, 280), Vector2(82, 735), Vector2(272, 747), Vector2(482, 737), Vector2(616, 657)]
		for i in garden_trees.size():
			add_plant(garden_trees[i], i % 4, rng.randf_range(0.58, 0.79))
	for i in range(76 if wooded else 33):
		var x: = rng.randf_range(45, 1840)
		var y: = rng.randf_range(85, 191) if i % 2 == 0 else rng.randf_range(777, 896)
		if region == 4 and x > 438 and x < 820 and y < 880 and i % 3 != 0:
			continue
		if region == 14 and y > 700:
			continue
		if region == 2 and x > 750 and x < 1580 and (y < 250 or y > 565):
			continue
		if region in POND_REGIONS and is_pond_water(Vector2(x, y), 16.0):
			continue
		var kind: = rng.randi_range(0, 3) if i % 3 != 0 else rng.randi_range(4, 7)
		if not wooded and i % 2 != 0:
			kind = rng.randi_range(4, 7)
		add_plant(Vector2(x, y), kind, rng.randf_range(0.75, 1.25))
	if region == 4:

		var edges: = [Vector2(374, 685), Vector2(420, 747), Vector2(459, 793), Vector2(547, 808), 
			Vector2(722, 804), Vector2(781, 766), Vector2(824, 718), Vector2(825, 635)]
		for at: Vector2 in edges:
			add_plant(at, rng.randi_range(0, 3), rng.randf_range(0.72, 1.06))
			for offset: Vector2 in [Vector2(-20, 12), Vector2(12, -6), Vector2(29, 11)]:
				add_plant(at + offset, rng.randi_range(4, 7), rng.randf_range(0.5, 1.05))
	set_process( not trees.is_empty())

static func is_pond_water(at: Vector2, margin: float = 0.0) -> bool:
	var inside := Geometry2D.is_point_in_polygon(at, PackedVector2Array(POND_OUTLINE))
	if margin <= 0.0 or inside:
		return inside
	for i in POND_OUTLINE.size():
		var closest := Geometry2D.get_closest_point_to_segment(at, POND_OUTLINE[i], POND_OUTLINE[(i + 1) % POND_OUTLINE.size()])
		if at.distance_squared_to(closest) < margin * margin:
			return true
	return false


func add_plant(at: Vector2, kind: int, variation: float) -> void :
	var sprite: = Sprite2D.new()
	sprite.texture = textures[kind]
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.position = at.round()
	sprite.offset.y = - sprite.texture.get_height() * 0.5
	var height: = (123.0 if kind < 4 else 32.0) * variation
	sprite.scale = Vector2.ONE * (height / sprite.texture.get_height())
	sprite.flip_h = posmod(roundi(at.x), 2) == 1
	sprite.z_index = 2 if kind < 4 else -2
	sprite.self_modulate = Color("#d5dbc6") if kind != 3 else Color("#c0b9a2")
	add_child(sprite)
	if kind < 4:
		var shadow: = Polygon2D.new()
		shadow.position = at.round()
		shadow.z_index = -2
		shadow.color = Color(0.08, 0.12, 0.11, 0.38)
		shadow.polygon = PackedVector2Array([Vector2(-14, 3), Vector2(-4, -7), Vector2(24, -4), Vector2(40, 4), Vector2(25, 10), Vector2(-8, 8)])
		add_child(shadow)
		tree_shadows.append(shadow)
		trees.append(sprite)

func set_sun(path: float, intensity: float) -> void :
	var sample: = Vector2i(roundi(path * 36.0), roundi(intensity * 24.0))
	if sample == sun_sample:
		return
	sun_sample = sample
	var progress: = float(sample.x) / 36.0
	var sun: = float(sample.y) / 24.0
	var elevation: = sin(progress * PI)
	for shadow in tree_shadows:
		shadow.rotation = lerpf(PI - 0.22, 0.22, progress)
		shadow.scale.x = lerpf(1.55, 0.64, elevation)
		shadow.color.a = lerpf(0.12, 0.42, sun)

func _process(dt: float) -> void :
	clock += dt
	for tree in trees:
		var near: = absf(player_at.x - tree.position.x) < 44.0 and player_at.y < tree.position.y + 8.0 and player_at.y > tree.position.y - 115.0
		tree.self_modulate.a = move_toward(tree.self_modulate.a, 0.23 if near else foliage_alpha, dt * 5.0)
		tree.rotation = 0.0 if reduced_motion else sin(clock * 1.2 + tree.position.x * 0.04) * 0.009
