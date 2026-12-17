extends Node2D

signal returned_to_menu
signal prologue_finished

var prologue_only: = false

@export var standalone: = false

const Bindings: = preload("res://scripts/bindings.gd")
const Materials: = preload("res://scripts/bruma_materials.gd")
const Items: = preload("res://scripts/item_art.gd")
const PLAYER: = preload("res://assets/Cast/O_sobrevivente/east.png")
const INFECTED: = preload("res://assets/Cast/O_Infectado/west.png")
const FRIEND: = preload("res://assets/Cast/O_Cientista_Prisioneiro/east.png")
const SAVE: = "user://bruma-ilha.save"
const VIEW: = Vector2(1024, 600)
const SEA: = Color("#172e3b")
const SAND: = Color("#b2a57d")
const LIGHT: = Color("#f1e7ce")
const GOLD: = Color("#efbd73")
const WRECK: = Vector2(330, 740)
const START: = Vector2(353, 807)
const RUNWAY: = Rect2(205, 698, 364, 86)
const LAND: = [Vector2(163, 818), Vector2(144, 621), Vector2(213, 421), Vector2(344, 216), 
	Vector2(531, 133), Vector2(870, 117), Vector2(1066, 198), Vector2(1330, 159), Vector2(1519, 304), 
	Vector2(1572, 570), Vector2(1450, 813), Vector2(1221, 909), Vector2(969, 946), 
	Vector2(692, 883), Vector2(495, 941), Vector2(253, 908)]
const SALVAGE: = {
	"fuel": ["Bidão de combustível", Vector2(1149, 754), "Porto das Salinas", "ration"], 
	"relay": ["Rádio de substituição", Vector2(549, 270), "Estação do Farol", "radio"], 
	"part": ["Peça do motor", Vector2(1335, 347), "Hangar da Encosta", "parts"], 
}
const ZONES: = [
	[Rect2(314, 359, 397, 270), [Vector2(370, 523), Vector2(537, 433), Vector2(603, 566)]], 
	[Rect2(403, 177, 334, 223), [Vector2(453, 290), Vector2(617, 352), Vector2(695, 249)]], 
	[Rect2(1065, 210, 389, 322), [Vector2(1127, 334), Vector2(1268, 449), Vector2(1411, 411)]], 
	[Rect2(1009, 601, 392, 241), [Vector2(1054, 672), Vector2(1228, 616), Vector2(1338, 773)]], 
]
const BUILDINGS: = [
	[Rect2(471, 220, 159, 115), "ESTAÇÃO DO FAROL", Color("#7d9392")], 
	[Rect2(1238, 269, 166, 142), "HANGAR DA ENCOSTA", Color("#938a79")], 
	[Rect2(1072, 708, 152, 108), "PORTO DAS SALINAS", Color("#87988a")], 
	[Rect2(768, 523, 147, 101), "POSTO DE SOCORRO", Color("#75878c")], 
]
const GATES: = [Vector2(559, 739), Vector2(731, 650), Vector2(895, 529), Vector2(1115, 387), Vector2(1377, 239)]
const FRIENDS: = [
	[Vector2(274, 826), "Inês", "Estou bem. Vi um farol a norte. Se houver rádio, talvez consigamos voltar a chamar alguém."], 
	[Vector2(424, 836), "Tomé", "Há um hangar a leste e um porto a sul. Se trouxeres as peças, fico aqui a preparar a pista."], 
]
const PHASES: = ["intro", "ground", "escape", "end"]

var controls: = Bindings.new()
var save_path: = SAVE
var testing: = false
var state: Dictionary
var walls: Array[Rect2] = []
var trees: PackedVector2Array
var coastline: = PackedVector2Array(LAND)
var enemies: Array[Dictionary] = []
var player_at: = START
var face: = Vector2.DOWN
var pilot: = Vector2(215, 120)
var flight_velocity: = Vector2(100, 54)
var flight_time: = 0.0
var landing_time: = 0.0
var gate_index: = 0
var stamina: = 100.0
var attack_time: = 0.0
var guard_time: = 0.0
var dodge_time: = 0.0
var hurt: = 0.0
var notice: = ""
var notice_for: = 0.0
var autosave: = 0.0
var paused: = false
var mapping: = false
var departed: = false
var passenger_at: = Vector2(560, 270)
var aerial_view: = false
var wildlife: Array[Vector2] = []

func _ready() -> void :
	texture_repeat = TEXTURE_REPEAT_ENABLED
	for building: Array in BUILDINGS:
		var box: Rect2 = building[0]
		var at: = box.position
		var bottom: = box.end.y
		var side: = box.end.x
		var door: = box.get_center().x
		walls.append_array([Rect2(at.x, at.y, box.size.x, 11), Rect2(at.x, at.y, 11, box.size.y), 
			Rect2(side - 11, at.y, 11, box.size.y), Rect2(at.x, bottom - 11, door - at.x - 26, 11), 
			Rect2(door + 26, bottom - 11, side - door - 26, 11)])
	walls.append_array([Rect2(687, 351, 117, 41), Rect2(922, 663, 66, 94), Rect2(992, 327, 65, 155)])
	var detail: = RandomNumberGenerator.new()
	detail.seed = 368
	for i in range(220):
		var spot: = Vector2(detail.randf_range(164, 1520), detail.randf_range(148, 920))
		if on_land(spot) and not RUNWAY.grow(41).has_point(spot) and not BUILDINGS.any( func(b): return b[0].grow(24).has_point(spot)):
			trees.append(spot)
	if "--colossal-test" in OS.get_cmdline_user_args():
		testing = true
	if prologue_only or testing or not load_game():
		new_flight()

func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not state.is_empty():
		save_game()

func new_flight() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	state = {"phase": "intro", "seed": rng.randi(), "taken": [], "defeated": [], "hp": 100, "position": START}
	player_at = START
	passenger_at = Vector2(560, 270)
	pilot = Vector2(215, 120)
	flight_velocity = Vector2(100, 54)
	flight_time = 0.0
	landing_time = 0.0
	gate_index = 0
	stamina = 100.0
	paused = false
	mapping = false
	aerial_view = false
	enemies.clear()
	set_notice("INÊS — A rádio ficou muda. Olha pela janela. Há uma ilha à frente.", 6.0)

func save_game() -> Error:
	if prologue_only or testing or state.phase == "intro" or int(state.hp) <= 0:
		return OK
	state.position = player_at
	var path: = save_path + ".tmp"
	var file: = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(state)
	file.close()
	return DirAccess.rename_absolute(path, save_path)

func load_game() -> bool:
	var file: = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var record: Variant = file.get_var()
	if not record is Dictionary or record.get("phase") not in PHASES or record.get("phase") == "intro":
		return false
	if not record.get("position") is Vector2 or not valid_position(record.position, 9.0):
		return false
	if not record.get("seed") is int or not record.get("taken") is Array or not record.get("defeated") is Array or not record.get("hp") is int:
		return false
	if record.hp < 1 or record.hp > 100 or record.taken.any( func(id): return id not in SALVAGE):
		return false
	state = record
	player_at = state.position
	spawn_enemies()
	if state.phase == "escape":
		start_escape()
	return true

func on_land(at: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(at, coastline)

func valid_position(at: Vector2, radius: float) -> bool:
	if not on_land(at):
		return false
	return not walls.any( func(wall: Rect2): return wall.grow(radius).has_point(at))

func slide(at: Vector2, motion: Vector2, radius: float) -> Vector2:
	var horizontal: = at + Vector2(motion.x, 0)
	if valid_position(horizontal, radius):
		at = horizontal
	var vertical: = at + Vector2(0, motion.y)
	if valid_position(vertical, radius):
		at = vertical
	return at

func spawn_enemies() -> void :
	enemies.clear()
	wildlife.clear()
	var fauna: = RandomNumberGenerator.new()
	fauna.seed = int(state.seed) + 73301
	for spot in [Vector2(429, 567), Vector2(843, 261), Vector2(1410, 568), Vector2(673, 814)]:
		if fauna.randf() < 0.19:
			wildlife.append(spot)
	var local: = RandomNumberGenerator.new()
	for zone in ZONES.size():
		var site: Array = ZONES[zone]
		local.seed = int(state.seed) + (zone + 1) * 31733
		var count: = local.randi_range(1, 5) if zone == 0 else local.randi_range(2, 7)
		var occupied: Array[Vector2] = []
		for index in count:
			var id: = zone * 16 + index
			var start_points: Array = site[1]
			var origin: Vector2 = start_points[index % start_points.size()]
			var at: = origin
			for attempt in range(7):
				var candidate: = origin + Vector2(local.randf_range(-32, 32), local.randf_range(-31, 31))
				if valid_position(candidate, 11.0) and occupied.all( func(other): return candidate.distance_to(other) > 25.0):
					at = candidate
					break
			var hp: = local.randi_range(30, 52)
			if not valid_position(at, 11.0):
				continue
			occupied.append(at)
			if id not in state.defeated:
				enemies.append({"id": id, "at": at, "home": at, "hp": hp, 
					"warning": 0.0, "recovery": 0.0, "aim": at, "side": 1 if index % 2 == 0 else -1, "heavy": index % 3 == 2})

func crash(controlled: bool) -> void :
	if prologue_only:
		departed = true
		prologue_finished.emit()
		return
	state.phase = "ground"
	player_at = START
	state.hp = 100
	spawn_enemies()
	set_notice("TOMÉ — Estamos todos vivos. Vê o que sobrou do avião." if controlled else
		"INÊS — Estamos vivos. O avião ficou na praia. Reúne-te connosco.", 7.0)
	save_game()

func start_escape() -> void :
	state.phase = "escape"
	mapping = false
	pilot = Vector2(356, 740)
	flight_velocity = Vector2(94, 0)
	gate_index = 0
	set_notice("TOMÉ — Estamos a bordo. Pilota pelos pontos luminosos e afasta-nos da ilha.", 7.0)
	save_game()

func tick_flight(dt: float, movement: Vector2) -> void :
	var before: = flight_time
	flight_time += dt
	var intro: bool = state.phase == "intro"
	if intro and before < 3.0 and flight_time >= 3.0:
		set_notice("TOMÉ — O motor falhou! Os comandos estão a responder mal. Segurem-se!", 6.0)
	var cruise: = 120.0 if intro else 182.0
	var desired: = movement.limit_length() * cruise
	if movement.length_squared() < 0.02:
		desired = flight_velocity.normalized() * cruise
	var gust: = sin(flight_time * 2.8) * (smoothstep(3.0, 9.0, flight_time) * 13.0 if intro else 0.0)
	flight_velocity = flight_velocity.move_toward(desired + Vector2(0, gust), dt * 610.0)
	pilot += flight_velocity * dt
	if intro:
		pilot = pilot.clamp(Vector2(24, 26), Vector2(1624, 982))
		if flight_time > 3.0 and pilot.distance_to(WRECK) < 112.0:
			landing_time += dt
			if landing_time > 0.48:
				crash(true)
		else:
			landing_time = 0.0
		if flight_time >= 15.0:
			crash(false)
		return
	if gate_index < GATES.size() and pilot.distance_to(GATES[gate_index]) < 96.0:
		gate_index += 1
		if gate_index == GATES.size():
			set_notice("INÊS — Vira para leste. Já vemos mar aberto.", 5.0)
	if gate_index >= GATES.size() and pilot.x > 1655.0:
		state.phase = "end"
		save_game()
	else:
		pilot = pilot.clamp(Vector2(25, 30), Vector2(1700, 980))

func movement_input() -> Vector2:
	var x: = float(Input.is_physical_key_pressed(controls.key_for("right")) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(controls.key_for("left")) or Input.is_physical_key_pressed(KEY_LEFT))
	var y: = float(Input.is_physical_key_pressed(controls.key_for("down")) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(controls.key_for("up")) or Input.is_physical_key_pressed(KEY_UP))
	var direction: = Vector2(x, y)
	if controls.pad_active and controls.pad_device in Input.get_connected_joypads():
		var pad_direction: = Vector2(Input.get_joy_axis(controls.pad_device, JOY_AXIS_LEFT_X), Input.get_joy_axis(controls.pad_device, JOY_AXIS_LEFT_Y))
		if pad_direction.length_squared() > 0.08:
			direction = pad_direction
	return direction.limit_length()

func _physics_process(dt: float) -> void :
	if departed:
		return
	queue_redraw()
	if paused or mapping or state.phase == "end" or state.hp <= 0:
		return
	notice_for = maxf(0.0, notice_for - dt)
	var movement: = movement_input()
	if state.phase == "intro":
		passenger_at = (passenger_at + movement * dt * 145.0).clamp(Vector2(282, 239), Vector2(686, 301))
		tick_flight(dt, Vector2.ZERO)
		return
	if state.phase == "escape":
		tick_flight(dt, movement)
		return
	hurt = maxf(0.0, hurt - dt)
	guard_time = maxf(0.0, guard_time - dt)
	attack_time = maxf(0.0, attack_time - dt)
	dodge_time = maxf(0.0, dodge_time - dt)
	if dodge_time > 0.0:
		movement = face
	elif movement.length() > 0.1:
		face = movement.normalized()
	stamina = minf(100.0, stamina + dt * 21.0)
	var speed: = 305.0 if dodge_time > 0.0 else 72.0 if guard_time > 0.0 else 154.0
	player_at = slide(player_at, movement * dt * speed, 11.0)
	tick_enemies(dt)
	autosave += dt
	if autosave > 12.0 and hurt <= 0.0 and state.hp > 0:
		var safe: = enemies.all( func(enemy): return enemy.at.distance_to(player_at) > 105.0)
		if safe:
			autosave = 0.0
			save_game()

func tick_enemies(dt: float) -> void :
	for enemy in enemies:
		var offset: Vector2 = player_at - enemy.at
		var distance: = offset.length()
		if enemy.recovery > 0.0:
			enemy.recovery -= dt
			continue
		if enemy.warning > 0.0:
			enemy.warning -= dt
			if enemy.warning <= 0.0:
				enemy.recovery = 0.91 if enemy.heavy else 0.58
				var radius: = 48.0 if enemy.heavy else 30.0
				if hurt <= 0.0 and dodge_time <= 0.0 and player_at.distance_to(enemy.aim) < radius and clear_blow(enemy.at, player_at):
					if guard_time > 0.0 and not enemy.heavy and face.dot( - offset.normalized()) > 0.35:
						enemy.recovery = 1.15
						stamina = minf(100.0, stamina + 11.0)
						set_notice("Aparo certo. Avança para contra-atacar.", 2.0)
					else:
						state.hp = maxi(0, state.hp - (23 if enemy.heavy else 13))
						hurt = 0.85
			continue
		if distance < 40.0 and clear_blow(enemy.at, player_at):
			if enemies.all( func(other): return other.warning <= 0.0 or player_at.distance_to(other.aim) > 94.0):
				enemy.warning = 0.92 if enemy.heavy else 0.62
				enemy.aim = enemy.at + offset.limit_length(33.0)
			continue
		if distance > 214.0:
			if enemy.at.distance_to(enemy.home) > 5.0:
				enemy.at = slide(enemy.at, enemy.at.direction_to(enemy.home) * dt * 39.0, 10.0)
			continue
		var movement: = offset.normalized()
		for other in enemies:
			if other.id != enemy.id and enemy.at.distance_squared_to(other.at) < 25.0 * 25.0:
				movement += other.at.direction_to(enemy.at) * 0.4
		var current: Vector2 = enemy.at
		enemy.at = slide(current, movement.limit_length() * dt * 67.0, 10.0)
		if current.distance_squared_to(enemy.at) < 0.15:
			enemy.at = slide(current, movement.orthogonal() * enemy.side * dt * 67.0, 10.0)

func clear_blow(from: Vector2, to: Vector2) -> bool:
	for wall in walls:
		for fraction in [0.25, 0.5, 0.75, 1.0]:
			if wall.has_point(from.lerp(to, fraction)):
				return false
	return true

func fight(action: String) -> void :
	if attack_time > 0.0 or guard_time > 0.0 or dodge_time > 0.0:
		return
	var cost: = 22.0 if action == "dodge" else 15.0
	if stamina < cost:
		set_notice("Precisas de recuperar o fôlego.", 1.3)
		return
	stamina -= cost
	if action == "dodge":
		dodge_time = 0.25
	elif action == "guard":
		guard_time = 0.31
	else:
		attack_time = 0.3
		for i in range(enemies.size() - 1, -1, -1):
			var enemy: = enemies[i]
			var offset: Vector2 = enemy.at - player_at
			if offset.length() <= 61.0 and face.dot(offset.normalized()) > 0.38 and clear_blow(player_at, enemy.at):
				enemy.hp -= 33 if enemy.recovery > 0.0 else 24
				enemy.at = slide(enemy.at, offset.normalized() * 12.0, 11.0)
				if enemy.hp <= 0:
					state.defeated.append(enemy.id)
					enemies.remove_at(i)

func nearby() -> String:
	for part: String in SALVAGE:
		if part not in state.taken and player_at.distance_to(SALVAGE[part][1]) < 52.0 and clear_blow(player_at, SALVAGE[part][1]):
			return part
	for index in FRIENDS.size():
		if player_at.distance_to(FRIENDS[index][0]) < 52.0:
			return "friend_%d" % index
	return "wreck" if player_at.distance_to(WRECK) < 72.0 else ""

func interact() -> void :
	var target: = nearby()
	if target in SALVAGE:
		state.taken.append(target)
		set_notice("%s recolhido. Avião · %d/%d." % [SALVAGE[target][0], state.taken.size(), SALVAGE.size()], 3.6)
		save_game()
	elif target.begins_with("friend_"):
		var friend: Array = FRIENDS[int(target.trim_prefix("friend_"))]
		set_notice("%s — %s" % [friend[1].to_upper(), friend[2]], 7.0)
	elif target == "wreck":
		if state.taken.size() >= SALVAGE.size():
			start_escape()
		else:
			set_notice("Faltam peças. Procura no farol, no hangar e no porto. Abre o mapa para te orientares.", 5.0)

func command(action: String) -> void :
	if action == "back" or action == "pause":
		if paused:
			if save_game() != OK:
				set_notice("Não foi possível guardar.", 3.0)
				return
			if standalone:
				get_tree().quit()
				return
			departed = true
			returned_to_menu.emit()
			queue_free()
		elif mapping:
			mapping = false
		else:
			paused = true
		return
	if paused:
		if action == "interact":
			paused = false
		return
	if state.phase == "end":
		if action == "interact":
			new_flight()
		return
	if int(state.hp) <= 0:
		if action == "interact" and not load_game():
			new_flight()
		hurt = 0.0
		return
	if state.phase in ["intro", "escape"]:
		if state.phase == "intro" and action == "interact":
			set_notice("INÊS — Fica perto de nós. O piloto está a tentar levar-nos até à praia.", 4.0)
		if action == "map":
			aerial_view = not aerial_view
		return
	if state.phase != "ground":
		return
	if action == "map":
		mapping = not mapping
	elif not mapping:
		match action:
			"interact": interact()
			"attack", "guard", "dodge": fight(action)
			"save":
				set_notice("Progresso guardado." if save_game() == OK else "Não foi possível guardar.", 2.5)

func _input(event: InputEvent) -> void :
	if departed:
		return
	controls.track_input(event)
	var action: = ""
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			action = "back"
		else:
			action = str(controls.keys.find_key(event.physical_keycode)) if event.physical_keycode in controls.keys.values() else ""
	elif event is InputEventJoypadButton and event.pressed:
		action = controls.pad_action(event.button_index)
		if (paused or mapping) and action == "attack" and controls.pad["back"] < 0:
			action = "back"
	if not action.is_empty():
		get_viewport().set_input_as_handled()
		command(action)

func set_notice(message: String, seconds: float) -> void :
	notice = message
	notice_for = seconds
	queue_redraw()

func _draw() -> void :
	if state.is_empty():
		return
	var screen: = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, screen), SEA)
	if state.phase in ["intro", "escape"] and not aerial_view:
		if state.phase == "intro":
			draw_passenger_cabin(screen)
		else:
			draw_cabin(screen)
		draw_overlay(screen)
		return
	var aerial: bool = state.phase != "ground" or mapping
	var fit: = minf(screen.x / 1710.0, screen.y / 1000.0) if aerial else minf(screen.x / VIEW.x, screen.y / VIEW.y)
	var origin: = (screen - Vector2(1710, 1000) * fit) * 0.5 if aerial else screen * 0.5 - player_at * fit
	draw_set_transform(origin, 0, Vector2.ONE * fit)
	draw_island(aerial)
	if state.phase in ["intro", "escape"]:
		draw_aircraft(pilot, flight_velocity.angle(), 1.0)
		if state.phase == "intro":
			draw_arc(WRECK, 112.0, 0, TAU, 48, GOLD, 3.0, true)
		elif gate_index < GATES.size():
			draw_arc(GATES[gate_index], 92.0, 0, TAU, 48, GOLD, 4.0, true)
		else:
			draw_line(Vector2(1620, 135), Vector2(1680, 135), GOLD, 4.0, true)
			draw_line(Vector2(1680, 135), Vector2(1658, 118), GOLD, 4.0, true)
	elif state.phase == "ground":
		if aerial:
			draw_circle(player_at, 14, LIGHT, true, -1.0, true)
		else:
			draw_wildlife()
			draw_ground_actors()
	draw_set_transform(Vector2.ZERO)
	draw_overlay(screen)


func draw_island(aerial: bool) -> void :
	for offset in [24.0, 52.0, 97.0]:
		var surf: = PackedVector2Array()
		for vertex: Vector2 in LAND:
			surf.append(vertex + Vector2(840, 503).direction_to(vertex) * offset)
		surf.append(surf[0])
		draw_polyline(surf, Color(0.4, 0.6, 0.6, 0.18), 2.0, true)
	var uv: = PackedVector2Array()
	for vertex: Vector2 in LAND:
		uv.append(vertex / 365.0)
	draw_polygon(coastline, PackedColorArray([Color("#9aab84")]), uv, Materials.texture(Materials.GRASS))
	var beach: = PackedVector2Array(LAND)
	beach.append(beach[0])
	draw_polyline(beach, SAND, 12.0, true)
	var paths: = [
		[Vector2(470, 738), Vector2(520, 579), Vector2(451, 443), Vector2(509, 345), Vector2(550, 333)], 
		[Vector2(467, 762), Vector2(678, 775), Vector2(775, 687), Vector2(1004, 637), Vector2(1138, 682), Vector2(1149, 820)], 
		[Vector2(707, 746), Vector2(687, 517), Vector2(887, 455), Vector2(956, 244), Vector2(1154, 224), Vector2(1330, 315)], 
		[Vector2(519, 346), Vector2(691, 284), Vector2(907, 197), Vector2(1154, 224)], 
		[Vector2(1140, 706), Vector2(1299, 601), Vector2(1443, 464), Vector2(1332, 418)], 
	]
	for path: Array in paths:
		draw_polyline(PackedVector2Array(path), Color("#4c5141"), 24.0, true)
		draw_polyline(PackedVector2Array(path), Color("#99856c"), 14.0, true)
	Materials.paint(self, RUNWAY, Materials.ROAD, Color("#c1bdab"))
	draw_rect(RUNWAY.grow(-3), Color("#bcb49a"), false, 2.0)
	for x in range(220, 550, 29):
		draw_line(Vector2(x, 740), Vector2(x + 13, 740), Color("#d0c297"), 2.0)
	for i in trees.size():
		var at: = trees[i]
		var radius: = 10.0 + float(i % 7)
		draw_circle(at + Vector2(6, 8), radius + 3, Color("#1f302c74"), true, -1.0, true)
		draw_circle(at, radius, Color("#4d6452").lerp(Color("#849571"), float(i % 7) / 8.0), true, -1.0, true)
		draw_circle(at - Vector2(3, 3), radius * 0.66, Color("#626f51"), true, -1.0, true)
	for building: Array in BUILDINGS:
		var box: Rect2 = building[0]
		var hue: Color = building[2]
		draw_rect(Rect2(box.position + Vector2(8, 10), box.size), Color("#28333088"))
		Materials.paint(self, box, Materials.CONCRETE, hue)
		if aerial or not box.grow(-9).has_point(player_at):
			Materials.paint(self, box.grow(-6), Materials.ROOF, hue)
			draw_line(box.position + Vector2(6, box.size.y / 2.0), box.get_center() + Vector2(box.size.x / 2.0 - 6, 0), hue.lightened(0.24), 3)
		else:
			draw_rect(Rect2(box.position + Vector2(20, 24), Vector2(38, 12)), hue.darkened(0.4))
		label_at(Vector2(box.get_center().x, box.end.y + 24), building[1], 13 if aerial else 12, LIGHT)
	for wall in walls:
		Materials.paint(self, wall, Materials.STONE, Color("#939383"))
		draw_line(wall.position, Vector2(wall.end.x, wall.position.y), Color("#bac1ac"), 2)
	if state.phase == "ground":
		draw_aircraft(WRECK, -0.07, 0.97)
		for id: String in SALVAGE:
			if id in state.taken:
				continue
			var entry: Array = SALVAGE[id]
			var at: Vector2 = entry[1]
			if aerial:
				draw_arc(at, 13, 0, TAU, 16, GOLD, 3, true)
			elif at.distance_to(player_at) < 121.0:
				draw_texture_rect(Items.preview(entry[3]), Rect2(at - Vector2(13, 11), Vector2(26, 22)), false)


func draw_ground_actors() -> void :
	for entry: Array in FRIENDS:
		draw_character(FRIEND, entry[0], Color.WHITE)
	for enemy in enemies:
		if enemy.warning > 0.0:
			var radius: = 48.0 if enemy.heavy else 30.0
			var ink: = Color("#d599f4") if enemy.heavy else GOLD
			draw_arc(enemy.aim, radius, 0, TAU, 25, ink, 2.5, true)
			draw_arc(enemy.aim, radius - 5.0, 0, TAU * clampf(1.0 - enemy.warning / (0.92 if enemy.heavy else 0.62), 0.0, 1.0), 22, ink, 3.5, true)
		draw_character(INFECTED, enemy.at, Color("#d1bea5") if enemy.heavy else Color.WHITE)
	draw_character(PLAYER, player_at, Color("#f9a396") if hurt > 0.56 else Color.WHITE)
	if attack_time > 0.16:
		draw_arc(player_at, 55.0, face.angle() - 0.76, face.angle() + 0.76, 20, LIGHT, 3.5, true)
	if guard_time > 0.0:
		draw_arc(player_at, 26.0, face.angle() - 0.84, face.angle() + 0.84, 18, Color("#86d7c6"), 3.0, true)


func draw_character(texture: Texture2D, at: Vector2, tint: Color) -> void :
	draw_circle(at + Vector2(3, 0), 11.0, Color("#19212189"), true, -1.0, true)
	draw_texture_rect(texture, Rect2(at - Vector2(22, 43), Vector2(44, 44)), false, tint)


func draw_aircraft(at: Vector2, heading: float, scale_factor: float) -> void :
	var shape: = PackedVector2Array([Vector2(39, 0), Vector2(20, -7), Vector2(4, -7), Vector2(-9, -34), 
		Vector2(-23, -35), Vector2(-15, -7), Vector2(-32, -5), Vector2(-42, -15), Vector2(-48, -14), 
		Vector2(-43, 0), Vector2(-48, 14), Vector2(-42, 15), Vector2(-32, 5), Vector2(-15, 7), 
		Vector2(-23, 35), Vector2(-9, 34), Vector2(4, 7), Vector2(20, 7)])
	var body: = PackedVector2Array()
	var shade: = PackedVector2Array()
	for vertex in shape:
		var point: = vertex.rotated(heading) * scale_factor
		body.append(at + point)
		shade.append(at + point + Vector2(11, 13))
	draw_colored_polygon(shade, Color("#151d2580"))
	draw_colored_polygon(body, Color("#d3d5ca"))
	draw_line(at + Vector2(-12, 0).rotated(heading), at + Vector2(31, 0).rotated(heading), Color("#586f77"), 4.0, true)
	draw_circle(at + Vector2(15, 0).rotated(heading), 4.0, Color("#213d51"), true, -1, true)


func label_at(at: Vector2, value: String, height: int, tint: Color) -> void :
	var font: = ThemeDB.fallback_font
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x
	draw_string(font, Vector2(at.x - width * 0.5, at.y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, tint)


func draw_overlay(screen: Vector2) -> void :
	var height: = clampi(roundi(screen.y * 0.027), 13, 24)
	var screen_center: = screen.x * 0.5
	var title: String = {"intro": "Voo sobre a ilha", "ground": "Ilha das Salinas · Após o apagão", 
		"escape": "Descolagem", "end": "Missão concluída"}[state.phase]
	draw_rect(Rect2(0, 0, screen.x, 62), Color("#101d23e8"))
	label_at(Vector2(screen_center, 26), title, height + 4, LIGHT)
	var detail: = ""
	match state.phase:
		"intro":
			detail = "%s · Anda pela cabine." % controls.movement_prompt()
		"ground":
			detail = "Peças %d/%d   ·   Vitalidade %d   ·   Fôlego %d   ·   %s Mapa" % [state.taken.size(), SALVAGE.size(), state.hp, int(stamina), controls.prompt("map")]
		"escape":
			detail = "%s · %s" % [controls.movement_prompt(), "Atravessa os círculos %d/%d para sair da ilha." % [gate_index, GATES.size()] if gate_index < GATES.size() else "Segue para leste até mar aberto."]
		"end":
			detail = "Diogo e os amigos deixaram a ilha no avião que repararam."
	if state.phase in ["intro", "escape"]:
		detail += " · %s %s" % [controls.prompt("map"), "Cabine" if aerial_view else "Vista aérea"]
	label_at(Vector2(screen_center, 49), detail, height - 1, GOLD)
	var prompt: = ""
	if state.phase == "ground" and not mapping:
		var target: = nearby()
		if target in SALVAGE:
			prompt = "%s · Recolher %s" % [controls.prompt("interact"), SALVAGE[target][0]]
		elif target.begins_with("friend_"):
			prompt = "%s · Falar com %s" % [controls.prompt("interact"), FRIENDS[int(target.trim_prefix("friend_"))][1]]
		elif target == "wreck":
			prompt = "%s · %s" % [controls.prompt("interact"), "Reparar e descolar" if state.taken.size() >= SALVAGE.size() else "Inspecionar o avião"]
		else:
			prompt = "%s Atacar   ·   %s Aparar   ·   %s Esquivar" % [controls.prompt("attack"), controls.prompt("guard"), controls.prompt("dodge")]
	if notice_for > 0.0 or not prompt.is_empty():
		draw_rect(Rect2(0, screen.y - 72, screen.x, 72), Color("#101d23e8"))
	if notice_for > 0.0:
		label_at(Vector2(screen_center, screen.y - 44), notice, height, LIGHT)
	if not prompt.is_empty():
		label_at(Vector2(screen_center, screen.y - 17), prompt, height - 1, GOLD)
	if paused or int(state.hp) <= 0 or state.phase == "end":
		draw_rect(Rect2(Vector2.ZERO, screen), Color("#121f26df"))
		var headline: String = "Pausa" if paused else "O avião levantou voo" if state.phase == "end" else "Diogo caiu"
		label_at(Vector2(screen_center, screen.y * 0.45), headline, height * 2, LIGHT)
		if not paused and state.phase == "end":
			label_at(Vector2(screen_center, screen.y * 0.45 + 32), "Diogo, Inês e Tomé chegaram a mar aberto.", height, LIGHT)
		var choice: = "%s Retomar · %s %s" % [controls.prompt("interact"), controls.prompt("back"), "Sair" if standalone else "Menu principal"] if paused else "%s %s · %s Pausa" % [controls.prompt("interact"), "Nova viagem" if state.phase == "end" else "Retomar gravação", controls.prompt("back")]
		label_at(Vector2(screen_center, screen.y * 0.58), choice, height, GOLD)

func draw_passenger_cabin(screen: Vector2) -> void :
	var scale_factor: = minf(screen.x / 960.0, screen.y / 540.0)
	draw_set_transform((screen - Vector2(960, 540) * scale_factor) * 0.5, 0, Vector2.ONE * scale_factor)
	draw_rect(Rect2(0, 0, 960, 540), Color("#254c60"))
	for i in range(90):
		var wave: = Vector2(fposmod(i * 83.0 - flight_time * 54.0, 1000.0), fposmod(i * 39.0, 540.0))
		draw_line(wave, wave + Vector2(18 + i % 23, 0), Color("#a5c1c84d"), 2, true)
	var whale: = Vector2(fposmod(750.0 - flight_time * 22.0, 960.0), 424.0)
	draw_line(whale, whale + Vector2(42, -4), Color("#578591"), 13, true)
	draw_polyline(PackedVector2Array([whale + Vector2(6, -2), whale + Vector2(-14, -10), whale + Vector2(-11, 6)]), Color("#578591"), 5, true)
	var coast_x: = 1120.0 - flight_time * 42.0
	draw_colored_polygon(PackedVector2Array([Vector2(coast_x, 540), Vector2(coast_x + 45, 431), 
		Vector2(coast_x + 144, 376), Vector2(1100, 354), Vector2(1100, 540)]), Color("#637c63"))
	var wing: = PackedVector2Array([Vector2(385, 208), Vector2(514, 79), Vector2(594, 78), Vector2(526, 226), 
		Vector2(526, 312), Vector2(594, 462), Vector2(514, 461), Vector2(385, 331)])
	draw_colored_polygon(wing, Color("#879ba0"))
	draw_line(Vector2(557, 89), Vector2(486, 213), Color("#c4cbc3"), 3)
	draw_line(Vector2(486, 328), Vector2(557, 452), Color("#c4cbc3"), 3)
	var hull: = PackedVector2Array([Vector2(112, 266), Vector2(216, 170), Vector2(727, 170), 
		Vector2(825, 197), Vector2(869, 270), Vector2(825, 343), Vector2(727, 370), Vector2(216, 370)])
	draw_colored_polygon(hull, Color("#252f37"))
	Materials.paint(self, Rect2(223, 185, 516, 169), Materials.WOOD, Color("#9f8c79"))
	draw_rect(Rect2(229, 239, 511, 62), Color("#5b625e"))
	for x in range(289, 711, 72):
		for top in [true, false]:
			var y: = 198 if top else 310
			var seat: = Rect2(x, y, 44, 30)
			draw_rect(seat.grow(2), Color("#30434a"))
			draw_rect(seat, Color("#667f84"))
			draw_rect(Rect2(x + 33, y, 10, 30), Color("#a0aaa2"))
			var window: = Vector2(x, 174 if top else 359)
			draw_rect(Rect2(window, Vector2(32, 7)), Color("#78a4b3"))
			draw_line(window + Vector2(fposmod(flight_time * 25.0, 23.0), 3), window + Vector2(fposmod(flight_time * 25.0, 23.0) + 7, 3), Color("#c0d8dd"), 1)
	draw_rect(Rect2(752, 219, 66, 104), Color("#50656a"))
	draw_rect(Rect2(795, 238, 35, 63), Color("#7d969c"))
	draw_line(Vector2(750, 201), Vector2(750, 339), Color("#abb9b4"), 4)
	draw_character(FRIEND, Vector2(455, 224), Color("#e8d2ba"))
	draw_character(FRIEND, Vector2(532, 345), Color("#c3d6c6"))
	draw_character(PLAYER, passenger_at, Color.WHITE)
	label_at(Vector2(455, 238), "Inês", 13, LIGHT)
	label_at(Vector2(532, 357), "Tomé", 13, LIGHT)
	if flight_time > 3.0:
		draw_circle(Vector2(755, 211), 7, Color("#e89967"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func draw_cabin(screen: Vector2) -> void :
	var scale_factor: = minf(screen.x / 960.0, screen.y / 540.0)
	var offset: = (screen - Vector2(960, 540) * scale_factor) * 0.5
	draw_set_transform(offset, 0.0, Vector2.ONE * scale_factor)
	var target: Vector2 = WRECK if state.phase == "intro" else GATES[gate_index] if gate_index < GATES.size() else Vector2(1750, pilot.y)
	var bearing: = pilot.direction_to(target)
	var heading: = flight_velocity.normalized()
	var sea_line: = 207.0 + heading.y * 22.0
	draw_rect(Rect2(0, 0, 960, sea_line), Color("#859c9d"))
	draw_rect(Rect2(0, sea_line, 960, 540 - sea_line), Color("#284e60"))
	for index in range(50):
		var x: = fposmod(index * 127.0 - pilot.x * 0.36, 1000.0) - 25.0
		var depth: = fposmod(index * 73.0 + pilot.y * 0.38, 190.0)
		draw_line(Vector2(x, sea_line + depth), Vector2(x + 8.0 + depth * 0.35, sea_line + depth), Color("#a3c4c64d"), 1.5, true)
	var coast_x: = clampf(480.0 + (bearing.x - heading.x) * 255.0, 145.0, 815.0)
	draw_colored_polygon(PackedVector2Array([Vector2(coast_x - 162, sea_line + 14), Vector2(coast_x - 98, sea_line - 21), 
		Vector2(coast_x + 19, sea_line - 45), Vector2(coast_x + 97, sea_line - 24), Vector2(coast_x + 166, sea_line + 14)]), 
		Color("#50685e") if gate_index < GATES.size() else Color("#385769"))
	if gate_index < GATES.size():
		draw_line(Vector2(coast_x - 158, sea_line + 14), Vector2(coast_x + 163, sea_line + 14), Color("#a79d78"), 4.0, true)
	var swim: = Vector2(fposmod(155.0 + flight_time * 19.0, 700.0) + 115.0, sea_line + 72.0)
	draw_line(swim - Vector2(24, 0), swim + Vector2(18, 0), Color("#75a5ab"), 9, true)
	draw_polyline(PackedVector2Array([swim + Vector2(11, 0), swim + Vector2(26, -8), swim + Vector2(22, 6)]), Color("#75a5ab"), 4, true)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 62), Vector2(132, 62), Vector2(71, 334), Vector2(0, 374)]), Color("#29393e"))
	draw_colored_polygon(PackedVector2Array([Vector2(828, 62), Vector2(960, 62), Vector2(960, 374), Vector2(889, 334)]), Color("#29393e"))
	for x in [323, 637]:
		draw_line(Vector2(x + (480 - x) * 0.24, 62), Vector2(x, 336), Color("#30434a"), 13.0, true)
		draw_line(Vector2(x + (480 - x) * 0.24 + 3, 62), Vector2(x + 3, 336), Color("#799093"), 2.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(45, 349), Vector2(180, 321), Vector2(780, 321), 
		Vector2(915, 349), Vector2(960, 540), Vector2(0, 540)]), Color("#25343b"))
	draw_line(Vector2(160, 329), Vector2(800, 329), Color("#8c9a90"), 3)
	Materials.paint(self, Rect2(255, 350, 450, 122), Materials.CONCRETE, Color("#657474"))
	for index in range(5):
		var at: = Vector2(336 + index * 72, 391)
		var ink: = Color("#eb926a") if state.phase == "intro" and flight_time > 3.0 and index == 2 else Color("#b5d5ad")
		draw_circle(at, 21, Color("#202d31"), true, -1.0, true)
		draw_arc(at, 18, 0.4, TAU - 0.4, 25, Color("#5e7779"), 2.0, true)
		draw_line(at, at + Vector2(12, 0).rotated(flight_time * 0.34 + index), ink, 2.0, true)
	draw_character(FRIEND, Vector2(159, 460), Color("#e8d2ba"))
	draw_character(FRIEND, Vector2(801, 460), Color("#c3d6c6"))
	label_at(Vector2(159, 481), "Inês", 16, LIGHT)
	label_at(Vector2(801, 481), "Tomé", 16, LIGHT)
	var cue: = Vector2(480 + bearing.x * 94.0, 203 + bearing.y * 62.0)
	draw_arc(cue, 20, 0, TAU, 28, GOLD, 2.5, true)
	draw_line(cue, cue + bearing * 32.0, GOLD, 3.0, true)
	label_at(cue + Vector2(0, 41), "%s · %d" % ["PISTA" if state.phase == "intro" else "ROTA", roundi(pilot.distance_to(target))], 15, LIGHT)
	draw_set_transform(Vector2.ZERO)


func draw_wildlife() -> void :
	for origin in wildlife:
		var distance: = player_at.distance_to(origin)
		if distance > 230.0:
			continue
		var direction: = player_at.direction_to(origin)
		var flee: = 1.0 - smoothstep(25.0, 118.0, distance)
		var at: = origin + direction * flee * 45.0
		var sway: = sin(Time.get_ticks_msec() * 0.007 + origin.x) * (1.0 + flee * 4.0)
		at.y += sway
		draw_ellipse_animal(at, direction.x > 0)


func draw_ellipse_animal(at: Vector2, east: bool) -> void :
	var sign_x: = 1.0 if east else -1.0
	draw_circle(at + Vector2(2, 4), 10, Color("#212e265e"), true, -1.0, true)
	draw_line(at + Vector2(-8, 0), at + Vector2(7, -1), Color("#985f42"), 7.0, true)
	draw_line(at + Vector2(-16 * sign_x, 3), at + Vector2(-5 * sign_x, 0), Color("#aa724d"), 4.0, true)
	draw_circle(at + Vector2(9 * sign_x, -2), 3.5, Color("#bd9064"), true, -1.0, true)
	draw_line(at + Vector2(7 * sign_x, -4), at + Vector2(7 * sign_x, -8), Color("#8d513a"), 2.0, true)
