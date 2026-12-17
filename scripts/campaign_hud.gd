extends Control

const TITLE_ART: = preload("res://assets/bruma/capa-diogo.png")
var resume_location: = ""
var resume_mission: = ""
var resume_backup: = false
const HOME_WIDTH: = 358.0
const HOME_HEIGHT: = 503.0
var title_font: FontVariation
var home_fade: GradientTexture2D

const ItemArt = preload("res://scripts/item_art.gd")
const Terrain = preload("res://scripts/campaign_terrain.gd")
const Materials = preload("res://scripts/bruma_materials.gd")
const MAP_WORLD: = Rect2(-340, -550, 2580, 2052)
const FULL_MAP_SIZE: = Vector2(778, 554)
const FULL_MAP_CIRCLE: = Vector2(248, 292)
const FULL_MAP_RADIUS: = 188.0
const PIN_TINT: = Color("#e6a5ff")
const CARDINALS: = ["N", "NE", "E", "SE", "S", "SO", "O", "NO"]
const PAPER: = Color("#f2e7d1")
const GOLD: = Color("#e9a44c")
const SIGNAL: = Color("#65cad2")
const SOFT: = Color("#aebbb2")
const PANEL: = Color(0.09, 0.145, 0.169, 0.96)
const ACHIEVEMENTS_PER_PAGE: = 6
const ACHIEVEMENT_FILTERS: = ["Todas", "Por desbloquear", "Concluídas"]
var game
var menu_box: VBoxContainer
var layout: = ""
var font: Font
var buttons: Dictionary = {}
var compass_angle: = 0.0
var button_parent: VBoxContainer
var settings_scroll: ScrollContainer
var map_texture: ImageTexture
var mapped_region: = -1
var mapped_floor: = -1
var rounded_styles: Dictionary = {}
var menu_time: = 0.0
var menu_layout_time: = 0.0

func _ready() -> void :
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	font = ThemeDB.fallback_font
	title_font = FontVariation.new()
	title_font.base_font = font
	title_font.variation_embolden = 0.8
	var fade: = Gradient.new()
	fade.colors = PackedColorArray([Color("#0c171c"), Color("#0c171cf5"), Color("#0c171c00")])
	fade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	home_fade = GradientTexture2D.new()
	home_fade.gradient = fade
	home_fade.height = 2
	home_fade.width = 256
	menu_box = VBoxContainer.new()
	menu_box.position = Vector2(58, 317)
	menu_box.custom_minimum_size.x = 365
	menu_box.add_theme_constant_override("separation", 8)
	add_child(menu_box)

func _process(dt: float) -> void :
	menu_time += dt
	if is_instance_valid(game.player):
		var bearing: float = game.player.face.angle() + PI / 2.0
		compass_angle = lerp_angle(compass_angle, bearing, 1.0 - exp( - dt * 16.0))
	var screen: = "game"
	if game.testing_gamepad and game.pad_test_back_at > 0 and Time.get_ticks_msec() >= game.pad_test_back_at:
		game.testing_gamepad = false
		game.pad_test_back_at = 0
	if game.testing_gamepad: screen = "pad_test"
	elif game.controls_guide: screen = "controls_guide"
	elif game.editing_controls: screen = "bindings"
	elif game.options: screen = "options"
	elif game.confirm: screen = "confirm"
	elif game.rehearsal_menu: screen = "rehearsal"
	elif game.demo_menu: screen = "demo"
	elif game.menu and game.achievements_open: screen = "achievements"
	elif game.menu: screen = "menu"
	elif game.paused: screen = "pause"
	elif not game.pap_result.is_empty(): screen = "pap_result"
	elif game.state.ending != "" or game.state.hp <= 0: screen = "result"
	if screen != layout:
		layout = screen
		menu_layout_time = 0.0
		refresh()
	else:
		menu_layout_time += dt
	if layout == "menu":
		var fit: = home_scale()
		var intro: = 1.0 - exp(-menu_layout_time * 7.0)
		menu_box.position = home_origin() + Vector2(26.0 - 14.0 * (1.0 - intro), 173.0) * fit
		menu_box.scale = Vector2.ONE * fit
		menu_box.modulate = Color(1.0, 1.0, 1.0, 0.35 + intro * 0.65)
		menu_box.size.x = 306.0
	elif layout == "achievements":
		menu_box.position = Vector2((size.x - 365.0) * 0.5, (size.y + achievement_panel_height()) * 0.5 - 45.0)
		menu_box.modulate = Color(1.0, 1.0, 1.0, 0.35 + (1.0 - exp(-menu_layout_time * 7.0)) * 0.65)
	elif layout != "game":
		menu_box.modulate = Color(1.0, 1.0, 1.0, 0.35 + (1.0 - exp(-menu_layout_time * 7.0)) * 0.65)
		if is_instance_valid(settings_scroll):
			settings_scroll.custom_minimum_size.y = maxf(120.0, size.y - 302.0)
		var minimum: = menu_box.get_combined_minimum_size()
		if minimum.y > 0.0:
			var fit: = minf(1.0, minf((size.x - menu_box.position.x - 15.0) / minimum.x, 
				(size.y - menu_box.position.y - 12.0) / minimum.y))
			menu_box.scale = Vector2.ONE * maxf(0.35, fit)
	else:
		menu_box.modulate = Color.WHITE
	queue_redraw()

func refresh() -> void :
	for child in menu_box.get_children():
		menu_box.remove_child(child)
		child.queue_free()
	menu_box.position = Vector2(58, 289)
	menu_box.scale = Vector2.ONE
	menu_box.custom_minimum_size.x = 0 if layout == "menu" else 365
	settings_scroll = null
	button_parent = menu_box
	match layout:
		"menu":
			var progress: Dictionary = game.read_save_slot(game.save_path)
			resume_backup = false
			if progress.is_empty():
				progress = game.read_save_slot(game.save_path + ".bak")
				resume_backup = not progress.is_empty()
			resume_location = ""
			resume_mission = ""
			add_home_section("Campanha")
			if not progress.is_empty():
				var region_index: = clampi(int(progress.get("region", 0)), 0, game.campaign.size() - 1)
				resume_location = str(game.campaign[region_index].name)
				var stamp: String = progress.get("saved_at_local", "")
				if stamp.length() >= 16:
					resume_location += "  ·  " + stamp.substr(11, 5)
				var frontier: Dictionary = progress.get("travel_frontier", {})
				if not frontier.is_empty():
					var mission_name: String = game.campaign[int(frontier.region)].name
					resume_mission = "Missão em " + mission_name
				var continue_button: = make_button("Continuar campanha", func(): game.begin_full(true))
				if resume_backup:
					continue_button.tooltip_text = "A partida será recuperada da cópia de segurança."
				style_home_button(continue_button, true)
			style_home_button(make_button("Nova campanha", func():
				if saved(): game.confirm = true
				else: game.begin_full(false)), progress.is_empty())
			add_home_section("Extras")
			var extras: = add_home_row()
			var demo: = make_button("Demo PAP", func(): game.demo_menu = true)
			demo.tooltip_text = words("Demonstração PAP")
			style_home_button(demo, false, extras)
			style_home_button(make_button("Conquistas", game.open_menu_achievements), false, extras)
			add_home_section("Jogo")
			var system: = add_home_row()
			style_home_button(make_button("Definições", func(): game.options = true), false, system)
			style_home_button(make_button("Sair", func(): get_tree().quit()), false, system)

		"achievements":
			make_button("Voltar ao menu", func(): game.achievements_open = false)
		"demo":
			make_button("Ensaio de apresentação", func(): game.rehearsal_menu = true)
			make_button("Arouca · cerca de 8–12 min", func(): game.request_new_demo(0))
			make_button("Central do Porto · a chamada em direto", func(): game.request_new_demo(13))
			make_button("Estação 17 · investigar a falsa voz", func(): game.request_new_demo(6))
			make_button("Hospital · cerca de 5–10 min", func(): game.request_new_demo(2))
			make_button("Cais · mantimentos partilhados", func(): game.begin_pap_showcase(1))
			make_button("Cais · mantimentos guardados", func(): game.begin_pap_showcase(2))
			var resume: = make_button("Retomar demonstração", func(): game.begin_demo(0, true))
			resume.disabled = game.read_campaign_save(game.demo_save_path).is_empty()
			make_button("Voltar", func(): game.demo_menu = false)
		"rehearsal":
			make_button("Tutorial jogável · movimento e combate", game.begin_rehearsal.bind("tutorial"))
			make_button("Galerias · explorar o centro comercial", game.begin_rehearsal.bind("mall"))
			make_button("Galerias · demonstrar o lockpick", game.begin_rehearsal.bind("lockpick"))
			make_button("Acampamento · falar com Tomé", game.begin_rehearsal.bind("tome"))
			make_button("Posto · encher o bidão", game.begin_rehearsal.bind("pump"))
			make_button("Hospital · abastecer o gerador", game.begin_rehearsal.bind("generator"))
			make_button("Souto · regressar a pé ao hospital", game.begin_rehearsal.bind("travel"))
			make_button("Arouca · treino de combate", game.begin_rehearsal.bind("training"))
			make_button("Oficina · praticar com um boss", game.begin_rehearsal.bind("boss"))
			var resume: = make_button("Retomar último ensaio", func(): game.begin_rehearsal())
			resume.disabled = game.rehearsal_checkpoint.is_empty()
			make_button("Voltar", func(): game.rehearsal_menu = false)
		"options":
			menu_box.position = Vector2(58, 282)
			var settings: = ScrollContainer.new()
			settings.custom_minimum_size = Vector2(390, maxf(120.0, size.y - 302.0))
			settings.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			settings.follow_focus = true
			settings_scroll = settings
			menu_box.add_child(settings)
			var choices: = VBoxContainer.new()
			choices.add_theme_constant_override("separation", 6)
			settings.add_child(choices)
			button_parent = choices
			make_button("Como jogar", func(): game.controls_guide = true)
			buttons.hazard_contrast = make_button(hazard_contrast_label(), func():
				game.hazard_contrast = not game.hazard_contrast
				game.save_presentation()
				buttons.hazard_contrast.text = words(hazard_contrast_label()))
			buttons.hints = make_button(hints_label(), func():
				game.contextual_hints = not game.contextual_hints
				game.save_presentation()
				buttons.hints.text = words(hints_label()))
			buttons.navigation = make_button(navigation_label(), func():
				game.guided_exploration = not game.guided_exploration
				game.save_presentation()
				buttons.navigation.text = words(navigation_label()))
			buttons.difficulty = make_button(difficulty_label(), func():
				game.story_mode = not game.story_mode
				game.save_presentation()
				buttons.difficulty.text = words(difficulty_label()))
			make_button("Teclado · Alterar teclas", func():
				game.binding_message = ""
				game.editing_gamepad = false
				game.editing_controls = true)
			make_button("Comando · Alterar botões", func():
				game.binding_message = ""
				game.editing_gamepad = true
				game.editing_controls = true)
			make_button("Comando · Testar entrada", func():
				game.pad_test_input = ""
				game.pad_test_axes.fill(0.0)
				game.pad_test_back_at = 0
				game.testing_gamepad = true)
			buttons.frame_limit = make_button(frame_limit_label(), func():
				game.set_frame_limit( not game.limit_fps)
				game.save_presentation()
				buttons.frame_limit.text = words(frame_limit_label()))
			var fx: = make_button(effect_label(), func():
				game.graphical = (game.graphical + 1) % 2
				game.save_presentation()
				game.update_atmosphere()
				buttons.fx.text = words(effect_label()))
			buttons.fx = fx
			buttons.reflections = make_button(reflection_label(), func():
				game.floor_reflections = not game.floor_reflections
				game.save_presentation()
				buttons.reflections.text = words(reflection_label()))
			buttons.audio = make_button(audio_label(), func():
				game.sound.set_muted( not game.sound.muted)
				if game.sound.muted: game.voice.cancel()
				buttons.audio.text = words(audio_label()))
			buttons.voice_language = make_button(words("Idioma das vozes · ") + game.LANGUAGE_NAMES[game.voice_language], func():
				game.change_dialogue_language(true)
				buttons.voice_language.text = words("Idioma das vozes · ") + game.LANGUAGE_NAMES[game.voice_language])
			buttons.subtitle_language = make_button(words("Idioma dos textos e legendas · ") + game.LANGUAGE_NAMES[game.subtitle_language], func():
				game.change_dialogue_language(false)
				refresh()
				focus_menu_button.call_deferred(buttons.subtitle_language))
			buttons.voices = make_button(voice_label(), func():
				game.voice.enabled = not game.voice.enabled
				if not game.voice.enabled: game.voice.cancel()
				game.save_presentation()
				buttons.voices.text = words(voice_label()))
			buttons.shake = make_button(shake_label(), func():
				game.shake_level = (game.shake_level + 1) % 3
				game.save_presentation()
				buttons.shake.text = words(shake_label()))
			buttons.subtitles = make_button(subtitle_label(), func():
				game.subtitle_scale = (game.subtitle_scale + 1) % 3
				game.save_presentation()
				buttons.subtitles.text = words(subtitle_label()))
			buttons.notices = make_button(notice_label(), func():
				game.achievement_notice_short = not game.achievement_notice_short
				game.save_presentation()
				buttons.notices.text = words(notice_label()))
			buttons.hud = make_button(hud_label(), func():
				game.hide_hud = not game.hide_hud
				game.save_presentation()
				buttons.hud.text = words(hud_label()))
			buttons.motion = make_button(motion_label(), func():
				game.reduced_motion = not game.reduced_motion
				game.save_presentation()
				game.update_atmosphere()
				buttons.motion.text = words(motion_label()))
			buttons.sprint = make_button(sprint_label(), func():
				game.sprint_toggle = not game.sprint_toggle
				game.sprint_latched = false
				game.save_presentation()
				buttons.sprint.text = words(sprint_label()))
			add_volume_button("Ambiente", "ambience_level")
			add_volume_button("Efeitos", "effects_level")
			add_volume_button("Vozes", "voice_level")
			make_button("Alternar ecrã inteiro", func():
				var full: = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN))
			make_button("Voltar", func(): game.options = false)
		"bindings":
			menu_box.position = Vector2(58, 279)
			var scroll: = ScrollContainer.new()
			scroll.custom_minimum_size = Vector2(365, minf(235.0, maxf(100.0, size.y - 394.0)))
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.follow_focus = true
			menu_box.add_child(scroll)
			var rows: = VBoxContainer.new()
			rows.add_theme_constant_override("separation", 4)
			scroll.add_child(rows)
			button_parent = rows
			var actions: Dictionary = game.controls.PAD_DEFAULTS if game.editing_gamepad else game.controls.LABELS
			for action: String in actions:
				var title: String = game.controls.LABELS.get(action, game.controls.PAD_LABELS.get(action, action))
				var key: String = game.controls.pad_label(action) if game.editing_gamepad else game.controls.label(action)
				if game.rebinding == action:
					key = "prime um botão" if game.editing_gamepad else "prime uma tecla"
				make_button("%s    [%s]" % [title, key], func():
					game.rebinding = action
					game.binding_message = "Prime o novo botão do comando. Esc cancela." if game.editing_gamepad else "Prime a nova tecla. Esc cancela."
					scroll.release_focus())
			button_parent = menu_box
			make_button("Repor botões originais" if game.editing_gamepad else "Repor teclas originais", func():
				var status: Error = game.controls.reset_pad() if game.editing_gamepad else game.controls.reset()
				game.rebinding = ""
				game.binding_message = "Controlos repostos." if status == OK else "Não foi possível guardar os controlos."
				refresh())
			make_button("Voltar", func():
				game.rebinding = ""
				game.editing_controls = false)
		"confirm":
			make_button("Voltar", game.cancel_start_confirmation)
			make_button("Substituir gravação", game.accept_start_confirmation)
		"pad_test":
			menu_box.position = Vector2(58, minf(426.0, size.y - 56.0))
			make_button("Voltar", func(): game.testing_gamepad = false)
		"controls_guide":
			menu_box.position = Vector2(58, minf(474.0, size.y - 62.0))
			make_button("Voltar", func(): game.controls_guide = false)
		"pause":
			make_button("Retomar", game.resume_play)
			if game.exploring_previous_regions():
				var resume: = make_button("Regressar à missão", game.resume_mission_from_pause)
				resume.disabled = not game.can_resume_mission()
				resume.tooltip_text = "Sai para uma zona segura antes de regressar." if resume.disabled else game.mission_region()
			make_button("Guardar ensaio na sessão" if game.pap_rehearsal else "Guardar", func():
				var saved: bool = game.save_game() == OK
				game.say(("Ensaio guardado nesta sessão." if game.pap_rehearsal else "Progresso guardado.") if saved else "Não foi possível guardar."))
			if game.pap_rehearsal:
				make_button("Repetir cena", func(): game.begin_rehearsal(game.rehearsal_scene))
			make_button("Definições", func(): game.options = true)
			make_button("Menu principal", back)
		"result":
			if not game.state.ending.is_empty():
				menu_box.position.y = minf(426.0, size.y - 112.0)
				var ending: String = game.state.ending
				if LAST_TRANSMISSION.has(ending) and "final/transmissao" not in game.state.loot:
					make_button(LAST_TRANSMISSION[ending][0], func():
						game.state.loot.append("final/transmissao")
						game.sound.signal_cue()
						game.save_game()
						refresh())
			if game.pap_rehearsal and not game.rehearsal_checkpoint.is_empty():
				make_button("Retomar ensaio", func(): game.begin_rehearsal())
			elif game.state.ending == "" and not game.read_campaign_save(game.current_save_path()).is_empty():
				make_button("Retomar gravação", func(): game.begin(true))
			make_button("Menu principal", back)
		"pap_result":
			make_button("Menu principal", back)
	if layout != "game" and layout != "achievements":
		for node in menu_box.find_children("*", "Button", true, false):
			if not node.disabled:
				focus_menu_button.call_deferred(node)
				break

func focus_menu_button(button: Variant) -> void :
	if is_instance_valid(button) and button.is_inside_tree() and button.is_visible_in_tree():
		button.grab_focus()

func confirm_menu_button() -> bool:
	var focused: = get_viewport().gui_get_focus_owner() as Button
	if focused != null and menu_box.is_ancestor_of(focused) and not focused.disabled and focused.is_visible_in_tree():
		focused.pressed.emit()
		return true
	for node in menu_box.find_children("*", "Button", true, false):
		var button: = node as Button
		if not button.disabled and button.is_visible_in_tree():
			button.grab_focus()
			button.pressed.emit()
			return true
	return false

func notice_label() -> String:
	return "Avisos de conquistas  ·  Breves" if game.achievement_notice_short else "Avisos de conquistas  ·  Normais"

func voice_label() -> String:
	return words("Vozes dos diálogos: ") + words("ligadas" if game.voice.enabled else "desligadas")

func audio_label() -> String:
	return words("Som: ") + words("desligado" if game.sound.muted else "ligado")

func effect_label() -> String:
	return words("Sombras e atmosfera: ") + words("ligadas" if game.graphical > 0 else "desligadas")

func reflection_label() -> String:
	return words("Reflexos no chão: ") + words("ligados" if game.floor_reflections else "desligados")

func saved() -> bool:
	return not game.read_campaign_save(game.save_path).is_empty()

func hud_label() -> String:
	return "HUD de exploração  ·  Oculto" if game.hide_hud else "HUD de exploração  ·  Visível"

func motion_label() -> String:
	return "Movimento visual  ·  Reduzido" if game.reduced_motion else "Movimento visual  ·  Normal"

func frame_limit_label() -> String:
	return "Desempenho · limite de 60 FPS" if game.limit_fps else "Desempenho · sem limite de FPS"

func navigation_label() -> String:
	return "Orientação · Guiada" if game.guided_exploration else "Orientação · Exploração"


func difficulty_label() -> String:
	return "Dificuldade · História" if game.story_mode else "Dificuldade · Normal"

func hazard_contrast_label() -> String:
	return "Avisos de combate · Contraste alto" if game.hazard_contrast else "Avisos de combate · Contraste normal"


func hints_label() -> String:
	return "Dicas de missão · Ligadas" if game.contextual_hints else "Dicas de missão · Desligadas"

func sprint_label() -> String:
	return "Correr  ·  Carregar para alternar" if game.sprint_toggle else "Correr  ·  Manter premido"

func back() -> void :
	game.return_to_menu()

func make_button(title: String, action: Callable) -> Button:
	var button: = Button.new()
	button.text = words(title)
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(345, 42) if layout == "bindings" else Vector2(365, 42)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", PAPER)
	var normal: = StyleBoxFlat.new()
	normal.bg_color = Color("#223236")
	normal.border_color = Color("#345054")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 14
	var hover: = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#394a46")
	hover.border_color = GOLD
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	var focus: = StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = SIGNAL
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(5)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_hover_color", PAPER)
	button.add_theme_color_override("font_focus_color", PAPER)
	button.pressed.connect(action)
	button_parent.add_child(button)
	return button

func shake_label() -> String:
	return words("Vibração: ") + words(["desligada", "suave", "normal"][game.shake_level])

func subtitle_label() -> String:
	return words("Legendas: ") + words(["pequenas", "médias", "grandes"][game.subtitle_scale])

func add_volume_button(title: String, property: String) -> void :
	buttons[property] = make_button(volume_label(title, property), func():
		game.set(property, (int(game.get(property)) + 1) % 3)
		game.apply_mix()
		game.save_presentation()
		buttons[property].text = words(volume_label(title, property)))

func volume_label(title: String, property: String) -> String:
	return words("Volume %s: %s") % [words(title).to_lower(), words(["silêncio", "baixo", "normal"][game.get(property)])]

func words(value: String) -> String:
	return game.localized_words(value)

func txt(x: float, y: float, value: String, px: int, tint: Color = PAPER) -> void :
	draw_string(font, Vector2(x, y), words(value), HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)

func center(text: String, y: float, px: int, tint: Color = PAPER) -> void :
	text = words(text)
	var width: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	txt((size.x - width) / 2, y, text, px, tint)

func field_panel(rect: Rect2, accent: Color) -> void :
	rounded(Rect2(rect.position + Vector2(0, 3), rect.size), Color("#080e11aa"), 7)
	rounded(rect, Color("#152226"), 7, Color("#52615e"))
	draw_line(rect.position + Vector2(12, 1), rect.position + Vector2(44, 1), accent, 2)

func _draw() -> void :
	if game == null or font == null:
		return
	if game.achievements_open:
		draw_achievements()
		draw_menu_fx()
		return
	if layout != "game" and layout != "":
		draw_menu()
		draw_menu_fx()
		return
	if not game.inspected_item.is_empty():
		draw_inspection()
		return
	if game.map_open:
		draw_map()
		return
	if game.bag or game.journal:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#08121395"))
		if game.bag: draw_bag()
		else: draw_journal()
		return
	var data: Dictionary = game.state
	if game.hide_hud and not game.deciding:
		if game.subtitle_time > 0:
			draw_dialogue()
		return
	var mission: = words(game.objective())
	var sky: String = words(game.phase_name)
	var forecast: String = words(game.weather_name)
	var panel_width: = minf(size.x - 155, maxf(260.0, font.get_string_size(mission, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 58.0))
	var lines: = wrap_text(mission, panel_width - 54, 16)
	var height: = 47 + 18 * lines.size()
	field_panel(Rect2(16, 15, panel_width, height), GOLD)
	txt(28, 33, words("%s   ·   DIA %02d") % ["%d · %s" % [game.region.chapter_number, words(game.region.chapter_title)], data.day], 11, GOLD)
	for i in range(lines.size()):
		txt(28, 53 + i * 18, lines[i], 16)
	if game.shows_objective_route():
		var guidance: Vector2 = game.guidance_target()
		var target_offset: Vector2 = guidance - game.player.position
		var heading_at: = Vector2(panel_width - 2, 48)
		var near_goal: bool = guidance == game.navigation_target() and target_offset.length_squared() <= 35.0 * 35.0
		if not near_goal and not target_offset.is_zero_approx():
			arrow(heading_at, target_offset.normalized(), 6.5, SIGNAL)
		else:
			diamond(heading_at, 4.0, SIGNAL)
	draw_daylight_status(Vector2(30, 15 + height - 6), int(data.minute), sky, forecast)
	if game.station_searching():
		draw_signal_meter()
	draw_vitality(data)
	for actor in game.actors:
		if actor.boss() and actor.hp > 0 and actor.position.distance_to(game.player.position) < 280:
			draw_rect(Rect2(size.x / 2 - 167, 113, 334, 46), PANEL)
			center(actor.title, 134, 15)
			bar(size.x / 2 - 148, 145, 296, float(actor.hp) / actor.max_hp, Color("#c36b5a"))
			break
	if game.caption_time > 0 and game.caption == game.region.name:
		var place: PackedStringArray = words(game.caption).split(" · ", false, 1)
		var heading: = place[0].to_upper()
		var label_width: = font.get_string_size(heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		if place.size() > 1:
			label_width = maxf(label_width, font.get_string_size(place[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
		var banner: = Rect2(16, 25 + height, label_width + 34, 53 if place.size() > 1 else 34)
		field_panel(banner, Color(SIGNAL, 0.62 + 0.38 * (0.5 + 0.5 * sin(menu_time * 4.0))))
		txt(32, banner.position.y + 23, heading, 19, PAPER)
		if place.size() > 1: txt(32, banner.position.y + 43, place[1], 13, SIGNAL)
	elif game.caption_time > 0 and game.caption.strip_edges() != mission.strip_edges():
		var caption_text := words(game.caption)
		var label_width := minf(font.get_string_size(caption_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, maxf(120.0, size.x - 60.0))
		var caption_lines := wrap_text(caption_text, label_width, 16)
		field_panel(Rect2(16, 24 + height, label_width + 28, 10.0 + 20.0 * caption_lines.size()), SIGNAL)
		for index in range(caption_lines.size()):
			txt(30, 45 + height + 20 * index, caption_lines[index], 16, PAPER)
	elif game.contextual_hints and not game.hint_text.is_empty():
		var hint_width: = minf(430.0, size.x - 156.0)
		var tips: = wrap_text(words(game.hint_text), hint_width - 24.0, 13)
		var hint: = Rect2(16.0, 24.0 + height, hint_width, 13.0 + 17.0 * tips.size())
		field_panel(hint, SIGNAL)
		for index in range(tips.size()):
			txt(hint.position.x + 12.0, hint.position.y + 18.0 + 17.0 * index, tips[index], 13, PAPER)
	if game.state.region == 0 and game.state.stage < 3 and game.subtitle_time <= 0.0 and game.inspected_item.is_empty() and not game.bag and not game.journal:
		draw_tutorial_card()
	draw_minimap()
	var failed_save: bool = game.elapsed < game.save_error_until
	if failed_save or game.elapsed < game.saved_notice_until:
		var saved_text: = words("Não foi possível guardar") if failed_save else words("Ensaio guardado nesta sessão" if game.pap_rehearsal else "Progresso guardado")
		var saved_width: = font.get_string_size(saved_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 24.0
		var status: = Rect2(size.x - saved_width - 18.0, 144, saved_width, 26)
		field_panel(status, Color("#df9b85") if failed_save else SIGNAL)
		txt(status.position.x + 12.0, status.position.y + 17.0, saved_text, 12, PAPER)
	if game.subtitle_time > 0 and not (game.journal or game.bag):
		draw_dialogue()
	if game.opening_title_time > 0.0 and not game.map_open and not game.bag and game.inspected_item.is_empty():
		draw_opening_title(game.opening_title_time)
	if game.pickup_time > 0 and not game.bag:
		draw_pickup()
	var prompt: = ""
	if not (game.journal or game.bag):
		if game.deciding:
			prompt = "%s  %s     •     %s  %s" % [game.controls.prompt("choice_a", "interact"), words(game.region.a), game.controls.prompt("choice_b", "attack"), words(game.region.b)]
		elif not game.nearest.is_empty():
			prompt = words(str(game.nearest.title))
	if not prompt.is_empty() and not game.deciding:
		var binding: String = game.controls.prompt("interact")
		var cap_width: = maxf(25, font.get_string_size(binding, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 14)
		var width: = font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + cap_width + 27
		var at: = Vector2((size.x - width) * 0.5, size.y - 64)
		var prompt_pulse: = 0.68 + 0.32 * (0.5 + 0.5 * sin(menu_time * 4.0))
		field_panel(Rect2(at, Vector2(width, 34)), Color(GOLD, prompt_pulse))
		rounded(Rect2(at + Vector2(7, 5), Vector2(cap_width, 24)), GOLD, 4)
		txt(at.x + 14, at.y + 22, binding, 13, Color("#162324"))
		txt(at.x + cap_width + 15, at.y + 22, prompt, 15, PAPER)
	elif prompt != "":
		var prompt_width: = minf(size.x - 24, font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 32)
		rounded(Rect2((size.x - prompt_width) * 0.5, size.y - 64, prompt_width, 32), PANEL, 6)
		center(prompt, size.y - 43, 15, GOLD)
	if data.region == 0 and data.stage < 3 and prompt.is_empty():
		var movement_help: = words("%s  Mover     ·     %s  Interagir     ·     %s  Atacar     ·     %s  Esquivar") % [game.controls.movement_prompt(), game.controls.prompt("interact"), game.controls.prompt("attack"), game.controls.prompt("dodge")]
		var utility_help: = words("%s  Mapa     ·     %s  Lanterna     ·     %s  Mochila") % [game.controls.prompt("map"), game.controls.prompt("torch"), game.controls.prompt("bag")]
		center(movement_help, size.y - 28, 12, SOFT)
		center(utility_help, size.y - 11, 12, SIGNAL)
	if game.subtitle_time <= 0 and game.caption_time <= 0 and game.achievement_notice != "" and game.elapsed < game.achievement_until:
		var badge: Array = game.ACHIEVEMENTS[game.achievement_notice]
		var right: = size.x - 267.0
		draw_rect(Rect2(right, 279, 235, 62), PANEL)
		draw_rect(Rect2(right, 279, 3, 62), SIGNAL)
		txt(right + 15, 299, "CONQUISTA DESBLOQUEADA", 11, SIGNAL)
		txt(right + 15, 324, badge[0], 18, PAPER)
	if game.fade > 0.02:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.035, 0.04, game.fade))

func draw_tutorial_card() -> void :
	var card: = Rect2(size.x - 326.0, 156.0, 300.0, 102.0)
	field_panel(card, SIGNAL)
	txt(card.position.x + 14.0, card.position.y + 21.0, "PRIMEIROS PASSOS", 11, SIGNAL)
	var lines: Array[String]
	if game.state.stage == 0:
		lines = [
			"Move-te com %s e aproxima-te da mesa." % game.controls.movement_prompt(),
			"Usa %s para interagir com pessoas e objetos." % game.controls.prompt("interact"),
			"Os marcadores dourados indicam pistas opcionais.",
		]
	else:
		lines = [
			"%s ataca · %s esquiva · %s defende." % [game.controls.prompt("attack"), game.controls.prompt("dodge"), game.controls.prompt("guard")],
			"Espera o círculo fechar para aparar no momento certo.",
			"No lockpick, a chave gira sozinha: prime Interagir no alvo.",
		]
	for index in range(lines.size()):
		txt(card.position.x + 14.0, card.position.y + 43.0 + index * 17.0, lines[index], 11, PAPER if index < 2 else SOFT)

func achievement_row_height() -> float:
	return 52.0

func achievement_rows_per_page() -> int:
	return clampi(floori((size.y - 204.0) / achievement_row_height()), 1, ACHIEVEMENTS_PER_PAGE)

func achievement_panel_height() -> float:
	return 163.0 + achievement_row_height() * achievement_rows_per_page()

func achievement_ids() -> Array:
	var earned: Array = game.menu_achievements if game.menu else game.earned_achievements()
	var ids: Array = game.ACHIEVEMENTS.keys()
	match game.achievement_filter:
		1: return ids.filter( func(id): return id not in earned)
		2: return ids.filter( func(id): return id in earned)
	return ids

func achievement_page_count() -> int:
	return maxi(1, ceili(float(achievement_ids().size()) / achievement_rows_per_page()))

func turn_achievement_page(delta: int) -> void :
	game.achievement_page = posmod(game.achievement_page + delta, achievement_page_count())

func set_achievement_filter(index: int) -> void :
	game.achievement_filter = posmod(index, ACHIEVEMENT_FILTERS.size())
	game.achievement_page = 0

func turn_achievement_filter(delta: int) -> void :
	set_achievement_filter(game.achievement_filter + delta)

func achievement_filter_button(index: int) -> Rect2:
	var width: = minf(504.0, size.x - 78.0)
	var segment: = width / ACHIEVEMENT_FILTERS.size()
	return Rect2((size.x - width) * 0.5 + segment * index, (size.y - achievement_panel_height()) * 0.5 + 59.0, segment - 4.0, 27.0)

func achievement_arrow(direction: int) -> Rect2:
	var width: = minf(548.0, size.x - 34.0)
	return Rect2(size.x * 0.5 + direction * (width * 0.5 - 42.0) - 18.0, 
		(size.y + achievement_panel_height()) * 0.5 - 84.0, 36.0, 30.0)

func click_achievement_page(at: Vector2) -> bool:
	for index in range(ACHIEVEMENT_FILTERS.size()):
		if achievement_filter_button(index).has_point(at):
			set_achievement_filter(index)
			return true
	for direction in [-1, 1]:
		if achievement_arrow(direction).has_point(at):
			turn_achievement_page(direction)
			return true
	return false

func draw_achievements() -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.02, 0.03, 0.82))
	var width: = minf(548.0, size.x - 34.0)
	var row_height: = achievement_row_height()
	var height: = achievement_panel_height()
	var origin: = (size - Vector2(width, height)) * 0.5
	draw_rect(Rect2(origin, Vector2(width, height)), PANEL)
	var earned: Array = game.menu_achievements if game.menu else game.earned_achievements()
	txt(origin.x + 22, origin.y + 35, "Conquistas", 24, PAPER)
	txt(origin.x + width - 72, origin.y + 35, "%d/%d" % [earned.size(), game.ACHIEVEMENTS.size()], 15, SIGNAL)
	bar(origin.x + 22.0, origin.y + 45.0, width - 44.0, float(earned.size()) / game.ACHIEVEMENTS.size(), SIGNAL)
	for index in range(ACHIEVEMENT_FILTERS.size()):
		var tab: = achievement_filter_button(index)
		var selected: bool = game.achievement_filter == index
		rounded(tab, Color("#31535b") if selected else Color("#1b303a"), 5, SIGNAL if selected else Color.TRANSPARENT)
		var label: String = ACHIEVEMENT_FILTERS[index]
		txt(tab.get_center().x - font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x * 0.5, tab.position.y + 18.0, label, 13, PAPER if selected else SOFT)
	var y: = origin.y + 90.0
	var ids: = achievement_ids()
	if ids.is_empty():
		center("Ainda não desbloqueaste conquistas." if game.achievement_filter == 2 else "Já desbloqueaste todas as conquistas.", y + row_height, 15, SOFT)
	var page_count: = achievement_page_count()
	var page: = clampi(game.achievement_page, 0, page_count - 1)
	var rows: = achievement_rows_per_page()
	var start: = page * rows
	for id in ids.slice(start, start + rows):
		var badge: Array = game.ACHIEVEMENTS[id]
		var unlocked: bool = id in earned
		draw_line(Vector2(origin.x + 20, y), Vector2(origin.x + width - 20, y), Color("#405563"))
		diamond(Vector2(origin.x + 31, y + 23), 5, SIGNAL if unlocked else SOFT)
		var secret: bool = id == "ending_secreto" and not unlocked
		txt(origin.x + 47, y + 20, "Conquista secreta" if secret else badge[0], 17, PAPER if unlocked else SOFT)
		var detail: String = "O objetivo aparece quando a desbloqueares." if secret else badge[1]
		var progress: = achievement_progress(id) if not unlocked else ""
		txt(origin.x + 47, y + 39, detail, 13, SOFT)
		if not progress.is_empty():
			txt(origin.x + width - 49.0, y + 20, progress, 13, SIGNAL)
		y += row_height
	var paging_y: = achievement_arrow(1).position.y
	center(words("%d / %d   ·   ← → Páginas   ↑ ↓ Filtros") % [page + 1, page_count], paging_y + 20.0, 13, SIGNAL)
	for direction in [-1, 1]:
		var button: = achievement_arrow(direction)
		rounded(button, Color("#294650"), 6)
		txt(button.position.x + 12.0, button.position.y + 21.0, "‹" if direction < 0 else "›", 20, PAPER)
	if not game.menu:
		var close: String = game.controls.pad_button_label(JOY_BUTTON_B) if game.controls.pad_active else "Esc"
		center(close + "   Fechar", origin.y + height - 19.0, 13, SIGNAL)

func achievement_progress(id: String) -> String:
	var data: Dictionary = game.menu_achievement_progress if game.menu else game.state
	var loot: Array = data.get("loot", [])
	match id:
		"post", "keys_found":
			return "%d/3" % loot.filter( func(item): return item in ["0/spare_0", "0/spare_1", "0/spare_2"]).size()
		"hospital":
			return "%d/3" % loot.filter( func(item): return item in ["2/operation", "2/xray", "2/ward"]).size()
		"crates":
			return "%d/3" % loot.filter( func(item): return item in ["1/crate_0", "1/crate_1", "1/crate_2"]).size()
		"evidence", "archive":
			return "%d/%d" % [data.get("docs", []).size(), 5 if id == "evidence" else 10]
	return ""

func wrap_text(value: String, limit: float, px: int) -> Array[String]:
	var lines: Array[String] = []
	var row: = ""
	for word in words(value).split(" ", false):
		var candidate: = word if row.is_empty() else row + " " + word
		if not row.is_empty() and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > limit:
			lines.append(row)
			row = word
		else:
			row = candidate
	lines.append(row)
	return lines

func draw_vitality(data: Dictionary) -> void :
	var top: = size.y - 89.0
	field_panel(Rect2(16, top, 158, 66), Color("#ce8776"))
	var warning: Dictionary = {}
	for hazard: Dictionary in game.hazards:
		if hazard.wait <= 0 or hazard.damage <= 0 or game.player.position.distance_squared_to(hazard.at) > pow(hazard.radius + 22.0, 2):
			continue
		if warning.is_empty() or hazard.wait < warning.wait:
			warning = hazard
	if not warning.is_empty():
		var y: = top - 59 if game.bruma_exposure > 0.06 else top - 29
		var parryable: bool = warning.get("parryable", false)
		field_panel(Rect2(16, y, 178, 25), GOLD if parryable else Color("#ff8979"))
		var cue: = words("%s   Aparar golpe") % game.controls.prompt("guard") if parryable else words("%s   Esquivar") % game.controls.prompt("dodge")
		txt(26, y + 17, cue, 12, PAPER)
		bar(26, y + 21, 156, 1.0 - clampf(warning.wait / warning.delay, 0.0, 1.0), GOLD if parryable else Color("#ff8979"))
	elif game.elapsed < game.combat_result_until:
		var y: = top - 59 if game.bruma_exposure > 0.06 else top - 29
		var feedback: String = words(game.combat_result)
		var width: = font.get_string_size(feedback, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		field_panel(Rect2(16, y, width + 20.0, 25), SIGNAL)
		txt(26, y + 17, feedback, 12, PAPER)
	var title := "CONTAMINADO" if game.slow > 0 else "VITALIDADE"
	txt(27, top + 19, title, 12, SOFT)
	txt(140, top + 19, str(data.hp), 13, PAPER)
	bar(27, top + 25, 136, data.hp / 100.0, Color("#bf7664"))
	txt(27, top + 47, "FÔLEGO", 10, SOFT)
	bar(27, top + 52, 136, game.stamina / 100.0, GOLD)
	if game.bruma_exposure > 0.06:
		var status: = "A recuperar" if game.weather.sheltered else "Exposição à Bruma"
		draw_rect(Rect2(27, top - 31, 178, 28), PANEL)
		txt(43, top - 15, status, 11, SIGNAL)
		bar(43, top - 10, 145, game.bruma_exposure, SIGNAL)

func draw_dialogue() -> void :
	var row: Dictionary = game.visible_speech_row()
	if row.is_empty():
		return
	var width: = minf(600, size.x - 40)
	if size.x >= 870: width = minf(width, size.x - 394)
	var left: = floorf((size.x - width) * 0.5)
	var font_size: = 14 + int(game.subtitle_scale) * 3
	var line_height: = font_size + 5.0
	var lines: = wrap_text(str(row.words), width - 32.0, font_size)
	var box_height: = 33.0 + lines.size() * line_height
	var bottom_space: = 76 if game.deciding or not game.nearest.is_empty() else 22
	if size.x < 870: bottom_space = maxi(bottom_space, 100)
	# Keep dialogue inside the viewport even with large subtitle settings or
	# unusually narrow window sizes.
	var top: = clampf(size.y - bottom_space - box_height, 8.0, maxf(8.0, size.y - box_height - 8.0))
	var speaker: = str(row.name).to_lower().get_slice(",", 0).get_slice(" ", 0)
	var accent: Color = {"inês": Color("#a9c5ff"), "joaquim": Color("#deb997"), "manel": Color("#c7d797"), 
		"mariana": Color("#86d4bc"), "gonçalo": Color("#d0b1eb"), "miguel": Color("#b1c8ec"), 
		"tomé": Color("#e0cba0"), "leonor": Color("#d3b5e5"), "catarina": Color("#e5b8b2"), 
		"eco": SIGNAL}.get(speaker, SIGNAL if str(row.name).contains("Rádio") else GOLD)
	field_panel(Rect2(left, top, width, box_height), accent)
	txt(left + 15, top + 18, str(row.name).to_upper(), 11, accent)
	if not game.deciding: txt(left + width - 104, top + 18, "Tab  Saltar fala", 11, SOFT)
	for i in range(lines.size()):
		txt(left + 15, top + 22 + line_height * (i + 1), lines[i], font_size, PAPER)

func pick_center() -> Vector2:
	return size * 0.5 - Vector2(0, 8)

func pick_radius() -> float:
	return minf(105, minf(size.x * 0.23, size.y * 0.16))

func pick_confirm_rect() -> Rect2:
	return Rect2(pick_center() + Vector2(-112, pick_radius() + 62), Vector2(224, 34))

func draw_salvage(item: Dictionary) -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080e12ed"))
	var c: = pick_center()
	var r := pick_radius()
	var brass: = Color("#c29f67") if item.id != "mall_case" else Color("#bc947e")
	var target: float = item.targets[item.step]
	center(item.title, c.y - r - 48, 23, PAPER)
	center(words("FECHADURA   ·   %d / %d") % [item.step + 1, item.targets.size()], c.y - r - 24, 11, brass)
	rounded(Rect2(c - Vector2(r + 24, r + 10), Vector2(r * 2 + 48, r * 2 + 20)), Color("#333d3d"), 15, Color("#68706b"))
	for dx in [-1, 1]:
		for dy in [-1, 1]:
			var bolt: = c + Vector2(dx * (r + 12), dy * (r - 5))
			draw_circle(bolt, 4, Color("#999385"), true, -1, true)
			draw_line(bolt - Vector2(2, 1), bolt + Vector2(2, 1), Color("#303332"), 1.5)
	draw_circle(c, r, Color("#161d20"), true, -1, true)
	draw_arc(c, r - 2, 0, TAU, 100, brass, 3, true)
	for i in range(60):
		var dir: = Vector2.RIGHT.rotated(TAU * i / 60)
		draw_line(c + dir * (r - 8), c + dir * (r - (17 if i % 5 == 0 else 11)), Color("#888a7c"), 1.5, true)
	var margin: float = game.pick_margin()
	draw_arc(c, r - 21, target - margin, target + margin, 24, SIGNAL, 8, true)
	for edge in [target - margin, target + margin]:
		var dir: = Vector2.RIGHT.rotated(edge)
		draw_line(c + dir * (r - 29), c + dir * (r - 12), PAPER, 2, true)
	var needle: = Vector2.RIGHT.rotated(game.pick_angle())
	var key_center := c
	var tip := key_center + needle * (r - 20)
	draw_line(key_center, tip, GOLD, 5, true)
	for tooth in [7.0, 15.0]:
		var at: Vector2 = tip - needle * tooth
		draw_line(at, at + needle.orthogonal() * 6.0, GOLD, 4, true)
	draw_circle(key_center, 12, brass, true, -1, true)
	draw_circle(key_center, 6, Color("#364041"), true, -1, true)
	for i in range(item.targets.size()):
		var at: = c + Vector2((i - (item.targets.size() - 1) * 0.5) * 23, r + 33)
		draw_circle(at, 5, SIGNAL if i < item.step else Color("#53605c"), true, -1, true)
		if i < item.step: draw_line(at - Vector2(2, 0), at + Vector2(2, 0), PAPER, 2)
	var speed_ratio: = clampf((game.pick_speed() - 1.65) / 1.5, 0.0, 1.0)
	txt(c.x - r, c.y + r + 15, "RITMO", 10, SOFT)
	bar(c.x - r + 42, c.y + r + 11, r * 2.0 - 42, speed_ratio, GOLD if speed_ratio < 0.55 else Color("#e5806d"))
	var hint := "%s  Pressiona no momento certo" % game.controls.prompt("interact")
	if game.elapsed - float(item.last_press) < 1.25: hint = item.feedback
	center(hint, c.y + r + 52, 14, PAPER)
	var button := pick_confirm_rect()
	field_panel(button, SIGNAL)
	center(words("%s  Tentar abrir") % game.controls.prompt("interact"), button.position.y + 22, 13, PAPER)
	center(words("%s  Sair") % game.controls.prompt("back"), button.end.y + 18, 12, SOFT)

const CASE_ART: = preload("res://assets/bruma/travel_case.png")
const PAGE_ART: = preload("res://assets/bruma/find_sheet.png")
const TRUNK_ART: = preload("res://assets/bruma/car_trunk.png")
const CABIN_ART: = preload("res://assets/bruma/car_interior.png")

func cabin_frame() -> Rect2:
	var scale_factor: = minf((size.x - 32) / 800, (size.y - 104) / 450)
	var extent: = Vector2(800, 450) * scale_factor
	return Rect2((size - extent) * 0.5, extent)

func cabin_switch_rect() -> Rect2:
	var frame: = cabin_frame()
	return Rect2(Vector2(frame.end.x - 220, frame.position.y - 44), Vector2(220, 37))

func cabin_zone(slot: int) -> Rect2:
	var frame: = cabin_frame()
	var anchor: Vector2 = [Vector2(0.22, 0.14), Vector2(0.79, 0.5), Vector2(0.49, 0.7), Vector2(0.11, 0.57), Vector2(0.75, 0.77), Vector2(0.3, 0.47), Vector2(0.7, 0.48), Vector2(0.52, 0.7)][slot]
	var at: = frame.position + frame.size * anchor
	return Rect2(at - Vector2(77, 21), Vector2(154, 42))

func find_rect(item: Dictionary, index: int) -> Rect2:
	var frame: = cabin_frame()
	var base: = size * 0.5 if item.id == "mall_case" else cabin_zone(item.slot).get_center() + Vector2(0, frame.size.y * 0.11)
	var span: = minf(75, frame.size.y * 0.15)
	var place: int = game.visible_finds()[index].place
	if item.id == "mall_case":
		var anchor: Vector2 = [Vector2(0.39, 0.62), Vector2(0.55, 0.58), Vector2(0.64, 0.68)][place]
		base = frame.position + frame.size * anchor
		span = frame.size.y * (0.3 if place == 0 else 0.19)
		return Rect2(base - Vector2.ONE * span * 0.5, Vector2.ONE * span)
	base.x += (place - (game.pocket_items(item).size() - 1) * 0.5) * span
	return Rect2(base - Vector2.ONE * span * 0.5, Vector2.ONE * span)

func draw_pocket_finds(item: Dictionary) -> void :
	var finds: Array = game.visible_finds()
	for i in range(finds.size()):
		var area: = find_rect(item, i)
		if area.has_point(get_local_mouse_position()):
			draw_arc(area.get_center(), area.size.x * 0.43, 0, TAU, 32, GOLD, 1.5, true)
		var object_art: = ItemArt.preview(finds[i].kind)
		draw_texture_rect(object_art, Rect2(area.position + Vector2(2, 3), area.size), false, Color(0, 0, 0, 0.34))
		draw_texture_rect(object_art, area, false)

func draw_windshield_actors(frame: Rect2) -> void :
	var visible_actors: Array = []
	for actor in game.actors:
		if actor.hp <= 0 or actor.friendly() or not actor.visible:
			continue
		var offset: Vector2 = actor.position - game.cabin_origin
		if offset.x < 14.0 or offset.x > 340.0 or absf(offset.y) > 18.0 + offset.x * 0.42:
			continue
		if game.has_cover(game.cabin_origin + Vector2(4, 0), actor.position, 1):
			continue
		visible_actors.append([actor, offset])
	visible_actors.sort_custom( func(a, b): return a[1].x > b[1].x)
	for entry in visible_actors:
		var actor = entry[0]
		var offset: Vector2 = entry[1]
		var near: = 1.0 - smoothstep(14.0, 340.0, offset.x)
		var depth: = maxf(offset.x, 40.0)
		var feet: = Vector2(0.5 + offset.y / (depth * 1.05), clampf(0.214 + (72.0 / depth - 0.115) / 11.0, 0.225, 0.365))
		if feet.x < 0.29 or feet.x > 0.84:
			continue
		var stride: = sin(actor.gait_phase) * minf(actor.gait, 1.0)
		var sprite: Texture2D = actor.image.texture
		var height: = frame.size.y * lerpf(0.027, 0.108, near)
		var width: = height * sprite.get_width() / sprite.get_height()
		var at: = frame.position + frame.size * feet
		draw_set_transform(at, stride * 0.065, Vector2.ONE)
		draw_texture_rect(sprite, Rect2( - width * 0.5, - height - absf(stride) * height * 0.045, width, height), false, Color("#c1c6be"))
		draw_set_transform(Vector2.ZERO)


func draw_car_interior(item: Dictionary) -> void :
	# Keep the car scene readable while still separating it from the world behind.
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0c1419d8"))
	var frame: = cabin_frame()
	var rear: bool = item.slot >= 5
	var garage: bool = str(item.id).begins_with("mall_car")
	if garage:
		draw_garage_car_art(frame, rear)
	else:
		draw_texture_rect(TRUNK_ART if rear else CABIN_ART, frame, false)
	if not garage and not rear and game.cabin_origin.is_finite():
		draw_windshield_actors(frame)
	draw_rect(frame, Color("#7e8478"), false, 1)
	txt(frame.position.x, frame.position.y - 12, item.title, 20, PAPER)
	var switch_rect: = cabin_switch_rect()
	field_panel(switch_rect, SIGNAL)
	draw_string(font, switch_rect.position + Vector2(0, 25), game.controls.prompt("inspect") + words("   Voltar aos bancos" if rear else "   Abrir bagageira"), HORIZONTAL_ALIGNMENT_CENTER, switch_rect.size.x, 19, PAPER)
	if not rear and item.opened.has(1):
		var progress: = 1.0 if game.reduced_motion else smoothstep(0, 0.32, game.elapsed - float(item.drawer_time))
		var hinge: = frame.position + frame.size * Vector2(0.64, 0.555)
		var width: = frame.size.x * 0.275
		var depth: = frame.size.y * 0.16 * progress
		var cavity: = Rect2(hinge, Vector2(width, depth))
		draw_rect(cavity, Color("#201e1c"))
		if depth > 4:
			draw_rect(cavity.grow(-2), Color("#413a31"), false, 2)
			var lip: = hinge + Vector2(0, depth)
			draw_colored_polygon(PackedVector2Array([lip, lip + Vector2(width, 0), lip + Vector2(width - 10, depth * 0.32), lip + Vector2(8, depth * 0.32)]), Color("#635042"))
			draw_line(lip, lip + Vector2(width, 0), Color("#b19570"), 2)
	for i in (range(5, 8) if rear else range(5)):
		var r: = cabin_zone(i)
		field_panel(r, GOLD if i == item.slot else Color(SOFT, 0.62))
		if i == item.slot:
			draw_rect(r.grow(3), Color("#e9a44c", 0.18), false, 2.0)
		draw_string(font, r.position + Vector2(0, 28), words(game.CABIN_SLOTS[i]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 19, PAPER)
	if item.opened.has(item.slot):
		draw_pocket_finds(item)
		var status := "Vazio." if game.visible_finds().is_empty() else "Há objetos para recolher."
		center(status, frame.end.y + 21, 21, PAPER)
	center(words("%s / %s  Escolher zona   ·   %s  Examinar ou recolher   ·   %s  Sair do carro") % [game.controls.prompt("prev"), game.controls.prompt("next"), game.controls.prompt("interact"), game.controls.prompt("back")], frame.end.y + 45, 18, PAPER)

func draw_garage_car_art(frame: Rect2, rear: bool) -> void:
	var tint := Color("#b7c8cf")
	if rear:
		# Frame the cargo area inside the open hatch, excluding the street at the edges.
		var source := Rect2(TRUNK_ART.get_size() * Vector2(0.13, 0.09), TRUNK_ART.get_size() * Vector2(0.74, 0.87))
		draw_texture_rect_region(TRUNK_ART, frame, source, tint)
		return

	draw_texture_rect(CABIN_ART, frame, false, tint)
	# Pane outlines follow the dashboard, pillars and mirror in the cabin illustration.
	var windshield := PackedVector2Array([
		Vector2(0.106, 0.056), Vector2(0.195, 0.008), Vector2(0.34, 0.0),
		Vector2(0.423, 0.0), Vector2(0.423, 0.032), Vector2(0.425, 0.12),
		Vector2(0.604, 0.12), Vector2(0.608, 0.026), Vector2(0.606, 0.0),
		Vector2(0.834, 0.016), Vector2(0.948, 0.038), Vector2(0.974, 0.072),
		Vector2(0.958, 0.22), Vector2(0.906, 0.403), Vector2(0.79, 0.42),
		Vector2(0.423, 0.403), Vector2(0.319, 0.363), Vector2(0.258, 0.321),
		Vector2(0.176, 0.337), Vector2(0.139, 0.27)
	])
	var side_window := PackedVector2Array([
		Vector2(0.0, 0.025), Vector2(0.049, 0.077), Vector2(0.086, 0.147),
		Vector2(0.114, 0.337), Vector2(0.089, 0.324), Vector2(0.018, 0.314),
		Vector2(0.008, 0.422), Vector2(0.102, 0.445), Vector2(0.0, 0.44)
	])
	var mirror := PackedVector2Array([
		Vector2(0.437, 0.046), Vector2(0.582, 0.038),
		Vector2(0.595, 0.06), Vector2(0.594, 0.103), Vector2(0.435, 0.103)
	])
	draw_set_transform(frame.position, 0.0, frame.size)
	var mirror_top := PackedVector2Array([Vector2(0.421, 0), Vector2(0.611, 0),
		Vector2(0.608, 0.048), Vector2(0.593, 0.046), Vector2(0.585, 0.034),
		Vector2(0.438, 0.038), Vector2(0.425, 0.064)])
	var side_mirror := PackedVector2Array([Vector2(0.013, 0.324), Vector2(0.086, 0.323),
		Vector2(0.099, 0.363), Vector2(0.091, 0.421), Vector2(0.012, 0.417)])
	for glass in [windshield, side_window, mirror, mirror_top, side_mirror]:
		draw_garage_surface(glass, Color("#6a747a"))
		for band in [
			[Rect2(0, 0, 1, 0.112), Color("#343c41")],
			[Rect2(0, 0.23, 1, 0.017), Color("#8a7b55")],
			[Rect2(0, 0.312, 1, 0.18), Color("#454b50")],
			[Rect2(0.68, 0.1, 0.064, 0.32), Color("#8e9490")],
			[Rect2(0.727, 0.17, 0.018, 0.24), Color("#3d4446")],
			[Rect2(0.635, 0.074, 0.151, 0.018), Color("#c4bfab")]
		]:
			var area: Rect2 = band[0]
			var corners := PackedVector2Array([area.position, Vector2(area.end.x, area.position.y),
				area.end, Vector2(area.position.x, area.end.y)])
			for fragment in Geometry2D.intersect_polygons(glass, corners):
				draw_garage_surface(fragment, band[1])
	draw_set_transform(Vector2.ZERO)


func draw_garage_surface(outline: PackedVector2Array, tint: Color) -> void:
	draw_polygon(outline, PackedColorArray([tint]), outline, Materials.texture(Materials.CONCRETE))


func dog_button(index: int) -> Rect2:
	return Rect2(size.x / 2 - 120, size.y / 2 - 60 + index * 29, 240, 26)

var name_panel: PanelContainer
var dog_edit: LineEdit

func show_name_editor(current: String) -> void :
	close_name_editor()
	name_panel = PanelContainer.new()
	add_child(name_panel)
	name_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var column: = VBoxContainer.new()
	column.custom_minimum_size.x = 300
	name_panel.add_child(column)
	var portrait: = Control.new()
	portrait.custom_minimum_size.y = 56
	column.add_child(portrait)
	var puppy: = preload("res://scripts/dog_companion.gd").new()
	portrait.add_child(puppy)
	puppy.position = Vector2(150, 49)
	puppy.scale = Vector2.ONE * 2.7
	var label: = Label.new()
	label.text = words("Como lhe queres chamar?")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	dog_edit = LineEdit.new()
	dog_edit.max_length = 24
	dog_edit.text = current
	column.add_child(dog_edit)
	var hint: = Label.new()
	hint.text = words(game.companion_access_hint())
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	for caption in ["Confirmar nome", "Escolher mais tarde"]:
		var button: = Button.new()
		column.add_child(button)
		button.text = words(caption)
		button.pressed.connect( func(): game.finish_dog_naming(dog_edit.text, caption == "Confirmar nome"))
	name_panel.reset_size()
	name_panel.position = (size - name_panel.size) * 0.5
	dog_edit.grab_focus()
	dog_edit.select_all()

func close_name_editor() -> void :
	if is_instance_valid(name_panel):
		remove_child(name_panel)
		name_panel.queue_free()
	name_panel = null

func draw_dog(item: Dictionary) -> void :
	var found: bool = item.kind == "dog_found"
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101b20cb"))
	field_panel(Rect2(size * 0.5 - Vector2(205, 145), Vector2(410, 290)), GOLD)
	center("Um cão na bagageira" if found else game.dog_name(), size.y / 2 - 110, 23, PAPER)
	center("Ouve-se um ganido. Uma coleira espreita atrás do saco." if found else words("Ração · %d porções") % int(game.state.get("dog_food", 0)), size.y / 2 - 83, 13, SOFT)
	for i in range(1 if found else game.DOG_COMMANDS.size()):
		var r: = dog_button(i)
		field_panel(r, GOLD if i == item.get("selection", 0) else SOFT)
		draw_string(font, r.position + Vector2(0, 20), words("Acolher o cão" if found else game.DOG_COMMANDS[i]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, PAPER)
	if found:
		center("Depois de o acolheres:", size.y / 2 + 12, 14, SOFT)
		center(game.companion_access_hint(), size.y / 2 + 36, 15, GOLD)
	center(words("%s / %s   Escolher     ·     %s   Confirmar     ·     %s   Fechar") % [game.controls.prompt("prev"), game.controls.prompt("next"), game.controls.prompt("interact"), game.controls.prompt("back")], size.y / 2 + 131, 12, SOFT)

func receiver_center_x() -> float:
	return clampf(size.x * 0.72, size.x * 0.5, maxf(size.x * 0.5, size.x - 263.0))

func receiver_button(index: int) -> Rect2:
	var width: = minf(480, size.x - 40)
	return Rect2(receiver_center_x() - width / 2 + (index % 2) * (width / 2 + 3), size.y / 2 + 32 + (index / 2) * 35, width / 2 - 3, 30)

func draw_receiver(item: Dictionary) -> void :
	const BENCH: = preload("res://assets/bruma/central_bench.webp")
	var extent: = BENCH.get_size()
	var crop: = size / maxf(size.x / extent.x, size.y / extent.y)
	draw_texture_rect_region(BENCH, Rect2(Vector2.ZERO, size), Rect2((extent - crop) * 0.5, crop))
	var width: = minf(500, size.x - 20)
	var at: = Vector2(receiver_center_x() - width / 2, size.y / 2 - 135)
	field_panel(Rect2(at, Vector2(width, 270)), SIGNAL)
	draw_string(font, at + Vector2(0, 25), words("CENTRAL · INTERCOMUNICADOR"), HORIZONTAL_ALIGNMENT_CENTER, width, 14, SOFT)
	draw_string(font, at + Vector2(0, 62), game.CENTRAL_CHANNELS[item.channel] + " MHz", HORIZONTAL_ALIGNMENT_CENTER, width, 30, GOLD)
	for i in range(31):
		var x: = at.x + 24 + i * (width - 48) / 30.0
		draw_line(Vector2(x, at.y + 73), Vector2(x, at.y + 73 + (11 if i % 10 == 0 else 4)), GOLD if i == 5 + int(item.channel) * 10 else SOFT)
	var lines: = wrap_text(item.feedback, width - 44, 15)
	for i in range(lines.size()): txt(at.x + 22, at.y + 110 + i * 18, lines[i], 15, PAPER)
	var labels: = ["‹   Canal", "Canal   ›", "Chamar · " + game.controls.prompt("interact"), "Ligar à porta · " + game.controls.prompt("inspect")]
	for i in range(4):
		var button: = receiver_button(i)
		rounded(button, Color("#354b48"), 4)
		draw_string(font, button.position + Vector2(0, 20), words(labels[i]), HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 14, PAPER)
	draw_string(font, at + Vector2(0, 254), words("%s   Desligar") % game.controls.prompt("back"), HORIZONTAL_ALIGNMENT_CENTER, width, 12, SOFT)

func draw_inspection() -> void :
	var item: Dictionary = game.inspected_item
	if item.kind == "central_receiver":
		draw_receiver(item)
		return
	if item.kind == "workshop_offer":
		draw_rect(Rect2(Vector2.ZERO, size), Color("#091319bd"))
		var card: = Rect2(memory_button(0).position - Vector2(12, 104), memory_button(0).size + Vector2(24, 153))
		field_panel(card, GOLD)
		txt(card.position.x + 14, card.position.y + 26, "BANCADA DE EQUIPAMENTO", 14, GOLD)
		txt(card.position.x + 14, card.position.y + 54, words("Reforçar o equipamento · Nível %d") % (int(game.state.upgrade) + 1), 19, PAPER)
		txt(card.position.x + 14, card.position.y + 79, words("%d peças disponíveis · Custo: %d") % [game.state.parts, item.price], 14, SOFT)
		for i in range(2):
			var button: = memory_button(i)
			rounded(button, Color("#345048") if i == 0 else PANEL, 4)
			center(("Melhorar   ·   " + game.controls.prompt("interact")) if i == 0 else "Agora não   ·   " + game.controls.prompt("back"), button.position.y + 20, 14, PAPER)
		return
	if item.kind == "dog_name":
		draw_texture_rect(TRUNK_ART, cabin_frame(), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#101b2099"))
		return
	if item.kind in ["dog", "dog_found"]:
		if item.kind == "dog_found": draw_texture_rect(TRUNK_ART, cabin_frame(), false)
		draw_dog(item)
		return
	if item.kind == "salvage_inside" and item.id != "mall_case":
		draw_car_interior(item)
		return
	if item.kind == "salvage_inside":
		draw_rect(Rect2(Vector2.ZERO, size), Color("#0c171be8"))
		var frame: = cabin_frame()
		draw_texture_rect(CASE_ART, frame, false)
		txt(frame.position.x, frame.position.y - 12, item.title, 20, PAPER)
		draw_pocket_finds(item)
		var hint: = "Mala vazia" if game.visible_finds().is_empty() else words("Clica num achado   ·   %s  Escolher o primeiro") % game.controls.prompt("interact")
		center(hint + "     ·     %s  Sair" % game.controls.prompt("back"), frame.end.y + 26, 13, SOFT)
		return
	if item.kind == "salvage":
		draw_salvage(item)
		return
	if item.kind in ["opening_memory", "archive_memory"]:
		draw_memory(item)
		return
	if item.kind == "apartment_lift":
		draw_apartment_lift()
		return
	if item.kind == "comparison":
		draw_evidence_comparison()
		return
	if item.kind == "phone":
		draw_phone(item)
		return
	if item.kind == "fuel_scene":
		draw_fuel_scene(item.mode)
		return
	if item.kind == "typed_radio":
		return
	if item.kind == "pharmacy_crates":
		draw_pharmacy_crates()
		return
	draw_object_close_up(item)

func memory_button(index: int) -> Rect2:
	var width: = minf(440.0, size.x - 62.0)
	return Rect2((size.x - width) / 2.0, size.y * 0.5 + 13.0 + index * 36.0, width, 31.0)

func click_memory(at: Vector2) -> void :
	if memory_button(0).has_point(at):
		game.advance_memory()
	elif game.inspected_item.kind == "archive_memory":
		for i in [1, 2]:
			if memory_button(i).has_point(at):
				game.resolve_archive_memory(i == 2)

func draw_memory(item: Dictionary) -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.06, 0.07, 0.89))
	var width: = minf(540.0, size.x - 30.0)
	var top: = size.y * 0.5 - 140.0
	rounded(Rect2((size.x - width) / 2.0, top, width, 292), PANEL, 8, Color("#47636b"))
	var opening: bool = item.kind == "opening_memory"
	var source: Array = game.OPENING_VOICE_ROWS[item.page] if opening else game.MEMORY_SOURCES[item.page]
	center("UMA TARDE EM AROUCA · %d/3" % (int(item.page) + 1) if opening else words("ARQUIVO MNEMOS · PARTE %d/3") % (int(item.page) + 1), top + 31, 16, SIGNAL)
	center(source[0], top + 66, 22, GOLD)
	var lines: = wrap_text(source[1], width - 58.0, 17)
	for i in lines.size():
		center(lines[i], top + 97 + i * 22, 17, PAPER)
	var labels: = ["%s  %s" % [game.controls.prompt("interact"), "Sintonizar" if opening else "Comparar outra fonte"]]
	if not opening and not item.get("solved", false):
		labels.append(words("%s  As três fontes mostram a mesma tarde") % game.controls.prompt("choice_a", "attack"))
		labels.append(words("%s  ECO juntou duas tardes") % game.controls.prompt("choice_b", "torch"))
	for i in labels.size():
		var button: = memory_button(i)
		rounded(button, Color("#31535b"), 5, SIGNAL if i == 0 else Color.TRANSPARENT)
		center(labels[i], button.position.y + 21, 14, PAPER)
	if opening:
		var radio: = Rect2(size.x * 0.5 - 58.0, top + 195.0, 116.0, 68.0)
		rounded(radio, Color("#243946"), 5, Color("#68818b"))
		draw_rect(Rect2(radio.position + Vector2(9, 10), Vector2(69, 13)), Color("#111e24"))
		var dial: = 14 + int(item.page) * 23
		for i in range(13):
			var x: = 12 + i * 5
			draw_line(radio.position + Vector2(x, 15), radio.position + Vector2(x, 20 if i % 3 == 0 else 17), Color("#758c87"))
		draw_line(radio.position + Vector2(dial, 12), radio.position + Vector2(dial, 21), GOLD, 2)
		draw_circle(radio.position + Vector2(97, 52), 7, Color("#a9dfa633"), true, -1, true)
		draw_circle(radio.position + Vector2(97, 52), 2.5, Color("#bbefbb"), true, -1, true)
		draw_circle(radio.position + Vector2(97, 17), 9, Color("#8a8b78"))
		for i in range(10):
			draw_line(radio.position + Vector2(12 + i * 7, 37), radio.position + Vector2(12 + i * 7, 55), Color("#14212a"), 2)
	center(item.get("feedback", "%s  Fechar" % game.controls.prompt("back", "dodge") if not opening else ""), top + 281, 13, SOFT)

func draw_apartment_lift() -> void :
	var phase: int = game.lift_phase
	var progress: float = game.lift_open
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101619"))
	var fit: = minf(1.0, minf((size.y - 115.0) / 380.0, (size.x - 24.0) / 560.0))
	draw_set_transform(size * 0.5 + Vector2(0, -26), 0.0, Vector2.ONE * fit)
	draw_rect(Rect2(-273, -175, 546, 350), Color("#283136"))
	Materials.paint(self, Rect2(-272, -174, 544, 348), Materials.CERAMIC, Color("#697875"))
	rounded(Rect2(-155, -155, 310, 301), Color("#141a1d"), 4, Color("#636c69"))
	draw_rect(Rect2(-139, -133, 278, 262), Color("#1b2b30"))
	Materials.paint(self, Rect2(-139, -133, 278, 262), Materials.CERAMIC, Color("#495e5c"))
	draw_line(Vector2(-125, 102), Vector2(125, 102), Color("#556764"), 3)
	var separation: = 95.0 * progress
	for side in [-1, 1]:
		var left: = -139.0 if side < 0 else separation
		var panel: = Rect2(left, -133, 139.0 - separation, 262)
		draw_rect(panel, Color("#76817d") if phase == 0 else Color("#3d494b"))
		Materials.paint(self, panel, Materials.CERAMIC, Color("#a8aaa4") if phase == 0 else Color("#737d7a"))
		for i in range(1, 8):
			var x: = panel.position.x + panel.size.x * float(i) / 8.0
			draw_line(Vector2(x, -132), Vector2(x, 128), Color(0.65, 0.72, 0.68, 0.1))
		var edge: float = separation * side
		draw_line(Vector2(edge, -133), Vector2(edge, 129), Color("#a5aaa1") if phase == 0 else Color("#6a7774"), 2)
		if phase == 2:
			var reach: = smoothstep(0.0, 0.27, float(game.lift_timer))
			var hand: = Vector2(edge + side * 4.0, 50)
			var wrist: = Vector2(side * 113, 161).lerp(hand + Vector2(side * 22, 38), reach)
			draw_line(Vector2(side * 126, 171), wrist, Color("#8d826c"), 25, true)
			draw_line(wrist, hand, Color("#ab8065"), 15, true)
			draw_circle(hand, 10.0, Color("#c4987d"))
			for finger in range(4):
				var knuckle: = hand + Vector2(side * (finger - 2) * 4, -4)
				draw_line(knuckle, knuckle + Vector2( - side * 8, -9 + finger), Color("#dbad8c"), 3, true)
	rounded(Rect2(-28, -170, 56, 23), Color("#161c1d"), 4)
	center_object("0 ↑" if phase == 0 else "—", -154, 14, GOLD)
	draw_circle(Vector2(193, -36), 6, Color("#9fc9a1") if phase == 0 else Color("#b97a5f"))
	draw_set_transform(Vector2.ZERO)
	var button: = fuel_button_rect()
	var message: = "A subir para o primeiro andar…" if phase == 0 else "A luz falhou. A cabine parou." if phase == 1 else "Diogo força as portas…"
	center(message, button.position.y - 15.0, 17, PAPER)
	if phase == 1:
		rounded(button, Color("#31535b"), 6, SIGNAL)
		center(words("%s  Abrir as portas") % game.controls.prompt("interact"), button.position.y + 28.0, 16, PAPER)

func draw_evidence_comparison() -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.029, 0.038, 0.86))
	var fit: = evidence_comparison_scale()
	var has_xray: bool = game.inspected_item.get("xray", false)
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * fit)
	rounded(Rect2(-342, -171, 684, 354), PANEL, 10, Color("#47636b"))
	center_object("O percurso de Tiago Sousa", -123, 25, PAPER)
	for index in range(2):
		var x: = -318.0 + index * 326.0
		var tint: = Color("#d7c6a7") if index == 0 else Color("#bccecb")
		var verified: bool = "2/timeline_checked" in game.state.loot
		rounded(Rect2(x, -74, 310, 154), tint, 6, SIGNAL if index == 1 and verified else Color.TRANSPARENT)
		txt(x + 16, -45, "FARMÁCIA · EXPEDIÇÃO" if index == 0 else "HOSPITAL · ADMISSÕES", 15, Color("#294650"))
		txt(x + 16, 11, "18h40" if index == 0 else "18h25", 36, Color("#23343e"))
		txt(x + 16, 48, "Saída da carrinha · Lote EF-17" if index == 0 else "Entrada de Tiago Sousa · tinta diferente", 13, Color("#294650"))
	var prompt: String = game.inspected_item.get("feedback", words("Qual aconteceu primeiro? Clica num registo ou usa %s / %s.") % [game.controls.prompt("prev"), game.controls.prompt("next")])
	if "2/timeline_checked" in game.state.loot:
		prompt = "A entrada foi registada 15 minutos antes da saída."
	center_object(prompt, 106, 16, GOLD)
	if has_xray:
		rounded(Rect2(-157, 118, 314, 28), Color("#31535b"), 5, SIGNAL)
		center_object(words("%s   Cruzar com o raio X · Processo 17") % game.controls.prompt("interact"), 138, 14, PAPER)
	else:
		center_object("Falta conferir o número na manga do raio X.", 138, 14, SOFT)
	center_object(words("%s / %s   Voltar ao diário") % [game.controls.prompt("inspect"), game.controls.prompt("back")], 165, 13, PAPER)
	draw_set_transform(Vector2.ZERO)

func evidence_comparison_scale() -> float:
	return minf(1.0, minf((size.x - 26.0) / 684.0, size.y / 386.0))

func evidence_record_button(index: int) -> Rect2:
	var fit: = evidence_comparison_scale()
	return Rect2(size * 0.5 + Vector2(-318.0 + index * 326.0, -74.0) * fit, Vector2(310, 154) * fit)

func evidence_xray_button() -> Rect2:
	var fit: = evidence_comparison_scale()
	return Rect2(size * 0.5 + Vector2(-157, 118) * fit, Vector2(314, 28) * fit)

func crate_button_rect(index: int) -> Rect2:
	var width: = minf(160.0, (size.x - 56.0) / 3.0)
	return Rect2(size.x * 0.5 - width * 1.5 - 8.0 + index * (width + 8.0), size.y * 0.5 - 27.0, width, 105.0)

func draw_pharmacy_crates() -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.029, 0.038, 0.86))
	center("Reservas da farmácia", size.y * 0.5 - 115, 27, PAPER)
	center("Compara as etiquetas com o quadro de expedição.", size.y * 0.5 - 78, 16, SOFT)
	var keys: = [game.controls.prompt("choice_a", "interact"), game.controls.prompt("choice_b", "attack"), game.controls.prompt("interact", "inspect")]
	for i in range(game.PHARMACY_CRATES.size()):
		var box: = crate_button_rect(i)
		rounded(box, Color("#765c43"), 7, Color("#ac8e64"))
		draw_rect(Rect2(box.position + Vector2(box.size.x * 0.46, 1), Vector2(box.size.x * 0.08, box.size.y - 2)), Color("#987b54"))
		rounded(Rect2(box.position + Vector2(8, 24), Vector2(box.size.x - 16, 39)), Color("#e8d8ba"), 3)
		txt(box.position.x + 14, box.position.y + 49, game.pharmacy_crate_label(i), 14, Color("#273941"))
		txt(box.position.x + 12, box.position.y + 88, keys[i], 14, PAPER)
	center(str(game.inspected_item.feedback), size.y * 0.5 + 117, 17, GOLD)
	center("%s   Voltar" % game.controls.prompt("back", "dodge"), size.y * 0.5 + 149, 13, SOFT)

func draw_object_close_up(item: Dictionary) -> void :
	var opened: = inspection_open()
	var fit: = minf(1.0, minf((size.y - 62.0) / 490.0, (size.x - 30.0) / 400.0))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.029, 0.038, 0.84 * opened))
	var paper_center: = size * 0.5
	if item.get("illustration") == "beatriz_key":
		const QUAY_KEY: = preload("res://assets/bruma/beatriz_key.webp")
		var extent: = QUAY_KEY.get_size()
		var crop: = size / maxf(size.x / extent.x, size.y / extent.y)
		draw_texture_rect_region(QUAY_KEY, Rect2(Vector2.ZERO, size), Rect2((extent - crop) * 0.5, crop))
		paper_center.x = clampf(size.x * 0.73, size.x / 2, maxf(size.x / 2, size.x - 211 * fit))
	draw_set_transform(paper_center + Vector2(0, 25.0 * (1.0 - opened)), -0.07 * (1.0 - opened), Vector2.ONE * fit * lerpf(0.87, 1.0, opened))
	if item.kind in ["paper", "xray"]:
		draw_record(item)
	elif item.kind == "photo" and item.get("transcript", false):
		draw_record({"kind": "paper", "header": "Verso da fotografia", "title": item.title, 
			"detail": item.detail if item.get("stamp") == "ENCONTRADO" else "Arouca, antes do acidente. O Miguel escreveu que nesse dia a antena só apanhava a previsão do tempo. Eu lembrava-me de música.", "stamp": "ÁLBUM DE FAMÍLIA"})
	else:
		var title: String = item.title
		center_object(title, -178.0, 24, PAPER)
		var art: = ItemArt.preview(item.kind)
		var ext: = art.get_size()
		var crop: Vector2 = ext / float(game.inspect_zoom)
		draw_texture_rect_region(art, Rect2(-125, -155, 250, 250), Rect2((ext - crop) * 0.5, crop))
		var lines: = wrap_text(item.get("detail", ""), 342.0, 16)
		for i in range(lines.size()):
			center_object(lines[i], 125.0 + i * 21.0, 16, PAPER)
	draw_set_transform(Vector2.ZERO)
	var close_key: String = game.controls.prompt("inspect")
	if item.kind in ["xray", "photo"]:
		var button: = record_mode_button()
		var reverse: bool = item.get("transcript", false)
		var label: = "Ver frente" if reverse else "Virar fotografia"
		if item.kind == "xray":
			label = "Ver exame" if reverse else "Ler transcrição"
		rounded(button, Color("#31535b"), 6, SIGNAL)
		center("%s  %s" % [game.controls.prompt("interact"), label], button.position.y + 19.0, 14, PAPER)
		center(words("%s / %s   Fechar") % [close_key, game.controls.prompt("back")], button.end.y + 18.0, 13, PAPER)
	else:
		center(words("%s / %s   Fechar") % [close_key, game.controls.prompt("back")], minf(size.y - 9.0, size.y * 0.5 + 255.0 * fit), 14, PAPER)

func record_mode_button() -> Rect2:
	var fit: = minf(1.0, minf((size.y - 62.0) / 490.0, (size.x - 30.0) / 400.0))
	return Rect2(size.x * 0.5 - 105.0, minf(size.y - 49.0, size.y * 0.5 + 231.0 * fit), 210.0, 27.0)

func center_object(value: String, y: float, px: int, tint: Color) -> void :
	value = words(value)
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	txt( - width * 0.5, y, value, px, tint)

func inspection_open() -> float:
	if game.reduced_motion:
		return 1.0
	var age: = float(Time.get_ticks_msec()) / 1000.0 - float(game.inspection_started)
	return 1.0 - pow(1.0 - clampf(age / 0.32, 0.0, 1.0), 3.0)

func draw_record(item: Dictionary) -> void :
	var page: = Rect2(-181, -228, 362, 454)
	rounded(Rect2(page.position + Vector2(6, 9), page.size), Color(0, 0, 0, 0.44), 4)
	draw_texture_rect(PAGE_ART, page, false)
	draw_rect(Rect2(-181, -228, 362, 5), Color("#66817c"))
	txt(-157, -192, words(str(item.get("header", "ARQUIVO DE DIOGO"))).to_upper(), 12, Color("#4a635f"))
	var title_size: = 24
	var title: = wrap_text(item.title, 310.0, title_size)
	while title.size() > 2 and title_size > 14:
		title_size -= 1
		title = wrap_text(item.title, 310.0, title_size)
	for i in range(title.size()):
		txt(-157, -157 + i * (title_size + 2), title[i], title_size, Color("#243742"))
	draw_line(Vector2(-157, -113), Vector2(156, -113), Color("#aa9d82"))
	var y: = -78.0
	var illustrated: bool = item.kind == "xray" and not item.get("transcript", false)
	if illustrated:
		draw_radiograph(Rect2(-148, -98, 296, 192))
		y = 120.0
	var px: = roundi(16.0 + (float(game.inspect_zoom) - 1.0) * (2.0 if illustrated else 5.0))
	var detail: String = item.get("detail", "")
	var lines: = wrap_text(detail, 310.0, px)
	var stamp: String = item.get("stamp", "")
	var limit: = 206.0 if stamp.is_empty() else 171.0 if illustrated else 177.0
	while y + (lines.size() - 1) * (px + 6) > limit and px > 12:
		px -= 1
		lines = wrap_text(detail, 310.0, px)
	for line in lines:
		txt(-157, y, line, px, Color("#33414a"))
		y += px + 6
	if not stamp.is_empty():
		var ink: = Color("#467268") if item.kind == "xray" else Color("#925e4d") if stamp == "LOTE EF-17" else Color("#526b70")
		var stamp_size: = 12 + roundi((float(game.inspect_zoom) - 1.0) * 3.0)
		stamp = words(stamp)
		var width: = font.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, stamp_size).x
		draw_rect(Rect2(156.0 - width - 18.0, 195.0 - stamp_size, width + 18.0, stamp_size + 10.0), ink, false)
		txt(147.0 - width, 203.0, stamp, stamp_size, ink)

func draw_radiograph(frame: Rect2) -> void :
	const FILM = preload("res://assets/bruma/study_17.webp")
	draw_rect(frame, Color("#14222b"))
	var fit: = FILM.get_size() * minf(frame.size.x / FILM.get_width(), frame.size.y / FILM.get_height())
	draw_texture_rect(FILM, Rect2(frame.get_center() - fit * 0.5, fit), false)
	txt(frame.position.x + 5, frame.end.y - 5, "17", 12, PAPER)

func fuel_button_rect() -> Rect2:
	return Rect2(size.x * 0.5 - 117, size.y * 0.5 + minf(200.0, size.y * 0.32), 234, 44)

func draw_fuel_scene(mode: String) -> void :
	var opened: = inspection_open()
	var progress: float = game.fuel_visual
	var pending: bool = not game.fuel_hold_inputs.is_empty()
	var fit: = minf(1.0, minf((size.y - 115.0) / 495.0, (size.x - 28.0) / 530.0))
	var center_at: = size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.029, 0.038, 0.86 * opened))
	var frame: = Transform2D(Vector2(fit, 0), Vector2(0, fit), center_at + Vector2(0, -22.0 + 26.0 * (1.0 - opened)))
	draw_set_transform_matrix(frame)
	center_object("Encher o bidão" if mode == "pump" else "Puxar o arranque" if mode == "starter" else "Abastecer o gerador", -165, 25, PAPER)
	if mode == "pump":
		draw_fuel_pump(progress, pending)
	elif mode == "starter":
		rounded(Rect2(-145, -45, 180, 122), Color("#9a7951"), 10, Color("#414e50"))
		draw_circle(Vector2(-35, 14), 36, Color("#343e42"))
		for i in range(8):
			var spoke: = Vector2.RIGHT.rotated(i * TAU / 8 + progress)
			draw_line(Vector2(-35, 14) + spoke * 9, Vector2(-35, 14) + spoke * 28, Color("#637174"), 4)
		var grip: = Vector2(44, 4) + Vector2(118, -76) * progress
		draw_line(Vector2(-9, 12), grip, Color("#caba97"), 3, true)
		draw_line(grip + Vector2(-6, -9), grip + Vector2(6, 10), Color("#272e30"), 8, true)
		draw_line(grip + Vector2(40, 20), grip + Vector2(7, 2), Color("#556768"), 16, true)
		draw_circle(grip + Vector2(3, 2), 8, Color("#b89273"))
	else:
		draw_generator_fill(progress, pending, frame)
	var bar_at: = Rect2(-125, 141, 250, 12)
	rounded(bar_at, Color("#253a43"), 5)
	if progress > 0.0:
		rounded(Rect2(bar_at.position, Vector2(bar_at.size.x * progress, 12)), SIGNAL, 5)
	center_object((words("Puxões  %d / 3") % game.fuel_steps) if mode == "starter" else "%d%%" % roundi(progress * 100.0), 176, 15, PAPER)
	draw_set_transform(Vector2.ZERO)
	var button: = fuel_button_rect()
	rounded(button, Color("#457267") if pending else Color("#31535b"), 8, Color("#6a99a0"))
	var action: = "Puxar a corda" if mode == "starter" else "Manter para encher" if mode == "pump" else "Manter para verter"
	center(action + "   ·   " + game.controls.prompt("interact"), button.position.y + 28, 17, PAPER)
	center("%s   Cancelar" % game.controls.prompt("back"), minf(size.y - 8.0, button.end.y + 26.0), 13, SOFT)

func draw_can(at: Vector2, width: float = 91.0) -> void :
	var can: = Rect2(at, Vector2(width, width * 0.77))
	rounded(can, Color("#686e48"), 10, Color("#a5a477"))
	rounded(Rect2(at + Vector2(12, -9), Vector2(41, 18)), Color("#686e48"), 4)
	rounded(Rect2(at + Vector2(19, -4), Vector2(27, 8)), Color("#15222b"), 3)
	var a: = at + Vector2(18, 19)
	var b: = at + Vector2(width - 18, can.size.y - 14)
	draw_line(a, b, Color("#838859"), 5, true)
	draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), Color("#838859"), 5, true)
	diamond(can.get_center() + Vector2(0, 4), 10, Color("#c47953"))

func draw_fuel_pump(progress: float, pending: bool) -> void :
	rounded(Rect2(-170, -115, 116, 227), Color("#7d8171"), 11, Color("#a2aca1"))
	rounded(Rect2(-159, -102, 94, 50), Color("#1a313a"), 5)
	txt(-145, -72, "%03d%%" % roundi(progress * 100.0), 20, SIGNAL)
	draw_rect(Rect2(-166, 49, 108, 13), Color("#8f634e"))
	draw_can(Vector2(51, 41))
	var reached: = smoothstep(0.08, 0.55, float(Time.get_ticks_msec()) / 1000.0 - float(game.inspection_started))
	var tip: = Vector2(-48, -12).lerp(Vector2(71, 41), reached)
	var connector: = Vector2(-56, -42)
	var nozzle: = tip + Vector2(12, 2)
	var pump_end: = connector + Vector2(22, 38)
	var nozzle_end: = nozzle + Vector2(-4, 36)
	var hose: = PackedVector2Array()
	for step in range(25):
		hose.append(connector.bezier_interpolate(pump_end, nozzle_end, nozzle, step / 24.0))
	draw_polyline(hose, Color("#0a1119"), 8, true)
	draw_polyline(hose, Color("#344652"), 2, true)
	draw_line(tip + Vector2(86, -34), tip + Vector2(15, -3), Color("#665f51"), 17, true)
	draw_line(tip + Vector2(13, -5), tip, Color("#ccc1a6"), 10, true)
	draw_line(tip + Vector2(10, -7), tip + Vector2(-7, 0), Color("#a5bebc"), 6, true)
	draw_line(tip + Vector2(8, -9), tip + Vector2(2, -10), Color("#dfcfaf"), 3, true)
	if pending:
		draw_circle(tip + Vector2(-6, 8), 3.2, Color("#e9b75f"))

func draw_generator_fill(progress: float, pending: bool, frame: Transform2D) -> void :
	rounded(Rect2(-106, 20, 214, 98), Color("#293744"), 11, Color("#849598"))
	rounded(Rect2(-94, 28, 190, 75), Color("#c08a49"), 8)
	rounded(Rect2(-9, 14, 28, 10), Color("#42525c"), 4)
	rounded(Rect2(-65, 58, 64, 29), Color("#233640"), 5)
	draw_circle(Vector2(-47, 72), 5, Color("#b37e5c").lerp(SIGNAL, progress))
	for i in range(7):
		draw_line(Vector2(23 + i * 7, 49), Vector2(23 + i * 7, 76), Color("#715937"), 3)
	var tilt: = lerpf(0.1, 0.47, clampf(progress * 3.0, 0.0, 1.0))
	draw_set_transform_matrix(frame * Transform2D(tilt, Vector2(-52, -71)))
	draw_can(Vector2(-48, -34), 96.0)
	draw_line(Vector2(43, 2), Vector2(57, -1), Color("#9f9e75"), 11, true)
	draw_set_transform_matrix(frame)
	if pending:
		var phase: = fposmod(float(Time.get_ticks_msec()) * 0.17, 15.0)
		for i in range(3):
			var y: = -35.0 + fposmod(phase + i * 13.0, 49.0)
			draw_circle(Vector2(4 + (y + 35.0) * 0.14, y), 3.5, Color("#e9b75f"))

func rounded(rect: Rect2, tint: Color, radius: int, border: Color = Color.TRANSPARENT) -> void :
	var key: = Vector3i(tint.to_rgba32(), border.to_rgba32(), radius)
	var style: StyleBoxFlat = rounded_styles.get(key)
	if style == null:
		style = StyleBoxFlat.new()
		style.bg_color = tint
		style.set_corner_radius_all(radius)
		if border.a > 0.0:
			style.set_border_width_all(1)
			style.border_color = border
		if is_equal_approx(tint.a, 1.0) or is_equal_approx(tint.a, 0.44) or is_equal_approx(tint.a, 0.45):
			rounded_styles[key] = style
	draw_style_box(style, rect)

func draw_phone(item: Dictionary) -> void :
	var age: = 1.0 if game.reduced_motion else float(Time.get_ticks_msec()) / 1000.0 - float(game.inspection_started)
	var opened: = inspection_open()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.029, 0.038, 0.82 * opened))
	var fit: = phone_scale()
	var scale_factor: = fit * lerpf(0.89, 1.0, opened)
	draw_set_transform(size * 0.5 + Vector2(0, 26.0 * (1.0 - opened)), 0.0, Vector2.ONE * scale_factor)
	rounded(Rect2(-151, -263, 302, 542), Color(0.0, 0.0, 0.0, 0.45), 37)
	rounded(Rect2(-143, -270, 286, 540), Color("#19212a"), 35, Color("#81919b"))
	rounded(Rect2(141, -157, 5, 47), Color("#66747e"), 2)
	rounded(Rect2(-146, -162, 5, 31), Color("#66747e"), 2)
	rounded(Rect2(-146, -123, 5, 31), Color("#66747e"), 2)
	rounded(Rect2(-134, -260, 268, 520), Color("#0d191f"), 28)
	rounded(Rect2(-37, -252, 74, 15), Color("#070d12"), 8)
	draw_circle(Vector2(24, -245), 3, Color("#293946"))
	txt(-114, -239, "20:55", 12, PAPER)
	draw_rect(Rect2(94, -249, 19, 9), Color("#a7c7ba"), false)
	draw_rect(Rect2(96, -247, 12, 5), Color("#a7c7ba"))
	draw_line(Vector2(-133, -171), Vector2(133, -171), Color("#405563"))
	rounded(Rect2(-114, -217, 34, 34), Color("#406b6d"), 17)
	txt(-103, -194, "M", 18, PAPER)
	txt(-67, -201, "Miguel Valadas", 17, PAPER)
	txt(-67, -183, "Mensagens guardadas", 11, SOFT)
	var draft: bool = item.get("transcript", false)
	if draft:
		txt(-111, -142, "RASCUNHO · POR ENVIAR", 12, GOLD)
		draw_phone_message("Onde estás? O Manel diz que deixaste a chave. Vou passar pelo apartamento.", -115, true, 1.0)
		txt(-111, 94, "SEM LIGAÇÃO À REDE", 11, Color("#6a949a"))
	else:
		txt(-43, -146, "Última conversa", 12, SOFT)
		draw_phone_message("Estou a sair do trabalho. Ponho-te a par amanhã.", -127, false, opened)
		draw_phone_message(game.OPENING_MESSAGE, -36, false, smoothstep(0.12, 0.5, age))
		txt(-111, 161, "20:55 · MENSAGEM GUARDADA", 10, Color("#6a949a"))
	rounded(Rect2(-111, 185, 222, 36), Color("#31535b"), 7, SIGNAL)
	center_object("%s   %s" % [game.controls.prompt("interact"), words("Voltar à conversa" if draft else "Ver rascunho")], 208, 14, PAPER)
	rounded(Rect2(-45, 237, 90, 4), Color("#acc0c2"), 2)
	draw_set_transform(Vector2.ZERO)
	var close_key: String = game.controls.prompt("inspect")
	center(words("%s / %s   Fechar") % [close_key, game.controls.prompt("back")], minf(size.y - 8.0, size.y * 0.5 + 286.0 * fit), 14, PAPER)

func phone_scale() -> float:
	return minf(1.0 + (float(game.inspect_zoom) - 1.0) * 0.3, minf((size.y - 52.0) / 550.0, (size.x - 26.0) / 290.0))

func phone_mode_button() -> Rect2:
	var opened: = inspection_open()
	var fit: = phone_scale() * lerpf(0.89, 1.0, opened)
	return Rect2(size * 0.5 + Vector2(0, 26.0 * (1.0 - opened)) + Vector2(-111, 185) * fit, Vector2(222, 36) * fit)

func draw_phone_message(message: String, y: float, outgoing: bool, opacity: float) -> void :
	if opacity <= 0.0:
		return
	var lines: = wrap_text(message, 196.0, 14)
	var offset: = 8.0 * (1.0 - opacity)
	var x: = -86.0 if outgoing else -115.0
	var fill: = Color("#23434c") if outgoing else Color("#1b303a")
	fill.a *= opacity
	rounded(Rect2(x, y + offset, 203, lines.size() * 19.0 + 22.0), fill, 13)
	for i in range(lines.size()):
		txt(x + 10, y + offset + 19.0 + i * 19.0, lines[i], 14, Color(PAPER, opacity))


func draw_pickup() -> void :
	var width: = minf(266.0, size.x - 32.0)
	var lines: = wrap_text(game.pickup.title, width - 86, 15)
	var height: = 68.0 + lines.size() * 18
	var left: = size.x - width - 16
	var top: = 150.0
	if not game.reduced_motion:
		left += 18.0 * (1.0 - smoothstep(0.0, 0.22, 4.5 - game.pickup_time))
	field_panel(Rect2(left, top, width, height), GOLD)
	rounded(Rect2(left + 10, top + 10, 53, 53), Color("#33403c"), 4)
	draw_texture_rect(ItemArt.preview(game.pickup.kind), Rect2(left + 12, top + 12, 49, 49), false)
	txt(left + 73, top + 21, "RECOLHIDO", 11, GOLD)
	for i in range(lines.size()):
		txt(left + 73, top + 43 + i * 18, lines[i], 15, PAPER)
	txt(left + 73, top + height - 13, words("%s  Ampliar") % game.controls.prompt("inspect"), 12, SOFT)
	bar(left + 2, top + height - 4, width - 4, game.pickup_time / 4.5, GOLD)

const BAG_SIZE: = Vector2(684, 374)
const BAG_PAGE: = 9

func bag_scale() -> float:
	return minf(1.0, minf((size.x - 20) / BAG_SIZE.x, (size.y - 20) / BAG_SIZE.y))

func bag_slot(slot: int) -> Rect2:
	return Rect2(24 + (slot % 3) * 72, 111 + (slot / 3) * 64, 66, 58)

const COMPANION_BUTTON: = Rect2(260, 42, 212, 26)

func bag_pointer(at: Vector2, button: int, double_click: bool) -> void :
	var scale_factor: = bag_scale()
	var local: = (at - (size - BAG_SIZE * scale_factor) * 0.5) / scale_factor
	var count: int = game.collection.size()
	var first: int = game.collection_page / BAG_PAGE * BAG_PAGE
	if button in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		game.collection_page = posmod(game.collection_page + (-1 if button == MOUSE_BUTTON_WHEEL_UP else 1), count)
	elif button == MOUSE_BUTTON_LEFT:
		if COMPANION_BUTTON.has_point(local) and is_instance_valid(game.dog):
			game.open_companion()
			return
		for slot in range(mini(BAG_PAGE, count - first)):
			if bag_slot(slot).has_point(local):
				game.collection_page = first + slot
				if double_click: game.open_inspection(game.collection[game.collection_page])
				break
		if Rect2(24, 309, 42, 27).has_point(local) and first > 0: game.collection_page = first - BAG_PAGE
		if Rect2(186, 309, 42, 27).has_point(local) and first + BAG_PAGE < count: game.collection_page = first + BAG_PAGE
		if Rect2(523, 305, 137, 32).has_point(local): game.open_inspection(game.collection[game.collection_page])
	queue_redraw()

func draw_bag() -> void :
	var factor: = bag_scale()
	draw_set_transform((size - BAG_SIZE * factor) * 0.5, 0, Vector2.ONE * factor)
	field_panel(Rect2(Vector2.ZERO, BAG_SIZE), GOLD)
	var data: Dictionary = game.state
	txt(24, 39, "Mochila", 27, PAPER)
	if is_instance_valid(game.dog):
		rounded(COMPANION_BUTTON, Color("#344944"), 4, GOLD)
		txt(269, 60, words("%s  ·  Chamar companheiro") % game.controls.prompt("interact"), 14, PAPER)
	var stats: = words("Pensos  %d     ·     Peças  %d") % [data.bandages, data.parts]
	txt(660 - font.get_string_size(stats, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x, 37, stats, 15, GOLD)
	txt(25, 63, words("%s · Nível %d") % ["Bastão" if data.weapon == 0 else "Lança", data.upgrade], 13, SOFT)
	draw_line(Vector2(24, 76), Vector2(660, 76), Color("#485b58"))
	var first: int = game.collection_page / BAG_PAGE * BAG_PAGE
	txt(24, 99, words("OBJETOS   ·   %02d") % game.collection.size(), 12, SOFT)
	for slot in range(BAG_PAGE):
		var rect: = bag_slot(slot)
		var selected: bool = first + slot == game.collection_page
		rounded(rect, Color("#344944") if selected else Color("#202f31"), 5, GOLD if selected else Color("#394a49"))
		if first + slot >= game.collection.size(): continue
		var obj: Dictionary = game.collection[first + slot]
		draw_texture_rect(ItemArt.preview(obj.kind), Rect2(rect.position + Vector2(10, 6), Vector2(46, 46)), false)
		if selected: draw_rect(Rect2(rect.position + Vector2(6, 48), Vector2(3, 4)), GOLD)
	for i in range(2):
		var x: = 24 if i == 0 else 186
		var enabled: bool = first > 0 if i == 0 else first + BAG_PAGE < game.collection.size()
		rounded(Rect2(x, 309, 42, 27), Color("#27393b"), 4)
		txt(x + 16, 329, "‹" if i == 0 else "›", 18, PAPER if enabled else Color("#697975"))
	txt(90, 327, "%d / %d" % [first / BAG_PAGE + 1, ceili(float(game.collection.size()) / BAG_PAGE)], 13, SOFT)
	draw_line(Vector2(249, 90), Vector2(249, 337), Color("#485b58"))
	var item: Dictionary = game.collection[game.collection_page]
	draw_texture_rect(ItemArt.preview(item.kind), Rect2(267, 90, 90, 90), false)
	var title_lines: = wrap_text(item.title, 285, 20)
	for i in range(mini(3, title_lines.size())): txt(366, 119 + i * 24, title_lines[i], 20, PAPER)
	var detail: = wrap_text(item.detail, 386, 15)
	for i in range(mini(5, detail.size())):
		txt(270, 202 + i * 20, detail[i] + ("…" if i == 4 and detail.size() > 5 else ""), 15, SOFT)
	rounded(Rect2(523, 305, 137, 32), Color("#354b48"), 5, Color("#69847a"))
	txt(538, 326, game.controls.prompt("inspect") + "   Ampliar", 14, PAPER)
	txt(270, 326, game.controls.prompt("heal") + "   Usar penso", 14, SOFT)
	draw_line(Vector2(24, 345), Vector2(660, 345), Color("#485b58"))
	txt(24, 364, words("Honra %d   ·   Vértice %d   ·   Bairro %d   ·   Sobreviventes %d") % [data.honour, data.reputation.get("Vértice", 0), data.reputation.get("Bairro", 0), data.reputation.get("Sobreviventes", 0)], 12, SOFT)
	draw_set_transform(Vector2.ZERO)

func draw_minimap() -> void :
	var center_at: = Vector2(size.x - 69.0, 64.0)
	var visible_span: = Vector2(590, 590)
	var position: Vector2 = game.player.position - visible_span * 0.5
	circular_map(center_at, 46.0, Rect2(position, visible_span), false)
	for i in range(12):
		var direction: = Vector2.UP.rotated(i * TAU / 12)
		draw_line(center_at + direction * 47, center_at + direction * (52 if i % 3 == 0 else 49), GOLD if i == 0 else SOFT, 1)
	txt(center_at.x - 4, center_at.y - 31, "N", 11, GOLD)
	txt(center_at.x - 44, center_at.y + 63, words("%s  Abrir mapa") % game.controls.prompt("map"), 12, SOFT)


func full_map_scale() -> float:
	return minf(1.0, minf((size.x - 20.0) / FULL_MAP_SIZE.x, (size.y - 20.0) / FULL_MAP_SIZE.y))

var map_zoom_step: = 0

func change_map_zoom(delta: int) -> void :
	map_zoom_step = clampi(map_zoom_step + delta, 0, 3)
	queue_redraw()

func full_map_extent() -> Rect2:
	var base: = base_map_extent()
	if map_zoom_step == 0: return base
	var span: = base.size / pow(1.6, map_zoom_step)
	var middle: Vector2 = game.player.position.clamp(base.position + span / 2, base.end - span / 2)
	return Rect2(middle - span / 2, span)

func base_map_extent() -> Rect2:
	if game.mall_floor() >= 0: return Rect2(740, 300, 870, 870)
	if game.apartment_floor() > 0:
		return Rect2(770, 0, 620, 620)
	if game.hospital_floor() > 0:
		return Rect2(700, -240, 900, 900)
	if Terrain.BRANCHES.has(game.state.region):
		return Rect2(-230, -550, 2360, 2360)
	return Rect2(-140, -610, 2180, 2180)

func click_map(at: Vector2, button: int) -> bool:
	if button in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		change_map_zoom(1 if button == MOUSE_BUTTON_WHEEL_UP else -1)
		return true
	if button not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return false
	var zoom: = full_map_scale()
	var offset: = (at - (size - FULL_MAP_SIZE * zoom) * 0.5) / zoom - FULL_MAP_CIRCLE
	if offset.length() >= FULL_MAP_RADIUS - 7.0:
		return false
	if button == MOUSE_BUTTON_RIGHT:
		game.clear_map_pin()
	else:
		var extent: = full_map_extent()
		game.place_map_pin(extent.get_center() + offset / (FULL_MAP_RADIUS * 2.0) * extent.size)
	return true

func draw_map() -> void :
	var zoom: = full_map_scale()
	var window: = Rect2(Vector2.ZERO, FULL_MAP_SIZE)
	var x: = window.position.x
	var y: = window.position.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.027, 0.046, 0.05, 0.77))
	draw_set_transform((size - FULL_MAP_SIZE * zoom) * 0.5, 0.0, Vector2.ONE * zoom)
	draw_rect(Rect2(window.position + Vector2(0, 6), window.size), Color(0.012, 0.023, 0.025, 0.72))
	draw_rect(window, Color("#172625"))
	draw_rect(window, Color("#617064"), false)
	draw_rect(Rect2(x, y, window.size.x, 3), GOLD)
	txt(x + 27, y + 32, "MAPA DA REGIÃO", 13, GOLD)
	txt(x + 27, y + 71, game.region.name, 31)
	if game.state.region == 2:
		var floor_index: int = game.hospital_floor()
		var floor_names: = ["PISO 0 · RECEÇÃO", "PISO 1 · DIAGNÓSTICO E CIRURGIA", "PISO 2 · INTERNAMENTO"]
		txt(x + 28, y + 96, str(Terrain.MALL_LEVELS[game.mall_floor()]).to_upper() if game.mall_floor() >= 0 else floor_names[floor_index], 13, SIGNAL)
	var close_x: = window.end.x - 155
	keycap(Vector2(close_x, y + 31), game.controls.prompt("map"))
	txt(close_x + 37, y + 49, "Fechar mapa", 14, SOFT)

	var middle: = FULL_MAP_CIRCLE
	circular_map(middle, FULL_MAP_RADIUS, full_map_extent(), true)
	var north: = middle - Vector2(0, 163)
	arrow(north + Vector2(0, 10), Vector2.UP, 5.0, GOLD)
	txt(north.x - 4.5, north.y, "N", 13, PAPER)
	var aside: = Rect2(x + 476, y + 120, 274, 343)
	draw_rect(aside, Color("#223330"))
	draw_line(aside.position, aside.position + Vector2(aside.size.x, 0), Color("#526458"))
	var zoom_hint: String = "%s / %s" % [game.controls.prompt("prev"), game.controls.prompt("next")] if game.controls.pad_active else "Roda do rato"
	var scale_text: = words("%.1f× · %s") % [pow(1.6, map_zoom_step), zoom_hint]
	var scale_width: = font.get_string_size(scale_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	txt(aside.end.x - 15 - scale_width, aside.position.y + 27, scale_text, 12, SIGNAL)
	txt(aside.position.x + 15, aside.position.y + 27, "OBJETIVO ATUAL", 12, GOLD)
	var lines: = wrap_text(game.objective(), aside.size.x - 30, 16)
	for i in range(lines.size()):
		txt(aside.position.x + 15, aside.position.y + 55 + i * 19, lines[i], 16)
	var divider_y: = maxf(86.0, 51.0 + lines.size() * 19.0)
	draw_line(aside.position + Vector2(15, divider_y), aside.position + Vector2(259, divider_y), Color("#526458"))
	var legend_y: = divider_y + 30.0
	if not game.shows_objective_route():
		var clue_lines: = wrap_text(game.exploration_clue(), aside.size.x - 30, 13)
		for index in range(clue_lines.size()):
			txt(aside.position.x + 15, aside.position.y + divider_y + 21 + index * 16, clue_lines[index], 13, SIGNAL)
		legend_y = maxf(188.0, divider_y + 30.0 + clue_lines.size() * 16.0)
	var start: = aside.position + Vector2(22, legend_y)
	arrow(start, Vector2.UP, 6, PAPER)
	txt(start.x + 18, start.y + 5, "Diogo", 14)
	diamond(start + Vector2(0, 25), 4.0, Color("#a5d3b3"))
	txt(start.x + 18, start.y + 30, "Objetivo" if game.shows_objective_route() else "Objetivo próximo", 14)
	draw_circle(start + Vector2(0, 50), 3.8, GOLD, true, -1, true)
	txt(start.x + 18, start.y + 55, "Entrada", 14)
	diamond(start + Vector2(0, 75), 3.2, Color("#d4c3a0"))
	txt(start.x + 18, start.y + 80, "Interação", 14)
	draw_rect(Rect2(start + Vector2(115, 71), Vector2(8, 6)), GOLD)
	txt(start.x + 129, start.y + 80, "Revistar", 14)
	draw_arc(start + Vector2(0, 100), 5, 0, TAU, 20, PIN_TINT, 1.5, true)
	txt(start.x + 18, start.y + 105, "Marca pessoal", 14, PIN_TINT)

	if game.at_travel_floor():
		if game.can_backtrack():
			var previous_name: String = str(game.campaign[game.state.region - 1].name).get_slice(" · ", 0)
			txt(x + 28, y + 486, "← " + words(previous_name), 14, SIGNAL)
		if game.can_advance_on_foot():
			var next_name: String = str(game.campaign[game.state.region + 1].name).get_slice(" · ", 0)
			var route_label: = words(next_name) + " →"
			var route_width: = font.get_string_size(route_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			txt(window.end.x - 27.0 - route_width, y + 486, route_label, 14, SIGNAL)
	draw_line(Vector2(x + 27, y + 500), Vector2(window.end.x - 27, y + 500), Color("#48584d"))
	var interact_key: String = game.controls.prompt("interact")
	var map_hint: = words("%s  Marcar aqui  ·  %s  Apagar") % [interact_key, game.controls.prompt("inspect")]
	if not game.controls.pad_active:
		map_hint = words("Clique  Marcar  ·  Direito  Apagar  ·  %s  Marcar aqui") % interact_key
	txt(x + 27, y + 531, map_hint, 14, PAPER)
	var clock: int = int(game.state.minute)
	txt(window.end.x - 182, y + 531, words("DIA %02d   %02d:%02d") % [game.state.day, clock / 60, clock % 60], 14, SOFT)
	draw_set_transform(Vector2.ZERO)

func keycap(at: Vector2, value: String) -> void :
	draw_rect(Rect2(at, Vector2(30, 24)), Color("#2e413a"))
	draw_rect(Rect2(at, Vector2(30, 24)), Color("#738073"), false)
	txt(at.x + 4, at.y + 17, value.left(5), 12, GOLD)


func build_map_texture() -> void :
	var region_index: int = game.state.region
	var floor_index: int = game.map_floor_id()
	if mapped_region == region_index and mapped_floor == floor_index and map_texture != null:
		return
	mapped_region = region_index
	mapped_floor = floor_index
	var image: = Image.create_empty(645, 513, false, Image.FORMAT_RGBA8)
	image.fill(Color("#263b36"))
	for i in range(540):
		var x: = posmod(i * 131 + i * i * 17, 644)
		var y: = posmod(i * 53 + i * i * 11, 512)
		image.set_pixel(x, y, Color("#374e44") if i % 2 == 0 else Color("#2c433b"))
	for x in range(0, 1900, 140): paint_map(image, Rect2(x, 0, 4, 950), Color("#344a42"))
	for y in range(0, 950, 140): paint_map(image, Rect2(0, y, 1900, 4), Color("#344a42"))
	if region_index == 0:
		paint_map(image, Rect2(18, 594, 554, 159), Color("#476143"))
	elif region_index in [3, 4, 8]:
		paint_map(image, Rect2(1250, 715, 600, 190), Color("#375c61"))
	elif region_index == 14:
		paint_map(image, Rect2(0, 694, 1900, 256), Color("#375c61"))
		paint_map(image, Rect2(0, 681, 1900, 17), Color("#a49d83"))
	if floor_index == 0:
		paint_map(image, Rect2(0, 389, 1900, 175), Color("#727464"))
		paint_map(image, Rect2(0, 404, 1900, 140), Color("#4c5953"))
		for dash in range(4, 1900, 66):
			paint_map(image, Rect2(dash, 469, 32, 4), Color("#89876a"))
		if region_index != 2:
			paint_map(image, Terrain.BUILDINGS[0], Color("#586c5f"))
	if region_index == 2:
		paint_map(image, Terrain.HOSPITAL, Color("#516f75") if floor_index == 1 else Color("#646d61"))
	else:
		paint_map(image, Terrain.BUILDINGS[1], Color("#586c5f"))
	var terrain: = game.get_node("Terrain") as Terrain
	if terrain.has_branch():
		var region_tint: Color = Terrain.BRANCHES[region_index][3]
		paint_map(image, Rect2(36, 899, 1828, 336), region_tint.darkened(0.65))
		for trail: Rect2 in terrain.branch_paths():
			paint_map(image, trail, region_tint.darkened(0.21))
	if terrain.has_district():
		paint_map(image, Rect2(1709, Terrain.DISTRICT_EXIT.position.y + 13, 191, 48), Color("#636c5b"))
		for slot in range(2):
			paint_map(image, terrain.district_footprint(slot), Color("#5d7168"))
	if game.mall_floor() >= 0:
		image.fill(Color("#192729"))
		paint_map(image, Terrain.MALL_ROOM, Color("#675f52"))
	for wall: Rect2 in terrain.walls:
		if game.apartment_floor() == 0 or wall.position.x >= Terrain.BUILDINGS[1].position.x:
			paint_map(image, wall, Color("#a5af95"))
	if floor_index > 0:
		for fixture: Rect2 in terrain.interiors:
			var bounds: Rect2 = Terrain.HOSPITAL if region_index == 2 else Terrain.BUILDINGS[1]
			if bounds.encloses(fixture) or game.mall_floor() >= 0:
				paint_map(image, fixture, Color("#799195"))
	map_texture = ImageTexture.create_from_image(image)

func paint_map(image: Image, world_rect: Rect2, tint: Color) -> void :
	var at: = Vector2i(floori((world_rect.position.x - MAP_WORLD.position.x) / 4.0), floori((world_rect.position.y - MAP_WORLD.position.y) / 4.0))
	var end: = Vector2i(ceili((world_rect.end.x - MAP_WORLD.position.x) / 4.0), ceili((world_rect.end.y - MAP_WORLD.position.y) / 4.0))
	var clipped: = Rect2i(at, end - at).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if clipped.has_area(): image.fill_rect(clipped, tint)

func circular_map(at: Vector2, radius: float, world: Rect2, expanded: bool) -> void :
	build_map_texture()
	var border: = PackedVector2Array()
	var uv: = PackedVector2Array()
	for i in range(72):
		var direction: = Vector2.RIGHT.rotated(i * TAU / 72.0)
		border.append(at + direction * radius)
		var uv_at: = (world.get_center() + direction * world.size * 0.5 - MAP_WORLD.position) / MAP_WORLD.size
		uv.append(uv_at)
	draw_circle(at + Vector2(0, 3), radius + 5, Color(0.02, 0.03, 0.03, 0.75), true, -1, true)
	draw_polygon(border, PackedColorArray([Color.WHITE]), uv, map_texture)
	if expanded and game.shows_objective_route():
		draw_map_route(at, radius, world)
	draw_arc(at, radius, 0, TAU, 72, Color("#958f73"), 2.0, true)
	var terrain: = game.get_node("Terrain") as Terrain
	for entrance: Vector2 in terrain.active_entrances():
		var spot: = circular_pos(entrance, world, at, radius)
		if spot.distance_to(at) < radius - 7:
			draw_circle(spot, 3.8 if expanded else 2.5, GOLD, true, -1, true)
	if expanded:
		for marker in game.points:
			if marker.get("available", false) and (game.reveals_map_markers() or game.player.position.distance_squared_to(marker.at) < 105.0 * 105.0):
				var spot: = circular_pos(marker.at, world, at, radius)
				if spot.distance_to(at) < radius - 7:
					if marker.has("car_body") or marker.id == "mall_case":
						draw_rect(Rect2(spot - Vector2(4, 3), Vector2(8, 6)), Color("#c49f65"), not (game.key(marker.id) in game.state.loot))
					else: diamond(spot, 3.2, Color("#d4c3a0"))
		if game.state.region == 0:
			round_label(circular_pos(Vector2(365, 142), world, at, radius), "Casa de Diogo")
			round_label(circular_pos(Vector2(1075, 119), world, at, radius), "Casa de Miguel")
		elif game.mall_floor() >= 0:
			round_label(circular_pos(Terrain.MALL_LIFT, world, at, radius), "Elevador avariado")
			if game.mall_floor() in [0, 1]:
				round_label(circular_pos(Terrain.MALL_UP, world, at, radius) + Vector2(-14, 14), "Subir")
			if game.mall_floor() in [1, 2]:
				round_label(circular_pos(Terrain.MALL_DOWN, world, at, radius) + Vector2(14, -12), "Descer")
			for shop: Array in Terrain.MALL_SHOPS.get(game.mall_floor(), []):
				var rect: Rect2 = shop[1]
				var spot: = circular_pos(rect.get_center(), world, at, radius)
				if spot.distance_to(at) < radius - 36.0:
					round_label(spot, shop[0])
		elif game.state.region == 2:
			var labels: = [
				[[Vector2(1011, 295), "Receção"], [Terrain.FUEL_STOP, "Posto"]], 
				[[Vector2(991, 137), "101 · Operações"], [Vector2(1358, 137), "102 · Raio X"]], 
				[[Vector2(991, 137), "201 · Enfermaria"], [Vector2(1358, 137), "202 · Enfermaria"]]
			]
			for room_label: Array in labels[game.hospital_floor()]:
				var spot: = circular_pos(room_label[0], world, at, radius)
				if spot.distance_to(at) < radius - 36.0:
					round_label(spot, room_label[1])
	var goal: Vector2 = game.navigation_target()
	if expanded:
		var locations: Dictionary = game.local_map_discoveries()
		for id: String in locations:
			var token: String = game.discovery_key(id)
			if not game.reveals_map_markers() and token not in game.state.loot:
				continue
			var entry: Array = locations[id]
			var spot: = circular_pos(entry[0], world, at, radius)
			if spot.distance_to(at) < radius - 36.0:
				draw_circle(spot, 3.0, SIGNAL, true, -1.0, true)
				round_label(spot + Vector2(0, -13), entry[1])
	if expanded and terrain.has_branch():
		if game.branch_exit_available() and game.can_advance_on_foot():
			var exit_spot: = circular_pos(Terrain.BRANCH_EXIT.get_center(), world, at, radius)
			if exit_spot.distance_to(at) < radius - 9.0:
				arrow(exit_spot, Vector2.RIGHT, 5.0, GOLD)
	if game.shows_objective_route() or game.player.position.distance_squared_to(goal) < 105.0 * 105.0:
		var goal_tint: = Color("#a5d3b3")
		var position: = circular_pos(goal, world, at, radius)
		var radial: = position - at
		if radial.length() <= radius - 8.0:
			draw_arc(position, 6.1, 0, TAU, 18, Color(goal_tint, 0.54), 1.0, true)
			diamond(position, 3.7, goal_tint)
		else:
			var pointer: = radial.normalized()
			arrow(at + pointer * (radius - 8.0), pointer, 4.7, goal_tint)
	var pin: Variant = game.map_pin()
	if pin != null:
		var pin_spot: = circular_pos(pin, world, at, radius)
		var pin_offset: = pin_spot - at
		if pin_offset.length() < radius - 8.0:
			draw_arc(pin_spot, 5, 0, TAU, 20, PIN_TINT, 2, true)
		else:
			var edge: = pin_offset.normalized()
			arrow(at + edge * (radius - 8.0), edge, 4.7, PIN_TINT)
	var player_at: = circular_pos(game.player.position, world, at, radius)
	draw_circle(player_at, 7, Color("#162925"), true, -1, true)
	arrow(player_at, game.player.face, 6.1, PAPER)

func circular_pos(position: Vector2, world: Rect2, at: Vector2, radius: float) -> Vector2:
	return at + (position - world.get_center()) / world.size * radius * 2.0

func draw_map_route(at: Vector2, radius: float, world: Rect2) -> void :
	game.guidance_target()
	var route: PackedVector2Array = game.guidance_path
	var inside: = (radius - 6.0) * (radius - 6.0)
	for index in range(1, route.size()):
		var start: = circular_pos(route[index - 1], world, at, radius)
		var finish: = circular_pos(route[index], world, at, radius)
		var sections: = maxi(1, ceili(start.distance_to(finish) / 10.0))
		for section in range(sections):
			var segment_start: = start.lerp(finish, float(section) / sections)
			var segment_end: = start.lerp(finish, float(section + 1) / sections)
			if segment_start.distance_squared_to(at) <= inside and segment_end.distance_squared_to(at) <= inside:
				draw_line(segment_start, segment_end, Color(0.55, 0.84, 0.71, 0.66), 2.0, true)

func round_label(at: Vector2, value: String) -> void :
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_rect(Rect2(at - Vector2(width / 2.0 + 5, 10), Vector2(width + 10, 18)), Color("#192b28"))
	txt(at.x - width / 2.0, at.y + 3, value, 12, SOFT)


func arrow(at: Vector2, direction: Vector2, radius: float, tint: Color) -> void :
	var side: = direction.orthogonal()
	draw_colored_polygon(PackedVector2Array([at + direction * radius, at - direction * radius * 0.55 + side * radius * 0.64, 
		at - direction * radius * 0.18, at - direction * radius * 0.55 - side * radius * 0.64]), tint)

func diamond(at: Vector2, radius: float, tint: Color) -> void :
	draw_colored_polygon(PackedVector2Array([at + Vector2.UP * radius, at + Vector2.RIGHT * radius, 
		at + Vector2.DOWN * radius, at + Vector2.LEFT * radius]), tint)


func journal_panel() -> Rect2:
	var width: = minf(540.0, size.x - 28.0)
	return Rect2((size.x - width) * 0.5, maxf(10.0, (size.y - 362.0) * 0.5), width, 362)

func journal_button(index: int) -> Rect2:
	var panel: = journal_panel()
	var row: = panel.end.y - 40.0
	match index:
		0: return Rect2(panel.position.x + 14, row, 40, 26)
		1: return Rect2(panel.end.x - 54, row, 40, 26)
		_: return Rect2(panel.get_center().x - 102, row - 37, 204, 26)

func click_journal(at: Vector2) -> bool:
	for index in range(2):
		if journal_button(index).has_point(at):
			game.journal_page = clampi(game.journal_page + (-1 if index == 0 else 1), 0, game.last_journal_page())
			return true
	if game.can_compare_evidence() and journal_button(2).has_point(at):
		game.open_evidence_comparison()
		return true
	return false

func draw_journal() -> void :
	var panel: = journal_panel()
	var x: = panel.position.x + 18.0
	var top: = panel.position.y
	var text_width: = panel.size.x - 36.0
	var ink: = Color("#332e28")
	var pencil: = Color("#665442")
	draw_rect(panel.grow(4), Color("#443c31"))
	draw_rect(panel, Color("#dfd1af"))
	draw_rect(Rect2(panel.position, Vector2(7, panel.size.y)), Color("#988664"))
	for ruled_y in range(int(top + 54), int(panel.end.y - 40), 20):
		draw_line(Vector2(x, ruled_y), Vector2(panel.end.x - 14, ruled_y), Color("#cabc9d"))
	txt(x, top + 27, "CADERNO DE MIGUEL", 15, ink)
	draw_line(Vector2(x, top + 39), Vector2(panel.end.x - 18, top + 39), Color("#43524f"))
	var index: int = game.journal_page
	var record: Dictionary = game.journal_record(index)
	if record.is_empty():
		txt(x, top + 69, "As pistas descobertas ficam aqui por ordem.", 16, pencil)
		return
	var entry: Dictionary = game.campaign[index]
	txt(x, top + 64, game.INVESTIGATION.get(index, entry.name), 19, ink)
	txt(x, top + 92, record.title, 16, pencil)
	var lines: = wrap_text(record.detail, text_width, 16)
	for i in range(lines.size()):
		txt(x, top + 123 + i * 20, lines[i], 16, ink)
	var filed: bool = index in game.state.docs
	var connections: Array[String] = game.journal_connections(index)
	var y: = top + maxf(200.0, 129.0 + lines.size() * 20.0)
	for note in connections:
		for row in wrap_text(note, text_width, 13):
			if y > panel.end.y - 93.0:
				break
			txt(x, y, row, 13, ink)
			y += 15.0
	txt(x, panel.end.y - 87, "Documento transcrito" if filed else "Pista registada", 13, pencil)
	if game.can_compare_evidence():
		var button: = journal_button(2)
		rounded(button, Color("#31535b"), 5, SIGNAL)
		center(words("%s  Comparar registos") % game.controls.prompt("interact"), button.position.y + 18, 13, PAPER)
	for direction in range(2):
		var button: = journal_button(direction)
		rounded(button, Color("#294650"), 5)
		txt(button.position.x + 14, button.position.y + 19, "‹" if direction == 0 else "›", 19, PAPER)
	center(words("%02d/%02d   ·   %s  Abrir documento") % [index + 1, game.last_journal_page() + 1, game.controls.prompt("inspect")], panel.end.y - 21, 13, pencil)


func home_height() -> float:
	return 440.0 if resume_location.is_empty() else HOME_HEIGHT + (24.0 if not resume_mission.is_empty() else 0.0) + (22.0 if resume_backup else 0.0)

func home_scale() -> float:
	return minf(1.0, minf((size.x - 24.0) / HOME_WIDTH, (size.y - 24.0) / home_height()))

func home_origin() -> Vector2:
	var scale_factor: = home_scale()
	return Vector2(clampf(size.x * 0.055, 12.0, size.x - HOME_WIDTH * scale_factor - 12.0), 
		(size.y - home_height() * scale_factor) * 0.5)

func add_home_section(caption: String) -> void :
	var gap: = Control.new()
	gap.custom_minimum_size.y = 3.0
	menu_box.add_child(gap)
	var label: = Label.new()
	label.text = words(caption).to_upper()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", SIGNAL)
	menu_box.add_child(label)

func add_home_row() -> HBoxContainer:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	menu_box.add_child(row)
	return row

func style_home_button(button: Button, primary: bool, row: HBoxContainer = null) -> void :
	if row != null:
		button.reparent(row, false)
	button.custom_minimum_size = Vector2(151.0 if row != null else 306.0, 38.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 15)
	var normal: = StyleBoxFlat.new()
	normal.bg_color = Color("#dca658") if primary else Color("#1b3035")
	normal.border_color = Color("#7d663f") if primary else Color("#385054")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	normal.content_margin_left = 12.0
	normal.content_margin_right = 8.0
	var hover: = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#f0bd76") if primary else Color("#305057")
	var focus: = StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#9fe4df")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(6)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", focus)
	var ink: = Color("#172327") if primary else PAPER
	for color_key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		button.add_theme_color_override(color_key, ink)

func draw_opening_title(remaining: float) -> void :
	var opacity: = 1.0 if game.reduced_motion else smoothstep(0.0, 0.65, remaining) * smoothstep(0.0, 0.45, 4.0 - remaining)
	var center_at: = Vector2(size.x * 0.5, size.y * 0.32)
	var width: = minf(442.0, size.x - 26.0)
	var panel: = Rect2(center_at - Vector2(width * 0.5, 34), Vector2(width, 89))
	rounded(panel, Color(0.045, 0.09, 0.1, opacity * 0.88), 6, Color(SIGNAL, opacity * 0.38))
	center("AROUCA  ·  2037", center_at.y - 7, 12, Color(GOLD, opacity))
	var title: = "A BRUMA"
	var font_size: = 33
	var title_width: = title_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(title_font, Vector2(center_at.x - title_width * 0.5, center_at.y + 31), title, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(PAPER, opacity))


func draw_home() -> void :
	var extent: = TITLE_ART.get_size()
	var cover: = maxf(size.x / extent.x, size.y / extent.y)
	var breathing_zoom: = 1.018 + 0.006 * sin(menu_time * 0.34)
	var image_size: = extent * cover * breathing_zoom
	var image_at: = (size - image_size) * 0.5
	image_at += Vector2(sin(menu_time * 0.18) * 5.0, cos(menu_time * 0.14) * 2.0)
	draw_texture_rect(TITLE_ART, Rect2(image_at, image_size), false)
	draw_texture_rect(home_fade, Rect2(0, 0, minf(size.x, 620.0), size.y), false)
	var origin: = home_origin()
	draw_set_transform(origin, 0.0, Vector2.ONE * home_scale())
	rounded(Rect2(0, 0, HOME_WIDTH, home_height()), Color("#101d22ef"), 14, Color("#405457"))
	var signal_pulse: = 0.5 + 0.5 * sin(menu_time * 2.2)
	var panel_sweep: = fposmod(menu_time * 76.0, HOME_WIDTH + 70.0) - 35.0
	draw_line(Vector2(panel_sweep, 160), Vector2(panel_sweep - 24.0, home_height() - 12.0), Color(SIGNAL, 0.035), 3.0)
	draw_line(Vector2(24, 160), Vector2(334, 160), Color(SIGNAL, 0.10 + signal_pulse * 0.10), 1.0)
	draw_line(Vector2(26, 34), Vector2(49 + 8.0 * signal_pulse, 34), Color(GOLD, 0.72 + signal_pulse * 0.28), 2.0)
	draw_circle(Vector2(331, 34), 1.8 + signal_pulse * 1.2, Color(SIGNAL, 0.45 + signal_pulse * 0.5))
	txt(58, 38, "PORTUGAL · 2037", 12, GOLD)
	draw_string(title_font, Vector2(24, 97), "A BRUMA", HORIZONTAL_ALIGNMENT_LEFT, -1, 49, PAPER)
	txt(28, 119, "PROJETO ORIGEM", 13, SIGNAL)
	txt(28, 143, "O último sinal veio da serra.", 15, PAPER)
	draw_line(Vector2(26, 154), Vector2(332, 154), Color("#3d5357"))
	var detail: = words(resume_location) if not resume_location.is_empty() else ""
	if not detail.is_empty():
		txt(26, 480, (words("Local") + " · " if not resume_mission.is_empty() else "") + detail, 12, SOFT)
	if not resume_mission.is_empty():
		txt(26, 501, words(resume_mission), 12, SIGNAL)
	if resume_backup:
		txt(26, 522 if not resume_mission.is_empty() else 501, words("Cópia de recuperação disponível"), 12, GOLD)
	draw_set_transform(Vector2.ZERO)
	txt(17, size.y - 10.0, "v" + str(ProjectSettings.get_setting("application/config/version", "")), 11, SOFT)

func draw_menu_fx() -> void :
	if game == null or game.reduced_motion or size.x < 760.0:
		return
	if layout != "menu":
		return
	draw_menu_character()

func draw_menu_character() -> void :
	# A personagem já existe na ilustração da capa. Animamos apenas a fonte de luz
	# da tocha, mantendo a arte limpa e sem sobrepor outro sprite.
	var extent: = TITLE_ART.get_size()
	var cover: = maxf(size.x / extent.x, size.y / extent.y)
	var breathing_zoom: = 1.018 + 0.006 * sin(menu_time * 0.34)
	var image_size: = extent * cover * breathing_zoom
	var image_at: = (size - image_size) * 0.5
	image_at += Vector2(sin(menu_time * 0.18) * 5.0, cos(menu_time * 0.14) * 2.0)
	# Coordenadas da chama na própria ilustração da capa.
	var torch: = image_at + Vector2(1318.0, 604.0) * cover * breathing_zoom
	var flame: = 0.5 + 0.5 * sin(menu_time * 5.2)
	for glow in range(3):
		var radius: = 18.0 + glow * 13.0 + flame * 4.0
		var alpha: = 0.075 - glow * 0.018
		draw_circle(torch, radius, Color(GOLD, alpha))
	draw_circle(torch + Vector2(sin(menu_time * 4.0) * 2.0, -flame * 2.0), 5.0 + flame * 2.0, Color("#ffd78b"))
	draw_arc(torch, 25.0 + flame * 5.0, -PI * 0.65, PI * 0.25, 18, Color(GOLD, 0.24), 1.0, true)

func draw_menu() -> void :
	if layout == "menu":
		draw_home()
		return
	if layout == "result" and game.state.ending != "" and size.x > 800.0:
		draw_finale(game.state.ending)
	draw_rect(Rect2(0, 0, 538, size.y), PANEL)
	draw_rect(Rect2(57, 116, 70, 3), GOLD)
	txt(58, 159, "A BRUMA", 44)
	txt(59, 182, "PROJETO ORIGEM", 13, GOLD)
	txt(59, 201, "v" + str(ProjectSettings.get_setting("application/config/version", "")), 11, SOFT)
	var sub: = "PORTUGAL · 2037"
	var detail: = ""
	match layout:
		"demo":
			sub = "Demonstração PAP"
			detail = "Abre o ensaio rápido ou escolhe uma demonstração de capítulo."
		"rehearsal":
			sub = "Ensaio de apresentação"
			detail = "Escolhe uma cena. O ensaio fica disponível até fechares o jogo e a campanha mantém a sua gravação."
		"pap_result":
			sub = "Demonstração concluída"
			detail = game.pap_result
		"pause":
			sub = "Pausa"
			detail = ("Ensaio PAP · " if game.pap_rehearsal else "") + str(game.region.name)
			if game.paused_for_controller:
				detail = "Comando desligado. Liga-o ou usa o teclado e escolhe Retomar."
			elif game.paused_for_focus:
				detail = "Mudaste de janela. Escolhe Retomar para continuar."
		"confirm":
			sub = "Começar de novo?"
			detail = "A nova demonstração substitui a gravação da demo." if game.demo_to_replace >= 0 else "A nova campanha substitui a gravação atual."
		"bindings":
			sub = "Configurar comando" if game.editing_gamepad else "Configurar teclas"
			var help: = "Escolhe uma ação. Um botão em uso troca de função." if game.editing_gamepad else "Escolhe uma ação. Uma tecla em uso troca de função."
			detail = game.binding_message if game.binding_message != "" else help
		"controls_guide":
			sub = "Como jogar"
			var guide: = [
				"%s   Mover" % game.controls.movement_prompt(), 
				"%s   Interagir     ·     %s   Mapa" % [game.controls.prompt("interact"), game.controls.prompt("map")], 
				"%s   Atacar     ·     %s   Esquivar     ·     %s   Aparar" % [game.controls.prompt("attack"), game.controls.prompt("dodge"), game.controls.prompt("guard")], 
				"%s   Mochila     ·     %s   Lanterna" % [game.controls.prompt("bag"), game.controls.prompt("torch")], 
				"Caminha pela estrada para mudar de zona.", 
				"Usa o mapa para encontrar o caminho até à missão.", 
			]
			var row_height: = minf(31.0, maxf(16.0, (size.y - 322.0) / guide.size()))
			for index in range(guide.size()):
				txt(59, 257.0 + index * row_height, words(guide[index]), 14, PAPER if index < 4 else SIGNAL)
		"pad_test":
			sub = "Testar comando"
			var devices: = Input.get_connected_joypads()
			var device: int = game.controls.pad_device if game.controls.pad_device in devices else devices[0] if not devices.is_empty() else -1
			var name: = Input.get_joy_name(device) if device >= 0 else "Nenhum comando ligado"
			var info: String = game.pad_test_input if not game.pad_test_input.is_empty() else "Prime um botão ou move um analógico."
			var back: String = game.controls.pad_button_label(JOY_BUTTON_B)
			detail = "%s\n%s\nMantém %s premido ou prime Esc para voltar." % [name, info, back]
			var axes: PackedFloat32Array = game.pad_test_axes
			var at: = Vector2(121.0, minf(361.0, size.y - 122.0))
			for index in range(2):
				var center_at: = at + Vector2(105.0 * index, 0.0)
				draw_circle(center_at, 21.0, Color("#243942"), true, -1.0, true)
				draw_arc(center_at, 21.0, 0.0, TAU, 28, SOFT, 1.0, true)
				var stick: = Vector2(axes[index * 2], axes[index * 2 + 1]).limit_length()
				draw_circle(center_at + stick * 16.0, 4.0, SIGNAL, true, -1.0, true)
				txt(center_at.x - 12.0, center_at.y + 38.0, "L3" if index == 0 else "R3", 12, PAPER)
				var pos_y: = at.y - 9.0 + index * 23.0
				var percent: = clampf(axes[4 + index], 0.0, 1.0)
				bar(300, pos_y, 93, percent, GOLD)
				txt(404, pos_y + 6.0, "%d%%" % roundi(percent * 100.0), 12, PAPER)
		"options":
			sub = "Definições"
			detail = "O jogo adapta a interface ao tamanho da janela."
		"result":
			sub = {"redenção": "Um Novo Amanhã", "sobrevivência": "Apenas Nós", "organização": "Ordem Acima de Tudo", "divisão": "O Mundo Que Merecemos", "secreto": "Para Além do Horizonte"}.get(game.state.ending, "O sinal perdeu-se")
			detail = game.EPILOGUES.get(game.state.ending, "Retoma a última gravação.")
	txt(59, 229, sub, 20, GOLD)
	var detail_row: = 254.0
	for line in wrap_text(detail, 420, 15):
		txt(59, detail_row, line, 15, SOFT)
		detail_row += 19.0
	if layout == "result" and not game.state.ending.is_empty():
		detail_row += 9.0
		var aftermath: String = game.ending_aftermath()
		if "final/transmissao" in game.state.loot and LAST_TRANSMISSION.has(game.state.ending):
			aftermath = LAST_TRANSMISSION[game.state.ending][1]
		for line in wrap_text(aftermath, 420, 14):
			txt(59, detail_row, line, 14, SIGNAL)
			detail_row += 17.0
	if game.subtitle_time > 0 and layout == "pause":
		var lines: = wrap_text(str(game.visible_speech_row().get("words", "")), 415, 15)
		for i in range(lines.size()):
			txt(59, size.y - 84 + i * 21, lines[i], 15, SOFT)

func bar(x: float, y: float, width: float, ratio: float, color: Color) -> void :
	draw_rect(Rect2(x, y, width, 5), Color("#253536"))
	draw_rect(Rect2(x, y, width * clampf(ratio, 0, 1), 5), color)

func draw_daylight_status(at: Vector2, minute: int, sky: String, forecast: String) -> void :
	var color: = GOLD if game.phase_name != "Noite" else SIGNAL
	var icon: = at + Vector2(4, -4)
	if game.phase_name == "Noite":
		draw_arc(icon, 4.2, 0.3, PI * 1.72, 12, color, 1.4, true)
		draw_circle(icon + Vector2(2.6, -2.0), 0.9, color)
	elif game.phase_name == "Dia":
		draw_circle(icon, 2.8, color, true, -1.0, true)
		for index in range(8):
			var ray: = Vector2.from_angle(TAU * float(index) / 8.0)
			draw_line(icon + ray * 4.0, icon + ray * 5.3, color, 1.0, true)
	else:
		draw_arc(icon, 3.4, PI, TAU, 10, color, 1.4, true)
		draw_line(icon + Vector2(-5.0, 1.0), icon + Vector2(5.0, 1.0), color, 1.0, true)
	var clock: = "%02d:%02d  ·  %s" % [minute / 60, minute % 60, sky]
	txt(at.x + 14, at.y, clock, 11, color)
	var width: = font.get_string_size(clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	txt(at.x + 22 + width, at.y, "·  " + forecast, 11, SOFT)

func draw_signal_meter() -> void :
	var distance: float = game.player.position.distance_to(game.STATION_REPEATER)
	var strength: = clampf(1.0 - distance / 430.0, 0.0, 1.0)
	draw_rect(Rect2(27, 135, 258, 37), PANEL)
	txt(43, 158, "Sinal do repetidor", 13, PAPER)
	for i in range(5):
		var height: = 4 + i * 4
		draw_rect(Rect2(175 + i * 12, 161 - height, 7, height), SIGNAL if strength >= i * 0.2 else Color("#38515b"))

const LAST_TRANSMISSION: = {
	"redenção": ["Abrir o microfone às famílias", "INÊS — A primeira família já chegou. Deixo o microfone na mesa. Falam quando quiserem."], 
	"sobrevivência": ["Chamar Miguel pelo portátil", "MIGUEL — Ouço-te. Pela primeira vez em três dias, posso responder por mim. Espera aí na curva."], 
	"organização": ["Pedir acesso ao arquivo", "OPERADORA — Pedido recebido. Só posso entregar a tua gravação com autorização da Guarda."], 
	"divisão": ["Procurar outro abrigo na frequência", "VOZ DA SERRA — Temos a folha da chegada. Se tiveres a da partida, talvez consigamos juntar as duas."], 
	"secreto": ["Entregar o comando a uma família", "ECO — Pedido de remoção recebido. A cópia foi apagada. Queres que desligue? Dois toques. Silêncio."]
}

func draw_finale(ending: String) -> void :
	var card: = Rect2(565, 84, size.x - 593, size.y - 168)
	var skies: = {"redenção": "#557778", "sobrevivência": "#735e56", "organização": "#585b69", "divisão": "#343746", "secreto": "#304d69"}
	var sky: = Color(skies.get(ending, "#304d69"))
	draw_rect(card, sky)
	var horizon: = card.position.y + card.size.y * 0.56
	var ridge: = Color("#233744").lerp(sky, 0.15)
	draw_rect(Rect2(card.position.x, horizon, card.size.x, card.end.y - horizon), ridge)
	for i in range(10):
		var x: = card.position.x + card.size.x * i / 10.0
		var height: = 12.0 + posmod(i * 19, 53)
		draw_rect(Rect2(x, horizon - height, card.size.x / 10.0 + 1, height), ridge)
	var middle: = card.get_center()
	var glow: = Color("#dfbe84") if ending in ["redenção", "sobrevivência"] else Color("#82bbc7")
	draw_circle(Vector2(middle.x + card.size.x * 0.24, horizon - 78), 23, glow)
	if ending in ["redenção", "secreto"]:
		draw_line(Vector2(middle.x, horizon - 72), Vector2(middle.x, horizon + 16), PAPER, 3)
		for i in range(3 if ending == "secreto" else 2):
			draw_arc(Vector2(middle.x, horizon - 72), 18 + i * 13, - PI * 0.85, - PI * 0.15, 20, glow, 2.0, true)
	elif ending == "sobrevivência":
		for dx in [-17, 15]:
			var at: = Vector2(middle.x + dx, horizon + 10)
			draw_circle(at, 6, PAPER)
			draw_line(at + Vector2(0, 6), at + Vector2(0, 26), PAPER, 8, true)
	else:
		for i in range(7):
			var x: = middle.x + (i - 3) * 19
			draw_line(Vector2(x, horizon - 11), Vector2(x, horizon + 31), glow, 3)
		if ending == "divisão":
			draw_line(middle + Vector2(-40, -42), middle + Vector2(45, 37), sky.darkened(0.35), 8)
