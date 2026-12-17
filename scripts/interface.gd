extends Control

const PAPER: = Color("#eee7ce")
const SOFT: = Color("#a5b4a8")
const AMBER: = Color("#d2ab70")
const DARK: = Color(0.037, 0.065, 0.069, 0.93)
const GUIDE_PRIMARY: = "WASD / SETAS   Mover    •    E   Interagir    •    ESPAÇO   Atacar"
const GUIDE_SECONDARY: = "SHIFT   Correr    •    F   Luz    •    I   Mochila"

var game
var font: Font

func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = ThemeDB.fallback_font
	resized.connect(queue_redraw)
	queue_redraw()

func text_at(pos: Vector2, value: String, font_size: int, tint: Color = PAPER) -> void :
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tint)

func centered(y: float, value: String, font_size: int, tint: Color = PAPER) -> void :
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	text_at(Vector2((size.x - width) * 0.5, y), value, font_size, tint)

func _draw() -> void :
	if not is_instance_valid(game) or font == null:
		return
	var data: Dictionary = game.story.data
	if data.escaped or data.health <= 0:
		draw_result(data)
		return
	var clock: = int(data.minute)
	var time_text: = "DIA %02d   /   %02d:%02d" % [data.day, clock / 60, clock % 60]
	var edge: = clampf(size.x * 0.03, 16.0, 30.0)
	var top: = 24.0
	var side_width: = 162.0
	var gap: = 18.0
	var has_side_panel: = size.x >= 620.0
	var objective_width: = size.x - edge * 2.0
	if has_side_panel:
		objective_width = minf(485.0, size.x - edge * 2.0 - side_width - gap)
	var objective_font_size: = 22 if objective_width >= 440.0 else 18
	var objective_lines: = wrap_text(game.objective(), maxf(180.0, objective_width - 36.0), objective_font_size)
	var objective_line_height: = objective_font_size + 5.0
	var objective_height: = maxf(80.0, 46.0 + objective_lines.size() * objective_line_height)
	draw_rect(Rect2(edge, top, objective_width, objective_height), DARK)
	draw_rect(Rect2(edge, top, 3, objective_height), AMBER)
	text_at(Vector2(edge + 18.0, top + 27.0), time_text, 13, AMBER)
	for index in range(objective_lines.size()):
		text_at(Vector2(edge + 18.0, top + 58.0 + index * objective_line_height), objective_lines[index], objective_font_size)
	if has_side_panel:
		var side_x: = edge + objective_width + gap
		draw_rect(Rect2(side_x, top, side_width, objective_height), DARK)
		text_at(Vector2(side_x + 18.0, top + 27.0), "VITALIDADE", 13, SOFT)
		draw_bar(Vector2(side_x + 18.0, top + 38.0), data.health / 100.0, Color("#bf705b"), side_width - 36.0)
		draw_bar(Vector2(side_x + 18.0, top + 57.0), game.stamina / 100.0, Color("#b6a26d"), side_width - 36.0)
	else:
		var compact_y: = top + objective_height + 8.0
		draw_rect(Rect2(edge, compact_y, objective_width, 32.0), DARK)
		text_at(Vector2(edge + 12.0, compact_y + 13.0), "VIDA", 10, SOFT)
		draw_bar(Vector2(edge + 47.0, compact_y + 8.0), data.health / 100.0, Color("#bf705b"), maxf(50.0, objective_width - 120.0))
		text_at(Vector2(edge + objective_width - 56.0, compact_y + 13.0), "FOLEGO", 10, SOFT)
	if game.intro > 0:
		draw_intro()
	if game.inventory:
		draw_inventory(data)
	if game.line_time > 0:
		draw_rect(Rect2(75, size.y - 139, size.x - 150, 43), DARK)
		centered(size.y - 111, game.line, 19)
	if game.decision:
		var share: = "1   Partilhar provisões" if data.food > 0 else "1   Partilhar (sem provisões)"
		draw_prompt(share + "          2   Recusar")
	elif not game.near.is_empty():
		draw_prompt("E   " + game.near[2])
	var guide_visible: = size.y >= top + objective_height + 52.0
	if guide_visible:
		var guide_height: = 46.0 if size.y >= 260.0 else 32.0
		draw_rect(Rect2(0, size.y - guide_height, size.x, guide_height), Color(0.037, 0.065, 0.069, 0.92))
		if size.y >= 260.0:
			centered(size.y - 27.0, GUIDE_PRIMARY, 12, SOFT)
			centered(size.y - 10.0, GUIDE_SECONDARY, 12, SOFT)
		else:
			centered(size.y - 11.0, "WASD Mover   •   E Interagir   •   Espaço Atacar", 11, SOFT)

func draw_prompt(value: String) -> void :
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 48
	draw_rect(Rect2((size.x - width) / 2, size.y - 84, width, 35), DARK)
	centered(size.y - 60, value, 18, AMBER)

func draw_bar(at: Vector2, amount: float, tint: Color, width: float = 126.0) -> void :
	width = maxf(20.0, width)
	draw_rect(Rect2(at, Vector2(width, 5)), Color("#293638"))
	draw_rect(Rect2(at, Vector2(width * clampf(amount, 0.0, 1.0), 5)), tint)

func wrap_text(value: String, max_width: float, font_size: int) -> Array[String]:
	var lines: Array[String] = []
	var current: = ""
	for word in value.split(" ", false):
		var candidate: = word if current.is_empty() else current + " " + word
		if not current.is_empty() and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width:
			lines.append(current)
			current = word
		else:
			current = candidate
	if not current.is_empty():
		lines.append(current)
	return lines

func draw_intro() -> void :
	var strength: = clampf(game.intro / 2.0, 0, 1)
	draw_rect(Rect2(0, 119, size.x, 145), Color(0.03, 0.05, 0.055, 0.84 * strength))
	var color: = PAPER
	color.a = strength
	centered(170, "COLOSSAL", 51, color)
	centered(208, "A ÚLTIMA FREQUÊNCIA", 19, color)
	centered(236, "E s t r a d a   F l o r e s t a l   /   0 7", 13, color)

func draw_inventory(data: Dictionary) -> void :
	var x: = size.x - 341.0
	draw_rect(Rect2(x, 129, 311, 220), DARK)
	draw_rect(Rect2(x, 129, 311, 2), AMBER)
	text_at(Vector2(x + 19, 162), "MOCHILA", 20)
	text_at(Vector2(x + 19, 193), "Provisões   %d      Bateria   %d" % [data.food, data.battery], 18)
	text_at(Vector2(x + 19, 220), "Pensos   %d    •    H   Usar penso" % data.bandages, 17)
	draw_line(Vector2(x + 19, 241), Vector2(x + 292, 241), SOFT)
	text_at(Vector2(x + 19, 270), "Honra    %+d     Reputação    %+d" % [data.honour, data.reputation], 17)
	text_at(Vector2(x + 19, 297), "Confiança de Mara    %+d" % data.trust, 17)
	var memory: String = "Ainda não falaste com Mara." if data.memory == "" else "Mara lembra-se que " + data.memory + "."
	text_at(Vector2(x + 19, 325), memory, 14, SOFT)

func draw_result(data: Dictionary) -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.024, 0.052, 0.059, 0.87))
	var y: = size.y * 0.42
	centered(y - 48, "COLOSSAL   /   A ÚLTIMA FREQUÊNCIA", 14, AMBER)
	if data.escaped:
		centered(y + 12, "A lancha chegou", 56)
		var outcome: = "Mara esperava por ti a bordo. A partilha valeu-te um lugar entre os seus." if data.trust > 0 else "Atravessaste o rio. Mara ficou na margem e a tua história chegou primeiro."
		if data.memory == "":
			outcome = "Atravessaste o rio. A tripulação só conhece a tua voz do rádio."
		centered(y + 60, outcome, 19, SOFT)
		centered(y + 95, "Dia %d   /   Honra %+d   /   Reputação %+d" % [data.day, data.honour, data.reputation], 17, AMBER)
	else:
		centered(y + 12, "O rádio ficou em silêncio", 49)
		centered(y + 60, "A estrada ainda guarda quem tentou atravessá-la.", 19, SOFT)
	centered(y + 157, "R   Recomeçar capítulo", 17, PAPER)
