extends Node2D

const ATLAS: = preload("res://assets/bruma/arquitetura.png")
static var facade_atlas: ImageTexture
enum {HOUSE, PHARMACY, HOSPITAL, GUARD, WORKSHOP, SERVICE}
const DOOR_OFFSETS: = [0.38, 0.37, 0.5, 0.44, 0.44, 0.22]

var footprint: Rect2
var artwork: int
var entrance_x: float
var doorway_width: = 52.0
var use_atlas_door := false
var sign_text := ""
var sign_offset := Vector2(25, 238)
var tone: Color
var inside: = false
var opacity: = 1.0

func configure(bounds: Rect2, variant: int, door_x: float, tint: Color, opening_width: float = 52.0) -> void :
	if facade_atlas == null:
		var art := ATLAS.get_image()
		if art.is_compressed():
			art.decompress()
		art.adjust_bcs(0.98, 0.95, 0.72)
		facade_atlas = ImageTexture.create_from_image(art)
	footprint = bounds
	artwork = variant
	entrance_x = door_x
	doorway_width = opening_width
	tone = Color.WHITE.lerp(tint, 0.19)
	queue_redraw()

func reveal(player_at: Vector2, immediate: bool = false) -> void :
	inside = footprint.grow(-2.0 if inside else -8.0).has_point(player_at)
	if use_atlas_door and not inside:
		var doorway := Rect2(entrance_x - doorway_width * 0.5, footprint.end.y - 8.0, doorway_width, 8.0)
		inside = doorway.has_point(player_at)
	if immediate or inside:
		set_opacity(0.0 if inside else 1.0)
	set_process( not is_equal_approx(opacity, 0.0 if inside else 1.0))

func _process(delta: float) -> void :
	var target: = 0.0 if inside else 1.0
	set_opacity(move_toward(opacity, target, delta * 12.0))
	if opacity == target:
		set_process(false)

func set_opacity(value: float) -> void :
	opacity = value
	modulate.a = value
	visible = value > 0.0

func _draw() -> void :
	var outer: = footprint.grow(4.0)
	for layer in [3.0, 7.0, 12.0]:
		draw_rect(Rect2(outer.position + Vector2(layer * 0.65, layer), outer.size), Color(0.06, 0.08, 0.07, 0.13))
	var cell: = facade_atlas.get_size() / Vector2(3.0, 2.0)
	var source: = Rect2(Vector2(artwork % 3, floori(artwork / 3.0)) * cell, cell).grow(-2.0)
	var left_width: float = source.size.x * DOOR_OFFSETS[artwork]
	var west: = Rect2(source.position, Vector2(left_width, source.size.y))
	var east: = Rect2(west.end.x, source.position.y, source.size.x - left_width, source.size.y)
	draw_texture_rect_region(facade_atlas, Rect2(outer.position, Vector2(entrance_x - outer.position.x, outer.size.y)), west, tone)
	draw_texture_rect_region(facade_atlas, Rect2(entrance_x, outer.position.y, outer.end.x - entrance_x, outer.size.y), east, tone)


	if not sign_text.is_empty():
		var font := ThemeDB.fallback_font
		var sign_at := footprint.position + sign_offset
		var text_limit := footprint.size.x - sign_offset.x - 12.0
		var px := 13
		while px > 8 and font.get_string_size(sign_text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > text_limit:
			px -= 1
		var width := minf(text_limit, font.get_string_size(sign_text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		draw_rect(Rect2(sign_at - Vector2(6, 14), Vector2(width + 12, 21)), Color("#17252b"))
		draw_string(font, sign_at, sign_text, HORIZONTAL_ALIGNMENT_LEFT, width + 1, px, Color("#a5c9b8"))

	if use_atlas_door:
		return
	var threshold: = Rect2(entrance_x - doorway_width * 0.5, footprint.end.y - 15.0, doorway_width, 19.0)
	draw_rect(threshold, Color("#222b2c"))
	draw_rect(Rect2(threshold.position + Vector2(4, 8), Vector2(threshold.size.x - 8, 11)), Color("#686452"))
	draw_line(Vector2(threshold.position.x, threshold.end.y), threshold.end, Color("#c1ab82"), 2)
	for x in [threshold.position.x + 2, threshold.end.x - 2]:
		draw_line(Vector2(x, threshold.position.y), Vector2(x, threshold.end.y), Color("#8e7e63"), 3)
