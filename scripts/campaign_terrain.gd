extends Node2D

const Roof = preload("res://scripts/building_roof.gd")
const Decor = preload("res://scripts/region_decor.gd")
const BrumaLandscape = preload("res://scripts/bruma_landscape.gd")
const Materials = preload("res://scripts/bruma_materials.gd")
const VEHICLES: = preload("res://assets/bruma/veiculos.png")
const MALL_FRONT: = preload("res://assets/bruma/mall_front.png")
const MALL_FASHION: = preload("res://assets/bruma/mall_fashion.png")
const MALL_DINING: = preload("res://assets/bruma/mall_dining.png")
const MALL_PARKING: = preload("res://assets/bruma/mall_parking.png")
const VEHICLE_CROPS: = [Rect2(23, 212, 642, 363), Rect2(711, 189, 697, 396), Rect2(1461, 123, 689, 468)]
var vehicle_textures: Array[ImageTexture] = []
var vehicle_sprites: Array[Sprite2D] = []
var vehicle_bodies: Array[Rect2] = []
const VEHICLE_DRAW_LAYER := 6
const PROPS: = preload("res://assets/bruma/objetos.png")
const REGION_ART: = preload("res://assets/bruma/marcos-regionais.png")
const REGION_ART_CROPS: = [
	Rect2(58, 12, 261, 310), Rect2(385, 19, 215, 307), Rect2(643, 15, 305, 303), 
	Rect2(966, 78, 291, 220), Rect2(1283, 25, 333, 300), 
	Rect2(12, 360, 304, 267), Rect2(324, 355, 313, 273), Rect2(668, 332, 251, 293), 
	Rect2(937, 398, 353, 206), Rect2(1319, 326, 257, 297), Rect2(18, 654, 300, 296), 
	Rect2(394, 646, 194, 303), Rect2(671, 649, 238, 305), Rect2(985, 632, 273, 320), Rect2(1299, 666, 319, 286), 
]
const REGION_ART_FEET: = [
	Vector2(201, 660), Vector2(921, 411), Vector2(1445, 429), Vector2(1200, 414), Vector2(731, 774), 
	Vector2(1361, 415), Vector2(1137, 417), Vector2(1132, 410), Vector2(1298, 419), Vector2(1253, 432), 
	Vector2(1277, 419), Vector2(1237, 271), Vector2(1199, 415), Vector2(1305, 424), Vector2(1608, 681), 
]
const REGION_ART_WIDTHS: = [52.0, 31.0, 54.0, 50.0, 78.0, 56.0, 53.0, 45.0, 58.0, 52.0, 48.0, 37.0, 45.0, 54.0, 36.0]
const PROP_CROPS: = [
	Rect2(15, 38, 420, 382), Rect2(463, 114, 410, 281), Rect2(922, 40, 382, 354), Rect2(1358, 8, 395, 425), 
	Rect2(11, 523, 435, 312), Rect2(500, 477, 332, 381), Rect2(926, 464, 354, 382), Rect2(1331, 522, 431, 309)
]

const BOUNDS: = Rect2(36, 45, 1828, 1190)
const ORIGINAL_SOUTH: = 905
const BRANCHES: = {
	1: ["Quintais dos Correios", "Poço dos Quintais", 1440, Color("#84986c")], 
	3: ["Caminho dos Moinhos", "Abrigo do Moinho", 1088, Color("#a49b73")], 
	4: ["Margem do Acampamento", "Armazém da Margem", 1120, Color("#929b74")], 
	5: ["Pátio das Oficinas", "Depósito das Oficinas", 1472, Color("#a88b6d")], 
	7: ["Hortas do Vale", "Casa das Sementes", 1512, Color("#8ca674")], 
	8: ["Trilho da Ribeira", "Abrigo da Ribeira", 1136, Color("#799894")], 
	11: ["Pátio do Arquivo", "Anexo de Cartografia", 1544, Color("#9c8476")], 
}
const MILL_RELAY: = Vector2(1152, 1196)
const BRANCH_WEST: = 336.0
const BRANCH_CACHE: = Vector2(791, 1130)
const BRANCH_EXIT: = Rect2(1818, 1158, 47, 72)

const LEAD: = Vector2(322, 473)
const HOME: = Vector2(285, 286)
const CLUE: = Vector2(1030, 305)
const ARCHIVE: = Vector2(1230, 276)
const EXIT: = Vector2(1770, 507)
const WEST_TRAVEL_GATE: = Rect2(36, 404, 66, 140)
const EAST_TRAVEL_GATE: = Rect2(1818, 404, 47, 140)
const SUPPLY: = Vector2(700, 655)
const OPTIONAL: = Vector2(553, 310)
const RADIO: = Vector2(297, 316)
const POST: = Vector2(685, 363)
const HOSPITAL: = Rect2(830, 84, 690, 296)
const HOSPITAL_DOOR_WIDTH := 76.0
const TRIAGE_CABINET: = Vector2(908, 175)
const MIGUEL_STAIRS: = Vector2(933, 337)
const MIGUEL_LIFT: = Vector2(1122, 295)
const MIGUEL_LANDING: = Vector2(1083, 346)
const MIGUEL_UPPER_FURNITURE: = [
	Rect2(859, 228, 86, 21), Rect2(856, 261, 27, 45), Rect2(900, 269, 37, 22), 
	Rect2(972, 228, 85, 23), Rect2(1007, 280, 43, 22), Rect2(1072, 226, 43, 20), 
	Rect2(1201, 237, 61, 43), Rect2(1268, 226, 23, 55), Rect2(1247, 325, 35, 29)
]
const STAIRS: = Vector2(1461, 329)
const STAIRS_DOWN: = Vector2(1377, 329)
const FUEL_STOP: = Vector2(596, 696)
const GENERATOR: = Vector2(858, 430)
const FUEL_PUMPS: = Rect2(542, 650, 66, 22)
const GENERATOR_BODY: = Rect2(835, 394, 46, 16)
const PHARMACY_SHELVES: = [Rect2(862, 238, 98, 21), Rect2(989, 238, 103, 21), 
	Rect2(1115, 238, 43, 21), Rect2(1201, 239, 79, 20), Rect2(870, 292, 92, 23), Rect2(1255, 296, 27, 49)]
const HOSPITAL_GROUND: = [Rect2(871, 280, 110, 31), Rect2(874, 129, 68, 28), Rect2(1011, 129, 70, 28), 
	Rect2(1208, 118, 47, 57), Rect2(1322, 118, 47, 57), Rect2(1384, 277, 49, 22)]
const HOSPITAL_UPPER: = [Rect2(955, 121, 34, 69), Rect2(895, 127, 33, 25), Rect2(1033, 124, 30, 25), 
	Rect2(1252, 114, 58, 64), Rect2(1334, 145, 75, 24), Rect2(1164, 276, 54, 25), Rect2(954, 276, 49, 25)]
const HOSPITAL_WARD: = [Rect2(875, 118, 38, 51), Rect2(932, 118, 38, 51), 
	Rect2(1045, 118, 38, 51), Rect2(1192, 118, 38, 51), Rect2(1321, 118, 38, 51), 
	Rect2(1390, 118, 38, 51), Rect2(944, 282, 89, 28), Rect2(1176, 274, 68, 34)]
const RELAYS: = [Vector2(880, 641), Vector2(1290, 635), Vector2(1550, 386)]
const BUILDINGS: = [Rect2(161, 221, 345, 156), Rect2(830, 200, 490, 180)]
const ENTRANCES: = [Vector2(286, 376), Vector2(1030, 378)]
const GUARD_POST: = Vector2(1030, 411)
const GUARD_DECISION: = Vector2(1135, 394)
const TOME_CAMP: = Vector2(647, 670)
const REFUGE_LIST: = Vector2(711, 665)
const REFUGE_ARCHIVE: = Vector2(754, 674)
const CAMP_FOOTPRINTS: = Vector2(506, 681)
const WORKSHOP_ENCOUNTER: = Vector2(1438, 705)
const WORKSHOP_BENCH := Vector2(913, 315)
const WORKSHOP_REGISTER: = Vector2(914, 1098)
const TUNNEL_SERVICE: = Vector2(1120, 674)
const QUAY_LETTER: = Vector2(1448, 641)
const REGION_LANDMARK_NAMES: = [
	"Casa dos Valadas", "Farmácia de São João", "Hospital Regional", "Posto da Guarda", 
	"Fogueira do acampamento", "Bancada da oficina", "Plataforma da Estação 17", "Antena da serra", 
	"Posto de triagem", "Entrada do laboratório", "Ala da Experiência 07", "Terminal de memórias", 
	"Sede da Vértice", "Central de comunicações", "Abrigo do cais", 
]
const DISTRICTS: = {
	3: ["Casa da Ronda", "Armazém da Guarda", Vector2(313, 571), Vector2(1508, 262), Color("#93a193"), 
		"A chave do armazém ficou junto à estrada. Segue a faixa de terra para sul até ao posto de apoio."], 
	5: ["Oficina de Bicicletas", "Garagem de Cargas", Vector2(350, 560), Vector2(1540, 248), Color("#b39b82"), 
		"O pátio tem duas entradas. A folha da manutenção ficou no pátio sul, para lá da oficina de bicicletas."], 
	7: ["Casa dos Cabos", "Abrigo de Escuta", Vector2(315, 603), Vector2(1502, 235), Color("#849ca7"), 
		"A voz vem da serra. O caderno da operadora ficou junto aos marcos à beira do caminho sul."], 
	8: ["Armazém de Camas", "Gabinete da Triagem", Vector2(353, 569), Vector2(1553, 250), Color("#9caf99"), 
		"A ficha que procuram ficou na sala de espera. A porta da escola é azul, como a porteira explicou à Teresa."], 
	11: ["Depósito de Cartografia", "Arquivo de Plantas", Vector2(318, 568), Vector2(1482, 242), Color("#ac9c7d"), 
		"Cada memória tem três fontes. Quem entrou pela estrada pode voltar pelo pátio e procurar o terminal antes de subir à sala."], 
	12: ["Casa da Portaria", "Garagem da Sede", Vector2(330, 595), Vector2(1510, 258), Color("#87979b"), 
		"A cópia assinada segue na pasta. Quem devolver documentos pode usar a passagem por trás da garagem, longe da avenida."], 
}
const DISTRICT_SIZE: = Vector2(160, 112)
const DISTRICT_DOOR_WIDTH := 62.0
const DISTRICT_EXIT: = Rect2(1818, 177, 47, 76)
const WORKSHOP_ISLANDS: = [Rect2(1310, 665, 72, 81), Rect2(1502, 665, 72, 81)]
const TUNNEL_ENCOUNTER: = Vector2(1288, 562)
const TUNNEL_REPEAT_BOX: = Vector2(1188, 586)
const STATION_LAMPS: = [Vector2(765, 555), Vector2(978, 555), Vector2(1178, 555), Vector2(1330, 555)]
const DEFENCE_AREA: = Rect2(349, 628, 188, 120)
const DEFENCE_START: = Vector2(418, 681)
const DEFENCE_DUMMY: = Vector2(475, 667)
const TRANSPORT_STOPS: = {1: Vector2(1168, 449), 2: Vector2(1280, 446), 3: Vector2(1282, 443)}
const REVISIT_STOPS: = {0: Vector2(640, 476), 1: Vector2(972, 413), 3: Vector2(1124, 420)}
const WALLS: = [
	Rect2(161, 221, 345, 19), Rect2(161, 240, 17, 128), Rect2(489, 240, 17, 128), 
	Rect2(161, 365, 102, 12), Rect2(310, 365, 196, 12), 
	Rect2(248, 239, 8, 64), Rect2(248, 347, 8, 18), 
	Rect2(368, 239, 8, 68), Rect2(368, 349, 8, 16), 
	Rect2(830, 200, 490, 22), Rect2(830, 222, 20, 155), Rect2(1300, 222, 20, 155), 
	Rect2(830, 368, 174, 12), Rect2(1056, 368, 264, 12), 
	Rect2(1173, 222, 9, 36), Rect2(1173, 316, 9, 52)
]
const SOLID_FURNITURE: = [
	Rect2(186, 250, 38, 48), Rect2(312, 270, 36, 22), 
	Rect2(393, 247, 81, 16), Rect2(461, 279, 16, 36), 
	Rect2(870, 291, 89, 20), Rect2(1111, 328, 44, 19), Rect2(1268, 308, 20, 34)
]
const AMBULANCE_AT: = Vector2(1120, 448)
const PARKED_CARS: = [Vector2(41, 444), Vector2(657, 498), Vector2(421, 446)]
const PARKED_SIZES := [Vector2(124, 39), Vector2(136, 43), Vector2(124, 39)]
const AMBULANCE_SIZE := Vector2(138, 44)
const COLORS: = ["#75964f", "#5e7167", "#687d75", "#527f51", "#7f7847", "#785a4a", "#404d53", 
	"#504a60", "#525c64", "#3d5b60", "#594453", "#56533c", "#4b5863", "#484157", "#584951"]
const COLORS_FOR_SIGNS: = ["#d9b48a", "#91cdb9", "#a9c8d8", "#bdc79c", "#d9c690", "#daa66c", 
	"#b4cad3", "#b8b2d8", "#c5cfa5", "#9accc6", "#d4b8cb", "#c8bd98", "#b1bdcf", "#a9b5d8", "#e7b997"]
const PUMP_COVER: = Rect2(504, 610, 164, 79)
var region: = 0
var station_service_open: = false
var quay_letter_light: = false
const MALL_DOOR: = Vector2(1050, 573)
const MALL_ROOM: = Rect2(830, 598, 690, 279)
const MALL_PANEL: = Vector2(1180, 833)
const MALL_TV: = Vector2(1134, 819)
const MALL_ELECTRONICS_SHOP: = Rect2(1038, 756, 250, 100)
const MALL_PARKING_PILLARS: = [
	Rect2(1016, 612, 17, 88), Rect2(1253, 612, 17, 88), 
	Rect2(1016, 782, 17, 81), Rect2(1253, 782, 17, 81), 
]
const MALL_SHOPS: = {
	1: [
		["Linha Norte", Rect2(847, 621, 157, 111), 926, false, Color("#746358")], 
		["Passo Certo", Rect2(1105, 621, 184, 111), 1203, false, Color("#566f71")], 
		["Casa do Linho", Rect2(847, 759, 157, 97), 929, true, Color("#756c55")], 
		["Pixel & Companhia", MALL_ELECTRONICS_SHOP, 1101, true, Color("#555e78")], 
	], 
	2: [
		["Café Aurora", Rect2(859, 625, 156, 98), 950, false, Color("#786049")], 
		["Forno da Vila", Rect2(1096, 625, 189, 98), 1187, false, Color("#745e53")], 
	], 
}
const MALL_LEVELS: = ["Garagem", "Moda e acessórios", "Restauração"]
const MALL_UP: = Vector2(1400, 817)
const MALL_DOWN: = Vector2(1480, 817)
const MALL_LIFT: = Vector2(1340, 649)
const MALL_CACHE: = Vector2(1000, 711)
var mall_floor: = -1

const MALL_SWITCH: = Vector2(1087, 634)
const MALL_LAMPS: = [Vector2(942, 710), Vector2(1140, 730), Vector2(1350, 746)]
var mall_roof := Roof.new()
var mall_reveal: Tween
var mall_power: = false
var mall_time: = 0.0

func reveal_mall(inside: bool, instant: bool = false) -> void :
	if mall_reveal and mall_reveal.is_valid():
		mall_reveal.kill()
	var opacity: = 0.0 if inside else 1.0
	if instant:
		mall_roof.modulate.a = opacity
	else:
		mall_reveal = create_tween()
		mall_reveal.tween_property(mall_roof, "modulate:a", opacity, 0.22)

func mall_fixtures(level: int = -1) -> Array:
	var current: = level if level >= 0 else (1 if mall_floor < 0 else mall_floor)
	match current:
		0: return [Rect2(862, 672, 104, 34), Rect2(1096, 658, 104, 34), Rect2(1210, 668, 104, 34), Rect2(970, 767, 104, 34), Rect2(1185, 781, 104, 34)]
		1: return [Rect2(872, 649, 68, 26), Rect2(1130, 649, 68, 26), Rect2(862, 796, 48, 22), Rect2(1055, 822, 68, 20), Rect2(1214, 834, 59, 15)]
		_: return [Rect2(875, 663, 56, 22), Rect2(1111, 662, 63, 22), Rect2(934, 746, 50, 24), Rect2(1020, 783, 50, 24), Rect2(1150, 741, 50, 24), Rect2(1238, 778, 50, 24)]

func shop_walls(shop: Array) -> Array[Rect2]:
	var bounds: Rect2 = shop[1]
	var x: = bounds.position.x
	var top: = bounds.position.y
	var right: = bounds.end.x
	var bottom: = bounds.end.y - 8.0
	var door_x: float = shop[2]
	var door_y: = top if shop[3] else bottom
	var back_y: = bottom if shop[3] else top
	return [
		Rect2(x, top, 8, bounds.size.y), Rect2(right - 8, top, 8, bounds.size.y), 
		Rect2(x + 8, back_y, bounds.size.x - 16, 8), 
		Rect2(x + 8, door_y, door_x - 25 - x - 8, 8), 
		Rect2(door_x + 25, door_y, right - 8 - door_x - 25, 8), 
	]

func draw_mall_shops(level: int) -> void :
	var art: Texture2D = MALL_PARKING
	if level == 1:
		art = MALL_FASHION
	elif level == 2:
		art = MALL_DINING
	Materials.paint(self, MALL_ROOM, Materials.STONE, Color("#3d4845"))
	draw_texture_rect(art, MALL_ROOM.grow(-14.0), false, Color("#66716b"))
	draw_rect(MALL_ROOM.grow(-14.0), Color(0.035, 0.06, 0.06, 0.30))
	# Sujidade, infiltrações e corredores sem manutenção quebram o aspeto demasiado limpo.
	for x in [887, 1084, 1296, 1462]:
		draw_line(Vector2(x, 615), Vector2(x + 4, 646), Color("#27383699"), 3.0)
		draw_line(Vector2(x + 4, 646), Vector2(x - 3, 669), Color("#27383699"), 2.0)
	for at in [Vector2(875, 840), Vector2(1002, 825), Vector2(1218, 846), Vector2(1438, 821)]:
		draw_circle(at, 9.0, Color("#111b1c88"))
		draw_line(at + Vector2(-12, 4), at + Vector2(16, -3), Color("#1b282788"), 2.0)
	for shop: Array in MALL_SHOPS[level]:
		var bounds: Rect2 = shop[1]
		var tint: Color = shop[4]
		draw_rect(bounds.grow(-8.0), Color("#1825269e"), false, 2)
		var door_y: = bounds.position.y if shop[3] else bounds.end.y - 8
		draw_rect(Rect2(shop[2] - 25, door_y, 50, 8), Color("#796b5290"))
	if level == 1:
		draw_mall_atrium()

func draw_mall_atrium() -> void:
	# O piso comercial tem um átrio reconhecível, separado da garagem inferior.
	var floor: = Rect2(968, 680, 416, 171)
	Materials.paint(self, floor, Materials.CERAMIC, Color("#707a70"))
	draw_rect(floor, Color(0.03, 0.06, 0.06, 0.20))
	for x in range(980, 1380, 32):
		draw_line(Vector2(x, floor.position.y), Vector2(x, floor.end.y), Color("#b3a88955"), 1.0)
	for y in range(696, 850, 26):
		draw_line(Vector2(floor.position.x, y), Vector2(floor.end.x, y), Color("#b3a88955"), 1.0)
	# Claraboia partida sobre a galeria central.
	draw_rect(Rect2(1030, 615, 292, 28), Color("#203b3d"))
	draw_rect(Rect2(1038, 620, 276, 17), Color("#71918b66"))
	for x in range(1050, 1310, 38):
		draw_line(Vector2(x, 620), Vector2(x + 18, 637), Color("#c8d0bb55"), 1.0)
	# Duas escadas rolantes, agora como referência visual do centro comercial.
	for side in [-1, 1]:
		var start: = Vector2(1028 if side < 0 else 1324, 707)
		var finish: = start + Vector2(48 * side, 116)
		draw_line(start, finish, Color("#9ba294"), 5.0)
		draw_line(start + Vector2(0, 8), finish + Vector2(0, 8), Color("#252f30"), 4.0)
		for step in range(7):
			var along: = start.lerp(finish, float(step + 1) / 8.0)
			draw_line(along, along + Vector2(12 * side, 4), Color("#c2b58e88"), 2.0)
	# Bancos, quiosque de informação e cartazes de lojas.
	furniture(Rect2(952, 753, 58, 12), Color("#715d4d"))
	furniture(Rect2(1384, 753, 58, 12), Color("#715d4d"))
	draw_rect(Rect2(1184, 738, 64, 42), Color("#435e5a"))
	draw_rect(Rect2(1192, 745, 48, 10), Color("#d0b77e"))
	draw_rect(Rect2(1200, 762, 32, 12), Color("#1b2b2e"))
	draw_mall_sign(Vector2(868, 614), "MODA", Color("#d6b17c"))
	draw_mall_sign(Vector2(1124, 614), "CALÇADO", Color("#a8c9bc"))
	draw_mall_sign(Vector2(1300, 614), "CAFÉ", Color("#d6a38c"))
	draw_mall_sign(Vector2(1112, 812), "INFORMAÇÃO", Color("#9cc8c2"))

func draw_mall_sign(at: Vector2, label: String, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	var width: = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 18.0
	draw_rect(Rect2(at, Vector2(width, 23)), Color("#13282b"))
	draw_rect(Rect2(at, Vector2(width, 23)), tint.darkened(0.55), false, 1.0)
	draw_string(font, at + Vector2(9, 16), label, HORIZONTAL_ALIGNMENT_LEFT, width - 12.0, 12, tint)

func draw_mall_exterior() -> void:
	# O posto de combustível ocupa o lado oeste da zona. A fachada das Galerias
	# começa depois dessa área para nunca desenhar o edifício por cima das bombas.
	var facade := Rect2(760, 538, 1070, 357)
	draw_rect(facade.grow(8.0), Color("#172426"))
	draw_texture_rect_region(MALL_FRONT, facade, Rect2(0, 0, 2172, 724), Color("#68746e"))
	draw_rect(facade, Color(0.025, 0.045, 0.045, 0.20))
	draw_rect(Rect2(785, 548, 300, 30), Color("#17383bcc"))
	draw_line(Vector2(785, 578), Vector2(1085, 578), Color("#b49a69"), 2.0)
	draw_mall_sign(Vector2(1450, 552), "GALERIAS DA AVENIDA", Color("#d4bd87"))
	# As lojas ficam na faixa comercial da fachada, afastadas do posto.
	draw_mall_sign(Vector2(826, 792), "LINHA NORTE", Color("#cfb097"))
	draw_mall_sign(Vector2(1018, 792), "PASSO CERTO", Color("#9ac7c1"))
	draw_mall_sign(Vector2(1500, 792), "PIXEL & COMPANHIA", Color("#a9b5d8"))
	draw_rect(Rect2(1010, 785, 270, 18), Color("#2b5b5e"))
	draw_line(Vector2(1020, 803), Vector2(1270, 803), Color("#c7ae76"), 2.0)
	for x in range(1032, 1260, 28):
		draw_line(Vector2(x, 785), Vector2(x + 10, 803), Color("#a8c0aa66"), 1.0)
	# Vegetação a invadir a fachada e placas partidas reforçam o abandono.
	for x in range(800, 1770, 88):
		draw_line(Vector2(x, 548), Vector2(x - 8, 575), Color("#536652aa"), 2.0)
		draw_line(Vector2(x - 8, 575), Vector2(x - 19, 584), Color("#53665288"), 1.5)
	for at in [Vector2(900, 716), Vector2(1082, 711), Vector2(1490, 716), Vector2(1690, 705)]:
		draw_line(at, at + Vector2(24, 9), Color("#151e1fbb"), 2.0)
		draw_line(at + Vector2(8, 3), at + Vector2(15, -12), Color("#151e1fbb"), 2.0)
	# Passeio de separação: mantém visualmente distintas as bombas e a entrada.
	draw_rect(Rect2(720, 576, 18, 286), Color("#101a1b99"))
	draw_line(Vector2(742, 576), Vector2(742, 862), Color("#a08b65"), 2.0)
	landmark(Vector2(1045, 835), "ENTRADA PRINCIPAL · SEM LUZ", Color("#c7a773"))
func draw_mall() -> void :
	if mall_floor < 0:
		draw_mall_exterior()
		return
	var level: = 1 if mall_floor < 0 else mall_floor
	if level == 1:
		Materials.paint(self, Rect2(1017, 545, 66, 54), Materials.STONE, Color("#a3a195"))
		landmark(Vector2(1098, 581), "ÁTRIO COMERCIAL · PISO 0", Color("#dec7a1"))
	if level == 0:
		Materials.paint(self, MALL_ROOM, Materials.CONCRETE, Color("#92938b") if mall_power else Color("#586263"))
		for y in range(650, 858, 49):
			draw_line(Vector2(843, y), Vector2(1507, y), Color("#353d3c60"), 1.0)
		for pillar: Rect2 in MALL_PARKING_PILLARS:
			furniture(pillar, Color("#6b7168"))
			draw_line(pillar.position + Vector2(0, 5), Vector2(pillar.end.x, pillar.position.y + 5), Color("#a49160"), 2.0)
		for i in range(10):
			var tire: = Vector2(1382 - i * 12, 743 - i * 4)
			for offset in [Vector2.ZERO, Vector2(0, 10)]:
				draw_line(tire + offset, tire + offset + Vector2(-7, -2), Color("#282a2d94"), 2.0, true)
	else:
		draw_mall_shops(level)
	if level == 1:
		furniture(Rect2(1096, 769, 22, 12), Color("#8d6349"))
		draw_rect(Rect2(1103, 766, 8, 4), Color("#b4a089"), false)
		draw_line(Vector2(1096, 775), Vector2(1118, 775), Color("#497b79"), 2)
		for x in [1101, 1113]: draw_rect(Rect2(x, 769, 2, 12), Color("#c1a17f"))
	var fixtures: = mall_fixtures()
	for index in fixtures.size():
		var box: Rect2 = fixtures[index]
		var at: = box.position
		match level:
			0:
				var bay := box.grow(5)
				var paint := Color("#b6ab82")
				draw_line(bay.position, Vector2(bay.position.x, bay.end.y), paint, 1.5)
				draw_line(Vector2(bay.end.x, bay.position.y), bay.end, paint, 1.5)
				draw_line(bay.position, Vector2(bay.end.x, bay.position.y), paint, 1.5)
				draw_vehicle_shadow(box)
			1:
				if index < 4:
					draw_mall_fixture(box, MALL_SHOPS[1][index][4], index == 3)
				else:
					furniture(box, Color("#564b45"))
			2:
				if index < 2:
					draw_mall_fixture(box, MALL_SHOPS[2][index][4], false)
				else:
					furniture(box, Color("#846e55"))
					for i in [13, 37]:
						draw_circle(at + Vector2(i, 12), 6, Color("#c1beac"))
						draw_rect(Rect2(at + Vector2(i - 4, 25), Vector2(11, 7)), Color("#566963"))
	for wall: Rect2 in walls:
		if MALL_ROOM.encloses(wall):
			Materials.paint(self, wall, Materials.CONCRETE, Color("#b3b0a1"))
			draw_line(wall.position, Vector2(wall.end.x, wall.position.y), Color("#aaa68a"), 1)
			draw_line(Vector2(wall.position.x, wall.end.y), wall.end, Color("#293436"), 2)
	if level == 1:
		draw_mall_service_panel()
	if level != 0:
		for shop: Array in MALL_SHOPS[level]:
			var bounds: Rect2 = shop[1]
			landmark(bounds.position + Vector2(16, 19), shop[0], Color("#f6dfaa"))
	furniture(Rect2(MALL_SWITCH - Vector2(7, 12), Vector2(14, 18)), Color("#566368"))
	draw_circle(MALL_SWITCH - Vector2(0, 6), 2.5, Color("#98ecc6") if mall_power else Color("#f8b36c"))
	for at: Vector2 in MALL_LAMPS:
		var lamp_index: = MALL_LAMPS.find(at)
		var flicker: = 0.78 + 0.22 * sin(mall_time * 2.4 + lamp_index * 1.7)
		var lamp_color: = Color("#ffedc3") if mall_power else Color("#414a50")
		if mall_power:
			draw_circle(at, 29.0 + flicker * 7.0, Color(1.0, 0.78, 0.48, 0.025 + flicker * 0.018))
		draw_rect(Rect2(at - Vector2(12, 2), Vector2(24, 4)), Color(lamp_color, flicker if mall_power else 1.0))
	furniture(Rect2(1321, 610, 46, 33), Color("#647076"))
	if level == 0:
		furniture(Rect2(1270, 689, 54, 18), Color("#8b7967"))
		draw_rect(Rect2(1289, 691, 15, 9), Color("#e2cd9e"))
	draw_rect(Rect2(1369, 628, 7, 10), Color("#958576"))
	draw_circle(Vector2(1372, 632), 2, Color("#4d514f"))
	draw_rect(Rect2(1327, 615, 11, 14), Color("#ddcea7"))
	draw_line(Vector2(1328, 615), Vector2(1334, 615), Color("#847e64"), 2)
	draw_line(Vector2(1344, 610), Vector2(1344, 643), Color("#222e33"), 2)
	landmark(Vector2(1310, 660), "FORA DE SERVIÇO", Color("#cf997a"))
	if level == 0: landmark(Vector2(860, 640), "GARAGEM", Color("#d2bb99"))
	if level < 2: draw_hospital_stairs(MALL_UP, "SUBIR ↑")
	if level > 0: draw_hospital_stairs(MALL_DOWN, "PARQUE −1 ↓" if level == 1 else "ENTRADA ↓")
	if level == 0:
		landmark(Vector2(1330, 702), "BALCÃO DO PARQUE", Color("#e1c48f"))
		landmark(Vector2(1214, 719), "LUGAR 03", Color("#b8cbd1"))
	if level == 1:
		landmark(Vector2(1018, 628), "SAÍDA ↑", Color("#a3c7ac"))
		landmark(Vector2(1007, 855), "SAÍDA ↓", Color("#a3c7ac"))

func draw_mall_fixture(box: Rect2, tint: Color, electronics: bool) -> void:
	furniture(box, tint)
	if electronics:
		var screen := Rect2(box.position + Vector2(8, 3), Vector2(21, 12))
		draw_rect(screen, Color("#202b2c"))
		draw_line(screen.position + Vector2(2, 2), Vector2(screen.end.x - 2, screen.position.y + 2), Color("#71948b"), 1.0)
		return
	for x in range(7, int(box.size.x) - 7, 13):
		draw_rect(Rect2(box.position + Vector2(x, 4), Vector2(8, 9)), tint.lightened(0.27))
		draw_line(box.position + Vector2(x, 7), box.position + Vector2(x + 7, 7), tint.darkened(0.15), 1.0)


func draw_mall_service_panel() -> void :
	var mount: = MALL_PANEL + Vector2(-8, 11)
	draw_rect(Rect2(mount + Vector2(1, 3), Vector2(18, 12)), Color("#272a29"))
	draw_rect(Rect2(mount, Vector2(16, 11)), Color("#6a6d60"))
	draw_rect(Rect2(mount + Vector2(2, 2), Vector2(12, 7)), Color("#202b2b"))
	draw_line(mount + Vector2(4, 4), mount + Vector2(10, 4), Color("#7db79a"))
	draw_line(mount + Vector2(7, 6), mount + Vector2(11, 6), Color("#856c58"))

var hospital_floor: = 0
var apartment_floor: = 0
var refuge_dressing: = false
var hospital_power: = false
var fuel_taken: = false
var puddle_strength: = 0
var surface_wetness: = 0.0
var evidence_copy_delivered: = false
var hospital_radio_decision: = 0
var trail_marked: = false
var evacuation_supplied: = false
var hospital_sign_power: = 0
var waterfront_motion: = false
var waterfront: Node2D
var water_time: = 0.0
var water_frame: = 0

func set_water_effects(enabled: bool, rain: float, animate: bool = true, dt: float = 0.0) -> void :
	waterfront_motion = enabled and animate and region == 14
	waterfront.visible = waterfront_motion
	set_process(interior_visible or waterfront_motion or campfire.visible or mall_floor >= 0)
	surface_wetness = maxf(rain, surface_wetness - dt * 0.042)
	var strength: = ceili(surface_wetness * 5.0) if enabled and surface_wetness > 0.12 else 0
	if strength == puddle_strength:
		return
	puddle_strength = strength
	queue_redraw()

func draw_puddle_reflections() -> void :
	if puddle_strength == 0:
		return
	for at: Vector2 in [Vector2(268, 416), Vector2(684, 530), Vector2(1029, 402), Vector2(1430, 509), Vector2(1690, 550)]:
		var gloss: = float(puddle_strength) / 5.0
		if region == 1 and at.distance_to(Vector2(1029, 402)) < 1:
			for band in range(5):
				var strip: = at + Vector2(-14 + band % 2 * 4, band * 3)
				draw_line(strip, strip + Vector2(29 - band * 4, 0), Color(0.59, 0.9, 0.73, gloss * (0.5 - band * 0.07)), 2)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-30, 2), at + Vector2(-16, -5), at + Vector2(17, -4), at + Vector2(33, 1), at + Vector2(21, 7), at + Vector2(-24, 6)]), Color(0.49, 0.66, 0.72, 0.24 * gloss))
		draw_line(at + Vector2(-15, 0), at + Vector2(15, 0), Color(0.77, 0.89, 0.92, 0.29 * gloss), 1.0)
var walls: Array = []
var interiors: Array = []
var layout_bodies: Array[StaticBody2D] = []
var roofs: Array[Roof] = []
var district_roofs: Array[Roof] = []
var decor: Decor
var landscape: BrumaLandscape
var campfire: Node2D
var interior_clock: = 0.0
var interior_frame: = 0
var interior_visible: = false
var interior_lights: Node2D
var daylight_band: = 12
var home_quiet: = false
var clothesline_fixed: = false
var clothesline_sag: = 11.0
var clothesline_tween: Tween

func set_home_state(quiet: bool, fixed: bool) -> void :
	home_quiet = quiet
	clothesline_fixed = fixed
	clothesline_sag = 4.0 if fixed else 11.0
	queue_redraw()

func animate_clothesline() -> void :
	if clothesline_tween != null and clothesline_tween.is_valid():
		clothesline_tween.kill()
	clothesline_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clothesline_tween.tween_method(set_clothesline_sag, 11.0, 4.0, 0.62)

func set_clothesline_sag(value: float) -> void :
	clothesline_sag = value
	queue_redraw()
var navigation: = AStarGrid2D.new()
var parked_bodies: Array[StaticBody2D] = []
const NAV_CELL: = 8

func _ready() -> void :
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var atlas := VEHICLES.get_image()
	for crop: Rect2 in VEHICLE_CROPS:
		var sprite := atlas.get_region(Rect2i(crop))
		sprite.resize(216, roundi(216.0 * crop.size.y / crop.size.x), Image.INTERPOLATE_LANCZOS)
		sprite.adjust_bcs(0.98, 0.95, 0.78)
		sprite.fix_alpha_edges()
		sprite.generate_mipmaps()
		vehicle_textures.append(ImageTexture.create_from_image(sprite))
	for i in range(5):
		var vehicle := Sprite2D.new()
		vehicle.centered = false
		vehicle.z_as_relative = false
		vehicle.z_index = VEHICLE_DRAW_LAYER
		vehicle.hide()
		add_child(vehicle)
		vehicle_sprites.append(vehicle)
	mall_roof.configure(MALL_ROOM, Roof.WORKSHOP, MALL_DOOR.x, Color("#8f9994"), 60.0)
	mall_roof.use_atlas_door = true
	mall_roof.z_index = 1
	add_child(mall_roof)
	decor = Decor.new()
	decor.z_index = 1
	add_child(decor)
	landscape = BrumaLandscape.new()
	landscape.z_as_relative = false
	add_child(landscape)
	campfire = Node2D.new()
	campfire.position = Vector2(615, 698)
	campfire.draw.connect(draw_campfire)
	add_child(campfire)
	interior_lights = Node2D.new()
	interior_lights.z_index = 2
	interior_lights.draw.connect(draw_interior_lights)
	add_child(interior_lights)
	waterfront = Node2D.new()
	waterfront.visible = false
	waterfront.draw.connect(draw_waterfront_motion)
	add_child(waterfront)
	for bounds: Rect2 in BUILDINGS:
		var roof: = Roof.new()
		roof.footprint = bounds
		roof.z_index = 4
		add_child(roof)
		roofs.append(roof)
	for slot in range(2):
		var roof: = Roof.new()
		roof.z_index = 4
		add_child(roof)
		district_roofs.append(roof)
	for i in range(PARKED_CARS.size()):
		parked_bodies.append(add_obstacle(Rect2(PARKED_CARS[i], PARKED_SIZES[i]), false))
	add_obstacle(Rect2(BOUNDS.position - Vector2(32, 32), Vector2(22, BOUNDS.size.y + 64)), false)
	add_obstacle(Rect2(Vector2(BOUNDS.end.x + 10, BOUNDS.position.y - 32), Vector2(22, BOUNDS.size.y + 64)), false)
	add_obstacle(Rect2(BOUNDS.position - Vector2(10, 32), Vector2(BOUNDS.size.x + 20, 22)), false)
	add_obstacle(Rect2(Vector2(BOUNDS.position.x - 10, BOUNDS.end.y + 10), Vector2(BOUNDS.size.x + 20, 22)), false)
	navigation.region = Rect2i(0, 0, 239, 160)
	navigation.cell_size = Vector2(NAV_CELL, NAV_CELL)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	set_region(0)

func rebuild_layout() -> void :
	for body in layout_bodies:
		remove_child(body)
		body.queue_free()
	layout_bodies.clear()
	walls = WALLS.duplicate()
	interiors = SOLID_FURNITURE.duplicate()
	if region == 0:
		walls = walls.slice(0, 14)
		if apartment_floor > 0:
			walls.append_array([Rect2(1004, 368, 52, 12), Rect2(958, 222, 8, 80), 
				Rect2(1173, 222, 9, 73), Rect2(1173, 340, 9, 28)])
		interiors = interiors.slice(0, 4)
		if apartment_floor > 0:
			interiors.append_array(MIGUEL_UPPER_FURNITURE)
		else:
			interiors.append_array([Rect2(858, 234, 63, 21), Rect2(1087, 225, 70, 38), Rect2(1227, 240, 56, 22)])
	elif region == 1:
		interiors = interiors.slice(0, 4) + PHARMACY_SHELVES
		walls.remove_at(11)
		walls.append_array([Rect2(1300, 222, 20, 53), Rect2(1300, 329, 20, 48)])
	elif region == 2:
		walls = [
			Rect2(830, 84, 690, 16), Rect2(830, 100, 19, 269), Rect2(1501, 100, 19, 269), 
			Rect2(830, 367, ENTRANCES[1].x - HOSPITAL_DOOR_WIDTH / 2.0 - 830, 13),
			Rect2(ENTRANCES[1].x + HOSPITAL_DOOR_WIDTH / 2.0, 367, HOSPITAL.end.x - ENTRANCES[1].x - HOSPITAL_DOOR_WIDTH / 2.0, 13), 
			Rect2(849, 208, 135, 9), Rect2(1035, 208, 225, 9), Rect2(1310, 208, 191, 9), 
			Rect2(1148, 100, 12, 108)]
		if hospital_floor > 0:
			walls.append(Rect2(ENTRANCES[1].x - HOSPITAL_DOOR_WIDTH / 2.0, 367, HOSPITAL_DOOR_WIDTH, 13))
		var layouts: = [HOSPITAL_GROUND, HOSPITAL_UPPER, HOSPITAL_WARD]
		interiors = layouts[hospital_floor]
	if region == 2 and hospital_floor == 0:
		if mall_floor in [0, 2]:
			walls = [Rect2(830, 598, 690, 14), Rect2(830, 612, 14, 265), Rect2(1506, 612, 14, 265), Rect2(844, 863, 662, 14)]
			interiors = mall_fixtures()
			if mall_floor == 0:
				interiors.append_array(MALL_PARKING_PILLARS)
		else:
			walls.append_array([Rect2(830, 598, 190, 14), Rect2(1080, 598, 440, 14), Rect2(830, 612, 14, 265), Rect2(1506, 612, 14, 265), Rect2(844, 863, 160, 14), Rect2(1060, 863, 446, 14)])
			interiors = interiors + mall_fixtures(1)
		if mall_floor != 0:
			for shop: Array in MALL_SHOPS[2 if mall_floor == 2 else 1]:
				walls.append_array(shop_walls(shop))
		interiors = interiors + [Rect2(1321, 610, 46, 33)]
	if has_district():
		walls.append_array(district_barriers())
	if region == 5:
		interiors = interiors + WORKSHOP_ISLANDS
	if has_branch():
		walls.append_array(branch_walls())
	else:
		layout_bodies.append(add_obstacle(Rect2(26, ORIGINAL_SOUTH + 10, 1848, 22), false))
	navigation.update()
	navigation.fill_solid_region(navigation.region, false)
	for rect: Rect2 in walls:
		layout_bodies.append(add_obstacle(rect, true))
		mark_nav(rect)
	for rect: Rect2 in interiors:
		layout_bodies.append(add_obstacle(rect, false))
		mark_nav(rect)
	if mall_floor < 0 and apartment_floor == 0 and hospital_floor == 0:
		var foot: Vector2 = REGION_ART_FEET[region]
		var width: float = REGION_ART_WIDTHS[region] * 0.68
		var base: = Rect2(foot.x - width * 0.5, foot.y - 8.0, width, 10.0)
		layout_bodies.append(add_obstacle(base, false))
		mark_nav(base)
	if region == 2 and hospital_floor == 0 and mall_floor in [-1, 1]:
		for rect in [FUEL_PUMPS, GENERATOR_BODY, Rect2(AMBULANCE_AT, AMBULANCE_SIZE)]:
			layout_bodies.append(add_obstacle(rect, false))
			mark_nav(rect)
	if region in BrumaLandscape.POND_REGIONS:
		var water := StaticBody2D.new()
		water.collision_mask = 0
		add_child(water)
		var shoreline := CollisionPolygon2D.new()
		shoreline.polygon = PackedVector2Array(BrumaLandscape.POND_OUTLINE)
		water.add_child(shoreline)
		layout_bodies.append(water)
		for y in range(floori(705.0 / NAV_CELL), ceili(923.0 / NAV_CELL)):
			for x in range(floori(1240.0 / NAV_CELL), ceili(1850.0 / NAV_CELL)):
				var cell := Vector2i(x, y)
				if navigation.region.has_point(cell) and BrumaLandscape.is_pond_water(navigation.get_point_position(cell), 13.0):
					navigation.set_point_solid(cell)
	if region == 14:
		var quay: = Rect2(36, 691, 1828, 24)
		layout_bodies.append(add_obstacle(quay, false))
		mark_nav(quay)
	for border in [Rect2(0, 0, 36, 1290), Rect2(1864, 0, 55, 1290), Rect2(0, 0, 1920, 45), Rect2(0, playable_bounds().end.y, 1920, 400)]:
		mark_nav(border, 0.0)
	if region == 0:
		for i in range(PARKED_CARS.size()):
			mark_nav(Rect2(PARKED_CARS[i], PARKED_SIZES[i]))
		var post_counter: = Rect2(POST + Vector2(-19, -31), Vector2(86, 20))
		layout_bodies.append(add_obstacle(post_counter, false))
		mark_nav(post_counter)

func mark_nav(rect: Rect2, clearance: float = 11.0) -> void :
	var padded: = rect.grow(clearance)
	var first: = Vector2i((padded.position / NAV_CELL).ceil())
	var last: = Vector2i((padded.end / NAV_CELL).floor())
	var grid: = Rect2i(first, last - first + Vector2i.ONE).intersection(navigation.region)
	if grid.has_area():
		navigation.fill_solid_region(grid)

func nearest_nav_cell(at: Vector2, within: Rect2 = BOUNDS) -> Vector2i:
	var center: = Vector2i((at / NAV_CELL).round())
	var closest: = Vector2i(-1, -1)
	var best: = INF
	for y in range(-2, 3):
		for x in range(-2, 3):
			var cell: = center + Vector2i(x, y)
			if not navigation.region.has_point(cell) or navigation.is_point_solid(cell):
				continue
			var position_on_grid: = navigation.get_point_position(cell)
			if not within.has_point(position_on_grid):
				continue
			var distance: = at.distance_squared_to(position_on_grid)
			if distance < best:
				closest = cell
				best = distance
	return closest

func draw_pond(rng: RandomNumberGenerator) -> void:
	var outline := PackedVector2Array(BrumaLandscape.POND_OUTLINE)
	for shore in Geometry2D.offset_polygon(outline, 8.0, Geometry2D.JOIN_ROUND):
		draw_pond_surface(shore, Materials.EARTH, Color("#716a54"))
	draw_pond_surface(outline, Materials.WATER, Color("#a5c3c0"))
	for i in range(120):
		var spot := Vector2(rng.randf_range(1260, 1830), rng.randf_range(723, 911))
		if BrumaLandscape.is_pond_water(spot) and BrumaLandscape.is_pond_water(spot + Vector2(16, 0)):
			draw_line(spot, spot + Vector2(16, 0), Color(0.47, 0.7, 0.71, 0.16))


func draw_pond_surface(outline: PackedVector2Array, material: int, tint: Color) -> void:
	var uv := PackedVector2Array()
	for point in outline:
		uv.append((point - Vector2(1220, 690)) / Vector2(655, 245))
	draw_polygon(outline, PackedColorArray([tint]), uv, Materials.texture(material))


func restore_pond_position(at: Vector2) -> Vector2:
	if region in BrumaLandscape.POND_REGIONS and BrumaLandscape.is_pond_water(at, 14.0):
		# Older saves could be written inside the pond.
		return Vector2(at.x, 700)
	return at


func restore_mall_position(at: Vector2) -> Vector2:
	if not MALL_ROOM.has_point(at):
		return MALL_UP
	for obstacles in [walls, interiors]:
		for obstacle: Rect2 in obstacles:
			if obstacle.grow(10.0).has_point(at):
				var cell: = nearest_nav_cell(at, MALL_ROOM.grow(-10.0))
				return navigation.get_point_position(cell) if cell.x >= 0 else MALL_UP
	return at

func has_district() -> bool:
	return DISTRICTS.has(region)


func district_footprint(slot: int) -> Rect2:
	return Rect2(DISTRICTS[region][slot + 2], DISTRICT_SIZE)


func district_door(slot: int) -> Vector2:
	var bounds: = district_footprint(slot)
	return Vector2(bounds.get_center().x, bounds.end.y)


func district_barriers() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for slot in range(2):
		var box: = district_footprint(slot)
		var x: = box.position.x
		var y: = box.position.y
		var right: = box.end.x
		var bottom: = box.end.y
		result.append_array([
			Rect2(x, y, box.size.x, 9.0), 
			Rect2(x, y + 9.0, 9.0, 40.0), Rect2(x, y + 87.0, 9.0, 25.0), 
			Rect2(right - 9.0, y + 9.0, 9.0, 103.0), 
			Rect2(x + 9.0, bottom - 9.0, (box.size.x - DISTRICT_DOOR_WIDTH) / 2.0 - 9.0, 9.0),
			Rect2(box.get_center().x + DISTRICT_DOOR_WIDTH / 2.0, bottom - 9.0, (box.size.x - DISTRICT_DOOR_WIDTH) / 2.0 - 9.0, 9.0), 
		])
	return result


func restore_district_position(at: Vector2) -> Vector2:
	if not has_district() or not district_barriers().any( func(wall: Rect2): return wall.grow(10.0).has_point(at)):
		return at
	var bounds: = playable_bounds()
	var closest: = at
	var distance: = INF
	var origin: = Vector2i((at / NAV_CELL).round())
	for y in range(-9, 10):
		for x in range(-9, 10):
			var cell: = origin + Vector2i(x, y)
			if not navigation.region.has_point(cell) or navigation.is_point_solid(cell):
				continue
			var position: = navigation.get_point_position(cell)
			var score: = at.distance_squared_to(position)
			if score < distance and bounds.has_point(position):
				distance = score
				closest = position
	return closest


func has_branch() -> bool:
	return BRANCHES.has(region)


func playable_bounds() -> Rect2:
	return BOUNDS if has_branch() else Rect2(BOUNDS.position, Vector2(BOUNDS.size.x, ORIGINAL_SOUTH - BOUNDS.position.y))


func branch_paths() -> Array[Rect2]:
	var east: float = BRANCHES[region][2]
	return [
		Rect2(BRANCH_WEST - 34, 785, 68, 362), Rect2(east - 34, 785, 68, 412), 
		Rect2(BRANCH_WEST - 34, 1104, 506 - BRANCH_WEST, 64), 
		Rect2(429, 1150, 68, 79), Rect2(429, 1170, 1471, 59), 
		Rect2(724, 1052, 128, 115), Rect2(845, 1066, east - 809, 68), 
	]


func branch_walls() -> Array[Rect2]:
	var east: float = BRANCHES[region][2]
	var offset: = 52.0 * (region % 3)
	return [
		Rect2(36, 899, BRANCH_WEST - 94, 24), 
		Rect2(BRANCH_WEST + 58, 899, east - BRANCH_WEST - 116, 24), 
		Rect2(east + 58, 899, BOUNDS.end.x - east - 58, 24), 
		Rect2(515 + offset, 976, 206, 80), 
		Rect2(940 + offset, 990, 86, 45), 
		Rect2(551, 1101, 142, 59), 
		Rect2(887, 1146, 124, 19), 
		Rect2(741, 1055, 96, 13), 
		Rect2(741, 1068, 12, 72), 
		Rect2(825, 1068, 12, 72), 
	]


func branch_register() -> Vector2:
	return Vector2(BRANCH_WEST + 31, 849)


func draw_branch() -> void :
	var branch: Array = BRANCHES[region]
	var hue: Color = branch[3]
	Materials.paint(self, Rect2(0, 920, 1900, 360), Materials.GRASS, hue.lightened(0.25))
	for trail: Rect2 in branch_paths():
		Materials.paint(self, trail, Materials.EARTH, hue.lerp(Color("#c5ad89"), 0.62))
	var rng: = RandomNumberGenerator.new()
	rng.seed = 1909 + region * 29
	var paths: = branch_paths()
	for i in range(165):
		var at: = Vector2(rng.randf_range(38, 1862), rng.randf_range(930, 1232))
		var on_path: = false
		for trail: Rect2 in paths:
			if trail.has_point(at):
				on_path = true
				break
		if on_path:
			draw_line(at, at + Vector2(6, -1), Color(hue.darkened(0.4), 0.39))
		else:
			draw_line(at, at + Vector2(-4, -7), Color(hue.lightened(0.24), 0.65), 2)
			draw_line(at, at + Vector2(3, -9), Color(hue.darkened(0.3), 0.65))
	for obstacle: Rect2 in branch_walls():
		draw_branch_wall(obstacle, hue)
	Materials.paint(self, Rect2(753, 1068, 72, 72), Materials.WOOD, Color("#aea087"))
	furniture(Rect2(BRANCH_CACHE - Vector2(11, 20), Vector2(23, 14)), Color("#795b38"))
	furniture(Rect2(branch_register() - Vector2(8, 18), Vector2(16, 13)), Color("#646e60"))
	draw_rect(Rect2(branch_register() - Vector2(5, 17), Vector2(10, 6)), Color("#d0bd96"))
	landmark(Vector2(BRANCH_WEST - 57, 883), branch[0], Color("#ebd4a3"))
	route_sign(Vector2(731, 1167), branch[1], Color("#ebd4a3"))
	landmark(Vector2(1690, 1160), "SAÍDA DE SERVIÇO  →", Color("#ebd4a3"))
	if region == 3:
		draw_mill_relay()
	elif region == 5:
		furniture(Rect2(WORKSHOP_REGISTER - Vector2(13, 23), Vector2(27, 16)), Color("#59666a"))
		draw_rect(Rect2(WORKSHOP_REGISTER - Vector2(9, 21), Vector2(19, 8)), Color("#e5d4a0"))
		landmark(WORKSHOP_REGISTER - Vector2(30, 30), "MANUTENÇÃO", Color("#e5d4a0"))


func draw_branch_wall(bounds: Rect2, hue: Color) -> void:
	var shadow := Rect2(bounds.position + Vector2(4, 6), bounds.size)
	draw_rect(shadow, Color("#17221d97"))
	Materials.paint(self, bounds, Materials.STONE, hue.lerp(Color("#a9a69a"), 0.6))
	var mortar := Color("#343d35")
	var cap := Color("#b4b1a0")
	for row in range(ceili(bounds.size.y / 10.0)):
		var y := bounds.position.y + row * 10.0
		draw_line(Vector2(bounds.position.x, y), Vector2(bounds.end.x, y), Color(mortar, 0.82), 1.5)
		for seam in range(14 + row % 2 * 11, int(bounds.size.x) - 3, 24):
			var x := bounds.position.x + seam
			var depth := minf(10.0, bounds.end.y - y)
			draw_line(Vector2(x, y), Vector2(x - 1, y + depth), Color(mortar, 0.8), 1.5)
			draw_line(Vector2(x + 2, y + 2), Vector2(minf(x + 19, bounds.end.x), y + 2), Color(cap, 0.53))
	draw_line(bounds.position + Vector2(0, 1), Vector2(bounds.end.x, bounds.position.y + 1), Color(cap, 0.7), 2)
	draw_line(Vector2(bounds.position.x, bounds.end.y - 2), bounds.end - Vector2(0, 2), mortar, 3)


func draw_mill_relay() -> void :
	var cable: = PackedVector2Array([branch_register() + Vector2(0, 5), Vector2(340, 890), 
		Vector2(340, 1111), Vector2(451, 1111), Vector2(451, 1207), Vector2(1133, 1207), MILL_RELAY])
	draw_polyline(cable, Color("#262523"), 4.0, true)
	draw_polyline(cable, Color("#ba9360"), 1.5, true)
	for x in range(495, 1128, 41):
		draw_rect(Rect2(x, 1204, 5, 6), Color("#302e27"))
	var at: = MILL_RELAY
	draw_set_transform(at)
	draw_colored_polygon(PackedVector2Array([Vector2(-19, -6), Vector2(15, -9), Vector2(37, 10), Vector2(-9, 16)]), Color("#151b1b8c"))
	Materials.paint(self, Rect2(-20, -23, 40, 28), Materials.CONCRETE, Color("#929c8c"))
	furniture(Rect2(-16, -24, 32, 24), Color("#526468"))
	draw_rect(Rect2(-11, -21, 22, 8), Color("#162a29"))
	draw_line(Vector2(-9, -17), Vector2(7, -17), Color("#82d7ac"), 2)
	draw_line(Vector2(11, -25), Vector2(11, -60), Color("#31393d"), 4, true)
	draw_line(Vector2(-4, -54), Vector2(29, -59), Color("#9baaad"), 2, true)
	for x in [-2, 9, 20, 28]:
		var antenna: = Vector2(x, -55 - (x + 2) * 0.15)
		draw_line(antenna + Vector2(0, -6), antenna + Vector2(0, 6), Color("#a6aaa1"), 1, true)
	for radius in [14.0, 9.0, 5.0]:
		draw_circle(Vector2(12, -59), radius, Color("#ffb96026"), true, -1.0, true)
	draw_circle(Vector2(12, -59), 2.8, Color("#ffe4a3"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)



func route(from: Vector2, to: Vector2) -> PackedVector2Array:
	var bounds: = playable_bounds()
	var start: = nearest_nav_cell(from, bounds)
	var end: = nearest_nav_cell(to, bounds)
	if start.x < 0 or end.x < 0:
		return PackedVector2Array()
	return navigation.get_point_path(start, end)

func guidance_segment_clear(from: Vector2, to: Vector2) -> bool:
	var corridor: = Rect2(from, to - from).abs().grow(10.0)
	for obstacles in [walls, interiors]:
		for obstacle: Rect2 in obstacles:
			if not corridor.intersects(obstacle):
				continue
			var bounds: = obstacle.grow(8.0)
			if bounds.has_point(from) or bounds.has_point(to):
				return false
			var north_east: = Vector2(bounds.end.x, bounds.position.y)
			var south_west: = Vector2(bounds.position.x, bounds.end.y)
			if Geometry2D.segment_intersects_segment(from, to, bounds.position, north_east) != null\
			or Geometry2D.segment_intersects_segment(from, to, north_east, bounds.end) != null\
			or Geometry2D.segment_intersects_segment(from, to, bounds.end, south_west) != null\
			or Geometry2D.segment_intersects_segment(from, to, south_west, bounds.position) != null:
				return false
	return true

func grip(at: Vector2, wet: float, grass: float) -> float:
	if region in BrumaLandscape.POND_REGIONS and BrumaLandscape.is_pond_water(at):
		return wet
	if region == 0 and Rect2(18, 594, 554, 159).has_point(at):
		return grass
	if region != 6 and hospital_floor == 0 and at.y >= 406.0 and at.y <= 543.0:
		return lerpf(1.0, wet, surface_wetness * 0.72)
	return 1.0

func sheltered_at(at: Vector2) -> bool:
	if mall_floor >= 0: return true
	for index in range(first_building_slot(), roofs.size()):
		var roof: = roofs[index]
		if roof.footprint.grow(-8.0).has_point(at):
			return true
	return region == 2 and hospital_floor == 0 and PUMP_COVER.has_point(at)

func first_building_slot() -> int:
	return 1 if region == 2 else 0

func active_entrances() -> Array:
	if mall_floor >= 0: return []
	if region == 0 and apartment_floor > 0:
		return []
	return ENTRANCES.slice(first_building_slot()) if hospital_floor == 0 else []

func add_obstacle(rect: Rect2, casts_shadow: bool) -> StaticBody2D:
	var body: = StaticBody2D.new()
	body.collision_mask = 0
	body.position = rect.get_center()
	add_child(body)
	var collision: = CollisionShape2D.new()
	var shape: = RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	if not casts_shadow:
		return body
	var caster: = LightOccluder2D.new()
	var outline: = OccluderPolygon2D.new()
	var half: = rect.size / 2
	outline.polygon = PackedVector2Array([ - half, Vector2(half.x, - half.y), half, Vector2( - half.x, half.y)])
	caster.occluder = outline
	body.add_child(caster)
	return body


func set_region(index: int, floor_index: int = 0, residence_floor: int = 0, shopping_floor: int = -1) -> void :
	var desired: = floor_index if index == 2 else 0
	var residence: = residence_floor if index == 0 else 0
	var shop: = shopping_floor if index == 2 else -1
	var changed: = mall_floor != shop or region != index or desired != hospital_floor or residence != apartment_floor or layout_bodies.is_empty()
	if region != index:
		surface_wetness = 0.0
	region = index
	mall_roof.visible = index == 2 and desired == 0 and shop == 1
	reveal_mall(shop == 1, true)
	mall_floor = shop
	hospital_floor = desired
	apartment_floor = residence
	campfire.visible = region in [3, 4, 5, 8, 11] and hospital_floor == 0
	for body in parked_bodies:
		body.collision_layer = 1 if region == 0 and apartment_floor == 0 else 0
	if changed:
		rebuild_layout()
		landscape.populate(region, hospital_floor)
		refresh_vehicles()
	decor.region = index
	decor.visible = mall_floor in [-1, 1] and hospital_floor == 0 and apartment_floor == 0
	landscape.visible = mall_floor in [-1, 1] and apartment_floor == 0
	decor.detailed_trees = not landscape.trees.is_empty()
	interior_visible = false
	interior_lights.queue_redraw()
	decor.queue_redraw()
	var tone := Color(COLORS[region]).lightened(0.24).lerp(Color("#b1b2a5"), 0.35)
	var primary: = Roof.HOUSE if region in [0, 1, 3, 4, 7, 8] else Roof.WORKSHOP
	roofs[0].configure(BUILDINGS[0], primary, ENTRANCES[0].x, tone, 47.0)
	roofs[0].use_atlas_door = region == 0
	if region == 2:
		roofs[0].inside = false
		roofs[0].set_process(false)
		roofs[0].set_opacity(0.0)
	var annex: int = {0: Roof.HOUSE, 1: Roof.PHARMACY, 2: Roof.HOSPITAL, 3: Roof.GUARD, 
		4: Roof.GUARD, 5: Roof.WORKSHOP, 6: Roof.GUARD, 7: Roof.HOUSE, 8: Roof.GUARD, 
		10: Roof.HOSPITAL, 13: Roof.WORKSHOP, 14: Roof.WORKSHOP}.get(region, Roof.SERVICE)
	roofs[1].configure(HOSPITAL if region == 2 else BUILDINGS[1], annex, ENTRANCES[1].x, tone, HOSPITAL_DOOR_WIDTH if region == 2 else 52.0)
	roofs[1].use_atlas_door = region in [0, 1, 2]
	roofs[1].visible = mall_floor in [-1, 1]
	for slot in range(district_roofs.size()):
		var roof: = district_roofs[slot]
		if has_district():
			var style: = Roof.WORKSHOP if slot == 1 or region == 5 else Roof.HOUSE if region in [3, 12] else Roof.SERVICE
			roof.configure(district_footprint(slot), style, district_door(slot).x, DISTRICTS[region][4], DISTRICT_DOOR_WIDTH)
			roof.use_atlas_door = true
			roof.sign_offset = Vector2(12, 42)
			roof.set_opacity(1.0)
		else:
			roof.set_process(false)
			roof.set_opacity(0.0)
	refresh_facade_signs()
	queue_redraw()

func set_daylight(amount: float) -> void :
	var band: = roundi(clampf(amount, 0.0, 1.0) * 12.0)
	if band == daylight_band:
		return
	daylight_band = band
	queue_redraw()


func refresh_facade_signs() -> void:
	roofs[1].sign_text = localize.call("HOSPITAL / RECEÇÃO") if region == 2 and localize.is_valid() else ""
	roofs[1].queue_redraw()
	for slot in district_roofs.size():
		var roof := district_roofs[slot]
		roof.sign_text = localize.call(DISTRICTS[region][slot]) if has_district() and localize.is_valid() else ""
		roof.queue_redraw()


func player_draw_order(at: Vector2) -> int:
	for body in vehicle_bodies:
		if Rect2(body.position.x - 12, body.end.y, body.size.x + 24, 94.0).has_point(at):
			return VEHICLE_DRAW_LAYER + 1
	for roof: Roof in roofs + district_roofs:
		if not roof.visible:
			continue
		var front: = Rect2(roof.footprint.position.x, roof.footprint.end.y - 5.0, roof.footprint.size.x, 62.0)
		if front.has_point(at):
			return 5
	return 0

func clear_vehicle_spawn(at: Vector2) -> Vector2:
	for body in vehicle_bodies:
		if body.grow(10.0).has_point(at):
			return Vector2(at.x, body.end.y + 13.0)
	return at


func follow_player(at: Vector2, immediate: bool = false) -> void :
	landscape.player_at = at
	for index in range(first_building_slot(), roofs.size()):
		roofs[index].reveal(at, immediate)
	if has_district():
		for roof in district_roofs:
			roof.reveal(at, immediate)
	var showing: = region in [1, 2] and roofs[1].inside
	if showing != interior_visible:
		interior_visible = showing
		interior_lights.queue_redraw()
	set_process(showing or waterfront_motion or campfire.visible or mall_floor >= 0)

func _process(delta: float) -> void :
	if mall_floor >= 0:
		mall_time += delta
		queue_redraw()
	if interior_visible or campfire.visible:
		interior_clock += delta
		var frame: = int(interior_clock * 12.0)
		if frame != interior_frame:
			interior_frame = frame
			interior_lights.queue_redraw()
			if campfire.visible:
				campfire.queue_redraw()
	if waterfront_motion:
		water_time += delta
		var frame: = int(water_time * 15.0)
		if frame != water_frame:
			water_frame = frame
			waterfront.queue_redraw()

func draw_interior_lights() -> void :
	if not interior_visible:
		return
	var wave: = 0.55 + 0.45 * sin(interior_clock * 3.0)
	if region == 1:
		interior_lights.draw_rect(Rect2(884, 300, 11, 5), Color(0.35, 0.86, 0.77, wave))
	elif hospital_floor == 1 and hospital_power:
		interior_lights.draw_circle(Vector2(1281, 146), 13, Color(0.28, 0.76, 0.84, wave * 0.26))
		var beam: = fposmod(interior_clock * 17.0, 28.0)
		interior_lights.draw_line(Vector2(1268, 131 + beam), Vector2(1293, 131 + beam), Color(0.48, 0.92, 0.94, 0.5), 1.0, true)

func draw_campfire() -> void :
	var age: = float(interior_frame) / 12.0 if not landscape.reduced_motion else 0.0
	for i in range(3):
		var phase: = fposmod(age * 0.85 + i * 0.33, 1.0)
		var tip: = Vector2(sin(age * 7.0 + i) * 3.0, -11.0 - phase * 7.0)
		campfire.draw_colored_polygon(PackedVector2Array([Vector2(-5 + i * 2, 1), tip, Vector2(6 - i, 1)]), 
			Color("#e49b59") if i == 0 else Color(1.0, 0.78, 0.48, 0.8 - phase * 0.4))
		if not landscape.reduced_motion:
			campfire.draw_rect(Rect2(Vector2(sin(age * 2.0 + i) * 6.0, -18.0 - phase * 17.0), Vector2(2, 2)), Color(0.95, 0.72, 0.44, 1.0 - phase))


func _draw() -> void :
	var tint: = Color(COLORS[region]).lerp(Color("#34433a"), 0.38)
	if mall_floor in [0, 2]:
		draw_rect(Rect2(0, 0, 1900, 950), Color("#152026"))
		draw_mall()
		return
	if region == 0 and apartment_floor > 0:
		draw_rect(Rect2(0, 0, 1900, 950), Color("#111c20"))
		buildings(tint)
		return
	if region == 2 and hospital_floor > 0:
		draw_rect(Rect2(0, 0, 1900, 950), Color("#15232d"))
		buildings(tint)
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = 912 + region * 137
	draw_rect(Rect2(0, 0, 1900, 950), tint)
	var ground: = Materials.GRASS
	if region in [6, 9, 10, 13]:
		ground = Materials.CONCRETE
	elif region in [11, 12, 14]:
		ground = Materials.COURTYARD
	Materials.paint(self, Rect2(0, 0, 1900, 950), ground, Color(0.75, 0.81, 0.78).lerp(tint.lightened(0.48), 0.3) if ground != Materials.GRASS else Color(0.88, 0.94, 0.9).lerp(tint.lightened(0.5), 0.39))
	if region == 0:
		draw_sidewalk(Rect2(0, 378, 1900, 26), 400)
		draw_sidewalk(Rect2(0, 544, 1900, 28), 545)
	else:
		Materials.paint(self, Rect2(0, 389, 1900, 172), Materials.STONE, Color(0.55, 0.6, 0.56))
	Materials.paint(self, Rect2(0, 404, 1900, 140), Materials.ROAD, Color(0.83, 0.87, 0.86))
	for x in range(12, 1890, 85):
		draw_line(Vector2(x, 470), Vector2(x + 43, 470), Color("#8a8167"), 2)
		draw_line(Vector2(x + 10, 470), Vector2(x + 15, 470), Color("#46443c"), 1)
	draw_ground_detail(rng, tint)
	if region == 1:

		draw_colored_polygon(PackedVector2Array([Vector2(636, 448), Vector2(1088, 444), Vector2(1164, 530), Vector2(1072, 542), Vector2(671, 536)]), Color("#3539379c"))
		for i in range(8):
			var y: = 411 + i * 16
			draw_rect(Rect2(1011, y, 36, 6), Color("#b4b4a07d"))
			draw_line(Vector2(1020 + i % 3 * 6, y), Vector2(1024 + i % 3 * 6, y + 5), Color("#515654"))
		for drain_x in [958, 1080]:
			draw_rect(Rect2(drain_x, 398, 22, 6), Color("#313d3c"))
			for dx in range(2, 20, 4):
				draw_line(Vector2(drain_x + dx, 399), Vector2(drain_x + dx, 403), Color("#7f8680"))
	if region == 0:
		for i in range(8):
			draw_rect(Rect2(562, 409 + i * 16, 52, 6), Color("#acaa92"))
		Materials.paint(self, Rect2(18, 594, 554, 159), Materials.GRASS, Color(0.92, 0.98, 0.83))
		draw_line(Vector2(22, 610), Vector2(565, 610), Color("#677563"), 4)
		draw_clothesline()
	elif region in BrumaLandscape.POND_REGIONS:
		draw_pond(rng)
	elif region == 6:
		for y in [431, 515]:
			draw_line(Vector2(0, y), Vector2(1900, y), Color("#877d68"), 4)
		for x in range(8, 1900, 25):
			draw_line(Vector2(x, 425), Vector2(x, 522), Color("#5d5646"), 3)

	if has_branch():
		draw_branch()
	buildings(tint)
	if has_district():
		draw_district()
	draw_puddle_reflections()
	if region == 0:
		for i in range(PARKED_CARS.size()):
			draw_vehicle_shadow(Rect2(PARKED_CARS[i], PARKED_SIZES[i]))
	draw_portugal_details()
	if region == 2:
		draw_hospital_utilities()
		draw_mall()
	if region == 14:
		draw_porto_waterfront()
	if region == 4:
		draw_refuge()
	draw_region_landmark()
	draw_wayfinding()
	match region:
		0:
			draw_mirante_details()
		1:
			draw_pharmacy_window(Vector2(1119, 374))
			draw_clinic_entry(Vector2(1030, 380), Color("#5aa48c"), false)
			landmark(Vector2(968, 395), "FARMÁCIA", Color("#65cad2"))
			draw_rect(Rect2(952, 395, 4, 14), Color("#65cad2"))
			draw_rect(Rect2(947, 400, 14, 4), Color("#65cad2"))
			landmark(Vector2(1331, 305), "SAÍDA DE SERVIÇO", Color("#a8e1c9"))
		2:
			draw_clinic_entry(Vector2(1030, 380), Color("#89b5a8") if hospital_power else Color("#637c7c"), true)
			for y in range(425, 474, 12):
				draw_rect(Rect2(1014, y, 35, 6), Color("#b2c7af"))
		3:
			landmark(Vector2(960, 416), "POSTO DA GUARDA", Color("#e0d6a5"))
		6:
			var booth: = Rect2(742, 444, 26, 34)
			furniture(booth, Color("#536764"))
			draw_rect(booth.grow(-4), Color("#293738"))
			for slot in range(5):
				draw_line(Vector2(748, 451 + slot * 2), Vector2(761, 451 + slot * 2), Color("#86918a"))
			draw_circle(Vector2(755, 468), 2, Color("#dfae7d"))
			var cable: = PackedVector2Array([Vector2(1020, 549), Vector2(1055, 550), Vector2(1084, 567), Vector2(1152, 568), Vector2(1188, 580)])
			draw_polyline(cable, Color("#40372e"), 4)
			draw_polyline(cable, Color("#ba8960"), 2)
			furniture(Rect2(1005, 540, 28, 15), Color("#697d79"))
			draw_rect(Rect2(1011, 543, 12, 6), Color("#c8c0a3"))
			draw_line(Vector2(1014, 546), Vector2(1020, 546), Color("#756f60"))
			for x in range(913, 1190, 46):
				var at: = Vector2(x, 537)
				draw_polyline(PackedVector2Array([at + Vector2(-4, -4), at, at + Vector2(-4, 4)]), Color("#e5e3d6"), 2, true)
			for x in [942, 1000, 1058, 1116, 1174]:
				draw_line(Vector2(x, 567), Vector2(x + 26, 577), Color("#bdd3cf"), 2)

func draw_clinic_entry(at: Vector2, paint: Color, hospital_entry: bool) -> void :
	var width: = 116.0 if hospital_entry else 81.0
	draw_rect(Rect2(at + Vector2( - width * 0.5 + 6, 2), Vector2(width, 10)), Color(0.07, 0.13, 0.15, 0.58))
	draw_rect(Rect2(at + Vector2( - width * 0.5, -12), Vector2(width, 14)), paint.darkened(0.35))
	draw_rect(Rect2(at + Vector2( - width * 0.5, -12), Vector2(width, 3)), paint)
	for direction in [-1, 1]:
		var support: = at + Vector2(direction * (width * 0.5 - 4.0), 2)
		draw_rect(Rect2(support, Vector2(3, 11)), paint.darkened(0.43))
	if not hospital_entry:
		for i in range(3):
			var step_width: = 42 + i * 6
			draw_rect(Rect2(at.x - step_width / 2.0, at.y + 11 + i * 3, step_width, 3), Color("#888a77").darkened(i * 0.1))
		for dx in [-26, 26]:
			draw_rect(Rect2(at + Vector2(dx, 0), Vector2(4, 9)), Color("#f3ddae"))
	if hospital_entry and hospital_power:
		draw_rect(Rect2(at + Vector2(-19, -5), Vector2(38, 3)), Color("#c7ffdb"))

func draw_pharmacy_window(at: Vector2) -> void :
	draw_rect(Rect2(at + Vector2(-2, -8), Vector2(91, 13)), Color("#243b3d"))
	draw_rect(Rect2(at + Vector2(1, -6), Vector2(84, 8)), Color("#548981"))
	for x in [9, 29, 49, 69]:
		draw_line(at + Vector2(x, -6), at + Vector2(x, 2), Color("#304f4c"), 2)
	draw_line(at + Vector2(49, 0), at + Vector2(64, -6), Color("#94c0b3"), 1)
	draw_rect(Rect2(at + Vector2(11, 6), Vector2(68, 3)), Color("#384844"))
	draw_rect(Rect2(at + Vector2(17, 9), Vector2(53, 3)), Color("#455349"))

	for side in [-1, 1]:
		var edge: = at + Vector2(42 + side * 48, 0)
		draw_rect(Rect2(edge, Vector2(3, 10)), Color("#53645b"))
		draw_rect(Rect2(edge - Vector2(1, 2), Vector2(5, 3)), Color("#e5c595"))

	draw_rect(Rect2(at + Vector2(-19, 12), Vector2(35, 12)), Color("#948e7d"))
	furniture(Rect2(at + Vector2(0, 8), Vector2(20, 9)), Color("#806648"))
	draw_cups(at + Vector2(5, 11))
	furniture(Rect2(at + Vector2(14, 20), Vector2(9, 8)), Color("#716653"))

func draw_cups(at: Vector2) -> void :
	for i in range(2):
		var pos: = at + Vector2(i * 10, i * 2)
		draw_circle(pos, 3.8, Color("#6f9fa8") if i == 0 else Color("#ddd3b1"))
		draw_circle(pos, 2.0, Color("#584336"))
		draw_arc(pos + Vector2(3, 0), 2, - PI / 2, PI / 2, 6, Color("#c1bba4"), 1)


func draw_ground_detail(rng: RandomNumberGenerator, tint: Color) -> void :
	for i in range(520):
		var at: = Vector2(rng.randi_range(27, 1872), rng.randi_range(67, 920))
		if at.y > 386 and at.y < 580:
			continue
		var patch: = tint.lightened(0.13) if i % 3 == 0 else tint.darkened(0.15)
		draw_rect(Rect2(at, Vector2(rng.randi_range(2, 8), 2)), patch)
		if i % 4 == 0:
			draw_line(at + Vector2(3, 1), at + Vector2(4, -2), patch, 1.0)
	for i in range(88):
		var at: = Vector2(rng.randi_range(8, 1880), rng.randi_range(411, 537))
		var width: = rng.randi_range(4, 19)
		draw_polyline(PackedVector2Array([at, at + Vector2(width * 0.5, 2), at + Vector2(width, -1)]), Color("#353d3c"), 1)
	if region in [1, 3, 11, 12, 14]:
		Materials.paint(self, Rect2(60, 553, 1730, 28), Materials.STONE, Color(0.78, 0.81, 0.78))
	elif region in [4, 7, 8]:
		for i in range(140):
			var x: = rng.randi_range(80, 1820)
			var y: = 690.0 + sin(x * 0.007) * 19.0 + rng.randf_range(-15, 15)
			draw_rect(Rect2(x, y, rng.randi_range(2, 10), 2), Color("#8b795f").lerp(tint, rng.randf_range(0.3, 0.8)))

const WHALE_WALL: = Vector2(585, 684)
const WHALE_QUAY: = Vector2(1470, 675)

func draw_whale_mark(at: Vector2) -> void :
	draw_set_transform(at)
	var chalk: = Color("#d6ceb2")
	draw_polyline(PackedVector2Array([Vector2(-13, -3), Vector2(-10, -8), Vector2(-4, -9), Vector2(3, -7), Vector2(7, -3), Vector2(11, -5), Vector2(15, -9), Vector2(15, -4), Vector2(11, 0), Vector2(6, 1), Vector2(1, 4), Vector2(-6, 4), Vector2(-12, 1), Vector2(-13, -3)]), chalk, 1.5)
	draw_line(Vector2(-2, 1), Vector2(-4, 6), chalk, 2)
	draw_circle(Vector2(-8, -4), 1, Color("#344548"))
	draw_set_transform(Vector2.ZERO)

var backtrack_available: = false
var revisit_stop_visible: = false
var forward_available: = false
var transport_outcome: = 0

func show_forward_gate(enabled: bool) -> void :
	if enabled != forward_available:
		forward_available = enabled
		queue_redraw()

func draw_wayfinding() -> void :
	if region == 0:
		draw_defence_yard()
	if backtrack_available:
		for x in [57, 78, 99]:
			draw_line(Vector2(x, 455), Vector2(x, 487), Color("#c1bb857d"), 2, true)
		landmark(Vector2(64, 418), "←", Color("#cbd3ac"))
	if forward_available:
		for x in [1808, 1829, 1850]:
			draw_line(Vector2(x, 455), Vector2(x, 487), Color("#c1bb857d"), 2, true)
		landmark(Vector2(1712, 418), "→", Color("#cbd3ac"))
	if revisit_stop_visible and REVISIT_STOPS.has(region):
		var stop: Vector2 = REVISIT_STOPS[region]
		furniture(Rect2(stop + Vector2(-14, -24), Vector2(30, 11)), Color("#806e53"))
		draw_rect(Rect2(stop + Vector2(-3, -23), Vector2(8, 5)), Color("#f0d7a9"))
		var label_at := stop + (Vector2(22, -9) if region == 3 else Vector2(-32, -31))
		landmark(label_at, "POSTO DE APOIO", Color("#e0c58a"))
	if transport_outcome > 0 and TRANSPORT_STOPS.has(region):
		draw_transport_stop(TRANSPORT_STOPS[region])
	if region == 3:
		for y in range(321, 362, 8):
			draw_line(Vector2(1030, y), Vector2(1030, y + 4), Color("#cbbc936e"), 2, true)
		furniture(Rect2(1181, 268, 28, 12), Color("#7d7360"))
		furniture(Rect2(1228, 400, 23, 8), Color("#5e676a"))
	match region:
		1: route_sign(Vector2(1115, 394), "RESERVAS →", Color("#a5c9b8"))
		2:
			if not hospital_power:
				route_sign(Vector2(588, 556), "↓ COMBUSTÍVEL", Color("#e0c58a"))
				route_sign(Vector2(837, 452), "GERADOR ↑", Color("#e0c58a"))
			route_sign(Vector2(1055, 557), "↓ GALERIAS · PARQUE −1", Color("#a5c9b8"))
		4: route_sign(Vector2(609, 570), "↓ ACAMPAMENTO", Color("#e1c48f"))
		5: route_sign(Vector2(969, 797), "↓ PÁTIO SUL · MANUTENÇÃO", Color("#e0c58a"))
		9: route_sign(Vector2(1065, 393), "LABORATÓRIO · ARQUIVO ↑", Color("#b2cbcf"))
		13: route_sign(Vector2(1220, 389), "INTERCOMUNICADOR ↑", Color("#b2cbcf"))
		14: route_sign(Vector2(1122, 666), "RÁDIO DO ABRIGO ↓", Color("#e0c58a"))
	if region == 4: draw_whale_mark(WHALE_WALL)
	if region == 14: draw_whale_mark(WHALE_QUAY)
	var accent: = Color(COLORS_FOR_SIGNS[region])
	if region in [1, 2, 5, 6, 11, 12, 13]:
		var approach: = Vector2(1027, 432 if region == 2 else 411)
		draw_polyline(PackedVector2Array([approach + Vector2(-9, 6), approach, approach + Vector2(9, 6)]), accent, 3.0)
	if region == 7 and trail_marked:
		for i in range(5):
			var at: = Vector2(414 + i * 47, 547 - i * 5)
			draw_polyline(PackedVector2Array([at + Vector2(-4, 4), at, at + Vector2(6, 3)]), Color("#e6bc8b"), 2)
	if region == 5:
		draw_workshop_yard()
	if region == 6:
		Materials.paint(self, Rect2(612, 521, 755, 36), Materials.CONCRETE, Color("#888981"))
		draw_line(Vector2(612, 524), Vector2(1367, 524), Color("#dfc887"), 3)
		for x in range(620, 1360, 42):
			draw_line(Vector2(x, 532), Vector2(x, 554), Color("#666d69"))
		for x in [834, 1082, 1280]:
			for y in [540, 544, 548]:
				draw_rect(Rect2(x, y, 31, 3), Color("#745941"))
			for dx in [3, 25]:
				draw_rect(Rect2(x + dx, 551, 3, 4), Color("#414743"))
		draw_rect(Rect2(897, 488, 3, 30), Color("#50595a"))
		draw_circle(Vector2(898, 487), 10, Color("#25363b"))
		draw_circle(Vector2(898, 487), 8, Color("#d3c8ab"))
		draw_line(Vector2(898, 487), Vector2(898, 481), Color("#363b39"), 2)
		draw_line(Vector2(898, 487), Vector2(903, 490), Color("#363b39"), 2)
		for i in range(2):
			var panel: = Vector2(1480 + 80 * i, 485)
			furniture(Rect2(panel - Vector2(16, 6), Vector2(32, 12)), Color("#476365"))
			landmark(panel - Vector2(18, 16), "OESTE" if i == 0 else "LESTE", Color("#d1bea0"))
		draw_line(Vector2(1558, 492), Vector2(1579, 511), Color("#bd7b48"), 2)
		draw_station_equipment()
		for x in [816, 914, 1012, 1109]:
			draw_polyline(PackedVector2Array([Vector2(x, 570), Vector2(x + 5, 565), Vector2(x, 560)]), Color("#ffc183"), 2, true)
		furniture(Rect2(1072, 640, 33, 17), Color("#60747a"))
		draw_line(Vector2(1079, 647), Vector2(1096, 647), Color("#bbdbc7"), 2, true)
		if station_service_open:
			Materials.paint(self, Rect2(1100, 620, 104, 74), Materials.STONE, Color("#899a9a"))
			draw_line(Vector2(1111, 675), Vector2(1111, 622), Color("#9fc9c3"), 3)
			landmark(Vector2(1119, 658), "ACESSO DE SERVIÇO", Color("#c1ead6"))
	if region == 14:
		if quay_letter_light:
			draw_circle(QUAY_LETTER - Vector2(0, 21), 17, Color("#ffc36532"), true, -1.0, true)
			draw_circle(QUAY_LETTER - Vector2(0, 21), 3, Color("#ffeac4"), true, -1.0, true)
		furniture(Rect2(1180, 689, 25, 12), Color("#785d49"))
		draw_rect(Rect2(1186, 686, 13, 8), Color("#26383b"))
		draw_line(Vector2(1196, 686), Vector2(1200, 676), Color("#c3c4aa"))
		draw_circle(Vector2(1189, 689), 1.5, Color("#edc073"))
	if region == 14 and evacuation_supplied:
		landmark(Vector2(1199, 664), "ABRIGO DOS EVACUADOS", Color("#e4c695"))
		for x_at in [1220, 1253, 1286]:
			draw_rect(Rect2(x_at, 642, 22, 10), Color("#9b7450"))
	match region:
		4:
			draw_prop(7, Rect2(482, 674, 40, 29))
		11:
			for i in range(4):
				var at: = Vector2(851 + i * 6, 389 + i % 2 * 3)
				draw_rect(Rect2(at, Vector2(9, 6)), Color("#c1b695").darkened(i * 0.1))
				draw_line(at + Vector2(1, 2), at + Vector2(6, 2), Color("#80765f"))

func draw_prop(index: int, area: Rect2, tint: Color = Color.WHITE) -> void :
	draw_texture_rect_region(PROPS, area, PROP_CROPS[index], tint)

func route_sign(at: Vector2, text: String, tint: Color) -> void:
	var post := Rect2(at + Vector2(4, 5), Vector2(5, 17))
	draw_rect(Rect2(post.position + Vector2(3, 2), post.size), Color("#20272580"))
	Materials.paint(self, post, Materials.WOOD, Color("#9c957d"))
	landmark(at, text, tint)


func draw_workshop_yard() -> void :
	draw_circle(Vector2(913, 315), 33.0, Color("#f0c77d24"), true, -1.0, true)
	draw_rect(Rect2(899, 304, 21, 3), Color("#b4ad94"))
	draw_circle(Vector2(918, 306), 2.0, Color("#f6cf89"))
	Materials.paint(self, Rect2(1268, 616, 353, 166), Materials.CONCRETE, Color("#a59b85"))
	for x in range(1280, 1612, 15):
		draw_line(Vector2(x, 644), Vector2(x + 8, 632), Color("#c59b50"), 2.0)
	for island: Rect2 in WORKSHOP_ISLANDS:
		draw_rect(Rect2(island.position + Vector2(3, 5), island.size + Vector2(4, 3)), Color("#18232276"))
		Materials.paint(self, island, Materials.CONCRETE, Color("#878879"))
		for y in range(8, 77, 20):
			furniture(Rect2(island.position + Vector2(5, y), Vector2(61, 13)), Color("#535f60"))
			for dx in [9, 29, 49]:
				draw_circle(island.position + Vector2(dx, y + 6), 2.5, Color("#bac0ae"))
	landmark(Vector2(1280, 628), "PÁTIO DE CARGA", Color("#efd098"))
	draw_line(Vector2(1401, 652), Vector2(1479, 652), Color("#c59b50"), 2)
	draw_line(Vector2(1291, 766), Vector2(1600, 766), Color("#729699"), 2)
	for x in [1339, 1547]:
		draw_polyline(PackedVector2Array([Vector2(x - 5, 771), Vector2(x, 766), Vector2(x - 5, 761)]), Color("#9dcbca"), 2, true)


func draw_station_equipment() -> void :
	var orange: = Color("#de995a")
	var cable: = PackedVector2Array([Vector2(755, 485), Vector2(774, 506), Vector2(774, 564), Vector2(1157, 564), Vector2(1157, 583), TUNNEL_REPEAT_BOX])
	draw_polyline(cable, Color("#242e32"), 6.0, true)
	draw_polyline(cable, orange, 2.5, true)
	for x in range(793, 1150, 39):
		draw_rect(Rect2(x, 560, 5, 8), Color("#505454"))
	for at: Vector2 in STATION_LAMPS:
		for radius in [24.0, 16.0, 8.0]:
			draw_circle(at, radius, Color("#ffc46e13"), true, -1.0, true)
		draw_rect(Rect2(at - Vector2(7, 3), Vector2(14, 6)), Color("#293234"))
		draw_line(at - Vector2(5, 0), at + Vector2(5, 0), Color("#ffd487"), 2.0, true)
	var at: = TUNNEL_REPEAT_BOX
	furniture(Rect2(at - Vector2(15, 20), Vector2(30, 18)), Color("#526267"))
	draw_rect(Rect2(at - Vector2(10, 17), Vector2(20, 6)), Color("#213735"))
	for dx in [-7, -2, 7]:
		draw_circle(at + Vector2(dx, -14), 1.4, orange)
	landmark(Vector2(872, 485), "PLATAFORMA 17  ·  SAÍDA →", Color("#ffe4ac"))
	landmark(Vector2(700, 432), "CABINE · OESTE", Color("#b1dce4"))
	landmark(TUNNEL_REPEAT_BOX + Vector2(16, 16), "REPETIDOR", Color("#efb984"))


func draw_refuge() -> void :
	var clearing: = PackedVector2Array([Vector2(458, 664), Vector2(520, 620), Vector2(682, 626), Vector2(769, 679), 
		Vector2(811, 794), Vector2(730, 830), Vector2(529, 810), Vector2(451, 743)])
	var uv: = PackedVector2Array()
	for vertex in clearing:
		uv.append((vertex - Vector2(450, 620)) / Vector2(370, 215))
	draw_polygon(clearing, PackedColorArray([Color("#d2bda0")]), uv, Materials.texture(Materials.EARTH))
	var rng: = RandomNumberGenerator.new()
	rng.seed = 1907
	for i in range(72):
		var at: = Vector2(rng.randf_range(461, 790), rng.randf_range(626, 817))
		if Geometry2D.is_point_in_polygon(at, clearing):
			var shade: = Color("#777654") if i % 3 == 0 else Color("#675940")
			draw_line(at, at + Vector2(1 + i % 4, -1), shade, 1)
	draw_rect(Rect2(635, 723, 29, 17), Color("#956a52"))
	for x in range(637, 664, 6):
		draw_line(Vector2(x, 723), Vector2(x, 739), Color("#cfb28b"), 2)
	for y in range(725, 740, 5):
		draw_line(Vector2(635, y), Vector2(664, y), Color("#66574b"))
	draw_rect(Rect2(646, 723, 10, 7), Color("#d6c7a5"))
	if refuge_dressing: draw_rect(Rect2(660, 721, 8, 4), Color("#e2ded1"))
	draw_prop(4, Rect2(493, 744, 24, 20), Color("#cbbd9e"))
	draw_rect(Rect2(505, 741, 10, 5), Color("#decfa6"))
	var trace: = CAMP_FOOTPRINTS
	for i in range(9):
		var print_at: = trace + Vector2(i * 11.0, sin(i * 0.6) * 7.0 + (i % 2) * 6.0)
		draw_set_transform(print_at, -0.5 + float(i % 2) * 0.4)
		draw_rect(Rect2(-2, -3, 4, 5), Color("#534335a8"))
		draw_rect(Rect2(-2, 3, 3, 2), Color("#534335a8"))
	draw_set_transform(Vector2.ZERO)
	furniture(Rect2(trace - Vector2(8, 27), Vector2(18, 12)), Color("#725d41"))
	draw_line(trace - Vector2(7, 26), trace + Vector2(7, -24), Color("#b59a65"), 2.0)
	var hearth: = Vector2(615, 698)
	for offset: Vector2 in [Vector2(-27, 21), Vector2(31, 16), Vector2(18, -25)]:
		var seat: = hearth + offset
		draw_prop(4, Rect2(seat - Vector2(9, 7), Vector2(18, 14)), Color("#b39f85"))
	draw_fire_ring(hearth)
	draw_prop(0, Rect2(476, 717, 77, 70), Color("#b5b79c"))
	draw_prop(1, Rect2(542, 725, 69, 45))
	furniture(Rect2(692, 640, 53, 14), Color("#856850"))
	draw_rect(Rect2(701, 642, 22, 8), Color("#ded2aa"))
	draw_line(Vector2(704, 645), Vector2(717, 645), Color("#8d826c"))
	draw_line(Vector2(704, 648), Vector2(713, 648), Color("#8d826c"))

func draw_defence_yard() -> void :
	Materials.paint(self, DEFENCE_AREA, Materials.GRASS, Color("#c1aa82"))
	draw_rect(DEFENCE_AREA, Color("#918366"), false, 1)
	var dummy: = DEFENCE_DUMMY
	draw_rect(Rect2(dummy - Vector2(12, 3), Vector2(24, 9)), Color("#473e33"))
	draw_rect(Rect2(dummy - Vector2(2, 27), Vector2(4, 29)), Color("#574735"))
	draw_circle(dummy - Vector2(0, 17), 10, Color("#9a7958"))
	draw_arc(dummy - Vector2(0, 17), 6, 0, TAU, 18, Color("#c5a77e"), 1.5, true)
	draw_line(dummy - Vector2(9, 17), dummy + Vector2(9, -17), Color("#695441"), 2)

func draw_district() -> void :
	var district: Array = DISTRICTS[region]
	var hue: Color = district[4]
	var approach: = district_door(0)
	var lane: = Rect2(1709, DISTRICT_EXIT.position.y + 13, 191, 48)
	Materials.paint(self, lane, Materials.STONE, hue.darkened(0.18))
	landmark(Vector2(1738, lane.position.y + 14), "RUA DE SERVIÇO  →", Color("#e5c282"))
	Materials.paint(self, Rect2(approach.x - 26, 550, 52, approach.y - 533), Materials.EARTH, hue.lightened(0.12))
	for slot in range(2):
		var box: = district_footprint(slot)
		var door: = district_door(slot)
		draw_rect(Rect2(box.position + Vector2(8, 9), box.size), Color("#161c1b65"))
		Materials.paint(self, box, Materials.WOOD if slot == 0 else Materials.CONCRETE, hue)
		for y in range(10, int(box.size.y), 14):
			draw_line(box.position + Vector2(9, y), box.position + Vector2(box.size.x - 9, y), Color(hue.darkened(0.4), 0.39))
		furniture(Rect2(box.position + Vector2(20, 17), Vector2(108, 16)), hue.darkened(0.3))
		furniture(Rect2(box.position + Vector2(111, 54), Vector2(28, 12)), hue.darkened(0.42))
		Materials.paint(self, Rect2(door - Vector2(DISTRICT_DOOR_WIDTH / 2.0, 3), Vector2(DISTRICT_DOOR_WIDTH, 16)), Materials.STONE, hue.lightened(0.13))
		route_sign(door + Vector2(-box.size.x * 0.5 - 8, 24), district[slot], Color("#ebd6a1"))
	for wall: Rect2 in district_barriers():
		Materials.paint(self, wall, Materials.CONCRETE, hue.darkened(0.32))
		draw_line(wall.position, Vector2(wall.end.x, wall.position.y), hue.lightened(0.26), 2)
		draw_line(Vector2(wall.position.x, wall.end.y), wall.end, Color("#354040"), 2)


func draw_region_landmark() -> void :
	var foot: Vector2 = REGION_ART_FEET[region]
	var crop: Rect2 = REGION_ART_CROPS[region]
	var width: float = REGION_ART_WIDTHS[region]
	var height: = width * crop.size.y / crop.size.x
	var apron: = Rect2(foot - Vector2(width * 0.64, 10.0), Vector2(width * 1.28, 19.0))
	var accent: = Color(COLORS_FOR_SIGNS[region])
	Materials.paint(self, apron, Materials.STONE, accent.darkened(0.35))
	draw_line(apron.position, Vector2(apron.end.x, apron.position.y), Color(accent, 0.5), 1.0)
	draw_line(Vector2(apron.position.x, apron.end.y), apron.end, Color("#29363290"), 2.0)
	draw_set_transform(foot, 0.0, Vector2(width * 0.47, 5.0))
	draw_circle(Vector2.ZERO, 1.0, Color(0.06, 0.09, 0.08, 0.45), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(REGION_ART, Rect2(foot.x - width * 0.5, foot.y - height, width, height), crop)

func draw_transport_stop(at: Vector2) -> void :
	var cloth: = Color("#877a5c") if transport_outcome == 1 else Color("#5d665f")
	furniture(Rect2(at + Vector2(-26, -27), Vector2(52, 14)), cloth)
	draw_rect(Rect2(at + Vector2(-15, -25), Vector2(12, 8)), Color("#cfc6ac"))
	draw_line(at + Vector2(-13, -22), at + Vector2(-6, -22), Color("#5b6052"))
	if transport_outcome == 1:
		draw_prop(4, Rect2(at + Vector2(34, -22), Vector2(31, 17)), Color("#c5cac0"))
		draw_prop(4, Rect2(at + Vector2(-62, -22), Vector2(29, 17)), Color("#a3b8ad"))
	else:
		draw_prop(7, Rect2(at + Vector2(34, -22), Vector2(28, 19)), Color("#c2b9a2"))

func draw_porto_waterfront() -> void :
	Materials.paint(self, Rect2(0, 694, 1900, 256), Materials.WATER, Color("#9fc1c8"))
	Materials.paint(self, Rect2(0, 681, 1900, 14), Materials.STONE, Color("#d0c4a4"))
	draw_rect(Rect2(0, 695, 1900, 6), Color(0.12, 0.14, 0.14, 0.48))
	for i in range(90):
		var at: = Vector2(posmod(i * 83, 1900), 707 + posmod(i * 71, 213))
		draw_line(at, at + Vector2(18 + i % 23, 0), Color(0.53, 0.71, 0.76, 0.19), 1.0)
	for x in [362, 810, 1294, 1605]:
		var boat: = PackedVector2Array([Vector2(x, 731), Vector2(x + 87, 732), Vector2(x + 105, 745), Vector2(x + 75, 756), Vector2(x + 6, 752)])
		draw_colored_polygon(boat, Color("#6a4e40"))
		draw_colored_polygon(PackedVector2Array([Vector2(x + 5, 734), Vector2(x + 86, 735), Vector2(x + 96, 744), Vector2(x + 74, 751), Vector2(x + 10, 748)]), Color("#382f2a"))
		for rib in range(16, 78, 11):
			draw_line(Vector2(x + rib, 736), Vector2(x + rib + 2, 748), Color("#846e51"), 2)
		for seat in [24, 55]:
			draw_rect(Rect2(x + seat, 735, 6, 14), Color("#b09a71"))
		draw_line(Vector2(x + 12, 746), Vector2(x + 72, 735), Color("#c1a982"), 2)
		draw_line(Vector2(x + 69, 736), Vector2(x + 82, 734), Color("#b79467"), 4)
		draw_arc(Vector2(x + 13, 689), 3, 0, TAU, 10, Color("#434748"), 2)
		draw_line(Vector2(x + 14, 689), Vector2(x + 18, 733), Color("#bcb39e"), 1.0)
	var tower: = Vector2(1770, 476)
	draw_line(tower, tower + Vector2(-14, 42), Color("#719390"), 4)
	draw_line(tower, tower + Vector2(14, 42), Color("#719390"), 4)
	draw_arc(tower, 22.0, PI * 0.1, PI * 0.9, 14, Color("#a1c9c1"), 3)
	landmark(Vector2(1584, 658), "CAIS · DOURO", Color("#d0c4a4"))

func draw_waterfront_motion() -> void :
	for index in range(34):
		var cycle: = fposmod(water_time * (0.32 + index % 4 * 0.025) + index * 0.137, 1.0)
		var x: = fposmod(float(index * 197) + water_time * 13.0, 1860.0)
		var y: = 709.0 + posmod(index * 59, 219)
		var tint: = Color(0.58, 0.76, 0.79, sin(cycle * PI) * 0.24)
		waterfront.draw_line(Vector2(x, y), Vector2(x + 13.0 + cycle * 25.0, y), tint, 1.0)
	for x in [188, 578, 989, 1473, 1742]:
		for row in range(7):
			var y: = 704.0 + row * 5.0
			var drift: = sin(water_time * 1.9 + row * 1.2) * (3.0 + row)
			var width: = 14.0 - row * 1.3
			var point: = Vector2(x + drift, y)
			var tint: = Color(0.94, 0.81, 0.6, (1.0 - daylight_band / 13.0) * (0.26 - row * 0.03))
			waterfront.draw_line(point - Vector2(width, 0), point + Vector2(width, 0), tint, 2.0)

var localize: Callable

func landmark(at: Vector2, label: String, tint: Color) -> void :
	if label.is_empty():
		return
	if localize.is_valid():
		label = localize.call(label)
	var font: = ThemeDB.fallback_font
	var width: = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_rect(Rect2(at - Vector2(6, 13), Vector2(width + 12, 20)), Color("#17252b"))
	draw_string(font, at + Vector2(0, 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, tint)

func draw_portugal_details() -> void :
	for index in range(31):
		var at: = Vector2(112 + index * 5, 556 + (index % 2) * 3)
		draw_rect(Rect2(at, Vector2(4, 3)), Color("#a7a28c") if index % 4 == 0 else Color("#646b65"))
	if region in [3, 5, 8, 9, 11, 13]:
		draw_fire_ring(Vector2(615, 698))

func draw_fire_ring(fire: Vector2) -> void :
	for i in range(8):
		var stone: = Color("#716b61").lightened(float(i % 3) * 0.08)
		draw_circle(fire + Vector2.RIGHT.rotated(i * TAU / 8.0) * 12.0, 3.2, stone)
	draw_line(fire + Vector2(-7, 5), fire + Vector2(7, -4), Color("#473b34"), 3)
	draw_line(fire + Vector2(-6, -4), fire + Vector2(7, 5), Color("#504034"), 3)
	draw_circle(fire, 4.5, Color("#9b573d"))
	draw_circle(fire + Vector2(-1, -2), 2.5, Color("#e9a44c"))

func buildings(tint: Color) -> void :
	var plaster: = Color("#a69579").lerp(tint.lightened(0.23), 0.28)
	if apartment_floor > 0:
		room(BUILDINGS[1].grow(-8), Color("#756b55"))
		for wall: Rect2 in walls:
			if wall.position.x >= BUILDINGS[1].position.x:
				draw_rect(wall, plaster.darkened(0.23))
				draw_line(wall.position, wall.position + Vector2(wall.size.x, 0), plaster.lightened(0.15), 2)
		miguel_interior()
		draw_line(Vector2(1181, 295), Vector2(1181, 340), Color("#a29477"), 2)
		draw_prop(3, Rect2(1178, 297, 15, 21), Color("#bdaf95"))
		return
	for i in range(first_building_slot(), BUILDINGS.size()):
		var bounds: Rect2 = HOSPITAL if region == 2 and i == 1 else BUILDINGS[i]
		var miguel_residence := region == 0 and i == 1
		if miguel_residence:
			var steps := Rect2(ENTRANCES[1].x - 26.0, bounds.end.y, 52.0, 25.0)
			draw_rect(Rect2(steps.position + Vector2(2.0, 3.0), steps.size), Color(0.05, 0.06, 0.05, 0.35))
			Materials.paint(self, steps, Materials.STONE, Color("#827966"))
			for y in range(8, 25, 8):
				var edge := steps.position + Vector2(0, y)
				draw_line(edge, edge + Vector2(steps.size.x, 0), Color("#5d584c"), 1.0)
		elif hospital_floor == 0:
			draw_rect(Rect2(Vector2(ENTRANCES[i].x - 27, bounds.end.y), Vector2(54, 28)), Color("#8e8874"))
			for step in range(0, 27, 7):
				var y: = bounds.end.y + step
				draw_line(Vector2(ENTRANCES[i].x - 27, y), Vector2(ENTRANCES[i].x + 27, y), Color("#696b5f"))
		room(bounds.grow(-8), Color("#766b57") if i == 0 else Color("#5c6c68"))
		if hospital_floor == 0:
			var width := 47.0 if i == 0 else HOSPITAL_DOOR_WIDTH if region == 2 else 52.0
			var door: = Rect2(ENTRANCES[i].x - width / 2.0, bounds.end.y - 13.0, width, 16.0)
			Materials.paint(self, door, Materials.STONE, Color("#b1a58a"))
			draw_line(Vector2(door.position.x, door.end.y), door.end, Color("#e0c895"), 2)

	var branch_obstacles: Array = branch_walls() if has_branch() else []
	var district_obstacles: Array = district_barriers() if has_district() else []
	for wall: Rect2 in walls:
		if wall in branch_obstacles or wall in district_obstacles:
			continue
		draw_rect(Rect2(wall.position + Vector2(3, 4), wall.size), Color("#45463d"))
		if region == 0 and wall.position.x >= BUILDINGS[1].position.x:
			Materials.paint(self, wall, Materials.STONE, Color("#a49b85"))
		else:
			draw_rect(wall, plaster)
		draw_line(wall.position, wall.position + Vector2(wall.size.x, 0), plaster.lightened(0.2), 2)
	for x in [190, 400, 858, 1105, 1252]:
		if region == 2 and x < 500:
			continue
		if region == 0 and x >= BUILDINGS[1].position.x:
			continue
		var y: = 353 if x < 500 else 356
		draw_prop(2, Rect2(x, y - 5, 44, 24), Color("#d0c8b7"))
	for entrance: Vector2 in active_entrances():
		if region == 0 and entrance == ENTRANCES[1]:
			continue
		draw_line(entrance + Vector2(21, -2), entrance + Vector2(21, -29), Color("#6a4837"), 4)
		draw_circle(entrance + Vector2(19, -22), 2, Color("#c4a873"))
		draw_circle(entrance + Vector2(-31, -8), 4, Color("#d4b47e"))
		draw_circle(entrance + Vector2(31, -8), 4, Color("#d4b47e"))
	if region == 0:
		draw_prop(3, Rect2(ENTRANCES[0] + Vector2(20, -23), Vector2(12, 24)), Color("#c6baa5"))
		landmark(ENTRANCES[1] + Vector2(46, 22), "N.º 24 · ENTRADA", Color("#d9c9ae"))
	if region == 0:
		home_interior()
	elif region != 2:
		annex_interior()
	match region:
		1: pharmacy_interior()
		2: hospital_interior()
		0: miguel_interior()
		_: service_interior()

func miguel_interior() -> void :
	if apartment_floor == 0:
		Materials.paint(self, Rect2(850, 222, 448, 142), Materials.CERAMIC, Color("#c5c6bd"))
		furniture(Rect2(858, 234, 63, 21), Color("#766854"))
		for i in range(6):
			draw_rect(Rect2(862 + i * 9, 240, 8, 10), Color("#858881"))
			draw_line(Vector2(864 + i * 9, 243), Vector2(868 + i * 9, 243), Color("#393e3d"))
		furniture(Rect2(1227, 240, 56, 22), Color("#676f56"))
		landmark(Vector2(945, 278), "ENTRADA · RÉS DO CHÃO", Color("#d5ccab"))
	else:
		Materials.paint(self, Rect2(972, 223, 195, 86), Materials.CERAMIC, Color("#d7cdb5"))
		Materials.paint(self, Rect2(1183, 224, 114, 139), Materials.WOOD, Color("#cbc5ac"))
		rug(Rect2(886, 256, 64, 49), Color("#71634e"))
		for i in range(MIGUEL_UPPER_FURNITURE.size()):
			furniture(MIGUEL_UPPER_FURNITURE[i], Color("#68756d") if i in [3, 4, 5, 8] else Color("#86735c"))
		draw_cups(Vector2(1022, 238))
		var bed: Rect2 = MIGUEL_UPPER_FURNITURE[6]
		draw_rect(bed.grow(-4), Color("#78827b"))
		draw_rect(Rect2(bed.position + Vector2(4, 5), Vector2(19, 32)), Color("#ddd0b3"))
		draw_rect(Rect2(bed.position + Vector2(26, 6), Vector2(30, 30)), Color("#596e71"))
		for x in [984, 994, 1004, 1014]:
			draw_circle(Vector2(x, 239), 3, Color("#353d3c"))
		draw_rect(Rect2(1260, 332, 13, 12), Color("#cec4aa"))
		draw_rect(Rect2(1205, 291, 16, 11), Color("#b7a683"))
		draw_line(Vector2(1212, 291), Vector2(1212, 302), Color("#76654d"))
		landmark(Vector2(989, 327), "1.º ANDAR · 1.º D", Color("#d5ccab"))
	var stairs: = Rect2(MIGUEL_STAIRS - Vector2(68, 34), Vector2(52, 52))
	Materials.paint(self, stairs, Materials.STONE, Color("#a3a39b"))
	for i in range(8):
		var at: = stairs.position + Vector2(0, 6 * i)
		draw_line(at, at + Vector2(52, 0), Color("#494e49"), 2)
	draw_line(stairs.position, stairs.position + Vector2(0, 53), Color("#b5a47d"), 4)
	var lift: = Rect2(MIGUEL_LIFT - Vector2(34, 69 if apartment_floor == 0 else 44), Vector2(69, 37))
	draw_rect(lift.grow(3), Color("#292f30"))
	draw_rect(lift, Color("#858d8a"))
	draw_line(lift.get_center() - Vector2(0, 18), lift.get_center() + Vector2(0, 18), Color("#404947"), 2)
	draw_rect(Rect2(lift.end.x + 5, lift.position.y + 13, 6, 9), Color("#bc7858") if home_quiet else Color("#9cd6ac"))

func draw_sidewalk(bounds: Rect2, curb_y: float) -> void:
	Materials.paint(self, bounds, Materials.SIDEWALK, Color("#c1c3ba"))
	draw_line(Vector2(0, curb_y + 2.0), Vector2(bounds.end.x, curb_y + 2.0), Color("#53564c"), 4)
	draw_line(Vector2(0, curb_y), Vector2(bounds.end.x, curb_y), Color("#a49f8c"), 3)
	for x in range(28, int(bounds.end.x), 38):
		draw_line(Vector2(x, curb_y - 1.5), Vector2(x, curb_y + 2.5), Color("#67695e"), 1.0)

func draw_clothesline() -> void :
	var left := OPTIONAL + Vector2(-34, 9)
	var right := OPTIONAL + Vector2(35, -1)
	var left_hook := left - Vector2(0, 27)
	var right_hook := right - Vector2(0, 27)
	for at in [left, right]:
		draw_line(at, at + Vector2(17, 6), Color(0.08, 0.10, 0.08, 0.34), 3, true)
		draw_line(at, at - Vector2(0, 29), Color("#514d40"), 4, true)
		draw_line(at - Vector2(1, 1), at - Vector2(1, 28), Color("#8f8167"), 1.0, true)
	var rope := PackedVector2Array()
	for i in range(17):
		var along := float(i) / 16.0
		rope.append(left_hook.lerp(right_hook, along) + Vector2(0, 4.0 * along * (1.0 - along) * clothesline_sag))
	draw_polyline(rope, Color("#a89b81"), 1.25, true)
	var fabric_count := 2 if clothesline_fixed else 1
	for i in range(fabric_count):
		var start := rope[3 + i * 7]
		var end := rope[7 + i * 7]
		var depth := 15.0 if i == 0 else 11.0
		var fabric := Color("#a9a18b") if i == 0 else Color("#718382")
		var hem_left := start + Vector2(1, depth)
		var hem_right := end + Vector2(-1, depth - 1)
		draw_colored_polygon(PackedVector2Array([start, end, hem_right, hem_left]), fabric)
		draw_line(hem_left, hem_right, fabric.darkened(0.23), 1.0, true)
		draw_line(start.lerp(end, 0.33), hem_left.lerp(hem_right, 0.33), fabric.lightened(0.13), 1.0, true)
		for hook in [start + Vector2(2, 0), end - Vector2(2, 0)]:
			draw_line(hook - Vector2(0, 2), hook + Vector2(0, 1), Color("#77563d"), 2.0, true)

func draw_mirante_details() -> void :

	var stop: = POST + Vector2(23, -29)
	draw_rect(Rect2(POST + Vector2(-35, -38), Vector2(126, 62)), Color("#888976"))
	draw_rect(Rect2(POST + Vector2(-31, -34), Vector2(118, 54)), Color("#a5a08a"))
	draw_rect(Rect2(stop + Vector2(-14, 8), Vector2(77, 12)), Color(0.1, 0.17, 0.16, 0.4))
	draw_rect(Rect2(stop + Vector2(-12, -9), Vector2(69, 19)), Color("#263d46"))
	draw_rect(Rect2(stop + Vector2(-9, -6), Vector2(63, 13)), Color("#466773"))
	draw_line(stop + Vector2(-10, -8), stop + Vector2(54, -8), Color("#93a9a0"), 2)
	draw_rect(Rect2(stop + Vector2(-9, 7), Vector2(4, 17)), Color("#263d46"))
	draw_rect(Rect2(stop + Vector2(49, 7), Vector2(4, 17)), Color("#263d46"))
	draw_string(ThemeDB.fallback_font, stop + Vector2(1, 4), "CORREIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f2e7d1"))
	for x in [173, 354, 798]:
		var at: = Vector2(x, 399)
		draw_line(at + Vector2(0, -21), at, Color("#32413f"), 3)
		draw_line(at, at + Vector2(17, 7), Color(0.12, 0.17, 0.15, 0.42), 3)
		draw_rect(Rect2(at + Vector2(-4, -26), Vector2(8, 6)), Color("#233738"))
		draw_rect(Rect2(at + Vector2(-3, -23), Vector2(6, 3)), Color("#ffe4aa"))
	var sign: = Rect2(243, 380, 22, 16)
	draw_rect(sign, Color("#17252b"))
	draw_rect(sign.grow(-2), Color("#e9a44c") if not home_quiet else Color("#708792"), false, 1.0)
	draw_string(ThemeDB.fallback_font, sign.position + Vector2(5, 12), "17", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f2e7d1"))
	for x in [214, 348]:
		draw_line(Vector2(x, 381), Vector2(x, 389), Color("#513d32"), 3)
		draw_rect(Rect2(x - 4, 377, 9, 6), Color("#e8b465") if not home_quiet else Color("#4c646c"))

func home_interior() -> void :

	rug(Rect2(194, 309, 45, 34), Color("#9d745b"))
	furniture(Rect2(184, 248, 43, 55), Color("#766f73"))
	draw_rect(Rect2(189, 251, 31, 13), Color("#d3c3aa"))
	draw_rect(Rect2(189, 270, 31, 28), Color("#687f80"))
	draw_line(Vector2(189, 274), Vector2(219, 274), Color("#9daca2"), 2)
	furniture(Rect2(228, 252, 14, 18), Color("#8d7857"))
	rug(Rect2(276, 259, 80, 59), Color("#7d6856"))
	var table: = Rect2(308, 267, 44, 29)
	furniture(table, Color("#a07c58"))
	draw_cups(Vector2(316, 289))
	if region == 0:
		var radio: = Vector2(338, 280)
		draw_rect(Rect2(radio - Vector2(10, 8), Vector2(20, 12)), Color("#233238"))
		draw_line(radio + Vector2(6, -8), radio + Vector2(12, -18), Color("#c1c5b7"), 1)
		draw_rect(Rect2(radio - Vector2(7, 5), Vector2(7, 3)), Color("#e9a44c"))
		for i in range(3):
			draw_line(radio + Vector2(2 + i * 2, -4), radio + Vector2(2 + i * 2, 1), Color("#647477"))
	furniture(Rect2(275, 244, 63, 14), Color("#726756"))
	furniture(Rect2(389, 247, 90, 23), Color("#77836e"))
	furniture(Rect2(456, 274, 23, 47), Color("#78837b"))
	draw_rect(Rect2(405, 252, 19, 12), Color("#a6af9f"))
	draw_rect(Rect2(408, 254, 13, 7), Color("#617578"))
	for x in [439, 450]:
		for y in [253, 262]:
			draw_circle(Vector2(x, y), 3, Color("#494d48"))
	draw_rect(Rect2(459, 305, 16, 3), Color("#b2bcad"))
	furniture(Rect2(433, 338, 32, 20), Color("#665d4a"))
	draw_circle(Vector2(448, 346), 6, Color("#79916a"))

func annex_interior() -> void :
	var accent: = Color("#657b83").lerp(Color(COLORS[region]), 0.35)
	for rect: Rect2 in interiors.slice(0, 4):
		furniture(rect, accent)
		draw_rect(Rect2(rect.position + Vector2(4, 4), Vector2(rect.size.x - 8, 4)), accent.lightened(0.3))
	landmark(Vector2(275, 339), "APOIO / SERVIÇOS", Color("#d0d5c6"))

func pharmacy_interior() -> void :
	room(Rect2(850, 224, 316, 140), Color("#5b7772"))
	room(Rect2(1183, 224, 115, 140), Color("#5b7772"))
	rug(Rect2(1007, 344, 46, 22), Color("#54796b"))
	draw_line(Vector2(1183, 325), Vector2(1298, 325), Color("#9da980"), 2)
	for i in range(4):
		var shelf: Rect2 = PHARMACY_SHELVES[i]
		var sections: = maxi(1, roundi(shelf.size.x / 34.0))
		var width: = shelf.size.x / sections
		for section in range(sections):
			draw_prop(5, Rect2(shelf.position + Vector2(section * width, -9), Vector2(width, shelf.size.y + 9)))
	var counter: Rect2 = PHARMACY_SHELVES[4]
	furniture(counter, Color("#718c84"))
	draw_rect(Rect2(counter.position + Vector2(10, 7), Vector2(19, 10)), Color("#263b43"))
	draw_rect(Rect2(counter.position + Vector2(14, 8), Vector2(11, 5)), Color("#65cad2"))
	furniture(PHARMACY_SHELVES[5], Color("#95b2a5"))
	landmark(Vector2(984, 289), "FARMÁCIA / BALCÃO", Color("#9ddbc6"))
	landmark(Vector2(1199, 285), "RESERVAS", Color("#f2e7d1"))
	for i in range(3):
		var at: = Vector2(1164 + i * 11, 330 + i % 2 * 5)
		draw_rect(Rect2(at, Vector2(7, 4)), Color("#a5aa97"))
		draw_rect(Rect2(at + Vector2(1, 0), Vector2(3, 4)), Color("#b99879"))

func hospital_interior() -> void :
	room(Rect2(850, 100, 297, 107), Color("#64898a"))
	room(Rect2(1161, 100, 338, 107), Color("#647c92"))
	room(Rect2(850, 219, 649, 143), Color("#839b94"))
	var route_color: Color = [Color("#8acbb1"), Color("#92b8d5"), Color("#d0b782")][hospital_floor]
	for sector in range(4):
		var from_x: = 860.0 + sector * 156.0
		var paint: = route_color if sector < hospital_sign_power else route_color.darkened(0.62)
		draw_line(Vector2(from_x, 231), Vector2(from_x + 149, 231), paint, 3)
	if hospital_sign_power < 3:
		route_color = route_color.darkened(0.43)
	var centre: = Vector2(1120, 323)
	for block in range(7):
		var x: = float(block * 11)
		draw_line(centre + Vector2(x, 0), centre + Vector2(x + 7, 0), route_color.darkened(0.26), 2)
	draw_polyline(PackedVector2Array([centre + Vector2(71, -5), centre + Vector2(79, 0), centre + Vector2(71, 5)]), route_color.darkened(0.26), 2)
	var reserve: = Rect2(1404, 321, 14, 8)
	draw_rect(reserve, Color("#33424a"))
	draw_rect(reserve.grow(-2), Color("#87c8ab") if hospital_power else Color("#e8a56b"))
	if hospital_floor == 0:
		for index in range(HOSPITAL_GROUND.size()):
			var rect: Rect2 = HOSPITAL_GROUND[index]
			if index in [3, 4]:
				draw_prop(4, rect.grow(3))
			else:
				furniture(rect, Color("#9bb4a9") if index in [0, 5] else Color("#768e91"))
				draw_rect(Rect2(rect.position + Vector2(6, 5), Vector2(rect.size.x - 12, 8)), Color("#b8cdbf"))
		var cupboard: Rect2 = HOSPITAL_GROUND[1]
		for x in [13, 32, 51]:
			draw_line(cupboard.position + Vector2(x, 17), cupboard.position + Vector2(x + 5, 17), Color("#34514d"), 2.0)
		landmark(Vector2(890, 195), "01 · TRIAGEM", Color("#a8e1c9"))
		landmark(Vector2(1197, 195), "OBSERVAÇÃO", Color("#bad9f3"))
		landmark(Vector2(879, 266), "RECEÇÃO", Color("#a8e1c9"))
		landmark(Vector2(1268, 267), "ARQUIVO CLÍNICO", Color("#f2e7d1"))
		draw_rect(Rect2(1131, 287, 10, 7), Color("#cbd0a8") if evidence_copy_delivered else Color("#58574e"))
		if evidence_copy_delivered:
			draw_line(Vector2(1136, 287), Vector2(1136, 294), Color("#8a907c"))
	elif hospital_floor == 1:
		furniture(Rect2(1259, 241, 20, 11), Color("#384c50"))
		draw_line(Vector2(1261, 242), Vector2(1277, 242), Color("#b7b3a3"), 3)
		draw_arc(Vector2(1279, 250), 4, 0, PI, 7, Color("#55625d"), 1)
		for rect: Rect2 in HOSPITAL_UPPER:
			furniture(rect, Color("#708f97"))
		draw_prop(6, Rect2(896, 116, 35, 40))
		var table: Rect2 = HOSPITAL_UPPER[0]
		draw_rect(table.grow(-5), Color("#86c1b4"))
		draw_line(table.position + Vector2(7, 43), table.position + Vector2(27, 44), Color("#acc8bc"), 2)
		draw_line(table.position + Vector2(7, 46), table.position + Vector2(25, 47), Color("#739c91"), 2)
		draw_circle(table.get_center() + Vector2(0, -29), 12, Color("#d7eadb"))
		draw_circle(table.get_center() + Vector2(0, -29), 6, Color("#f4e7c1"))
		var scanner: Rect2 = HOSPITAL_UPPER[3]
		draw_rect(scanner.grow(-4), Color("#c1d3d5"))
		draw_circle(scanner.get_center(), 15, Color("#294551"))
		draw_circle(scanner.get_center(), 9, Color("#6c9fb8"))
		draw_rect(Rect2(1341, 151, 59, 11), Color("#9abdc5"))
		draw_line(Vector2(1360, 155), Vector2(1300, 155), Color("#80d7de"), 2)
		landmark(Vector2(873, 195), "101 · BLOCO OPERATÓRIO", Color("#a8e1c9"))
		landmark(Vector2(1197, 195), "102 · RAIO X", Color("#bad9f3"))
		landmark(Vector2(881, 253), "RECUPERAÇÃO", Color("#f2e7d1"))
		landmark(Vector2(1157, 253), "CONTROLO", Color("#bad9f3"))
	else:
		for i in range(HOSPITAL_WARD.size()):
			var bed: Rect2 = HOSPITAL_WARD[i]
			furniture(bed, Color("#819e9f"))
			if i < 6:
				draw_rect(Rect2(bed.position + Vector2(6, 5), Vector2(26, 12)), Color("#e0e2d5"))
				draw_rect(Rect2(bed.position + Vector2(6, 19), Vector2(26, 26)), Color("#6a939a"))
		landmark(Vector2(873, 195), "201 · ENFERMARIA A", Color("#a8e1c9"))
		landmark(Vector2(1190, 195), "202 · ENFERMARIA B", Color("#bad9f3"))
		landmark(Vector2(925, 265), "SALA DE VISITAS", Color("#f2e7d1"))
		landmark(Vector2(1157, 253), "ENFERMAGEM", Color("#a8e1c9"))
	if hospital_floor == 0 and hospital_radio_decision > 0:
		var letter: = Vector2(1300, 337)
		var paper: = Color("#e8dac0") if hospital_radio_decision == 1 else Color("#a7d3c8")
		draw_rect(Rect2(letter + Vector2(2, 2), Vector2(15, 10)), Color("#26383c"))
		draw_rect(Rect2(letter, Vector2(15, 10)), paper)
		draw_polyline(PackedVector2Array([letter, letter + Vector2(7, 5), letter + Vector2(14, 0)]), paper.darkened(0.35))
	if hospital_floor < 2:
		draw_hospital_stairs(STAIRS, "SUBIR ↑")
	if hospital_floor > 0:
		draw_hospital_stairs(STAIRS_DOWN, "DESCER ↓")

func set_hospital_sign_power(sectors: int) -> void :
	if sectors != hospital_sign_power:
		hospital_sign_power = sectors
		queue_redraw()

func draw_hospital_stairs(at: Vector2, label: String) -> void :
	var landing: = Rect2(at - Vector2(25, 16), Vector2(49, 32))
	draw_rect(landing, Color("#243942"))
	for y in range(5, 29, 5):
		draw_line(landing.position + Vector2(6, y), landing.position + Vector2(42, y), Color("#9bbdb5"), 2)
	landmark(at + Vector2(-25, 29), label, Color("#65cad2"))

func draw_hospital_utilities() -> void :
	for y in range(285, 366, 9):
		for x in [1007, 1050]:
			draw_line(Vector2(x, y), Vector2(x, y + 5), Color("#637b8577"), 2)
	draw_line(Vector2(930, 307), Vector2(1010, 307), Color("#63a8ab") if hospital_power else Color("#566266"), 2.0)
	var ambulance := Rect2(AMBULANCE_AT, AMBULANCE_SIZE)
	if ambulance in vehicle_bodies and vehicle_sprites[0].visible:
		draw_vehicle_shadow(ambulance)
	draw_line(Vector2(1202, 423), Vector2(1224, 439), Color("#8b8b7c"), 5)
	var forecourt := Rect2(484, 598, 207, 142)
	draw_rect(Rect2(forecourt.position + Vector2(3, 5), forecourt.size), Color("#18211e66"))
	Materials.paint(self, forecourt, Materials.STONE, Color("#6c7472"))
	Materials.paint(self, forecourt.grow(-6), Materials.CONCRETE, Color("#86877f"))
	for seam_y in [641, 684]:
		draw_line(Vector2(491, seam_y), Vector2(684, seam_y), Color("#4c514a80"), 1.0)
	draw_rect(Rect2(508, 627, 156, 63), Color(0.13, 0.18, 0.2, 0.4))
	for y in [684, 719]:
		draw_line(Vector2(507, y), Vector2(660, y), Color("#b6ab8b"), 2)
	for x in [513, 641]:
		draw_rect(Rect2(x, 630, 6, 34), Color("#374851"))
		draw_rect(Rect2(x - 2, 657, 10, 6), Color("#a49b76"))
	Materials.paint(self, Rect2(504, 610, 164, 30), Materials.ROOF, Color("#647b80"))
	draw_rect(Rect2(504, 608, 164, 5), Color("#8fa39e"))
	draw_rect(Rect2(504, 638, 164, 3), Color("#9b7656"))
	landmark(Vector2(527, 631), "POSTO DE COMBUSTÍVEL", Color("#e0c58a"))
	furniture(FUEL_PUMPS, Color("#8d8571"))
	for x in [548, 583]:
		draw_rect(Rect2(x, 653, 16, 15), Color("#29434b"))
		draw_rect(Rect2(x + 3, 655, 10, 5), Color("#a5bdad"))
		draw_arc(Vector2(x + 16, 662), 6.0, - PI * 0.5, PI * 0.5, 8, Color("#27353a"), 2.0)
		draw_rect(Rect2(x + 13, 665, 4, 5), Color("#b78260"))
	draw_line(Vector2(662, 693), Vector2(675, 715), Color("#3d4d52"), 2)
	draw_line(Vector2(518, 705), Vector2(531, 711), Color("#596265"), 4)
	if not fuel_taken:
		draw_rect(Rect2(FUEL_STOP + Vector2(-7, -13), Vector2(14, 14)), Color("#b37e4b"))
		draw_rect(Rect2(FUEL_STOP + Vector2(-4, -15), Vector2(7, 4)), Color("#d0ab71"), false)
	furniture(GENERATOR_BODY, Color("#9b815b"))
	for x in range(843, 867, 5):
		draw_line(Vector2(x, 397), Vector2(x, 405), Color("#554b3d"), 2)
	draw_circle(Vector2(873, 399), 2.5, Color("#87d3a7") if hospital_power else Color("#bc6656"))
	if hospital_power: landmark(Vector2(842, 443), "GERADOR", Color("#a8e1c9"))

func service_interior() -> void :
	var industrial: = region in [5, 6, 8, 9, 10, 12, 13, 14]
	var paint: = Color("#688888") if industrial else Color("#8c7962")
	var shelves: = [858, 933, 1008, 1083, 1197]
	if region in [3, 4, 7]:
		shelves = [858, 1083, 1197]
	elif region in [9, 10, 11]:
		shelves = [933, 1008, 1083]
	for x in shelves:
		furniture(Rect2(x, 233, 52, 24), paint)
		for column in range(5, 51, 13):
			draw_line(Vector2(x + column, 237), Vector2(x + column, 252), paint.darkened(0.28))
		draw_rect(Rect2(x + 6, 239, 8, 4), Color("#bfb28c"))
	furniture(Rect2(863, 287, 103, 28), paint.darkened(0.17))
	var sector: String = {0: "POSTO DE ESCUTA", 3: "COMANDO", 4: "REFÚGIO", 5: "OFICINA", 
		6: "CONTROLO TÉCNICO", 7: "ESCUTA", 8: "QUARENTENA", 9: "LABORATÓRIO", 
		10: "ALA CLÍNICA", 11: "ARQUIVO", 12: "SEDE", 13: "CENTRAL", 14: "TRANSMISSÃO"}.get(region, "")
	landmark(Vector2(1007, 280), sector, Color("#b9d1c9"))
	draw_service_counter(Vector2(875, 292))
	furniture(Rect2(1107, 324, 54, 28), paint)
	furniture(Rect2(1263, 304, 28, 43), paint)
	for row in [313, 324, 335]:
		draw_rect(Rect2(1267, row, 18, 3), paint.lightened(0.21))
	rug(Rect2(1010, 338, 42, 26), Color("#6d7e76"))
	draw_rect(Rect2(1221, 261, 21, 8), Color("#bbb69b"))

func draw_service_counter(at: Vector2) -> void :
	match region:
		5:
			draw_rect(Rect2(at, Vector2(74, 14)), Color("#473e35"))
			draw_line(at + Vector2(7, 5), at + Vector2(29, 10), Color("#bcb3a0"), 3)
			draw_arc(at + Vector2(29, 10), 4, 0, PI * 1.5, 9, Color("#ada897"), 2)
			for x in range(39, 67, 8):
				draw_rect(Rect2(at + Vector2(x, 4), Vector2(5, 7)), Color("#947d55"))
		6, 7, 13, 14:
			draw_rect(Rect2(at, Vector2(76, 15)), Color("#273f46"))
			for x in [4, 31, 58]:
				draw_rect(Rect2(at + Vector2(x, 3), Vector2(13, 7)), Color("#609899"))
				draw_line(at + Vector2(x + 2, 8), at + Vector2(x + 10, 5), Color("#b4d7b6"), 1)
			for x in [22, 24, 49, 51]:
				draw_circle(at + Vector2(x, 9), 1.1, Color("#cf9e70"))
		3, 8, 11, 12:
			for x in [0, 27, 54]:
				draw_rect(Rect2(at + Vector2(x + 3, 2), Vector2(18, 12)), Color("#544e43"))
				draw_rect(Rect2(at + Vector2(x, 0), Vector2(18, 11)), Color("#c7b795"))
				draw_line(at + Vector2(x + 3, 4), at + Vector2(x + 14, 4), Color("#8d826c"))
		9, 10:
			draw_rect(Rect2(at, Vector2(73, 14)), Color("#516f74"))
			for x in range(5, 68, 11):
				draw_rect(Rect2(at + Vector2(x, 1), Vector2(5, 10)), Color("#97b6b2"))
				draw_line(at + Vector2(x, 8), at + Vector2(x + 4, 8), Color("#5e8388"))
		_:
			draw_rect(Rect2(at, Vector2(31, 13)), Color("#536568"))
			draw_line(at + Vector2(2, 2), at + Vector2(29, 2), Color("#9babab"), 2)

func furniture(rect: Rect2, colour: Color) -> void :
	draw_rect(Rect2(rect.position + Vector2(3, 5), rect.size).grow(2), Color(0.06, 0.09, 0.08, 0.29))
	draw_rect(Rect2(rect.position + Vector2(2, 3), rect.size), Color(0.08, 0.1, 0.09, 0.36))
	draw_rect(rect, colour.darkened(0.18))
	var top: = Rect2(rect.position + Vector2(1, 1), rect.size - Vector2(2, 5))
	if top.has_area():
		Materials.paint(self, top, Materials.WOOD, Color.WHITE.lerp(colour, 0.62))
	draw_line(rect.position + Vector2(2, 2), Vector2(rect.end.x - 2, rect.position.y + 2), colour.lightened(0.23))

func rug(rect: Rect2, colour: Color) -> void :
	draw_rect(rect, colour.darkened(0.24))
	draw_rect(rect.grow(-3), colour)
	draw_rect(rect.grow(-6), colour.lightened(0.17), false, 1)
	for x in range(int(rect.position.x) + 7, int(rect.end.x) - 4, 7):
		draw_line(Vector2(x, rect.position.y + 3), Vector2(x, rect.end.y - 3), colour.darkened(0.12))

func room(rect: Rect2, tint: Color) -> void :
	var material: = Materials.WOOD if region == 0 or region in [4, 5, 7] else Materials.CERAMIC
	Materials.paint(self, rect, material, Color.WHITE.lerp(tint, 0.27))
	for inset in range(5, 0, -2):
		draw_rect(rect.grow( - float(inset)), Color(0.04, 0.07, 0.06, 0.17), false, 3)

func refresh_vehicles() -> void:
	vehicle_bodies.clear()
	for vehicle in vehicle_sprites:
		vehicle.hide()
	if region == 0 and apartment_floor == 0:
		for i in range(PARKED_CARS.size()):
			var tint: Color = [Color("#cfb29a"), Color.WHITE, Color("#cdd0bc")][i]
			show_vehicle(Rect2(PARKED_CARS[i], PARKED_SIZES[i]), int(i == 1), tint)
	elif mall_floor == 0:
		for box: Rect2 in mall_fixtures(0):
			var index := vehicle_bodies.size()
			var tint: Color = [Color("#acb9bd"), Color("#b8aa9d"), Color("#a9b5a5")][index % 3]
			show_vehicle(box, index % 2, tint)
	elif region == 2 and hospital_floor == 0 and mall_floor in [-1, 1]:
		show_vehicle(Rect2(AMBULANCE_AT, AMBULANCE_SIZE), 2, Color.WHITE)

func show_vehicle(footprint: Rect2, model: int, tint: Color) -> void:
	var sprite := vehicle_sprites[vehicle_bodies.size()]
	sprite.texture = vehicle_textures[model]
	sprite.scale = Vector2.ONE * (footprint.size.x / sprite.texture.get_width())
	sprite.position = Vector2(footprint.position.x, footprint.end.y - sprite.texture.get_height() * sprite.scale.y)
	sprite.modulate = Color.WHITE.lerp(tint, 0.6)
	sprite.show()
	vehicle_bodies.append(footprint)

func draw_vehicle_shadow(footprint: Rect2) -> void:
	var contact := Rect2(footprint.position + Vector2(7, footprint.size.y - 17), Vector2(footprint.size.x - 12, 17))
	for edge in [5.0, 2.0]:
		draw_rect(contact.grow(edge), Color(0.04, 0.05, 0.06, 0.18))
