extends Node2D

const Story = preload("res://scripts/story.gd")
const Figure = preload("res://scripts/figure.gd")
const Terrain = preload("res://scripts/scenery.gd")
const AtmosphereFX = preload("res://scripts/atmosphere.gd")
const Interface = preload("res://scripts/interface.gd")
const Soundscape = preload("res://scripts/soundscape.gd")
const SAVE: = "user://colossal.save"
const SPAWNS: = [
	Vector2(665, 537), Vector2(875, 700), Vector2(1040, 510), 
	Vector2(1320, 396), Vector2(1674, 637), Vector2(1840, 830), 
	Vector2(1550, 876), Vector2(689, 864)
]
const LOCATIONS: = [
	["mara", Vector2(410, 662), "Falar com Mara", ""], 
	["medical", Vector2(523, 670), "Revistar carrinha", "bandages"], 
	["pantry", Vector2(1070, 419), "Recolher provisões", "food"], 
	["battery", Vector2(1430, 355), "Recolher bateria", "battery"], 
	["radio", Vector2(1492, 405), "Usar o rádio", ""], 
	["cache", Vector2(1640, 823), "Abrir estojo", "bandages"], 
	["pier", Vector2(1960, 981), "Sinalizar a lancha", ""]
]

var story: = Story.new()
var sound: = Soundscape.new()
var player: CharacterBody2D
var hud: Control
var weather: Control
var camera: Camera2D
var lamp: PointLight2D
var beacon: PointLight2D
var enemies: Dictionary = {}
var markers: Dictionary = {}
var near: Array = []
var line: = ""
var line_time: = 0.0
var decision: = false
var inventory: = false
var elapsed: = 0.0
var stamina: = 100.0
var cooldown: = 0.0
var invulnerable: = 0.0
var save_timer: = 0.0
var intro: = 7.0
var ambient_update: = 0.0
var flashlight: = true
var storm: = 0.0
var daylight: = 0.0
var radio_noise: = 0.0
var testing: = false
var save_path: = SAVE

func _ready() -> void :
	testing = "--colossal-test" in OS.get_cmdline_user_args()
	if not testing:
		load_game()
	add_child(sound)
	player = spawn_actor(Vector2(story.data.x, story.data.y), Color("#bb925f"))
	var mara: = spawn_actor(LOCATIONS[0][1], Color("#64857f"))
	mara.face = Vector2.LEFT
	for index in range(SPAWNS.size()):
		if index in story.data.dead:
			continue
		var enemy: = spawn_actor(SPAWNS[index], Color("#686453"))
		enemy.skin = Color("#8e9a73")
		enemy.infected = true
		enemies[index] = enemy
	for point in LOCATIONS:
		var token: = make_marker(point[1], point[0])
		markers[point[0]] = token
		token.visible = point[0] not in story.data.loot
	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.zoom = Vector2(1.18, 1.18)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_right = 2200
	camera.limit_top = 0
	camera.limit_bottom = 1250
	camera.position = player.position
	add_child(camera)
	camera.make_current()
	camera.reset_smoothing()
	var gradient: = make_light_texture()
	lamp = make_light(player.position, Color("#ffe1aa"), 1.0, 0.76, gradient)
	lamp.shadow_enabled = true
	lamp.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	make_light(Vector2(185, 555), Color("#d97445"), 1.2, 0.64, gradient)
	make_light(Vector2(1488, 390), Color("#76a99b"), 0.9, 0.76, gradient)
	beacon = make_light(Vector2(1960, 981), Color("#e5ad66"), 0.25, 0.95, gradient)
	weather = AtmosphereFX.new()
	$HUD.add_child(weather)
	hud = Interface.new()
	hud.game = self
	$HUD.add_child(hud)
	if intro > 0:
		sound.signal_cue()
		say("RÁDIO 07   —   Se alguém me ouve, procurem o posto antes de escurecer.", 7.0)
	update_light()

func spawn_actor(at: Vector2, coat: Color) -> CharacterBody2D:
	var actor: = Figure.new()
	actor.position = at
	actor.jacket = coat
	$Actors.add_child(actor)
	return actor

func make_marker(at: Vector2, id: String) -> Polygon2D:
	var marker: = Polygon2D.new()
	marker.position = at
	marker.polygon = PackedVector2Array([Vector2(0, -12), Vector2(7, -5), Vector2(0, 2), Vector2(-7, -5)])
	marker.color = Color("#c6b27c") if id != "mara" else Color("#87b8a9")
	$Actors.add_child(marker)
	return marker

func make_light_texture() -> GradientTexture2D:
	var gradient: = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.24, 0.58, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(0.8, 0.8, 0.8, 0.82), 
		Color(0.47, 0.47, 0.47, 0.42), Color(0, 0, 0, 0)])
	var texture: = GradientTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	texture.gradient = gradient
	return texture

func make_light(at: Vector2, tint: Color, energy: float, scale_factor: float, texture: Texture2D) -> PointLight2D:
	var light: = PointLight2D.new()
	light.position = at
	light.texture = texture
	light.texture_scale = scale_factor
	light.color = tint
	light.energy = energy
	add_child(light)
	return light

func _physics_process(delta: float) -> void :
	if story.data.health <= 0 or story.data.escaped:
		hud.queue_redraw()
		return
	elapsed += delta
	story.advance(delta * 1.65)
	line_time = maxf(line_time - delta, 0)
	intro = maxf(intro - delta, 0)
	invulnerable = maxf(0, invulnerable - delta)
	cooldown = maxf(0, cooldown - delta)
	radio_noise = maxf(0, radio_noise - delta)
	var direction: = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	direction += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), 
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	direction = direction.limit_length()
	var running: = Input.is_physical_key_pressed(KEY_SHIFT) and direction != Vector2.ZERO and stamina > 8
	stamina = clampf(stamina + delta * (-33.0 if running else 22.0), 0.0, 100.0)
	player.step(direction, 290.0 if running else 186.0, delta)
	player.position = player.position.clamp(Terrain.BOUNDS.position, Terrain.BOUNDS.end)
	camera.position = player.position + player.get_real_velocity().limit_length(290.0) * 0.07
	lamp.position = player.position + player.face * 48
	update_enemies(delta, running)
	find_interaction()
	if decision and (near.is_empty() or near[0] != "mara"):
		decision = false
	ambient_update += delta
	if ambient_update >= 0.1:
		ambient_update = 0
		update_light()
	save_timer += delta
	if save_timer >= 12.0:
		save_game()
	hud.queue_redraw()

func update_enemies(delta: float, running: bool) -> void :
	var detection: = 250.0 if running else 145.0
	detection += (1.0 - daylight) * 38.0
	if radio_noise > 0.0:
		detection += 135.0
	for id in enemies:
		var enemy: CharacterBody2D = enemies[id]
		var offset: = player.position - enemy.position
		if offset.length_squared() > 670.0 * 670.0:
			continue
		var distance: = offset.length()
		var direction: = Vector2.ZERO
		if distance < detection and distance > 22.0:
			direction = offset.normalized()
			if enemy.test_move(enemy.transform, direction * 26.0):
				var detour: = direction.orthogonal()
				direction = - detour if enemy.test_move(enemy.transform, detour * 24.0) else detour
		elif distance >= detection:
			var patrol: Vector2 = SPAWNS[id] + Vector2(sin(elapsed * 0.46 + id) * 36, cos(elapsed * 0.43 + id) * 28)
			direction = (patrol - enemy.position).limit_length(30.0) / 30.0
		enemy.step(direction, (91.0 if distance < detection else 50.0), delta)
		if distance < 27.0 and invulnerable <= 0 and wall_clear(enemy.position, player.position):
			story.data.health = maxi(0, story.data.health - 18)
			player.impact_velocity = offset.normalized() * 110.0
			invulnerable = 0.85
			say("Foste atingido. Afasta-te e usa um penso com H.", 2.8)

func update_light() -> void :
	daylight = clampf(sin((float(story.data.minute) - 360.0) / 1440.0 * TAU) * 1.65, 0.0, 1.0)
	var dusk: = 1.0 - clampf(absf(float(story.data.minute) - 1110.0) / 150.0, 0.0, 1.0)
	storm = smoothstep(0.24, 0.76, sin(elapsed * 0.035 - 0.65))
	var tint: = Color("#778b9b").lerp(Color("#ede6cf"), daylight).lerp(Color("#d1ad91"), dusk * 0.53)
	$Atmosphere.color = tint.darkened(storm * 0.17)
	lamp.enabled = flashlight
	lamp.energy = lerpf(1.16, 0.38, daylight)
	beacon.energy = 1.12 if story.data.radio else 0.25
	weather.storm = storm
	sound.set_rain(storm)

func find_interaction() -> void :
	near = []
	var best: = 64.0 * 64.0
	for point in LOCATIONS:
		if point[0] in story.data.loot:
			continue
		var distance: = player.position.distance_squared_to(point[1])
		if distance < best:
			best = distance
			near = point

func _unhandled_key_input(event: InputEvent) -> void :
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if story.data.health <= 0 or story.data.escaped:
		if event.physical_keycode == KEY_R:
			restart()
		return
	match event.physical_keycode:
		KEY_E: interact()
		KEY_I: inventory = not inventory
		KEY_H:
			if story.heal():
				say("Ferida tratada.", 3)
				save_game()
			else:
				say("Sem feridas a tratar ou sem pensos.", 3)
		KEY_F: flashlight = not flashlight
		KEY_SPACE: attack()
		KEY_1:
			if decision: resolve_mara(true)
		KEY_2:
			if decision: resolve_mara(false)
		KEY_F5:
			if save_game() == OK:
				say("Progresso guardado.", 2)
			else:
				say("Falha ao guardar o progresso.", 3)

func attack() -> void :
	if cooldown > 0 or stamina < 19:
		return
	cooldown = 0.39
	player.swing = 0.19
	stamina -= 19
	for id in enemies.keys():
		var enemy: CharacterBody2D = enemies[id]
		var offset: = enemy.position - player.position
		if offset.length_squared() > 76.0 * 76.0 or player.face.dot(offset.normalized()) < -0.12:
			continue
		if not wall_clear(player.position, enemy.position):
			continue
		enemy.hp -= 1
		sound.impact_cue()
		enemy.impact_velocity = offset.normalized() * 155.0
		if enemy.hp <= 0:
			story.data.dead.append(id)
			enemy.queue_free()
			enemies.erase(id)

func wall_clear(from: Vector2, to: Vector2) -> bool:
	var sight: = PhysicsRayQueryParameters2D.create(from, to, 1)
	return get_world_2d().direct_space_state.intersect_ray(sight).is_empty()

func interact() -> void :
	if near.is_empty():
		return
	var id: String = near[0]
	match id:
		"mara":
			if story.data.memory == "":
				decision = true
				say("MARA   —   Ainda tens comida? Eu sei onde acaba esta estrada.", 9)
			elif story.data.trust > 0 and not story.data.aid:
				story.data.aid = true
				story.data.bandages += 1
				say("MARA   —   Lembro-me da comida. Leva este penso. A lancha espera no cais, a sudeste.", 7)
			else:
				say("MARA   —   Vou avisar a lancha." if story.data.trust > 0 else "MARA   —   Lembro-me da tua resposta. Terás de encontrar a saída sozinho.", 6)
		"radio":
			if story.repair():
				radio_noise = 5.0
				sound.signal_cue()
				say("RÁDIO 07   —   Recebido. Segue para o cais a sudeste. Procura a luz âmbar.", 7)
			elif story.data.radio:
				say("RÁDIO 07   —   A lancha espera no cais a sudeste.", 5)
			else:
				say("Falta uma bateria. Há uma na bancada do posto.", 4)
		"pier":
			if story.escape():
				save_game()
			else:
				say("O cais está vazio. Chama a lancha pelo rádio do posto.", 5)
		_:
			if story.take(id, near[3]):
				markers[id].hide()
				say("Guardado no inventário.", 2.5)
	save_game()

func resolve_mara(share: bool) -> void :
	if not story.decide(share):
		say("Não tens comida para partilhar.", 3)
		return
	decision = false
	say("MARA   —   Obrigada. Procura o rádio no posto, a nordeste." if share else "MARA   —   Entendido. Vou lembrar-me.", 5)
	save_game()

func say(message: String, seconds: float) -> void :
	line = message
	line_time = seconds

func objective() -> String:
	if story.data.radio:
		return "Chega ao cais a sudeste"
	if story.data.battery > 0:
		return "Liga o rádio no posto"
	return "Procura uma bateria no posto a nordeste"

func save_game() -> Error:
	save_timer = 0
	if testing or story.data.health <= 0:
		return ERR_UNAVAILABLE
	story.data.x = player.position.x
	story.data.y = player.position.y
	var file: = FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(story.data)
	file.flush()
	var result: = file.get_error()
	file.close()
	if result != OK:
		return result
	return DirAccess.rename_absolute(save_path + ".tmp", save_path)

func load_game() -> void :
	var file: = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var saved: Variant = file.get_var()
	if saved is Dictionary:
		story.restore(saved)
		intro = 0

func restart() -> void :
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	get_tree().reload_current_scene()

func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(player):
		save_game()
