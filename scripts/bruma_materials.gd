extends RefCounted

const SHEET: = preload("res://assets/bruma/superficies.png")
const LAND_SHEET: = preload("res://assets/bruma/terrenos.png")
const GRASS_ART := "res://assets/bruma/relva-natural.png"
enum {GRASS, ROAD, ROOF, STONE, WOOD, CERAMIC, COURTYARD, WATER, EARTH, CONCRETE, SIDEWALK}
const SCALES: = [320, 384, 160, 180, 160, 144]
static var tiles: Array[ImageTexture] = []

static func texture(material: int) -> ImageTexture:
	if tiles.is_empty():
		append_atlas(SHEET.get_image(), 3, SCALES)
		append_atlas(LAND_SHEET.get_image(), 2, [216, 352, 300, 228])
		var paving := tiles[COURTYARD].get_image()
		paving.adjust_bcs(1.12, 0.9, 0.12)
		tiles.append(ImageTexture.create_from_image(paving))
		var grass := Image.new()
		if ResourceLoader.exists(GRASS_ART, "Texture2D"):
			var imported := load(GRASS_ART) as Texture2D
			grass = imported.get_image()
		elif FileAccess.file_exists(GRASS_ART):
			grass.load_png_from_buffer(FileAccess.get_file_as_bytes(GRASS_ART))
		if not grass.is_empty():
			var ground := tiles[GRASS].get_image()
			grass.resize(ground.get_width(), ground.get_height(), Image.INTERPOLATE_LANCZOS)
			grass.adjust_bcs(0.95, 0.90, 0.42)
			for y in range(ground.get_height()):
				for x in range(ground.get_width()):
					ground.set_pixel(x, y, ground.get_pixel(x, y).lerp(grass.get_pixel(x, y), 0.19))
			ground.generate_mipmaps()
			tiles[GRASS] = ImageTexture.create_from_image(ground)
	return tiles[material]

static func append_atlas(atlas: Image, columns: int, scales: Array) -> void :
	if atlas.is_compressed():
		atlas.decompress()
	var cell: = Vector2i(atlas.get_width() / columns, atlas.get_height() / 2)
	for i in range(scales.size()):
		var source: = atlas.get_region(Rect2i(Vector2i(i % columns, i / columns) * cell, cell).grow(-3))
		source.resize(scales[i], scales[i], Image.INTERPOLATE_LANCZOS)
		source.adjust_bcs(1.0, 0.96, 0.80)
		tiles.append(ImageTexture.create_from_image(source))

static func paint(canvas: CanvasItem, area: Rect2, material: int, tint: Color = Color.WHITE) -> void :
	canvas.draw_texture_rect(texture(material), area, true, tint)
