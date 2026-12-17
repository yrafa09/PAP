extends Node2D

static var textures: Dictionary = {}
var kind: = "paper"
var on_table: = false

static func texture(type: String) -> ImageTexture:
	if textures.has(type):
		return textures[type]
	var art: = Image.create_empty(40, 40, false, Image.FORMAT_RGBA8)
	match type:
		"key":
			box(art, 7, 12, 10, 9, "#bca374")
			box(art, 10, 14, 4, 4, "#3e413b")
			box(art, 16, 16, 17, 3, "#d1ba86")
			box(art, 26, 18, 3, 4, "#aa915e")
			box(art, 30, 18, 3, 6, "#aa915e")
		"cassette":
			box(art, 3, 9, 34, 22, "#343c3c")
			box(art, 5, 11, 30, 12, "#b2aa90")
			box(art, 8, 15, 24, 5, "#655f52")
			for x in [9, 25]:
				box(art, x, 14, 5, 6, "#d6cdb2")
				box(art, x + 2, 16, 2, 2, "#413e34")
			box(art, 10, 25, 20, 3, "#71716a")
		"phone":
			box(art, 9, 4, 23, 33, "#15232c")
			box(art, 11, 4, 19, 33, "#455e63")
			box(art, 12, 7, 17, 25, "#172c37")
			box(art, 13, 8, 15, 22, "#638f9e")
			box(art, 14, 10, 11, 4, "#b3d0be")
			box(art, 15, 19, 12, 7, "#335468")
			box(art, 18, 33, 5, 2, "#d0bf9a")
		"photo":
			box(art, 3, 6, 34, 29, "#7f7057")
			box(art, 4, 5, 32, 29, "#e5cf9e")
			box(art, 7, 8, 26, 19, "#9caa7a")
			box(art, 7, 19, 26, 8, "#666e4e")
			box(art, 13, 14, 5, 5, "#c98c67")
			box(art, 12, 18, 7, 7, "#d6b579")
			box(art, 23, 13, 5, 5, "#dcaa7b")
			box(art, 22, 17, 7, 8, "#a36a56")
			box(art, 9, 29, 14, 1, "#a89574")
		"box":
			box(art, 4, 13, 32, 19, "#594532")
			box(art, 6, 11, 28, 9, "#ba9260")
			box(art, 6, 21, 28, 8, "#82623e")
			box(art, 9, 14, 4, 14, "#d1b27b")
			box(art, 27, 14, 4, 14, "#d1b27b")
			box(art, 17, 19, 7, 5, "#d4b785")
		"parts":
			box(art, 8, 24, 20, 5, "#65574c")
			box(art, 9, 23, 19, 3, "#b7b6a5")
			box(art, 18, 11, 9, 9, "#889698")
			box(art, 21, 14, 3, 3, "#374549")
			for x in [12, 16, 20]: box(art, x, 22, 2, 6, "#81837b")
		"ration":
			box(art, 10, 7, 21, 26, "#8d7650")
			box(art, 11, 9, 19, 21, "#a69060")
			box(art, 12, 10, 17, 3, "#56665b")
			box(art, 14, 18, 11, 7, "#65523b")
			box(art, 12, 29, 18, 3, "#706148")
		"bandage":
			box(art, 7, 13, 26, 15, "#59645c")
			box(art, 8, 11, 24, 14, "#e7d6ac")
			box(art, 12, 13, 16, 10, "#bfa581")
			box(art, 18, 14, 4, 8, "#ae6659")
			box(art, 16, 16, 8, 4, "#ae6659")
		"radio", "relay":
			box(art, 7, 12, 26, 21, "#263139")
			box(art, 9, 13, 22, 17, "#5c7773")
			box(art, 24, 4, 2, 11, "#b6b89b")
			box(art, 12, 16, 15, 5, "#b1c589")
			box(art, 12, 24, 9, 3, "#2e4247")
			box(art, 25, 24, 3, 3, "#d88b67")
		"sample":
			box(art, 13, 6, 14, 28, "#283e41")
			box(art, 15, 9, 10, 23, "#8daab0")
			box(art, 16, 18, 8, 12, "#9bb761")
			box(art, 17, 19, 2, 8, "#dae192")
			box(art, 13, 6, 14, 4, "#686c57")
		_:
			box(art, 9, 5, 23, 31, "#756951")
			box(art, 8, 4, 22, 30, "#dac6a1")
			box(art, 11, 7, 16, 4, "#a98062")
			for y in [14, 18, 22, 26]:
				box(art, 11, y, 15 if y != 26 else 9, 1, "#8e8970")
	var result: = ImageTexture.create_from_image(art)
	textures[type] = result
	return result

const FINDS: = {
	"paper": preload("res://assets/bruma/find_paper.png"), 
	"photo": preload("res://assets/bruma/find_photo.png"), 
	"bandage": preload("res://assets/bruma/find_bandage.png"), 
	"parts": preload("res://assets/bruma/find_parts.png"), 
	"ration": preload("res://assets/bruma/find_ration.png")
}

static func preview(type: String) -> Texture2D:
	if FINDS.has(type): return FINDS[type]
	return texture(type)

static func box(art: Image, x: int, y: int, width: int, height: int, tint: String) -> void :
	art.fill_rect(Rect2i(x, y, width, height), Color(tint))

func _ready() -> void :
	texture_filter = TEXTURE_FILTER_NEAREST

func _draw() -> void :
	if on_table:
		draw_rect(Rect2(-18, -9, 36, 19), Color("#584737"))
		draw_rect(Rect2(-18, -10, 36, 15), Color("#897155"))
		draw_line(Vector2(-16, -7), Vector2(12, -7), Color("#a18968"))
		for x in [-16, 12]:
			draw_rect(Rect2(x, 10, 4, 4), Color("#514437"))
	var sheet: = kind in ["paper", "photo", "key", "cassette", "xray"]
	var extent: = Vector2(30, 21) if sheet else Vector2(28, 26)
	var footprint: = Rect2( - extent * 0.5, extent)
	var art: Texture2D = preload("res://assets/bruma/study_17.webp") if kind == "xray" else preview(kind)
	draw_set_transform(Vector2.ZERO, surface_angle(), Vector2.ONE)
	draw_texture_rect(art, Rect2(footprint.position + Vector2(1, 1.5), extent), false, Color(0.06, 0.07, 0.06, 0.58))
	draw_texture_rect(art, footprint, false, Color("#e2dac8"))

func surface_angle() -> float:
	return -0.1 if kind in ["photo", "cassette", "paper", "key"] else 0.0
