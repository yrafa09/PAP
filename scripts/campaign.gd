extends Node2D

const Actor = preload("res://scripts/campaign_actor.gd")
const Terrain = preload("res://scripts/campaign_terrain.gd")
const Overlay = preload("res://scripts/campaign_hud.gd")
const Weather = preload("res://scripts/atmosphere.gd")
const Sound = preload("res://scripts/soundscape.gd")
const Voice = preload("res://scripts/dialogue_voice.gd")
const RadioDialogue = preload("res://scripts/radio_dialogue.gd")
const RadioPanel = preload("res://scripts/radio_panel.gd")
const Bindings = preload("res://scripts/bindings.gd")
const ItemArt = preload("res://scripts/item_art.gd")
const AttackFX = preload("res://scripts/attack_fx.gd")
const HitFX = preload("res://scripts/hit_fx.gd")
const Tuning = preload("res://scripts/physics_tuning.gd")
const Prop = preload("res://scripts/physics_prop.gd")
const COVER_MASK: = 1 | 4
const DISPATCH_BOARD: = Vector2(963, 275)
const PHARMACY_GUIDE: = Vector2(1230, 298)
const PHARMACY_CRATES: = ["EF-04 · 18h40", "EF-17 · 18h40", "EF-17 · 18h10"]
const STATION_REPEATER: = Terrain.TUNNEL_REPEAT_BOX
const MALL_ENTRY := Vector2(1050, 626)
const MALL_CASE_AT := Vector2(1105, 780)
const GARAGE_CAR_AT := Vector2(1260, 706)
const OPERATING_ROOM := Vector2(1008, 166)
const XRAY_ROOM := Vector2(1363, 184)
const WARD_RECORDS := Vector2(1096, 188)
const GARAGE_COMPARE: = Vector2(1300, 717)
const TRIAGE_BOARD: = Vector2(1138, 290)
const INSPECTION_SIDES: = ["xray", "photo", "phone"]
const HOSPITAL_XRAY: = {"kind": "xray", "title": "Exame de raio X", "header": "Radiologia · Processo 17", 
	"detail": "Tiago Sousa · Processo 17. A nota de radiologia autoriza o regresso à enfermaria. A ordem do transporte usou o mesmo processo, sem alta.", 
	"stamp": "PROCESSO 17"}
const ACHIEVEMENTS: = {
	"signal": ["Do outro lado", "Ouve a gravação de Miguel no recetor."], 
	"copper": ["A chave do apartamento", "Recupera a chave deixada pelo Manel."], 
	"power": ["Voltou a luz", "Liga o gerador do hospital."], 
	"hospital": ["De piso em piso", "Inspeciona três salas nos pisos superiores."], 
	"evidence": ["Sem deixar rasto", "Transcreve cinco documentos."], 
	"ending": ["O último sinal", "Conclui a campanha."], 
	"antenna": ["Última mensagem", "Lê a mensagem de Miguel em Arouca."], 
	"photo": ["Lembranças de casa", "Guarda a fotografia dos irmãos."], 
	"garden": ["Plantações trocadas", "Visita os canteiros antes de partir."], 
	"post": ["De volta ao posto", "Devolve as três chaves ao correio."], 
	"crates": ["Carbono e carimbos", "Compara as três caixas da farmácia."], 
	"compare": ["As horas não batem", "Cruza a expedição com o livro de admissões."], 
	"xray": ["Processo 17", "Inspeciona o exame de raio X do Tiago."], 
	"repeater": ["Eco na serra", "Encontra o repetidor da Estação 17."], 
	"relays": ["Circuito fechado", "Resolve um quadro de relés."], 
	"shelters": ["De fogueira em fogueira", "Ouve histórias em três abrigos."], 
	"reunion": ["Finalmente", "Fala com Miguel na central de comunicações."], 
	"porto": ["O rio vai para lá", "Encontra Tomé no cais do Douro."], 
	"first_enemy": ["Caminho desimpedido", "Derrota um adversário."], 
	"five_enemies": ["Mantenho-me de pé", "Derrota cinco adversários."], 
	"upgrade": ["De volta à bancada", "Melhora o equipamento uma vez."], 
	"fully_upgraded": ["Afinação completa", "Melhora o equipamento três vezes."], 
	"choices": ["Palavra dada", "Toma decisões em três regiões diferentes."], 
	"archive": ["Arquivo de campo", "Transcreve dez documentos."], 
	"mapmaker": ["Cartógrafo da Bruma", "Descobre todos os pontos de interesse de uma zona."], 
	"echoes": ["Vozes na neblina", "Regista seis ecos da Bruma."], 
	"journey": ["De Arouca ao Douro", "Chega à última região da campanha."], 
	"ending_redenção": ["Um Novo Amanhã", "Partilha a investigação com as comunidades."], 
	"ending_organização": ["Ordem Acima de Tudo", "Chega ao desfecho controlado pela Guarda."], 
	"ending_sobrevivência": ["Apenas Nós", "Deixa o Porto com Miguel."], 
	"ending_divisão": ["O Mundo Que Merecemos", "Vê o que acontece quando a rede se divide."], 
	"ending_secreto": ["Para Além do Horizonte", "Encontra o desfecho secreto."], 
	"keys_found": ["Chaveiro de Arouca", "Encontra as três chaves do posto."], 
	"dispatch": ["Guia de transporte", "Lê o quadro de expedição da farmácia."], 
	"fuel": ["Reserva de emergência", "Enche o bidão no posto de combustível."], 
	"operation": ["Último turno", "Lê a folha de serviço no bloco operatório."], 
	"ward": ["Uma cama junto à janela", "Consulta o registo de internamento."], 
	"platform": ["Três notas a leste", "Escuta o sinal na plataforma da Estação 17."]
}
const HOSPITAL_FIXTURES: = [
	[Vector2(976, 154), Vector2(1291, 150), Vector2(1038, 320), Vector2(1360, 298)], 
	[Vector2(971, 151), Vector2(1321, 165), Vector2(996, 296), Vector2(1228, 298)], 
	[Vector2(953, 155), Vector2(1322, 156), Vector2(999, 312), Vector2(1214, 313)]
]
const SOUTO_WITNESS: = Vector2(1240, 407)
const SOUTO_FILE: = Vector2(1196, 285)
const STATION_PANEL: = Vector2(1088, 663)
const METRO_SIGNAL: = Vector2(895, 529)
const RUI_ID: = "O_Carteiro_Mensageiro_Local"
const RUI_POST: = Terrain.POST
const OPENING_VOICE_ROWS: = [
	["Miguel", "Roda devagar. A mãe queria a previsão para estender a roupa. Eu ficava a ouvir até dizerem Arouca."], 
	["Diogo", "A mim ficou-me a música. E a tua maneira de dares dois toques na mesa cada vez que saías."], 
	["Miguel", "Dois toques e volto já. ... Ouviste? Dois curtos, uma pausa e outro. O rádio está desligado."]
]

const OPENING: = "DIOGO — O meu irmão Miguel prometeu passar depois do turno. Pus a chávena dele na mesa. Há uma mensagem no telemóvel."
const QUAY_RADIO: = Vector2(1190, 704)
const MEMORY_AT: = Vector2(320, 305)
const ARCHIVE_MEMORY_AT: = Vector2(1072, 309)
const MEMORY_SOURCES: = [
	["Fotografia", "Vidro seco. Às 17h, Miguel dá dois toques na mesa."], 
	["Gravação de ECO", "Há chuva e música. A voz diz: «Dois toques e volto já.»"], 
	["Caderno de Miguel", "17h · Previsão do tempo. Música e chuva ficaram numa gravação de outra tarde."]
]
const HOSPITAL_RECEIPT: = Vector2(1300, 347)
const EPILOGUES: = {
	"redenção": "Miguel testemunha em público. ECO pede autorização para guardar cada relato. As famílias podem retirar os seus registos.", 
	"sobrevivência": "Miguel sai com Diogo. ECO fica em silêncio. Os testemunhos continuam fechados no arquivo.", 
	"organização": "A Guarda toma a antena. Miguel fica para depor. A VÉRTICE volta a decidir quem pode aceder às memórias.", 
	"divisão": "Miguel procura as famílias por terra. ECO perde a ligação à rede. Cada abrigo guarda só as provas que recebeu.", 
	"secreto": "Miguel entrega as chaves do arquivo. ECO aceita apagar as cópias recusadas. As famílias elegem quem pode guardar os relatos."
}
const FIELD_NOTES: = {
	3: "JOSÉ — O comandante fechou a estrada. Foi o mesmo homem que me levou a filha à enfermaria. As duas coisas são verdade.", 
	4: "TOMÉ — A Beatriz desenhou uma baleia na parede. Se seguir para o Douro, vou procurar a mesma marca junto à água.", 
	5: "FÁTIMA — O Manel ainda afina o gravador do rapaz todas as noites.", 
	8: "VASCO — A lista tem três linhas riscadas. São as aldeias que nunca chegaram ao posto.", 
	9: "LEONOR — O caderno foi encadernado duas vezes. A segunda capa conserva os sulcos das páginas que o Duarte mandou tirar.", 
	11: "VIGIA — Ofereceram-me um lugar na carrinha. A minha mãe vive do outro lado do cordão. Um lugar só não me serve.", 
	13: "CATARINA — Se guardaste o nome do meu irmão, lê-o em voz alta quando a antena abrir."
}
const BRUMA_ECHOES: = {
	1: ["Uma campainha toca atrás da farmácia. Quando chegas à porta, já não há ninguém.", "A voz de Miguel sai do nevoeiro: «Não sigas a luz. Segue os nomes.»"],
	2: ["O hospital respira por uma conduta partida. Por baixo do ruído, alguém conta até seis.", "Uma luz acende-se num piso vazio e apaga-se antes de conseguires ver a janela."],
	3: ["Há pegadas que começam no posto e acabam no meio da estrada, sem marcas de regresso.", "O livro de ronda vira uma página sozinho. A tinta ainda está húmida."],
	4: ["A fogueira estala uma vez, como se alguém tivesse acabado de pousar um ramo.", "O cheiro a fumo vem do lado errado do vento."],
	5: ["Uma ferramenta cai dentro da oficina. Quando olhas, todas continuam penduradas.", "O portão de serviço vibra três vezes, no mesmo ritmo do rádio de Miguel."],
	6: ["O cabo laranja pulsa debaixo da lama. O sinal parece responder aos teus passos.", "A plataforma anuncia um comboio que foi cancelado há anos."],
	7: ["A água leva uma voz pela margem. Só consegues distinguir o teu nome.", "Alguém deixou uma vela acesa dentro do abrigo fechado."],
	8: ["A linha do trilho muda de direção quando a neblina passa por cima dela.", "Há uma mochila pequena junto à vedação. Quando te aproximas, só fica a marca na lama."],
	9: ["O laboratório regista uma entrada no minuto em que chegaste, mas a porta continua selada.", "O vidro devolve o teu reflexo com um atraso impossível."],
	10: ["A Experiência 07 repete uma frase que ainda não disseste.", "Um monitor apagado mostra durante um segundo a fotografia de Arouca."],
	11: ["O arquivo cheira a papel molhado, embora não exista uma janela aberta.", "Uma gaveta fecha-se no fundo da sala. O número gravado é o do teu processo."],
	12: ["As luzes da sede acendem-se numa ordem que parece uma mensagem.", "O terminal pede uma palavra-passe e sugere o nome de Miguel."],
	13: ["A antena apanha dois toques vindos de baixo da central.", "A voz de ECO chama-te por um nome que não está em nenhum registo."],
	14: ["A água do cais devolve uma luz que não existe no céu.", "A baleia desenhada na pedra parece apontar para o rio quando a maré sobe."]
}
const AMBIENT_EVENTS: = {
	1: ["Uma persiana bate atrás da farmácia. O vento parou há segundos.", "O semáforo muda para verde numa rua sem carros."],
	2: ["Uma montra das galerias acende-se por um instante e volta a apagar.", "O altifalante do shopping tenta anunciar uma loja que já não existe."],
	3: ["O portão do posto range sozinho. Henrique olha para o lado errado.", "Uma carrinha passa ao longe, mas a estrada continua vazia."],
	4: ["Tomé deixou uma caneca junto à fogueira. Ainda está quente.", "O vento leva cinza até à estrada e apaga uma pegada."],
	6: ["A plataforma anuncia uma chegada. O eco demora demasiado a desaparecer."],
	14: ["Uma luz move-se no rio e desaparece atrás do cais.", "A água bate três vezes na pedra, no ritmo de Miguel."]
}
const DIOGO_WALK: = [
	Vector2(436, 505), Vector2(445, 392), Vector2(600, 392), Vector2(600, 337), 
	Vector2(577, 336)
]
const INVESTIGATION: = {
	0: "Onde está o Miguel?", 
	1: "Quem autorizou a viagem da carrinha?", 
	2: "Porque alteraram as horas da transferência?", 
	6: "Por onde passaram os passageiros do metro?"
}
@export var physics_tuning: Tuning = Tuning.new()
const START: = Vector2(140, 494)
const TOME_ID: = "O_Homem_da_Mascara"
const DISK: = "user://bruma-campaign.dat"
const PRESENTATION: = "user://colossal-presentation.cfg"
const DEMO_DISK: = "user://bruma-demo.dat"
const MIGUEL_NOTE: = Vector2(1220, 318)
var lift_phase: = 0
var lift_timer: = 0.0
var lift_open: = 0.0
const OPENING_MESSAGE: = "Diogo, se eu não voltar amanhã, procura o meu caderno. Não confies em ninguém da VÉRTICE."
const INITIAL: = {"region": 0, "stage": 0, "day": 1, "minute": 965.0, "hp": 100, "honour": 50, 
	"bandages": 2, "parts": 0, "upgrade": 0, "weapon": 0, "docs": [], "loot": [], "dead": [], 
	"decisions": {}, "relations": {}, "reputation": {}, "bruma_echoes": [], "x": 140.0, "y": 494.0, "ending": ""}
var campaign: Array
const TRAVEL_FINDS: = [
	["Horário dobrado", "Na paragem, alguém riscou o último autocarro. Miguel escreveu no verso: «Se cortarem a estrada, pergunta pelo carro azul da farmácia.»", Vector2(543, 525)], 
	["Talão de estacionamento", "O carro azul saiu às 18h42. A anotação da farmacêutica diz que a cancela do hospital já estava aberta.", Vector2(745, 560)], 
	["Senha de visitante", "Número 43, sem hora de saída. No verso: «O guarda de Souto ficou com a lista em papel. Aqui apaga-se tudo quando falta a luz.»", Vector2(1100, 380)], 
	["Folha de ronda", "A guarda contou onze pessoas no último transporte. À margem, alguém acrescentou a lápis: «Doze. A miúda vinha ao colo.»", Vector2(730, 490)], 
	["Etiqueta de uma manta", "A manta pequena foi entregue sem nome. Uma das voluntárias desenhou uma estrela no canto para a criança reconhecer a sua cama.", Vector2(552, 724)], 
	["Molde de cartão", "Tomé cortou uma estrela para remendar a mochila da filha. Ao lado da medida escreveu só: «Ela já cresceu mais dois dedos.»", Vector2(706, 575)], 
	["Bilhete perfurado", "A cancela ficou aberta para um só comboio. O revisor guardou os bilhetes das crianças para poder contar quem chegava ao outro lado.", Vector2(977, 503)], 
	["Caderno de escuta", "Três vozes deram o mesmo nome no rádio. A operadora distinguiu-as pelo relógio de cozinha que se ouvia atrás de uma delas.", Vector2(610, 548)], 
	["Cartão de passagem", "A fotografia soltou-se à chuva. O guarda deixou passar a dona depois de ela descrever a cicatriz que a imagem escondia.", Vector2(1418, 561)], 
	["Envelope de amostras", "A etiqueta diz «devolver à família». Por baixo da cola ainda se lê a instrução anterior: «destruir depois de copiar».", Vector2(930, 545)], 
	["Ficha de cabeceira", "Uma enfermeira trocou a pergunta «qual é o seu número?» por «como quer que lhe chamemos?». Quatro pessoas responderam pela primeira vez.", Vector2(1420, 490)], 
	["Pedido de retificação", "Uma mãe pediu que lhe devolvessem o som da voz do filho. O arquivo só lhe conseguiu imprimir as palavras.", Vector2(690, 556)], 
	["Minuta sem assinatura", "Duarte deixou por assinar a autorização para apagar os originais. A caneta marcou o papel no sítio do nome.", Vector2(985, 540)], 
	["Prova de emissão", "A locutora sublinhou a palavra «escolher». Na margem pediu quatro segundos de silêncio antes de a dizer.", Vector2(1256, 540)], 
	["Postal por enviar", "«Hoje o rio voltou a ter barcos.» O remetente deixou a data em branco. Queria ter a certeza antes de mandar a notícia.", Vector2(630, 623)]
]
var state: Dictionary = INITIAL.duplicate(true)
var region: Dictionary
var player: Actor
const Dog = preload("res://scripts/dog_companion.gd")
const DOG_COMMANDS: = ["Carinho", "Dar comida", "Saltar", "Seguir alguém", "Voltar para mim", "Escolher nome"]
const MALL_NOTES: = [
	[1, 0, Vector2(967, 674), "Bordado de emergência", "Na bainha de um casaco, alguém bordou três números de telefone. O quarto é o do posto da Guarda, repetido duas vezes."], 
	[1, 1, Vector2(1241, 678), "Lista junto à montra", "Pediam calçado seco para doze pessoas que seguiam para Souto. No fim, acrescentaram a lápis: «Tamanho 29, se houver.»"], 
	[1, 2, Vector2(959, 816), "Encomenda de mantas", "As mantas foram para a zona de triagem. A dona guardou uma com uma estrela no canto, caso a menina voltasse."], 
	[2, 0, Vector2(962, 685), "Recibo sem total", "O último pedido foram seis cafés e um copo de leite. No lugar do preço escreveram: «À ordem da próxima pessoa.»"], 
	[2, 1, Vector2(1237, 686), "Cartão do forno", "Enquanto houve luz, deixaram pão no balcão para as famílias do hospital. Alguém traçou uma seta para as escadas de serviço."], 
	[1, 3, Vector2(1218, 824), "Chave escondida", "Atrás do televisor, alguém deixou uma chave de fendas e escreveu: «Não abras a porta. Repara a luz primeiro.» O recado tem a data de amanhã."], 
]
var dog: Dog
var actors: Array[Actor] = []
var points: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
const DEFENCE_SEQUENCE: = ["guard", "dodge", "guard", "dodge"]
var defence_step: = -1
var defence_next: = 0.0
var defence_dodged: = false
var nearest: Dictionary = {}
var camera: Camera2D
var lookahead: = Vector2.ZERO
var noise_at: = Vector2.ZERO
var noise_until: = 0.0
var discovery_refresh_key: = Vector2i(-1, -1)
var discovery_locations: Dictionary = {}
var station_cue_at: = 0.0
var discovery_check_at: = 0.0
var arrival_line: = ""
var arrival_line_at: = 0.0
var dialogue_focus: = Vector2.ZERO
var focus_time: = 0.0
var shake: = 0.0
var shake_level: = 2
const LANGUAGE_CODES: = ["pt", "en", "es"]
const LANGUAGE_NAMES: = ["Português", "English", "Español"]
var voice_language: = 0
var subtitle_language: = 0
var text_catalog: Dictionary = {}
var dialogue_catalog: Dictionary = {}
var subtitle_scale: = 1
var ambience_level: = 2
var effects_level: = 2
var voice_level: = 2
var attack_requested: = false
var attack_preparation: = 0.0
var attack_heading: = Vector2.DOWN
var lamp: PointLight2D
var mall_lights: Array[PointLight2D] = []
var hospital_lights: Array[PointLight2D] = []
var phone_next_ring: = 0.0
var hospital_started_at: = -100.0
var radio_panel: RadioPanel
var radio_channel: = ""
var radio_pending: = 0
var radio_history: Dictionary = {}
var achievements_open: = false
var menu_achievements: Array = []
var menu_achievement_progress: Dictionary = {}
var achievement_profile_path: = "user://bruma-achievements.dat"
var achievement_page: = 0
var achievement_filter: = 0
var achievement_queue: Array[String] = []
var achievement_notice: = ""
var achievement_until: = 0.0
var achievement_notice_short: = false
var hide_hud: = false
var reduced_motion: = false
var hazard_contrast: = false
var sprint_toggle: = false
var sprint_latched: = false
var home_light: PointLight2D
var street_lights: Array[PointLight2D] = []
var camp_light: PointLight2D
var entry_light: PointLight2D
var reserve_light: PointLight2D
var lights: Node2D
var light_texture: GradientTexture2D
var world_lights: Array[PointLight2D] = []
var markers: Node2D
var effects: Node2D
var weather: Control
var hud: Control
var cabin_origin: = Vector2.INF
var sound: Node
var voice: Voice
var elapsed: = 0.0
var stamina: = 100.0
var bruma_exposure: = 0.0
var bruma_echo_region: = -1
var bruma_echo_index: = 0
var bruma_echo_cooldown: = 0.0
var ambient_event_region: = -1
var ambient_event_index: = 0
var ambient_event_cooldown: = 20.0
var sprint_exhausted: = false
var dodge_left: = 0.0
var dodge_heading: = Vector2.ZERO
var queued_defence: = ""
var queued_defence_until: = 0.0
var guard_left: = 0.0
var guard_cooldown: = 0.0
var guard_heading: = Vector2.DOWN
var swing: = 0.0
var hurt: = 0.0
var combat_result: = ""
var combat_result_until: = 0.0
var slow: = 0.0
var opening_miguel: Actor
var ines_deferred: = ""
var subtitle: = ""
var speech_rows: Array[Dictionary] = []
var speech_cues: Array[float] = []
var subtitle_duration: = 0.0
var spoken_duration: = 0.0
var speaker_regex: = RegEx.new()
var controls: = Bindings.new()
var editing_controls: = false
var editing_gamepad: = false
var testing_gamepad: = false
var pad_test_input: = ""
var pad_test_back_at: = 0
var pad_test_axes: = PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
var paused_for_controller: = false
var paused_for_focus: = false
var saved_notice_until: = 0.0
var save_error_until: = 0.0
var guidance_until: = 0.0
var guidance_goal: = Vector2.INF
var guidance_step: = Vector2.ZERO
var guidance_path: = PackedVector2Array()
var guidance_floor: = -1
var rebinding: = ""
var binding_message: = ""
var collection_page: = 0
var collection: Array[Dictionary] = []
var pickup: Dictionary = {}
var inspected_item: Dictionary = {}
var inspect_zoom: = 1.0
var inspection_started: = 0.0
const FUEL_FILL_SECONDS: = 2.4
var fuel_steps: = 0
var fuel_visual: = 0.0
var fuel_animation: Tween
var fuel_hold_inputs: = {}
var pickup_time: = 0.0
var opening_title_time: = 0.0
const MINUTES_PER_DAY: = 1440.0
const CLOCK_RATE: = 2.4
const DAWN_START: = 330.0
const DAY_START: = 435.0
const DUSK_START: = 1080.0
const NIGHT_START: = 1200.0
var daylight: = 1.0
var phase_name: = "Dia"
var weather_name: = "Céu limpo"
var reunion_followup: = ""
var diogo_waypoint: = -1
var diogo_departure: = 0.0
var subtitle_time: = 0.0
var pending_rumour: = ""
var caption: = ""
var caption_time: = 0.0
var fade: = 0.0
var leaving: = false
var travel_direction: = 1
var deciding: = false
var bag: = false
var map_open: = false
var journal: = false
var journal_page: = 0
var torch: = false
var menu: = true
var paused: = false
var controls_guide: = false
var story_mode: = false
var contextual_hints: = true
var guided_exploration: = false
var hint_goal: = Vector2.INF
var hint_best_distance: = INF
var hint_idle: = 0.0
var hint_text: = ""
var confirm: = false
var options: = false
var graphical: = 1
var floor_reflections: = true
var demo_menu: = false
var rehearsal_menu: = false
var pap_rehearsal: = false
var rehearsal_scene: = ""
var rehearsal_checkpoint: Dictionary = {}
var demo_to_replace: = -1
var demo_active: = false
var pap_showcase: = false
var pap_result: = ""
var demo_save_path: = DEMO_DISK
var puzzle: = 0
var save_timer: = 0.0
var limit_fps: = true
var save_path: = DISK
var testing: = false

func _ready() -> void :
	Input.joy_connection_changed.connect(on_joy_connection_changed)
	get_window().title = "A Bruma — Projeto Origem"
	dialogue_catalog = JSON.parse_string(FileAccess.get_file_as_string("res://assets/dialogue_languages.json"))
	var translated_text: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/text_languages.json"))
	if translated_text is Dictionary:
		text_catalog = translated_text
	$Terrain.localize = localized_words
	speaker_regex.compile("((?:[A-ZÀ-Ý][A-ZÀ-Ý0-9 ,.]*?|07)) — (.+?)(?=\\s+(?:[A-ZÀ-Ý][A-ZÀ-Ý0-9 ,.]*?|07) — |$)")
	testing = "--colossal-test" in OS.get_cmdline_user_args()
	campaign = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign.json"))
	var adapted: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/eden.json"))
	var bruma: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/bruma_campaign.json"))
	for index in campaign.size():
		campaign[index].merge(adapted[index], true)
		campaign[index].merge(bruma[index], true)
		campaign[index].chapter_number = int(campaign[index].chapter_number)
		campaign[index].chapter = "%d · %s" % [campaign[index].chapter_number, campaign[index].chapter_title]
		for actor in campaign[index].cast:
			actor.name = {"O_Tecnico": "Manel", RUI_ID: "Joaquim, o carteiro", "O_Guarda_Municipal_Policia": "Catarina", "O_Guardiao": "Henrique Moura · O Guardião"}.get(actor.id, actor.name)
			if int(index) == 0 and actor.role not in ["Civilian", "Trader"]:
				actor.role = "Civilian"
				actor.name = "Vizinho do bairro"
			elif int(index) == 10 and actor.id == "A_Experiencia_07":
				actor.role = "Civilian"
				actor.name = "Experiência 07"
	for slot in [[1, "Inês Carvalho"], [2, "Inês Carvalho"], [3, "Henrique Moura"], [4, "Tomé Ferreira"], [5, "Lopes Sousa"], [9, "Leonor Matos"], [10, "Experiência 07"], [12, "Duarte Seabra"]]:
		for actor in campaign[slot[0]].cast:
			if actor.role in ["Civilian", "Trader"]:
				actor.name = slot[1]
	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.zoom = Vector2(1.18, 1.18)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = physics_tuning.camera_smoothing
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1900
	camera.limit_bottom = 950
	add_child(camera)
	camera.make_current()
	lights = Node2D.new()
	markers = Node2D.new()
	effects = Node2D.new()
	effects.z_index = -1
	add_child(lights)
	add_child(markers)
	add_child(effects)
	weather = Weather.new()
	$HUD.add_child(weather)
	hud = Overlay.new()
	hud.game = self
	$HUD.add_child(hud)
	radio_panel = RadioPanel.new()
	radio_panel.localize = localized_words
	$HUD.add_child(radio_panel)
	radio_panel.transmitted.connect(transmit_radio)
	radio_panel.closed.connect(close_radio_channel)
	sound = Sound.new()
	add_child(sound)
	voice = Voice.new()
	add_child(voice)
	load_presentation()
	load_region()

func load_presentation() -> void :
	var config: = ConfigFile.new()
	set_frame_limit(limit_fps)
	if testing or config.load(PRESENTATION) != OK:
		return
	voice_language = clampi(int(config.get_value("audio", "language", 0)), 0, 2)
	voice.enabled = bool(config.get_value("audio", "voices_enabled", true))
	subtitle_language = clampi(int(config.get_value("visual", "language", 0)), 0, 2)
	shake_level = clampi(int(config.get_value("visual", "shake", 2)), 0, 2)
	subtitle_scale = clampi(int(config.get_value("visual", "subtitles", 1)), 0, 2)
	floor_reflections = bool(config.get_value("visual", "floor_reflections", true))
	achievement_notice_short = bool(config.get_value("visual", "achievement_notice_short", false))
	hide_hud = bool(config.get_value("visual", "hide_hud", false))
	reduced_motion = bool(config.get_value("visual", "reduced_motion", false))
	hazard_contrast = bool(config.get_value("visual", "hazard_contrast", false))
	graphical = clampi(int(config.get_value("visual", "effects", graphical)), 0, 1)
	set_frame_limit(bool(config.get_value("visual", "limit_fps", limit_fps)))
	story_mode = bool(config.get_value("gameplay", "story_mode", false))
	contextual_hints = bool(config.get_value("gameplay", "contextual_hints", true))
	guided_exploration = bool(config.get_value("gameplay", "guided_exploration", false))
	sprint_toggle = bool(config.get_value("controls", "sprint_toggle", false))
	ambience_level = clampi(int(config.get_value("audio", "ambience", 2)), 0, 2)
	effects_level = clampi(int(config.get_value("audio", "effects", 2)), 0, 2)
	voice_level = clampi(int(config.get_value("audio", "voice", 2)), 0, 2)
	apply_mix()

func save_presentation() -> void :
	if testing:
		return
	var config: = ConfigFile.new()
	config.set_value("visual", "language", subtitle_language)
	config.set_value("audio", "language", voice_language)
	config.set_value("audio", "voices_enabled", voice.enabled)
	config.set_value("visual", "shake", shake_level)
	config.set_value("visual", "subtitles", subtitle_scale)
	config.set_value("visual", "floor_reflections", floor_reflections)
	config.set_value("visual", "achievement_notice_short", achievement_notice_short)
	config.set_value("visual", "hide_hud", hide_hud)
	config.set_value("visual", "reduced_motion", reduced_motion)
	config.set_value("visual", "hazard_contrast", hazard_contrast)
	config.set_value("visual", "effects", graphical)
	config.set_value("visual", "limit_fps", limit_fps)
	config.set_value("gameplay", "story_mode", story_mode)
	config.set_value("gameplay", "contextual_hints", contextual_hints)
	config.set_value("gameplay", "guided_exploration", guided_exploration)
	config.set_value("controls", "sprint_toggle", sprint_toggle)
	config.set_value("audio", "ambience", ambience_level)
	config.set_value("audio", "effects", effects_level)
	config.set_value("audio", "voice", voice_level)
	config.save(PRESENTATION)

func apply_mix() -> void :
	const LEVELS: = [-80.0, -9.0, 0.0]
	sound.ambience_trim = LEVELS[ambience_level]
	sound.effects_trim = LEVELS[effects_level]
	sound.set_rain(weather.storm, $Terrain.sheltered_at(player.position) if is_instance_valid(player) else false)
	voice.base_gain = -1.5 + LEVELS[voice_level]
	voice.player.volume_db = voice.base_gain

func set_frame_limit(enabled: bool) -> void :
	limit_fps = enabled
	Engine.max_fps = 60 if enabled else 0

func load_region() -> void :
	hint_goal = Vector2.INF
	hint_text = ""
	if is_instance_valid(dog):
		remove_child(dog)
		dog.queue_free()
	dog = null
	if not menu and not state.has("dog_car") and state.region <= 2 and not state.get("dog_adopted", false):
		var vehicles: Array[String] = ["hospital_ambulance"]
		for bay in range($Terrain.mall_fixtures(0).size()):
			vehicles.append("mall_car" if bay == 3 else "mall_car_%d" % bay)
		if state.region == 0:
			for i in range(Terrain.PARKED_CARS.size()):
				vehicles.append("parked_boot" if i == 1 else "street_car_%d" % i)
		state.dog_car = vehicles.pick_random()
	for group in [$Actors, lights, markers, effects]:
		for child in group.get_children():
			group.remove_child(child)
			child.queue_free()
	actors.clear()
	mall_lights.clear()
	hospital_lights.clear()
	world_lights.clear()
	street_lights.clear()
	camp_light = null
	hospital_started_at = -100.0
	close_radio_channel()
	points.clear()
	arrival_line = ""
	guard_left = 0.0
	guard_cooldown = 0.0
	hazards.clear()
	defence_step = -1
	nearest.clear()
	puzzle = 0
	deciding = false
	reunion_followup = ""
	diogo_waypoint = -1
	pickup_time = 0.0
	opening_title_time = 0.0
	inspected_item.clear()
	pending_rumour = ""
	ines_deferred = ""
	hurt = 0
	combat_result_until = 0.0
	slow = 0
	lookahead = Vector2.ZERO
	noise_until = 0.0
	discovery_refresh_key = Vector2i(-1, -1)
	focus_time = 0.0
	shake = 0.0
	camera.offset = Vector2.ZERO
	attack_requested = false
	attack_preparation = 0.0
	sprint_exhausted = false
	dodge_left = 0.0
	queued_defence = ""
	region = campaign[state.region]
	sound.set_region(state.region)
	$Terrain.set_region(state.region, hospital_floor(), apartment_floor(), mall_floor())
	$Terrain.backtrack_available = state.region > 0 and ( not demo_active or pap_rehearsal) and not pap_showcase
	$Terrain.revisit_stop_visible = exploring_previous_regions()
	$Terrain.transport_outcome = int(state.decisions.get("3", 0))
	$Terrain.show_forward_gate(can_advance_on_foot())
	guidance_goal = Vector2.INF
	$Terrain.hospital_power = hospital_powered()
	$Terrain.station_service_open = "5/service_repaired" in state.loot
	$Terrain.quay_letter_light = "14/camp_letter_delivered" in state.loot
	$Terrain.refuge_dressing = "2/donated" in state.loot
	$Terrain.fuel_taken = "2/fuel" in state.loot or "2/primed" in state.loot or hospital_powered()
	$Terrain.evidence_copy_delivered = int(state.decisions.get("1", 0)) == 1
	$Terrain.hospital_radio_decision = int(state.decisions.get("2", 0))
	$Terrain.trail_marked = int(state.decisions.get("6", 0)) == 1
	$Terrain.evacuation_supplied = int(state.decisions.get("4", 0)) == 1
	$Terrain.queue_redraw()
	var bounds: Rect2 = $Terrain.playable_bounds()
	camera.limit_bottom = int(bounds.end.y + 45)
	var arrival: Vector2 = $Terrain.restore_district_position(Vector2(state.x, state.y).clamp(bounds.position, bounds.end))
	arrival = $Terrain.restore_pond_position(arrival)
	if mall_floor() >= 0 or (state.region == 2 and hospital_floor() == 0 and Terrain.MALL_ROOM.has_point(arrival)):
		arrival = $Terrain.restore_mall_position(arrival)
	player = spawn({"id": "O_sobrevivente", "name": "Diogo Valadas", "role": "Civilian", "hp": 100}, arrival)
	player.hp = state.hp
	$Terrain.follow_player(player.position, true)
	player.z_index = $Terrain.player_draw_order(player.position)
	if state.region < 13:
		add_crate(Vector2(725, 705), physics_tuning.light_crate_mass, 25.0, Color("#916b48"))
		add_crate(Vector2(774, 718), physics_tuning.heavy_crate_mass, 58.0, Color("#555e58"))
	var count: = 0
	var friendly_count: = 0
	for entry: Dictionary in region.cast:
		if entry.role in ["Civilian", "Trader"]:
			var at: = Terrain.LEAD + Vector2(friendly_count * 80, 0)
			friendly_count += 1
			if key(entry.id) in state.dead or (entry.id == "O_Tecnico" and state.stage >= 2):
				continue
			if state.region == 0 and entry.id == RUI_ID:
				at = RUI_POST
			var souto_henrique: bool = state.region == 3 and entry.id == "O_Cacador"
			if souto_henrique:
				at = Terrain.GUARD_DECISION
			var camp_tome: bool = state.region == 4 and entry.id == TOME_ID
			if camp_tome:
				at = Terrain.TOME_CAMP
			var person: = spawn(entry, at)
			actors.append(person)
			if at != lead_position() and entry.id not in [RUI_ID, "O_Tecnico"] and not camp_tome and not souto_henrique:
				var path: PackedVector2Array = $Terrain.route(person.position, person.position + Vector2(40, 0))
				if path.size() >= 2 and path.size() <= 7:
					person.stroll_origin = person.position
					person.stroll_destination = path[-1]
					person.stroll_wait = 0.6 + float(friendly_count % 3) * 0.45
			if opening_diogo(person) and state.stage == 1:
				person.position = DIOGO_WALK.back()
				person.reset_physics_interpolation()
			if entry.id != "O_Tecnico":
				point(entry.id, at, "Falar com " + entry.name, func(): meet(person), 
					func(): return person.hp > 0 and (state.stage > 0 or at != lead_position()) and (not camp_tome or not camp_choice_pending()) and (not souto_henrique or not souto_choice_pending()), entry.id == RUI_ID)
				points.back()["speaker"] = person
		else:
			var at: = Vector2(1000 + count * 142, 530 if count % 2 == 0 else 617)
			if state.region == 1:
				at = Vector2(1000, 530) if count == 0 else Vector2(1100, 323)
			elif state.region == 2:
				at = Vector2(952, 409) if count == 0 else Vector2(1055, 256)
			elif state.region == 14:
				at = Vector2(1570, 531)
			count += 1
			if key(entry.id) not in state.dead:
				var enemy: = spawn(entry, at)
				actors.append(enemy)
				if state.region == 1 and count == 1:
					enemy.patrol_home = at
	if state.region in [5, 6]:
		var workshop: bool = state.region == 5
		var identity: = "workshop_guard" if workshop else "tunnel_guard"
		if key(identity) not in state.dead:
			var at: = Terrain.WORKSHOP_ENCOUNTER if workshop else Terrain.TUNNEL_ENCOUNTER
			var guard: = spawn({"id": "O_Blindado" if workshop else "O_Infectado", "name": "Blindado da oficina" if workshop else "Vigia da estação", "role": "Armoured" if workshop else "Stalker", "hp": 68}, at)
			guard.encounter_id = identity
			guard.face = Vector2.LEFT
			actors.append(guard)
	if state.region == 1:
		var ines := spawn({"id": "O_Tecnico_de_Manutencao", "name": "Inês Carvalho", "role": "Civilian", "hp": 45}, lead_position())
		ines.face = Vector2.LEFT
		actors.append(ines)
		point("ines_pharmacy", ines.position, "Falar com Inês", func(): meet(ines), func(): return state.stage > 0, false)
		var forgotten: = spawn({"id": "O_Infectado", "name": "Esquecido", "role": "Routine", "hp": 45}, Vector2(740, 448))
		actors.append(forgotten)
		point("forgotten", Vector2(740, 448), "Observar a rotina", func():
			remember_detail("forgotten")
			say("INÊS — Veio à porta três vezes. Vês como procura a chave no bolso? Espera que ele se vire. Os outros ouvem-te se correres."), func(): return forgotten.hp > 0)
	if state.region == 13:
		var miguel: = spawn({"id": "O_Tecnico", "name": "Miguel Valadas", "role": "Civilian", "hp": 100}, Terrain.CLUE + Vector2(55, 0))
		actors.append(miguel)
		point("reunion", miguel.position, "Falar com Miguel", reunite, func(): return state.stage >= 3)
	var opening: bool = state.region == 0
	var lead_title: String = {
		0: "Pedir ajuda ao Manel", 1: "Falar com Inês", 2: "Investigar a entrada do hospital", 
		3: "Falar com Henrique no posto", 4: "Falar com Tomé", 5: "Falar com Lopes", 
		9: "Falar com Leonor", 12: "Falar com Duarte"
	}.get(state.region, "Investigar")
	point("lead", lead_position(), lead_title, lead, func(): return state.stage == 0 and not radio_check_pending() and not opening_memory_pending())
	if FIELD_NOTES.has(state.region):
		point("field_note", Terrain.SUPPLY + Vector2(-85, 43), "Ouvir junto ao abrigo", listen_at_shelter, func(): return state.stage >= 2)
	if opening:
		if opening_memory_pending():
			opening_miguel = spawn({"id": "O_Tecnico", "name": "Miguel Valadas", "role": "Civilian", "hp": 100}, MEMORY_AT + Vector2(32, -3))
			actors.append(opening_miguel)
		point("memory_radio", MEMORY_AT, "Sintonizar o rádio com Miguel", open_opening_memory, opening_memory_pending)
		for i in range(3):
			var spare: = "spare_%d" % i
			var at: Vector2 = [Vector2(740, 350), Vector2(375, 630), Vector2(590, 567)][i]
			point(spare, at, "Recolher chave perdida", func(): find_spare_key(spare), func(): return key(spare) not in state.loot)
		point("return_keys", RUI_POST + Vector2(67, -4), "Devolver chaves ao posto", return_spare_keys, func(): return spare_keys_ready())
		point("radio_check", Terrain.RADIO, "Ler a mensagem de Miguel", check_opening_radio, radio_check_pending)
		point("defence_training", Terrain.DEFENCE_START, "Praticar esquiva e defesa", begin_defence_training, 
			func(): return defence_step < 0 and not opening_memory_pending() and apartment_floor() == 0)
		point("brothers_note", Vector2(365, 262), "Ler o bilhete do Miguel", read_brothers_note, 
			func(): return not opening_memory_pending() and state.stage < 2)
		point("stairs_flat", Terrain.MIGUEL_STAIRS, "Subir as escadas", func(): set_apartment_floor(1, Terrain.MIGUEL_STAIRS), func(): return apartment_floor() == 0 and state.stage >= 1 and not clothesline_pending())
		point("stairs_flat_down", Terrain.MIGUEL_STAIRS, "Descer as escadas", func(): set_apartment_floor(0, Terrain.MIGUEL_STAIRS), func(): return apartment_floor() == 1)
		point("lift_flat", Terrain.MIGUEL_LIFT, "Usar o elevador", start_apartment_lift, func(): return apartment_floor() == 0 and state.stage == 1 and not clothesline_pending())
		point("home", MIGUEL_NOTE, "Investigar o apartamento de Miguel", disappear, func(): return apartment_floor() == 1 and state.stage == 1)
		point("keepsake", Vector2(300, 264), "Ver a fotografia dos irmãos", keepsake, func(): return key("photo") not in state.loot)
		point("garden", Vector2(273, 608), "Ver os canteiros", visit_garden, func(): return state.stage < 2 and key("garden") not in state.loot)
		point("chore", Terrain.OPTIONAL, "Recolher a chave junto ao estendal", repair_clothesline, clothesline_pending)
		point("radio", MIGUEL_NOTE, "Responder ao sinal no recetor", listen_at_home, func(): return apartment_floor() == 1 and return_pending())
	if Terrain.BRANCHES.has(state.region):
		var path_guard: String = {3: "Stalker", 5: "Duelist", 8: "Rusher"}.get(state.region, "")
		if not path_guard.is_empty() and key("branch_patrol") not in state.dead:
			var patrol_at: = Vector2(967, 1085)
			var patrol: = spawn({"id": "O_Infectado", "name": "Patrulheiro do trilho", "role": path_guard, "hp": 62}, patrol_at)
			patrol.encounter_id = "branch_patrol"
			patrol.patrol_home = patrol_at
			patrol.patrol_offset = {3: Vector2(76, -9), 5: Vector2(38, -14), 8: Vector2(92, 0)}[state.region]
			actors.append(patrol)
		point("branch_register", $Terrain.branch_register(), "Ler o livro de ronda", read_branch_register, at_travel_floor, false)
		point("branch_cache", Terrain.BRANCH_CACHE, "Abrir a caixa de reserva", open_branch_cache, 
			func(): return at_travel_floor() and key("branch_cache") not in state.loot, false)
	if $Terrain.has_district():
		var district: Array = Terrain.DISTRICTS[state.region]
		if state.region in [7, 8, 12] and key("district_patrol") not in state.dead:
			var patrol_at: Vector2 = $Terrain.district_door(1) + Vector2(6, 30)
			var patrol_role: = "Armoured" if state.region == 12 else "Stalker" if state.region == 7 else "Duelist"
			var patrol: = spawn({"id": "O_Blindado" if state.region == 12 else "O_Infectado", "name": "Vigia do pátio", "role": patrol_role, "hp": 62}, patrol_at)
			patrol.encounter_id = "district_patrol"
			patrol.patrol_home = patrol_at
			patrol.patrol_offset = Vector2(54, 2)
			patrol.face = Vector2.LEFT
			actors.append(patrol)
		point("district_cache", $Terrain.district_door(0) + Vector2(26, -48), "Revistar a caixa · " + str(district[0]), 
			func(): collect("district_cache", "Encontraste peças numa caixa que ficou no edifício."), 
			func(): return at_travel_floor() and key("district_cache") not in state.loot, false)
		point("district_log", $Terrain.district_door(1) + Vector2(-24, -45), "Ler a folha de serviço", read_district_log, 
			at_travel_floor, false)
	var find: Array = TRAVEL_FINDS[state.region]
	point("travel_find", find[2], "Examinar · " + str(find[0]), inspect_travel_find, func(): return mall_floor() < 0 and apartment_floor() == 0 and hospital_floor() == 0)
	if state.region == 3:
		point("branch_relay", Terrain.MILL_RELAY, "Ligar o repetidor dos Moinhos", recover_mill_dispatch, 
			func(): return state.stage == 2 and at_travel_floor(), false)
	if state.region == 4 and "3/mill_dispatch" in state.loot:
		point("mill_parcel", Terrain.REFUGE_ARCHIVE + Vector2(49, 40), "Recolher a reserva dos Moinhos", collect_mill_parcel, 
			func(): return key("mill_parcel") not in state.loot)
	if Terrain.REVISIT_STOPS.has(state.region):
		point("revisit_stop", Terrain.REVISIT_STOPS[state.region], "Visitar o posto de apoio", visit_reopened_stop, 
			func(): return exploring_previous_regions() and at_travel_floor())
	if Terrain.TRANSPORT_STOPS.has(state.region):
		point("transport_update", Terrain.TRANSPORT_STOPS[state.region], "Ver as chegadas do transporte", inspect_transport_update, 
			func(): return state.decisions.has("3") and at_travel_floor())
	if state.region == 2 and state.decisions.has("3"):
		var arrived: = int(state.decisions["3"]) == 1
		var name: = "Rosa, de Souto" if arrived else "Voluntário da receção"
		var spot: = Vector2(1338, 460)
		var witness: = spawn({"id": "O_Cacador" if arrived else "O_Tecnico_de_Manutencao", "name": name, "role": "Civilian", "hp": 45}, spot)
		actors.append(witness)
		point("transport_witness", spot, "Falar com " + name, func(): speak_to_transport_witness(arrived), 
			func(): return at_travel_floor() and witness.hp > 0)
	if opening:
		for i in range(Terrain.PARKED_CARS.size()):
			var id: = "parked_boot" if i == 1 else "street_car_%d" % i
			add_car(id, ["Utilitário do bairro", "Carrinha dos correios", "Carro da passadeira"][i], Rect2(Terrain.PARKED_CARS[i], Terrain.PARKED_SIZES[i]), false)
	if state.region == 2:
		add_car("hospital_ambulance", "Ambulância do hospital", Rect2(Terrain.AMBULANCE_AT, Terrain.AMBULANCE_SIZE), false)
		var bays: Array = $Terrain.mall_fixtures(0)
		for i in range(bays.size()):
			var id: = "mall_car" if i == 3 else "mall_car_%d" % i
			add_car(id, "Carro da garagem · Lugar %02d" % (i + 1), bays[i], true)
		point("mall_compare", GARAGE_COMPARE, "Cruzar o talão com a guia da farmácia", compare_van, 
			func(): return mall_floor() == 0 and "1/dispatch_time" in state.loot and "2/van_receipt" in state.loot)
		point("mall_case", MALL_CASE_AT, "Examinar a mala fechada", func(): search_container("mall_case", "Mala de viagem"), func(): return mall_floor() == 1)
		point("mall_panel", Terrain.MALL_PANEL, "Examinar painel de manutenção", inspect_mall_service_panel,
			func(): return mall_floor() == 1 and Terrain.MALL_ELECTRONICS_SHOP.has_point(player.position) and player.position.distance_squared_to(Terrain.MALL_PANEL) < 27.0 * 27.0, false)
		add_mall_notes()
		point("mall_tv", Terrain.MALL_TV, "Sintonizar o televisor", tune_mall_tv, 
			func(): return mall_floor() == 1 and Terrain.MALL_ELECTRONICS_SHOP.has_point(player.position) and player.position.distance_squared_to(Terrain.MALL_TV) < 38.0 * 38.0)
	if opening:
		point("cups", Vector2(1027, 259), "Ver as chávenas", inspect_cups, func(): return apartment_floor() == 1)
	if state.region == 1:
		point("shop_note", Vector2(1120, 395), "Virar a base do pires", read_saucer, func(): return true)
	if state.region == 4:
		point("reunion", Vector2(650, 725), "Ler o recado junto à fogueira", read_refuge_note, func(): return true)
		point("camp_footprints", Terrain.CAMP_FOOTPRINTS, "Examinar as pegadas junto à cancela", examine_camp_footprints, at_travel_floor, false)
	if state.region == 2:
		point("ward_phone", Vector2(1268, 257), "Levantar o auscultador", answer_ward_phone, func(): return hospital_floor() == 1 and hospital_powered())
		point("mall_offer", Vector2(920, 825), "Deixar um penso para a próxima pessoa", donate_dressing, func(): return mall_floor() == 1 and state.bandages > 0 and key("donated") not in state.loot)
	if state.region == 1:
		point("clue", PHARMACY_GUIDE, "Conferir as caixas da expedição", open_pharmacy_crates, func(): return state.stage >= 2 and clue_ready() and key("crate_note") not in state.loot)
	else:
		var clue_at: = MIGUEL_NOTE if opening else Terrain.REFUGE_LIST if state.region == 4 else Terrain.CLUE
		point("clue", clue_at, region.evidence, clue, func(): return state.stage == 2 and clue_ready() and ( not opening or apartment_floor() == 1))
	var archive_at: = Vector2(1140, 318) if opening else Terrain.REFUGE_ARCHIVE if state.region == 4 else Terrain.ARCHIVE
	point("doc", archive_at, "Transcrever documento", document, func(): return state.stage >= 2 and ( not opening or apartment_floor() == 1) and state.region not in state.docs and can_read_hospital_records())
	var supply_at: = Vector2(753, 725) if state.region == 4 else Terrain.SUPPLY
	point("box", supply_at, "Revistar a caixa", func(): collect("box", "Encontraste um penso e duas peças."), func(): return key("box") not in state.loot)
	if not opening:
		var reply: = open_choice if state.region != 2 else func(): open_radio_channel("hospital")
		var reply_at: = Terrain.GUARD_DECISION if state.region == 3 else Terrain.TOME_CAMP if state.region == 4 else Vector2(1395, 321)
		var reply_title: String = {3: "Falar com Henrique sobre o transporte", 4: "Falar com Tomé sobre os mantimentos"}.get(state.region, "Responder")
		point("choice", reply_at, reply_title, reply, 
			func(): return state.stage >= 3 and not region.choice.is_empty() and not state.decisions.has(str(state.region)))
	if state.region == 2:
		point("mall_switch", Terrain.MALL_SWITCH, "Acender as luzes do piso", toggle_mall_lights, func(): return mall_floor() >= 0 and not mall_lit())
		point("mall_off", Terrain.MALL_SWITCH, "Apagar as luzes do piso", toggle_mall_lights, func(): return mall_floor() >= 0 and mall_lit())
		point("mall_up", Terrain.MALL_UP, "Subir pelas escadas", func(): visit_mall(mall_floor() + 1, Terrain.MALL_DOWN), func(): return mall_floor() in [0, 1])
		point("mall_down", Terrain.MALL_DOWN, "Descer pelas escadas", func(): visit_mall(mall_floor() - 1, Terrain.MALL_UP), func(): return mall_floor() in [1, 2])
		point("mall_lift", Terrain.MALL_LIFT, "Chamar o elevador", func(): say("DIOGO — O painel está apagado. As escadas ficam ao fundo, à direita."), func(): return mall_floor() >= 0)
		point("mall_cache", Terrain.MALL_CACHE, "Procurar recursos", collect_mall_cache, func(): return mall_floor() >= 0 and key("mall_%d" % mall_floor()) not in state.loot)
		point("radio_hospital", Vector2(1011, 347), "Chamar a Inês pelo rádio", func(): open_radio_channel("hospital"), func(): return state.stage >= 2)
		point("fuel", Terrain.FUEL_STOP, "Encher o bidão na bomba", find_hospital_fuel, func(): return state.stage >= 2 and not hospital_powered() and key("primed") not in state.loot and key("fuel") not in state.loot)
		point("generator", Terrain.GENERATOR, "Verificar o gerador", start_hospital_generator, func(): return state.stage >= 2 and not hospital_powered())
		point("stairs_up", Terrain.STAIRS, "Subir um piso", func(): change_hospital_floor(hospital_floor() + 1), func(): return hospital_floor() < 2)
		point("stairs_down", Terrain.STAIRS_DOWN, "Descer um piso", func(): change_hospital_floor(hospital_floor() - 1), func(): return hospital_floor() > 0)
		point("operating_room", OPERATING_ROOM, "Inspecionar a sala de operações", func(): inspect_hospital_room("operation", "DIOGO — A marquesa ainda está preparada. A folha de serviço termina a meio do turno."), func(): return hospital_floor() == 1)
		point("xray", XRAY_ROOM, "Ver exames de raio X", func(): inspect_hospital_room("xray", "DIOGO — Os exames do Tiago foram retirados da manga. Ficou o número do processo."), func(): return hospital_floor() == 1)
		point("ward", WARD_RECORDS, "Ver registos da enfermaria", func(): inspect_hospital_room("ward", "DIOGO — Deixaram os nomes nas cabeceiras. O Tiago tinha a cama junto à janela."), func(): return hospital_floor() == 2)
		point("triage", Terrain.TRIAGE_CABINET, "Abrir o armário da triagem", func(): collect("triage", "Inês deixou um penso no armário a pedido de Joaquim."), func(): return int(state.decisions.get("0", 0)) == 1 and key("triage") not in state.loot)
		point("triage_board", TRIAGE_BOARD, "Comparar o livro de admissões", inspect_triage, func(): return state.stage >= 2 and can_read_hospital_records())
		point("radio_receipt", HOSPITAL_RECEIPT, "Ler a resposta da Catarina", read_hospital_radio_receipt, func(): return state.decisions.has("2"))
		point("copy_reply", Vector2(1241, 352), "Ler a nota da Catarina", func(): read_consequence_note(2), func(): return int(state.decisions.get("1", 0)) == 1)
	if state.region == 1:
		point("dispatch_board", DISPATCH_BOARD, "Ver o quadro de expedição", inspect_dispatch, func(): return state.stage >= 2)
		point("radio_pharmacy", Vector2(1055, 344), "Chamar a Inês pelo rádio", func(): open_radio_channel("pharmacy"), func(): return state.stage >= 2)
	if state.region == 3:
		if "2/garage_route" in state.loot:
			var driver: = spawn({"id": "O_Cientista_Prisioneiro", "name": "Condutora das Galerias", "role": "Civilian", "hp": 45}, SOUTO_WITNESS + Vector2(18, 0))
			actors.append(driver)
		point("henrique_proof", Terrain.GUARD_DECISION + Vector2(63, 13), "Mostrar a prova do hospital", question_henrique, 
			func(): return state.stage >= 2 and hospital_proof_available() and key("henrique_proof") not in state.loot)
		point("souto_witness", SOUTO_WITNESS, "Ouvir a testemunha do transporte", read_souto_followup, 
			func(): return key("henrique_proof") in state.loot and "2/garage_route" in state.loot, false)
		point("souto_case17", SOUTO_FILE, "Consultar a folha do processo 17", read_souto_followup, 
			func(): return key("henrique_proof") in state.loot and "2/garage_route" not in state.loot, false)
		point("souto_return_note", Terrain.GUARD_DECISION + Vector2(63, 13), "Ler a resposta no posto", read_souto_return, 
			func(): return exploring_previous_regions() and key("henrique_proof") in state.loot)
	if state.region == 5:
		point("branch_maintenance", Terrain.WORKSHOP_REGISTER, "Ler o registo de manutenção", read_workshop_register, 
			func(): return state.stage >= 2 and at_travel_floor(), false)
		point("branch_service_key", Terrain.WORKSHOP_REGISTER + Vector2(50, 0), "Reparar o acesso de serviço · 1 peça", repair_workshop_access, 
			func(): return state.stage >= 2 and key("maintenance_read") in state.loot and key("service_repaired") not in state.loot, false)
		point("bench_tape", Terrain.WORKSHOP_BENCH, "Rebobinar a fita da oficina", inspect_workshop_tape, func(): return state.stage >= 2)
	if state.region == 6:
		point("station_panel", STATION_PANEL, "Consultar o quadro de manutenção", inspect_station_panel, 
			func(): return "5/service_repaired" in state.loot, false)
		point("tape_compare", METRO_SIGNAL + Vector2(44, 5), "Comparar o sinal com a bobina", compare_station_tape, 
			func(): return state.stage >= 2 and "5/tape_splice" in state.loot and key("tape_matched") not in state.loot, false)
		point("west_line", Vector2(1480, 500), "Selecionar linha oeste", func(): select_line(false), line_pending)
		point("east_line", Vector2(1560, 500), "Selecionar linha leste", func(): select_line(true), line_pending)
		point("station_voice", Vector2(755, 485), "Responder à voz no intercomunicador", answer_station_voice, func(): return station_searching() and key("answered_voice") not in state.loot)
		point("station_log", Vector2(1020, 558), "Abrir a caixa do chefe da estação", read_station_log, station_searching)
		point("platform_signal", METRO_SIGNAL, "Escutar na plataforma", listen_at_platform, func(): return state.stage >= 2)
		point("repeater", STATION_REPEATER, "Inspecionar o repetidor", inspect_repeater, station_searching)
		point("radio_station", Vector2(783, 543), "Contactar o posto de escuta", func(): open_radio_channel("station"), func(): return state.stage >= 2)
	if state.region == 11:
		point("memory_archive", ARCHIVE_MEMORY_AT, "Confrontar a memória de ECO", open_archive_memory, func(): return state.stage >= 2)
		point("radio_archive", Vector2(1030, 344), "Falar com ECO pelo rádio", func(): open_radio_channel("archive"), func(): return state.stage >= 2)
	if state.region == 14:
		point("radio_port", Vector2(1678, 552), "Contactar ECO pelo rádio", func(): open_radio_channel("port"), func(): return not pap_showcase and state.stage >= 2)
	if state.region == 7 and int(state.decisions.get("6", 0)) == 1:
		point("chalk_reply", Vector2(647, 555), "Ler a mensagem junto à trilha", func(): read_consequence_note(7), func(): return true)
	if state.region == 14 and int(state.decisions.get("4", 0)) == 1:
		var goncalo: = spawn({"id": "O_Homem_da_Mascara", "name": "Tomé Ferreira", "role": "Civilian", "hp": 45}, Vector2(1270, 637))
		actors.append(goncalo)
		point("porto_goncalo", goncalo.position, "Falar com Tomé", meet_goncalo_at_port, func(): return true)
		point("supply_reply", Vector2(1210, 665), "Ler a lista do abrigo", func(): read_consequence_note(14), func(): return true)
		var beatriz: = spawn({"id": "O_Cientista_Prisioneiro", "name": "Beatriz Ferreira", "role": "Civilian", "hp": 45}, Vector2(1321, 647))
		actors.append(beatriz)
		point("beatriz", beatriz.position, "Falar com Beatriz", func():
			say("BEATRIZ — O meu pai chegou com as caixas. Dei a última a uma família que veio a pé. Amanhã volto para ajudar."), func(): return true)
	elif state.region == 14 and int(state.decisions.get("4", 0)) == 2:
		point("empty_shelter", Vector2(1210, 665), "Ler aviso no cais", func():
			open_inspection({"kind": "paper", "title": "Cais encerrado", "header": "AVISO DO ABRIGO", 
				"detail": "A carrinha de Tomé foi desviada por falta de mantimentos. Beatriz saiu a pé para procurar a equipa. Ninguém confirmou a sua chegada.", "stamp": "ROTA SUSPENSA"}), func(): return true)
	if state.region == 4:
		point("camp_letter", Terrain.CAMP_FOOTPRINTS + Vector2(5, 65), "Aceitar entregar a carta no cais", accept_camp_letter, 
			func(): return state.stage >= 2 and key("carry_letter") not in state.loot, false)
		point("whale_wall", Terrain.WHALE_WALL, "Observar a baleia a giz", read_whale_mark, func(): return state.stage >= 2, false)
	if state.region == 14 and "4/carry_letter" in state.loot:
		var celeste: = spawn({"id": "O_Cientista_Prisioneiro", "name": "Celeste, do cais", "role": "Civilian", "hp": 45}, Terrain.QUAY_LETTER)
		actors.append(celeste)
		point("quay_letter", celeste.position, "Entregar a carta a Celeste", deliver_camp_letter, 
			func(): return key("camp_letter_delivered") not in state.loot)
	if state.region == 14 and "4/whale_mark" in state.loot:
		point("whale_quay", Terrain.WHALE_QUAY, "Seguir a marca de Beatriz", read_whale_locker, func(): return true, false)
	if state.region == 8:
		point("school_card", SCHOOL_DESK, "Virar a ficha de Teresa", read_school_card, school_pending)
		point("school_radio", SCHOOL_DESK + Vector2(90, 0), "Chamar a escola pelo rádio", func(): send_school_message(true), school_routes_open)
		point("school_bag", SCHOOL_DESK + Vector2(0, 82), "Entregar o bilhete ao estafeta", func(): send_school_message(false), school_routes_open)
	if state.region == 14 and school_message_sent():
		point("school_reply", Vector2(1360, 672), "Ler a resposta da escola", read_school_reply, func(): return true)
	if state.region == 9:
		point("lab_register", LAB_REGISTER, "Consultar o livro de entradas", read_lab_register, lab_pending)
		point("lab_morning", LAB_REGISTER + Vector2(70, 0), "Conferir a ordem das 08h10", func(): verify_lab_order(true), lab_orders_available)
		point("lab_evening", LAB_REGISTER + Vector2(140, 0), "Conferir a ordem das 18h40", func(): verify_lab_order(false), lab_orders_available)
	if puzzle_required():
		point("central_receiver", CENTRAL_RECEIVER, "Sintonizar a porta de serviço", open_central_receiver, central_pending)
		point("panel", Vector2(1590, 506), "Ler esquema elétrico", show_puzzle, func(): return key("relays") not in state.loot)
		for i in range(3):
			point("relay" + str(i), Terrain.RELAYS[i], "Relé " + char(65 + i), func(): relay(i), func(): return key("relays") not in state.loot)
	if state.region == 14:
		point("quay_radio", QUAY_RADIO, "Responder no rádio do cais", finish_quay, quay_pending)
	if state.region == campaign.size() - 1:
		point("exit", Terrain.EXIT, "Ativar a transmissão", exit_region, func(): return state.stage >= 3)
	if state.get("dog_adopted", false): spawn_dog()
	refresh_floor_actors()
	lamp = light(player.position, Color("#ffdcab"), 0.0, 1.1)
	lamp.shadow_enabled = true
	lamp.scale = Vector2(1.36, 0.66)
	home_light = null if state.region == 2 else light(Terrain.HOME, Color("#e9a44c"), 0.72, 0.74)
	entry_light = null
	reserve_light = null
	refresh_home()
	if state.region == 14 and $Terrain.quay_letter_light:
		light(Terrain.QUAY_LETTER - Vector2(0, 21), Color("#ffd593"), 0.6, 1.1)
	if state.region == 5:
		light(Terrain.WORKSHOP_BENCH, Color("#ffe4ac"), 0.39, 0.65)
	var clue_light: = light(Terrain.CLUE, Color("#83bad0"), 0.65, 0.84)
	world_lights.append(light(Terrain.EXIT, Color("#a0b9a0"), 0.78, 0.86))
	if state.region != 2:
		world_lights.append(clue_light)
	if home_light != null and state.region != 0:
		world_lights.append(home_light)
	if state.region == 1:
		entry_light = light(Vector2(1027, 389), Color("#93ecd2"), 0.0, 0.61)
	if state.region in [0, 1, 3, 5, 11, 12, 14]:
		for at in [Vector2(526, 409), Vector2(1506, 409)]:
			var fixture: = light(at, Color("#f3ba78"), 0.0, 0.9)
			fixture.shadow_enabled = true
			street_lights.append(fixture)
	if state.region == 6:
		for at: Vector2 in Terrain.STATION_LAMPS:
			light(at, Color("#ffd097"), 0.53, 0.74)
	if state.region in [3, 4, 5, 8, 11]:
		camp_light = light(Vector2(615, 698), Color("#ffad61"), 0.48, 1.65)
		camp_light.shadow_enabled = true
	if state.region == 2:
		for at: Vector2 in Terrain.MALL_LAMPS:
			mall_lights.append(light(at, Color("#ffdfae"), 0.0, 1.5))
		sync_mall_lights()
		clue_light.hide()
		entry_light = light(Vector2(1031, 392), Color("#b5f2d8"), 0.0, 0.64)
		reserve_light = light(Vector2(1411, 325), Color("#f3a965"), 0.0, 0.39)
		for at: Vector2 in HOSPITAL_FIXTURES[hospital_floor()]:
			hospital_lights.append(light(at, Color.WHITE, 0.0, 0.96))
		position_hospital_fixtures()
	camera.position = player.position
	camera.reset_smoothing()
	camera.reset_physics_interpolation()
	refresh_collection()
	caption = region.name
	caption_time = 3.0
	update_interaction()
	update_atmosphere()
	fade = 0.0
	var prior: = str(int(state.region) - 1)
	if state.decisions.has(prior) and "rumour/" + prior not in state.loot:
		state.loot.append("rumour/" + prior)
		if int(state.decisions[prior]) == 1:
			state.bandages += 1
			pending_rumour = "RÁDIO — Ainda se fala do que fizeste. Deixámos um penso na tua mochila."
		else:
			pending_rumour = "RÁDIO — A notícia chegou primeiro do que tu. Vamos fechar o canal."
		if state.region == 2 and int(state.decisions[prior]) == 1:
			pending_rumour = "INÊS, NO RÁDIO — A Catarina recebeu a cópia. O Tiago deu entrada às 18h25. Deixei o livro aberto e pus um penso na tua mochila."
		elif state.region == 3:
			pending_rumour = "CATARINA, NO RÁDIO — Duas famílias reconheceram os nomes. Vou levar os seus testemunhos ao posto." if int(state.decisions[prior]) == 1 else "CATARINA, NO RÁDIO — A condutora reconheceu as horas. Posso ouvi-la sem identificar os utentes."

func spawn(entry: Dictionary, at: Vector2) -> Actor:
	var person: = Actor.new()
	person.tuning = physics_tuning
	person.controlled = not is_instance_valid(player) or entry.id == "O_sobrevivente"
	person.id = entry.id
	person.title = entry.name
	person.role = entry.role
	person.hp = entry.hp
	person.max_hp = entry.hp
	person.position = $Terrain.clear_vehicle_spawn(at)
	person.z_index = $Terrain.player_draw_order(person.position)
	$Actors.add_child(person)
	return person

func add_crate(at: Vector2, weight: float, durability: float, color: Color) -> void :
	if at.distance_squared_to(player.position) < 30.0 * 30.0:
		at.y += 52.0
	var prop: = Prop.new()
	prop.position = at
	prop.mass = weight
	prop.inertia = weight * physics_tuning.crate_inertia_per_mass
	prop.friction = physics_tuning.crate_friction
	prop.tint = color
	prop.durability = durability
	prop.broken.connect(crate_fragments)
	$Actors.add_child(prop)

func crate_fragments(at: Vector2) -> void :
	var fragments: = HitFX.new()
	fragments.position = at
	effects.add_child(fragments)

func has_cover(from: Vector2, to: Vector2, mask: int = COVER_MASK) -> bool:
	if from.is_equal_approx(to):
		return false
	var query: = PhysicsRayQueryParameters2D.create(from, to, mask)
	query.hit_from_inside = true
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func point(id: String, at: Vector2, title: String, action: Callable, enabled: Callable, symbol: bool = true) -> void :
	var marker: = Polygon2D.new()
	marker.position = at
	marker.polygon = PackedVector2Array([Vector2(0, -10), Vector2(6, -4), Vector2(0, 2), Vector2(-6, -4)])
	marker.color = Color("#d4b477")
	marker.visible = symbol and enabled.call()
	markers.add_child(marker)
	var art: = art_for_point(id)
	var item: Node2D
	if art != "":
		item = ItemArt.new()
		item.kind = art
		item.on_table = id in ["doc", "brothers_note", "bench_tape", "station_log", "ward"]
		item.position = at
		item.z_index = -1
		markers.add_child(item)
		marker.hide()
		item.visible = item_present(id)
	points.append({"id": id, "at": at, "title": title, "use": action, "enabled": enabled, "symbol": symbol, "marker": marker, "item": item})


func item_present(id: String) -> bool:
	if id.begins_with("mall_note_"):
		return mall_floor() == MALL_NOTES[int(id.trim_prefix("mall_note_"))][0]
	if id == "mall_cache":
		return mall_floor() >= 0 and key("mall_%d" % mall_floor()) not in state.loot
	if mall_floor() >= 0:
		return false
	if id in ["ward", "xray"]:
		return hospital_floor() == (2 if id == "ward" else 1)
	if hospital_floor() > 0:
		return false
	if state.region == 0:
		if id in ["clue", "doc"]:
			return apartment_floor() == 1
		if apartment_floor() > 0:
			return false
	if id == "keepsake":
		return key("photo") not in state.loot
	if id.begins_with("spare_"):
		return key(id) not in state.loot
	if id == "chore":
		return key("chore") not in state.loot and state.stage < 2
	return true


func light(at: Vector2, color: Color, energy: float, size: float) -> PointLight2D:
	var node: = PointLight2D.new()
	if light_texture == null:
		var gradient: = Gradient.new()
		gradient.colors = PackedColorArray([Color.WHITE, Color.TRANSPARENT])
		light_texture = GradientTexture2D.new()
		light_texture.width = 256
		light_texture.height = 256
		light_texture.fill = GradientTexture2D.FILL_RADIAL
		light_texture.fill_from = Vector2(0.5, 0.5)
		light_texture.fill_to = Vector2(1, 0.5)
		light_texture.gradient = gradient
	node.texture = light_texture
	node.position = at
	node.color = color
	node.energy = energy
	node.texture_scale = size
	lights.add_child(node)
	return node

func _physics_process(dt: float) -> void :
	elapsed += dt
	if inspected_item.get("kind") == "apartment_lift":
		update_apartment_lift(dt)
	if inspected_item.get("kind") == "fuel_scene" and not paused:
		update_fuel_fill(dt)
	if subtitle_time > 0.0 or caption_time > 0.0:
		if achievement_until > elapsed - dt:
			achievement_until += dt
	elif achievement_until <= elapsed and not achievement_queue.is_empty():
		achievement_notice = achievement_queue.pop_front()
		achievement_until = elapsed + (1.7 if achievement_notice_short else 3.2)
	if leaving:
		update_zone_transition(dt)
		hud.queue_redraw()
		return
	fade = move_toward(fade, 0.0, dt * 3.8)
	if menu:
		camera.position = Vector2(435 + (0.0 if reduced_motion else sin(elapsed * 0.21) * 32), 325)
		if state.region == 0:
			$Atmosphere.color = Color("#71859e")
	voice.active = not menu and not sound.muted
	voice.player.stream_paused = paused or achievements_open or map_open or bag or journal or ( not inspected_item.is_empty() and inspected_item.kind not in ["opening_memory", "typed_radio"])
	if menu or state.hp <= 0 or state.ending != "":
		voice.cancel()
	var front_view: bool = not menu and not paused and state.hp > 0 and state.ending.is_empty() and update_cabin_view()
	if not front_view:
		cabin_origin = Vector2.INF
	if front_view and at_travel_floor():
		hurt = maxf(0.0, hurt - dt)
		var hp: int = state.hp
		combat(dt, false)
		if state.hp < hp:
			inspected_item.clear()
			cabin_origin = Vector2.INF
			show_combat_result("Foste atingido junto ao carro")
	if menu or paused or leaving or achievements_open or map_open or bag or journal or not inspected_item.is_empty() or state.hp <= 0 or state.ending != "" or not pap_result.is_empty():
		queued_defence = ""
		sound.update_score(dt, voice.player.playing and not voice.player.stream_paused, false, false)
		sound.update_campfire(dt, false, 0.0)
		attack_requested = false
		camera.offset = Vector2.ZERO
		shake = 0.0
		hud.queue_redraw()
		return
	advance_clock(dt * CLOCK_RATE)
	subtitle_time = maxf(0, subtitle_time - dt)
	if state.region == 1:
		update_pharmacy_dialogue()
	pickup_time = maxf(0, pickup_time - dt)
	opening_title_time = maxf(0.0, opening_title_time - dt)
	if subtitle_time == 0 and not reunion_followup.is_empty():
		var followup: = reunion_followup
		reunion_followup = ""
		say(followup)
	if subtitle_time == 0 and not pending_rumour.is_empty():
		say(pending_rumour)
		pending_rumour = ""
	caption_time = maxf(0, caption_time - dt)
	guard_left = maxf(0, guard_left - dt)
	guard_cooldown = maxf(0, guard_cooldown - dt)
	dodge_left = maxf(0.0, dodge_left - dt)
	player.guard_direction = guard_heading if guard_left > 0 else Vector2.ZERO
	swing = maxf(0, swing - dt)
	player.recovery = maxf(0.0, player.recovery - dt)
	if attack_preparation > 0.0:
		attack_preparation = maxf(0.0, attack_preparation - dt)
		player.windup = attack_preparation
		if attack_preparation <= 0.0:
			player.face = attack_heading
			attack()
	hurt = maxf(0, hurt - dt)
	slow = maxf(0, slow - dt)
	if not queued_defence.is_empty():
		if elapsed >= queued_defence_until or try_defence(queued_defence):
			queued_defence = ""
	var direction: = controls.direction()
	if stamina <= 8.0:
		sprint_exhausted = true
	elif stamina >= 24.0:
		sprint_exhausted = false
	var wants_to_run: = sprint_latched if sprint_toggle else controls.pressed("run") or controls.gamepad_run_pressed()
	var running: = wants_to_run and not sprint_exhausted and direction != Vector2.ZERO and attack_preparation <= 0.0 and dodge_left <= 0.0
	if dodge_left <= 0.0:
		stamina = clampf(stamina + dt * (-30.0 if running else 19.0), 0, 100)
	var before: = player.position
	var speed: = physics_tuning.run_speed if running else physics_tuning.walk_speed
	if dodge_left > 0.0:
		direction = dodge_heading
		speed = physics_tuning.run_speed * 1.65
	player.dodge_effect = 0.0 if reduced_motion else clampf(dodge_left / 0.25, 0.0, 1.0)
	player.dodge_vector = dodge_heading
	var grip: float = $Terrain.grip(player.position, physics_tuning.wet_grip, physics_tuning.grass_grip)
	var attack_drag: = 0.55 if attack_preparation > 0.0 else 0.8 if player.recovery > 0.0 else 1.0
	player.step(direction, speed * (0.68 if slow > 0 else 1.0) * attack_drag, dt, grip)
	update_mall_threshold()
	if is_instance_valid(dog):
		dog.advance(dt, player, $Terrain)
		if mall_floor() == 0 and not state.get("blanket_sniffed", false) and dog.position.distance_to(Vector2(1260, 704)) < 76:
			state.blanket_sniffed = true
			dog.react("Farejar")
			save_game()
	$Terrain.follow_player(player.position)
	player.z_index = $Terrain.player_draw_order(player.position)
	var indoors: bool = $Terrain.sheltered_at(player.position)
	bruma_exposure = move_toward(bruma_exposure, 1.0 if not indoors and weather.fog > 0.27 and state.region > 0 else 0.0, dt * (0.055 if not indoors else 0.25))
	weather.exposure_pressure = bruma_exposure
	if bruma_exposure > 0.65:
		stamina = minf(stamina, lerpf(100.0, 62.0, smoothstep(0.65, 1.0, bruma_exposure)))
	if player.foot_planted:
		if running:
			noise_at = player.position
			noise_until = elapsed + 0.65
		sound.footstep(indoors, running, $Terrain.surface_wetness > 0.35, (state.region == 2 and $Terrain.roofs[1].inside) or mall_floor() >= 0 or (state.region == 6 and player.position.y > 518 and player.position.y < 564))
		if grip < 1.0 and not indoors:
			var flecks: = HitFX.new()
			flecks.position = player.position
			flecks.footstep = true
			effects.add_child(flecks)
	lookahead = lookahead.lerp(player.get_real_velocity().limit_length(speed) / speed * physics_tuning.camera_lookahead, 
		1.0 - exp( - dt * 8.0))
	focus_time = move_toward(focus_time, 0.0, dt * (5.0 if direction != Vector2.ZERO else 1.0))
	var framing: = (dialogue_focus - player.position).limit_length(48.0) * minf(focus_time, 1.0) * 0.5
	camera.position = player.position + (Vector2.ZERO if reduced_motion else lookahead + framing)
	weather.camera_origin = camera.position
	shake = move_toward(shake, 0.0, dt * 5.0)
	camera.offset = Vector2.ZERO if reduced_motion else Vector2(sin(elapsed * 91.0), cos(elapsed * 71.0)) * shake * physics_tuning.camera_shake * (shake_level * 0.5)
	update_interaction()
	update_contextual_hint(dt)
	if attack_requested:
		attack_requested = false
		if swing <= 0.0 and attack_preparation <= 0.0 and stamina >= (22.0 if state.weapon == 1 else 16.0):
			attack_heading = player.face
			attack_preparation = 0.19 if state.weapon == 1 else 0.1
			player.windup = attack_preparation
	if mall_floor() < 0 and hospital_floor() == 0 and apartment_floor() == 0 and not pap_showcase:
		update_defence_training()
		combat(dt, running)
	for actor in actors:
		if actor.visible:
			actor.z_index = $Terrain.player_draw_order(actor.position)
	if station_searching() and elapsed >= station_cue_at:
		var distance: = player.position.distance_to(STATION_REPEATER)
		if distance < 360.0:
			sound.station_cadence(lerpf(-6.0, -24.0, distance / 360.0))
			station_cue_at = elapsed + lerpf(1.7, 4.0, distance / 360.0)
	if state.region == 2 and hospital_powered() and hospital_floor() == 1 and mall_floor() < 0 and key("phone_heard") not in state.loot and elapsed >= phone_next_ring:
		phone_next_ring = elapsed + 8.0
		sound.signal_cue(-10.0)
		if subtitle_time <= 0:
			caption = "Telefone interno · corredor do piso 1"
			caption_time = 2.4
	update_map_discoveries()
	if not arrival_line.is_empty() and elapsed >= arrival_line_at and subtitle_time <= 0.0 and safe_to_autosave():
		say(arrival_line, 8.5)
	sound.update_score(dt, subtitle_time > 0.0, hurt > 0.0 or not hazards.is_empty(), indoors)
	$Terrain.show_forward_gate(can_advance_on_foot())
	update_travel_gate(before)
	if leaving:
		return
	update_atmosphere(dt)
	update_bruma_echo(dt)
	update_ambient_events(dt)
	sound.set_rain(weather.storm, indoors, dt)
	sound.update_generator(dt, state.region == 2 and hospital_powered(), player.position.distance_to(Terrain.GENERATOR))
	sound.update_campfire(dt, not indoors and is_instance_valid(camp_light), player.position.distance_to(Vector2(615, 698)))
	save_timer += dt
	if save_timer > 16:
		if safe_to_autosave():
			save_game()
		else:
			save_timer = 15.0
	hud.queue_redraw()

func safe_to_autosave() -> bool:
	if not at_travel_floor():
		return true
	if hurt > 0.0:
		return false
	for actor in actors:
		if actor.hp > 0 and not actor.friendly() and actor.awareness >= 0.45 and actor.position.distance_squared_to(player.position) < 150.0 * 150.0:
			return false
	return not hazards.any( func(hazard): return hazard.damage > 0 and player.position.distance_squared_to(hazard.at) < 110.0 * 110.0)

func update_contextual_hint(dt: float) -> void :
	if not contextual_hints or defence_step >= 0 or not safe_to_autosave():
		hint_idle = 0.0
		hint_text = ""
		return
	var goal: = navigation_target()
	var distance: = player.position.distance_to(goal)
	if goal != hint_goal or distance + 24.0 < hint_best_distance:
		hint_goal = goal
		hint_best_distance = distance
		hint_idle = 0.0
		hint_text = ""
		return
	hint_idle += dt
	var opening_objective: bool = state.region == 0 and (opening_memory_pending() or radio_check_pending())
	if hint_idle < (10.0 if opening_objective else 19.0):
		return
	if not nearest.is_empty() and nearest.at == goal:
		hint_text = localized_words("Usa %s junto ao objetivo.") % controls.prompt("interact")
	elif opening_memory_pending():
		hint_text = "Aproxima-te da mesa para sintonizar o rádio com o Miguel."
	elif radio_check_pending():
		hint_text = "Aproxima-te do rádio para procurar a frequência do Miguel."
	elif state.region == 4 and state.stage == 0:
		hint_text = "Sai da estrada pelo lado sul. O Tomé está na clareira, junto à fogueira."
	elif state.region == 2 and state.stage == 2 and goal == Terrain.FUEL_STOP:
		hint_text = localized_words("A bomba fica a sul da estrada. Mantém %s premido para encher o bidão.") % controls.prompt("interact")
	elif goal == Terrain.DISTRICT_EXIT.get_center():
		hint_text = "Segue a rua de serviço para leste."
	elif goal == Terrain.BRANCH_EXIT.get_center():
		hint_text = "Segue o trilho junto ao muro sul até à saída de serviço."
	elif goal == Terrain.EAST_TRAVEL_GATE.get_center():
		hint_text = "Segue a estrada até à passagem a leste."
	elif shows_objective_route():
		hint_text = localized_words("Abre o mapa com %s e segue a linha verde.") % controls.prompt("map")
	else:
		hint_text = exploration_clue()

func update_bruma_echo(dt: float) -> void:
	bruma_echo_cooldown = maxf(0.0, bruma_echo_cooldown - dt)
	if bruma_echo_region != state.region:

		bruma_echo_region = state.region
		bruma_echo_index = 0
		bruma_echo_cooldown = 8.0
	if bruma_echo_cooldown > 0.0 or bruma_exposure < 0.78:
		return
	if not at_travel_floor() or subtitle_time > 0.0 or caption_time > 0.0 or not nearest.is_empty():
		return
	if not BRUMA_ECHOES.has(state.region):
		return
	var echoes: Array = BRUMA_ECHOES[state.region]
	if echoes.is_empty():
		return
	var echo_index: int = bruma_echo_index % echoes.size()
	var message: String = str(echoes[echo_index])
	bruma_echo_index += 1
	bruma_echo_cooldown = 28.0
	caption = "A Bruma · " + message
	caption_time = 3.8
	sound.signal_cue(-18.0)
	if not state.has("bruma_echoes"):
		state.bruma_echoes = []
	var already_recorded: bool = state.bruma_echoes.any(func(entry): return int(entry.get("region", -1)) == state.region and int(entry.get("index", -1)) == echo_index)
	if not already_recorded:
		state.bruma_echoes.append({"region": state.region, "index": echo_index, "text": message})
		award_achievement("echoes")
		refresh_collection()
		save_game()

func update_ambient_events(dt: float) -> void:
	ambient_event_cooldown = maxf(0.0, ambient_event_cooldown - dt)
	if ambient_event_region != state.region:
		ambient_event_region = state.region
		ambient_event_index = 0
		ambient_event_cooldown = 18.0
	if ambient_event_cooldown > 0.0 or not at_travel_floor():
		return
	if subtitle_time > 0.0 or caption_time > 0.0 or not nearest.is_empty() or not AMBIENT_EVENTS.has(state.region):
		return
	var events: Array = AMBIENT_EVENTS[state.region]
	if events.is_empty():
		return
	var event_text: String = str(events[ambient_event_index % events.size()])
	ambient_event_index += 1
	ambient_event_cooldown = 34.0 + float(state.region % 4) * 7.0
	caption = "AMBIENTE · " + event_text
	caption_time = 3.2
	sound.signal_cue(-23.0)

func advance_clock(minutes: float) -> void :
	var total: = float(state.minute) + minutes
	state.day += floori(total / MINUTES_PER_DAY)
	state.minute = fposmod(total, MINUTES_PER_DAY)

func update_atmosphere(dt: float = 0.0) -> void :
	var minute: float = state.minute
	var sun_up: = smoothstep(DAWN_START, DAY_START, minute)
	var sun_down: = 1.0 - smoothstep(DUSK_START, NIGHT_START, minute)
	daylight = sun_up * sun_down
	var sunrise: = 4.0 * sun_up * (1.0 - sun_up)
	var sunset: = 4.0 * sun_down * (1.0 - sun_down)
	var warm_region: bool = state.region in [0, 3, 4]
	var palette: = Color("#fff4dc") if warm_region else Color("#e7f1e9")
	var night: = Color("#475772") if warm_region else Color("#3d4d69")
	var underground: bool = state.region in [6, 9, 10, 13] or mall_floor() == 0
	var sky: = night.lerp(palette, daylight)
	sky = sky.lerp(Color("#eac2a3"), sunrise * 0.32)
	sky = sky.lerp(Color("#e7a675"), sunset * 0.47)
	if underground:
		sky = Color("#576475")
	elif state.region == 0 and state.stage >= 2:
		sky = sky.lerp(Color("#71859e"), 0.22)
	$Atmosphere.color = sky
	if minute >= DAWN_START and minute < DAY_START:
		phase_name = "Amanhecer"
	elif minute >= DAY_START and minute < DUSK_START:
		phase_name = "Dia"
	elif minute >= DUSK_START and minute < NIGHT_START:
		phase_name = "Anoitecer"
	else:
		phase_name = "Noite"
	weather.visible = graphical > 0
	weather.set_process(weather.visible)
	weather.reduced_motion = reduced_motion
	$Terrain.landscape.reduced_motion = reduced_motion
	var wet_region: bool = state.region in [1, 3, 7, 11]
	var rain_band: = smoothstep(0.18, 0.75, (sin((minute - 275.0) * TAU / 1440.0) + 1.0) * 0.5)
	var rain: = (0.28 + rain_band * 0.64 if wet_region else maxf(0.0, rain_band - 0.82) * 0.85)
	if underground:
		rain = 0.0
	var morning_mist: = smoothstep(200.0, 340.0, minute) * (1.0 - smoothstep(410.0, 545.0, minute)) * 0.48
	var mist: = morning_mist + (0.28 if state.region in [3, 4, 7, 8] else 0.08)
	weather.storm = rain
	weather.wind = 0.65 + float(state.region % 4) * 0.17 + rain * 0.38
	$Terrain.set_water_effects(floor_reflections and graphical > 0, rain, not reduced_motion, dt)
	weather.fog = 0.0 if underground else mist
	weather.sheltered = $Terrain.sheltered_at(player.position)
	weather_name = "Subsolo" if underground else "Chuva forte" if rain > 0.65 else "Chuva miúda" if rain > 0.16 else "Neblina" if mist > 0.22 else "Céu limpo"
	$Atmosphere.color = $Atmosphere.color.lerp(Color("#a7c3d0"), rain * 0.22)
	lamp.position = player.position + player.face * 38.0
	lamp.rotation = player.face.angle()
	lamp.energy = lerpf(1.38, 0.62, 0.0 if underground else daylight) if torch else 0.0
	lamp.shadow_enabled = graphical > 0
	for fixture in world_lights:
		fixture.energy = 0.2 + (1.0 - daylight) * 0.68
	for fixture in street_lights:
		fixture.energy = (1.0 - daylight) * 0.74 if state.region == 0 and state.stage < 2 else (1.0 - daylight) * 0.27 if fixture == street_lights[0] and state.region != 0 else 0.0
		fixture.shadow_enabled = graphical > 0
	if camp_light != null:
		var pulse_amount: = 0.0 if reduced_motion else sin(elapsed * 9.0) * 0.065 + sin(elapsed * 13.0) * 0.025
		camp_light.energy = 0.4 + (1.0 - daylight) * 0.72 + pulse_amount
		camp_light.shadow_enabled = graphical > 0
	if state.region == 1:
		entry_light.energy = lerpf(0.84, 0.22, daylight) + weather.storm * 0.18
	if state.region == 2:
		var indoors: bool = $Terrain.roofs[1].inside
		var powered: = hospital_powered()
		if indoors and not hospital_powered():
			$Atmosphere.color = $Atmosphere.color.lerp(Color("#435267"), 0.6)
		entry_light.energy = lerpf(0.89, 0.34, daylight) if powered and hospital_floor() == 0 else 0.0
		reserve_light.energy = 0.49 if indoors and not powered else 0.0
		var active_sectors: = 0
		for i in range(hospital_lights.size()):
			var age: = elapsed - hospital_started_at - float(i) * 0.45
			var intensity: = 0.38 if i == 3 else 0.92
			hospital_lights[i].energy = intensity * smoothstep(0.0, 0.28, age) if indoors and powered else 0.0
			if hospital_lights[i].energy > 0.24:
				active_sectors += 1
		$Terrain.set_hospital_sign_power(active_sectors)
	if state.region == 0:
		home_light.energy = 0.1 if state.stage >= 2 else 0.65
		sound.opening_quiet = state.stage >= 2
	$Terrain.set_daylight(daylight)
	var sun_path: = clampf(inverse_lerp(DAWN_START, NIGHT_START, minute), 0.0, 1.0)
	$Terrain.landscape.set_sun(sun_path, daylight * (1.0 - rain * 0.65))


func spawn_dog() -> void :
	if not state.get("dog_adopted", false) or is_instance_valid(dog): return
	dog = Dog.new()
	add_child(dog)
	dog.z_index = player.get_parent().z_index + 1
	dog.position = player.position

func open_companion() -> void :
	if bag and is_instance_valid(dog):
		bag = false
		open_inspection({"kind": "dog", "selection": 0})

func adopt_dog() -> void :
	if inspected_item.get("kind") != "dog_found" or inspected_item.get("id", "") != state.get("dog_car", "") or state.get("dog_adopted", false):
		return
	if not state.get("dog_adopted", false):
		state.dog_adopted = true
		state.dog_food = int(state.get("dog_food", 0)) + 3
		spawn_dog()
		save_game()
	start_dog_naming()

func dog_name() -> String:
	return str(state.get("dog_name", "Bravio"))

func companion_access_hint() -> String:
	return "Mochila (%s) → Companheiro (%s)" % [controls.prompt("bag"), controls.prompt("interact")]

func start_dog_naming() -> void :
	open_inspection({"kind": "dog_name"})
	hud.show_name_editor(dog_name())

func finish_dog_naming(value: String, confirmed: bool) -> void :
	hud.close_name_editor()
	if confirmed:
		var cleaned: = value.strip_edges().left(24)
		state.dog_name = "Bravio" if cleaned.is_empty() else cleaned
		dog.react("Carinho")
		save_game()
	open_inspection({"kind": "dog", "selection": 0})

func dog_command(index: int) -> void :
	if not is_instance_valid(dog): return
	if index == 5:
		start_dog_naming()
		return
	var choice: String = DOG_COMMANDS[index]
	var message: = ""
	match index:
		0: message = dog_name() + " encosta a cabeça à tua mão."
		1:
			if int(state.get("dog_food", 0)) <= 0:
				message = "Procura ração nos sacos das bagageiras."
			else:
				state.dog_food -= 1
				message = dog_name() + " come uma porção e abana a cauda."
				save_game()
		2: message = dog_name() + " dá um salto."
		3:
			var closest: = 290.0
			for actor in actors:
				var distance: float = actor.position.distance_to(player.position)
				if actor.visible and actor.hp > 0 and distance < closest:
					dog.target = actor
					closest = distance
			message = dog_name() + " segue " + dog.target.title + "." if is_instance_valid(dog.target) else "Não há ninguém por perto."
		4:
			dog.target = null
			message = dog_name() + " volta para junto de ti."
	dog.react(choice)
	inspected_item.clear()
	caption = message
	caption_time = 2.4

func update_interaction() -> void :
	var previous: Variant = nearest.get("id")
	nearest = {}
	var best: = INF
	var target: = navigation_target()
	var player_position := player.position
	var current_mall_floor := mall_floor()
	var current_apartment_floor := apartment_floor()
	var current_hospital_floor := hospital_floor()
	var reveal_markers := reveals_map_markers()
	for entry in points:
		var speaker: Variant = entry.get("speaker")
		if is_instance_valid(speaker):
			entry.at = speaker.position
			entry.marker.position = entry.at
		var visible: bool = entry.enabled.call()
		if current_mall_floor >= 0 and not str(entry.id).begins_with("mall_"):
			visible = false
		if current_apartment_floor == 1 and entry.id not in ["stairs_flat_down", "cups", "home", "radio", "clue", "doc"]:
			visible = false
		if current_hospital_floor > 0 and entry.id not in ["stairs_up", "stairs_down", "ward_phone", "operating_room", "xray", "ward"]:
			visible = false
		var at: Vector2 = entry.at
		if visible and entry.id == "radio_hospital":
			visible = Terrain.HOSPITAL.has_point(player_position) and not has_cover(player_position, at, 1)
		entry["available"] = visible and (entry.symbol or entry.has("car_body"))
		var item: Node2D = entry.item
		if item != null:
			item.visible = item_present(entry.id)
		var show_marker: bool = reveal_markers or player_position.distance_squared_to(at) < 105.0 * 105.0
		entry.marker.visible = visible and entry.symbol and item == null and show_marker
		var is_goal: bool = at == target
		var marker_pulse: float = 1.0 + (0.10 + 0.04 * sin(elapsed * 3.2)) if is_goal and not reduced_motion else 1.0
		entry.marker.color = Color("#86e5e9") if is_goal else Color("#e9a44c")
		entry.marker.scale = Vector2.ONE * ((1.22 if is_goal else 1.0) * marker_pulse)
		if not visible:
			continue
		var offset: Vector2 = at - player_position
		if entry.has("car_body"):
			var body: Rect2 = entry.car_body
			offset = player_position.clamp(body.position, body.end) - player_position
		var retained: bool = previous == entry.id
		var reach: = 38.0 if entry.id == "radio" else 60.0
		reach += 4.0 if retained else 0.0
		if offset.length_squared() >= reach * reach:
			continue
		var distance := offset.length()
		if (str(entry.id).begins_with("branch_") or str(entry.id).begins_with("district_")) and has_cover(player.position, entry.at, 1):
			continue
		var score: = distance + 9.0 * (1.0 - player.face.dot(offset.normalized())) * smoothstep(0.0, 20.0, distance)
		if entry.at == target and distance <= 44.0:
			score -= 7.0
		if retained:
			score -= 4.0
		if score < best:
			nearest = entry
			best = score
	if deciding and (nearest.is_empty() or nearest.id not in ["choice", "O_Carteiro_Mensageiro_Local"]):
		deciding = false

func on_joy_connection_changed(device: int, connected: bool) -> void :
	if connected:
		return
	var fueling: = fuel_hold_inputs.has("pad_%d" % device)
	fuel_hold_inputs.erase("pad_%d" % device)
	if controls.pad_device != device:
		return
	var using_pad: = controls.pad_active or fueling
	controls.pad_active = false
	controls.pad_device = -1
	pad_test_axes.fill(0.0)
	pad_test_back_at = 0
	pad_test_input = ""
	if not using_pad or menu or paused or not is_instance_valid(player) or state.hp <= 0 or not state.ending.is_empty():
		return
	close_radio_channel()
	stop_player_input()
	paused_for_controller = true
	paused = true

func stop_player_input() -> void:
	fuel_hold_inputs.clear()
	sprint_latched = false
	queued_defence = ""
	attack_requested = false
	player.drive = Vector2.ZERO
	player.velocity = Vector2.ZERO

func resume_play() -> void :
	paused_for_controller = false
	paused_for_focus = false
	paused = false

func _input(event: InputEvent) -> void :
	controls.track_input(event)
	if handle_fuel_hold(event):
		get_viewport().set_input_as_handled()
		return
	if testing_gamepad:
		if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B:
			pad_test_back_at = Time.get_ticks_msec() + 700 if event.pressed else 0
		if event is InputEventJoypadButton and event.pressed:
			var action: = controls.pad_action(event.button_index)
			var title: String = controls.LABELS.get(action, controls.PAD_LABELS.get(action, "Sem ação atribuída"))
			pad_test_input = "%s  ·  %s" % [controls.pad_button_label(event.button_index), title]
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			testing_gamepad = false
			get_viewport().set_input_as_handled()
		elif event is InputEventJoypadMotion and event.axis in range(pad_test_axes.size()):
			pad_test_axes[event.axis] = clampf(event.axis_value, -1.0, 1.0)
			get_viewport().set_input_as_handled()
		return
	var pad_press: bool = event is InputEventJoypadButton and event.pressed
	var pad_action: = controls.pad_action(event.button_index) if pad_press else ""
	if editing_controls and editing_gamepad and not rebinding.is_empty():
		if pad_press:
			var action: = rebinding
			var status: = controls.bind_pad(action, event.button_index)
			rebinding = ""
			binding_message = "Guardado: %s" % controls.pad_label(action) if status == OK else "Não foi possível guardar o botão."
			hud.refresh()
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			rebinding = ""
			binding_message = "Alteração cancelada."
			get_viewport().set_input_as_handled()
		return
	if pad_press and (menu or paused or options or confirm or demo_menu or editing_controls) and not achievements_open:
		if event.button_index == JOY_BUTTON_B:
			if not rebinding.is_empty():
				rebinding = ""
				binding_message = "Alteração cancelada."
			else:
				var back: = InputEventKey.new()
				back.pressed = true
				back.physical_keycode = KEY_ESCAPE
				_unhandled_key_input(back)
			get_viewport().set_input_as_handled()
			return
		if event.button_index == JOY_BUTTON_A and rebinding.is_empty() and hud.confirm_menu_button():
			get_viewport().set_input_as_handled()
			return
	if inspected_item.get("kind") == "dog_name":
		if event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]:
			finish_dog_naming(hud.dog_edit.text, event.keycode != KEY_ESCAPE)
			get_viewport().set_input_as_handled()
		elif pad_action == "interact" or is_pad_back(pad_action):
			finish_dog_naming(hud.dog_edit.text, pad_action == "interact")
			get_viewport().set_input_as_handled()
		return
	if not radio_channel.is_empty():
		if (event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE) or is_pad_back(pad_action):
			close_radio_channel()
			get_viewport().set_input_as_handled()
		elif pad_press and radio_panel.handle_pad(pad_action):
			get_viewport().set_input_as_handled()
		return
	if not editing_controls or rebinding.is_empty() or not event is InputEventKey or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode == KEY_ESCAPE:
		rebinding = ""
		binding_message = "Alteração cancelada."
	elif not controls.allowed(event.physical_keycode):
		binding_message = "Escolhe outra tecla. Esc, Tab e as setas estão reservadas."
	else:
		var action: = rebinding
		var status: = controls.bind(action, event.physical_keycode)
		rebinding = ""
		binding_message = "Guardado: %s" % controls.label(action) if status == OK else "A tecla mudou, mas não foi possível guardar."
	hud.refresh()

func _unhandled_input(event: InputEvent) -> void :
	if not radio_channel.is_empty():
		return
	if bag and inspected_item.is_empty() and not paused and not achievements_open and event is InputEventMouseButton and event.pressed:
		hud.bag_pointer(event.position, event.button_index, event.double_click)
		get_viewport().set_input_as_handled()
		return
	if achievements_open and event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT:
				hud.turn_achievement_page(-1)
			JOY_BUTTON_DPAD_RIGHT:
				hud.turn_achievement_page(1)
			JOY_BUTTON_DPAD_UP:
				hud.turn_achievement_filter(-1)
			JOY_BUTTON_DPAD_DOWN:
				hud.turn_achievement_filter(1)
			JOY_BUTTON_B:
				achievements_open = false
			_:
				return
		get_viewport().set_input_as_handled()
		return
	if achievements_open and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			hud.turn_achievement_page(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_LEFT and hud.click_achievement_page(event.position):
			get_viewport().set_input_as_handled()
			return
	if event is InputEventJoypadButton and event.pressed and not menu and not editing_controls:
		var action: = controls.pad_action(event.button_index)
		if inspected_item.get("kind") == "pharmacy_crates":
			action = {"interact": "choice_a", "attack": "choice_b", "inspect": "interact", "dodge": "back"}.get(action, action)
		elif deciding:
			action = {"interact": "choice_a", "attack": "choice_b"}.get(action, action)
		elif inspected_item.get("kind") == "archive_memory":
			action = {"attack": "choice_a", "torch": "choice_b", "dodge": "back"}.get(action, action)
		elif ( not inspected_item.is_empty() or bag or journal or map_open) and is_pad_back(action):
			action = "back"
		if inspected_item.get("kind") == "comparison" and action in ["prev", "next"]:
			select_timeline_record(int(action == "next"))
			get_viewport().set_input_as_handled()
			return
		if action != "":
			var key: = InputEventKey.new()
			key.pressed = true
			key.physical_keycode = KEY_ESCAPE if action in ["pause", "back"] else controls.key_for(action)
			_unhandled_key_input(key)
			get_viewport().set_input_as_handled()
		return
	if not event is InputEventMouseButton or not event.pressed:
		return
	if menu or paused or leaving or state.hp <= 0 or state.ending != "":
		return
	if event.button_index == MOUSE_BUTTON_LEFT and inspected_item.get("kind") == "central_receiver":
		for i in range(4):
			if hud.receiver_button(i).has_point(event.position): radio_dial(i)
		get_viewport().set_input_as_handled()
		return
	if event.button_index == MOUSE_BUTTON_LEFT and inspected_item.get("kind") == "workshop_offer":
		if hud.memory_button(0).has_point(event.position): buy_workshop_upgrade()
		elif hud.memory_button(1).has_point(event.position): inspected_item.clear()
		get_viewport().set_input_as_handled()
		return
	if event.button_index == MOUSE_BUTTON_LEFT and inspected_item.get("kind") in ["opening_memory", "archive_memory"]:
		hud.click_memory(event.position)
		get_viewport().set_input_as_handled()
		return
	if inspected_item.get("kind") in ["dog", "dog_found"] and event.button_index == MOUSE_BUTTON_LEFT:
		for i in range(1 if inspected_item.kind == "dog_found" else DOG_COMMANDS.size()):
			if hud.dog_button(i).has_point(event.position):
				if inspected_item.kind == "dog_found": adopt_dog()
				else: dog_command(i)
				break
		get_viewport().set_input_as_handled()
		return
	if inspected_item.get("kind") == "apartment_lift":
		if event.button_index == MOUSE_BUTTON_LEFT and hud.fuel_button_rect().has_point(event.position):
			pry_apartment_lift()
			get_viewport().set_input_as_handled()
		return
	if inspected_item.get("kind") == "salvage_inside" and event.button_index == MOUSE_BUTTON_LEFT:
		var hit: = false
		for i in range(visible_finds().size()):
			if hud.find_rect(inspected_item, i).has_point(event.position):
				collect_visible_find(i)
				hit = true
				break
		if hit:
			get_viewport().set_input_as_handled()
			return
		if inspected_item.id == "mall_case":
			pass
		elif hud.cabin_switch_rect().has_point(event.position):
			switch_cabin_view()
		else:
			for slot in (range(5, 8) if inspected_item.slot >= 5 else range(5)):
				if hud.cabin_zone(slot).has_point(event.position):
					search_cabin_slot(slot)
					break
		get_viewport().set_input_as_handled()
		return
	if inspected_item.get("kind") == "salvage" and event.button_index == MOUSE_BUTTON_LEFT:
		if hud.pick_confirm_rect().grow(10).has_point(event.position) or (event.position - hud.pick_center()).length() <= hud.pick_radius() + 22.0:
			pick_action(0)
		get_viewport().set_input_as_handled()
		return
	if inspected_item.is_empty():
		if map_open and hud.click_map(event.position, event.button_index):
			get_viewport().set_input_as_handled()
		elif journal and event.button_index == MOUSE_BUTTON_LEFT and hud.click_journal(event.position):
			get_viewport().set_input_as_handled()
		return
	if inspected_item.kind == "pharmacy_crates" and event.button_index == MOUSE_BUTTON_LEFT:
		for i in range(PHARMACY_CRATES.size()):
			if hud.crate_button_rect(i).has_point(event.position):
				select_pharmacy_crate(i)
				get_viewport().set_input_as_handled()
				break
		return
	if inspected_item.kind == "fuel_scene":
		if event.button_index == MOUSE_BUTTON_LEFT and hud.fuel_button_rect().has_point(event.position):
			advance_fuel_scene()
			get_viewport().set_input_as_handled()
		return
	if inspected_item.kind == "comparison":
		if event.button_index == MOUSE_BUTTON_LEFT and inspected_item.get("xray", false) and hud.evidence_xray_button().has_point(event.position):
			open_inspection(HOSPITAL_XRAY.merged({"return_to_comparison": true}))
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			for record in range(2):
				if hud.evidence_record_button(record).has_point(event.position):
					select_timeline_record(record)
					get_viewport().set_input_as_handled()
					break
		return
	if inspected_item.kind in INSPECTION_SIDES and event.button_index == MOUSE_BUTTON_LEFT:
		var side_button: Rect2 = hud.phone_mode_button() if inspected_item.kind == "phone" else hud.record_mode_button()
		if side_button.has_point(event.position):
			toggle_inspection_side()
			get_viewport().set_input_as_handled()
			return
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			change_zoom(0.25)
		MOUSE_BUTTON_WHEEL_DOWN:
			change_zoom(-0.25)
		_:
			return
	get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void :
	if inspected_item.get("kind") == "dog_name": return
	if not radio_channel.is_empty():
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var keycode: int = event.physical_keycode
	if paused_for_controller and paused and not options and not controls_guide and not editing_controls:
		if keycode == KEY_ESCAPE:
			resume_play()
		return
	if keycode == controls.key_for("achievements") and not menu and not paused and state.hp > 0 and state.ending == "" and inspected_item.is_empty():
		achievements_open = not achievements_open
		achievement_page = 0
		achievement_filter = 0
		return
	if achievements_open:
		if keycode == KEY_ESCAPE:
			achievements_open = false
		elif keycode in [KEY_LEFT, controls.key_for("prev")]:
			hud.turn_achievement_page(-1)
		elif keycode in [KEY_RIGHT, controls.key_for("next")]:
			hud.turn_achievement_page(1)
		elif keycode in [KEY_UP, KEY_DOWN]:
			hud.turn_achievement_filter(1 if keycode == KEY_DOWN else -1)
		return
	if keycode == KEY_TAB and subtitle_time > 0.0 and inspected_item.is_empty() and not menu:
		voice.cancel()
		subtitle_time = 0.0
		return
	if not inspected_item.is_empty():
		if inspected_item.kind == "central_receiver":
			if keycode == KEY_ESCAPE: inspected_item.clear()
			elif keycode in [KEY_LEFT, controls.key_for("prev")]: radio_dial(0)
			elif keycode in [KEY_RIGHT, controls.key_for("next")]: radio_dial(1)
			elif keycode == controls.key_for("interact"): radio_dial(2)
			elif keycode == controls.key_for("inspect"): radio_dial(3)
			return
		if inspected_item.kind == "workshop_offer":
			if keycode == KEY_ESCAPE: inspected_item.clear()
			elif keycode == controls.key_for("interact"): buy_workshop_upgrade()
			return
		if inspected_item.kind in ["dog", "dog_found"]:
			if keycode == KEY_ESCAPE: inspected_item.clear()
			elif keycode == controls.key_for("interact"):
				if inspected_item.kind == "dog_found": adopt_dog()
				else: dog_command(inspected_item.selection)
			elif inspected_item.kind == "dog" and keycode in [KEY_LEFT, KEY_RIGHT, controls.key_for("prev"), controls.key_for("next")]:
				inspected_item.selection = posmod(int(inspected_item.selection) + (-1 if keycode in [KEY_LEFT, controls.key_for("prev")] else 1), DOG_COMMANDS.size())
			return
		if inspected_item.kind in ["opening_memory", "archive_memory"]:
			if keycode == controls.key_for("interact"):
				advance_memory()
			elif inspected_item.kind == "archive_memory":
				if keycode in [controls.key_for("choice_a"), controls.key_for("choice_b")]:
					resolve_archive_memory(keycode == controls.key_for("choice_b"))
				elif keycode == KEY_ESCAPE:
					inspected_item.clear()
			return
		if inspected_item.kind == "salvage_inside":
			if keycode == KEY_ESCAPE:
				inspected_item.clear()
			elif inspected_item.id != "mall_case" and keycode == controls.key_for("inspect"):
				switch_cabin_view()
			elif inspected_item.id != "mall_case" and keycode in [controls.key_for("prev"), controls.key_for("next"), KEY_LEFT, KEY_RIGHT]:
				var direction: = -1 if keycode in [controls.key_for("prev"), KEY_LEFT] else 1
				select_cabin_slot(posmod(int(inspected_item.slot) + direction, CABIN_SLOTS.size()))
			elif keycode == controls.key_for("interact"): take_salvage()
			return
		if inspected_item.kind == "salvage":
			if keycode == KEY_ESCAPE: inspected_item.clear()
			elif keycode == controls.key_for("interact"): pick_action(0)
			return
		if inspected_item.kind == "apartment_lift":
			if keycode == controls.key_for("interact"):
				pry_apartment_lift()
			return
		if inspected_item.has("return_pocket") and keycode in [KEY_ESCAPE, controls.key_for("inspect")]:
			open_inspection(inspected_item.return_pocket)
			return
		if keycode == KEY_ESCAPE or keycode == controls.key_for("inspect"):
			if inspected_item.get("return_to_comparison", false):
				open_evidence_comparison()
			else:
				inspected_item.clear()
		elif inspected_item.kind == "comparison":
			if keycode in [controls.key_for("prev"), controls.key_for("next")]:
				select_timeline_record(int(keycode == controls.key_for("next")))
				return
			if keycode == controls.key_for("interact") and inspected_item.get("xray", false):
				open_inspection(HOSPITAL_XRAY.merged({"return_to_comparison": true}))
		elif keycode == controls.key_for("interact") and inspected_item.kind in INSPECTION_SIDES:
			toggle_inspection_side()
		elif inspected_item.kind == "pharmacy_crates":
			var keys: = [controls.key_for("choice_a"), controls.key_for("choice_b"), controls.key_for("interact")]
			var index: = keys.find(keycode)
			if index >= 0:
				select_pharmacy_crate(index)
		elif keycode == controls.key_for("interact") and inspected_item.kind == "fuel_scene":
			advance_fuel_scene()
		elif keycode == controls.key_for("next"):
			change_zoom(0.25)
		elif keycode == controls.key_for("prev"):
			change_zoom(-0.25)
		return
	if keycode == KEY_ESCAPE:
		if controls_guide:
			controls_guide = false
		elif editing_controls:
			rebinding = ""
			editing_controls = false
		elif options or confirm:
			options = false
			cancel_start_confirmation()
		elif rehearsal_menu:
			rehearsal_menu = false
		elif demo_menu:
			demo_menu = false
		elif map_open:
			map_open = false
		elif bag:
			bag = false
		elif journal:
			journal = false
		elif deciding:
			deciding = false
		elif not menu and (state.hp <= 0 or state.ending != "" or not pap_result.is_empty()):
			return_to_menu()
		elif not menu:
			if paused:
				resume_play()
			else:
				paused = true
		return
	if menu or paused or leaving or state.hp <= 0 or state.ending != "" or not pap_result.is_empty():
		return
	if map_open:
		if keycode in [controls.key_for("prev"), controls.key_for("next")]:
			hud.change_map_zoom(1 if keycode == controls.key_for("next") else -1)
			return
		if keycode == controls.key_for("map"):
			map_open = false
		elif keycode == controls.key_for("interact"):
			place_map_pin(player.position)
		elif keycode == controls.key_for("inspect"):
			clear_map_pin()
		return
	if keycode == controls.key_for("run") and sprint_toggle and not (bag or journal or map_open or deciding):
		sprint_latched = not sprint_latched
		return
	if bag and keycode == controls.key_for("interact"):
		open_companion()
		return
	if journal and keycode == controls.key_for("interact"):
		open_evidence_comparison()
		return
	if (bag or journal) and keycode not in [controls.key_for("bag"), controls.key_for("journal"), 
			controls.key_for("map"), controls.key_for("prev"), controls.key_for("next"), 
			controls.key_for("inspect"), controls.key_for("heal") if bag else 0]:
		return
	if keycode == controls.key_for("interact"):
		update_interaction()
	if keycode == controls.key_for("interact") and not nearest.is_empty() and not deciding:
		sound.interaction_cue()
		dialogue_focus = nearest.at
		focus_time = 2.4
		nearest.use.call()
	elif keycode == controls.key_for("choice_a") and deciding:
		choose(1)
	elif keycode == controls.key_for("choice_b") and deciding:
		choose(2)
	elif keycode == controls.key_for("guard") and not deciding:
		request_defence("guard")
	elif keycode == controls.key_for("dodge") and not deciding:
		request_defence("dodge")
	elif keycode == controls.key_for("attack") and guard_left <= 0 and dodge_left <= 0:
		attack_requested = true
	elif keycode == controls.key_for("bag"):
		bag = not bag
		if bag:
			journal = false
			map_open = false
			refresh_collection()
	elif keycode == controls.key_for("inspect") and not map_open:
		if bag and not collection.is_empty():
			open_inspection(collection[collection_page])
		elif journal:
			var note: = journal_record(journal_page)
			if not note.is_empty():
				open_inspection(note)
		elif pickup_time > 0:
			open_inspection(pickup)
	elif keycode == controls.key_for("map"):
		map_open = true
		bag = false
		journal = false
	elif keycode == controls.key_for("journal"):
		journal = not journal
		if journal:
			bag = false
			map_open = false
			journal_page = last_journal_page()
	elif keycode == controls.key_for("prev"):
		if bag: collection_page = posmod(collection_page - 1, collection.size())
		elif journal: journal_page = maxi(0, journal_page - 1)
	elif keycode == controls.key_for("next"):
		if bag: collection_page = posmod(collection_page + 1, collection.size())
		elif journal: journal_page = mini(last_journal_page(), journal_page + 1)
	elif keycode == controls.key_for("torch"):
		torch = not torch
	elif keycode == controls.key_for("weapon"):
		if attack_preparation > 0.0:
			return
		state.weapon = 1 - int(state.weapon)
	elif keycode == controls.key_for("heal") and state.bandages > 0 and state.hp < 100:
		state.bandages -= 1
		state.hp = mini(100, state.hp + 40)
		say("Penso aplicado.")
		save_game()
	elif keycode == controls.key_for("save"):
		say("Progresso guardado." if save_game() == OK else "Não foi possível guardar.")


func evidence_art(index: int) -> String:
	match index:
		0: return "paper"
		3, 10, 14: return "radio"
		11: return "sample"
	return "paper"

func art_for_point(id: String) -> String:
	if id.begins_with("mall_note_"): return "paper"
	if id.begins_with("spare_") or id == "chore": return "key"
	if id.begins_with("relay") or id == "panel": return "relay"
	match id:
		"clue": return "box" if state.region == 1 else evidence_art(state.region)
		"school_card", "school_reply", "school_bag", "lab_register", "lab_morning", "lab_evening", "doc", "travel_find", "brothers_note", "radio_receipt", "copy_reply", "supply_reply", "empty_shelter", "ward", "triage_board": return "paper"
		"reunion": return "paper" if state.region == 4 else ""
		"station_log": return "box"
		"central_receiver", "school_radio": return "radio"
		"bench_tape": return "cassette"
		"xray": return "xray"
		"mall_cache": return ["parts", "bandage", "ration"][clampi(mall_floor(), 0, 2)]
		"keepsake": return "photo"
		"box", "triage", "district_cache": return "box"
		"district_log", "souto_case17": return "paper"
	return ""

func show_pickup(kind: String, title: String) -> void :
	pickup = {"kind": kind, "title": title, "detail": pickup_detail(kind, title)}
	pickup_time = 4.5
	refresh_collection()

func pickup_detail(kind: String, title: String) -> String:
	if title == region.evidence:
		return region.document
	if kind == "photo":
		return "Diogo e Miguel em Arouca, antes do acidente."
	if kind == "bandage":
		return "Um penso e peças que podes trocar com os comerciantes."
	if kind == "paper":
		return region.document
	return ""

func open_inspection(item: Dictionary) -> void :
	inspected_item = item.duplicate()
	inspect_zoom = 1.0
	inspection_started = float(Time.get_ticks_msec()) / 1000.0

func mall_floor() -> int:
	return clampi(int(state.get("mall_floor", -1)), -1, 2) if state.region == 2 else -1

func update_mall_threshold() -> void :
	if state.region != 2 or hospital_floor() != 0 or mall_floor() not in [-1, 1]:
		return
	var inside: = Terrain.MALL_ROOM.has_point(player.position)
	if inside == (mall_floor() == 1):
		return
	state.mall_floor = 1 if inside else -1
	$Terrain.mall_floor = state.mall_floor
	$Terrain.reveal_mall(inside, reduced_motion)
	sync_mall_lights()
	refresh_floor_actors()
	nearest = {}
	save_game()

func add_mall_notes() -> void :
	for index in MALL_NOTES.size():
		var note: Array = MALL_NOTES[index]
		var shop: Array = Terrain.MALL_SHOPS[note[0]][note[1]]
		var bounds: Rect2 = shop[1]
		var id: = "mall_note_%d" % index
		point(id, note[2], "Ler · " + str(note[3]), func(): read_mall_note(id, note, shop[0]), 
			func(): return mall_floor() == note[0] and bounds.has_point(player.position) and key(id) not in state.loot)

func visit_reopened_stop() -> void :
	var lines: = {
		0: "JOAQUIM — Voltámos a abrir a portinhola. Os recados que apareceram depois de partires estão no correio.", 
		1: "INÊS — Voltámos a abrir este balcão. Há um penso para quem regressar pela estrada.", 
		3: "CATARINA — Montámos uma mesa no exterior. Quem chegar agora pode deixar aqui os nomes da família.", 
	}
	if key("revisit_help") not in state.loot:
		state.bandages += 1
		show_pickup("bandage", "Penso do posto de apoio")
		remember_detail("revisit_help")
	say(lines[state.region], 9.0)

func inspect_transport_update() -> void :
	var waited: bool = int(state.decisions.get("3", 0)) == 1
	var reports: = {
		1: ["O balcão recebeu o pedido de mais pensos para as famílias que chegaram no transporte de Souto.", 
			"A farmácia guardou um saco à espera do transporte. Duas famílias foram procurar os seus noutra estrada."], 
		2: ["Inês marcou a chegada das famílias de Souto. Junto às duas macas de reserva, alguém deixou uma manta de criança.", 
			"A receção tem apenas uma lista provisória. Depois de a ordem sair na rádio, a escolta dispersou. A equipa ainda espera confirmação das chegadas."], 
		3: ["Catarina assinalou a partida do último carro. As famílias que esperavam no posto seguiram juntas para o hospital.", 
			"A ordem saiu na rádio. Alguns nomes estão riscados na lista da escolta e só parte das famílias seguiu na primeira carrinha."], 
	}
	remember_detail("transport_update")
	open_inspection({"kind": "paper", "header": region.name, "title": "Estado do transporte de Souto", 
		"detail": reports[state.region][0 if waited else 1], "stamp": "ATUALIZAÇÃO DE ROTA"})

func speak_to_transport_witness(arrived: bool) -> void :
	var testimony: = "O Henrique ficou até embarcar a última família. Vim no carro de trás. Já nos deram mantas na receção." if arrived else "Só confirmei as pessoas da primeira carrinha. Deixei lugar e mantas prontas para as outras."
	if key("transport_witness") not in state.loot:
		if not state.has("salvage_documents"):
			state.salvage_documents = []
		state.salvage_documents.append({"kind": "paper", "header": region.name, "title": "Testemunho do transporte de Souto", 
			"detail": testimony, "stamp": "TESTEMUNHO"})
	remember_detail("transport_witness")
	say(("ROSA — " if arrived else "VOLUNTÁRIO — ") + testimony)

func tune_mall_tv() -> void :
	var record: = {"kind": "paper", "header": "PIXEL & COMPANHIA · REPRODUÇÃO", "title": "Último aviso no circuito interno", 
		"detail": "A fita arranca a meio de uma frase. «O transporte para Souto sai pelo parque, piso menos um. Os nomes que faltam estão com a Guarda. Não se separem.»", "stamp": "GRAVAÇÃO RECUPERADA"}
	if key("mall_tv") not in state.loot:
		if not state.has("salvage_documents"):
			state.salvage_documents = []
		state.salvage_documents.append(record.duplicate())
		remember_detail("mall_tv")
	sound.signal_cue()
	open_inspection(record)

func read_mall_note(id: String, note: Array, shop: String) -> void :
	var record: = {"kind": "paper", "header": shop, "title": note[3], "detail": note[4], "stamp": "ENCONTRADO"}
	if not state.has("salvage_documents"): state.salvage_documents = []
	state.salvage_documents.append(record)
	remember_detail(id)
	var all_notes: = true
	for index in MALL_NOTES.size():
		if key("mall_note_%d" % index) not in state.loot:
			all_notes = false
			break
	if all_notes and key("mall_notes_complete") not in state.loot:
		state.parts += 1
		state.loot.append(key("mall_notes_complete"))
		caption = "Galerias mapeadas · +1 peça"
		caption_time = 2.8
		sound.interaction_cue()
		save_game()
	open_inspection(record.duplicate())

func mall_lit() -> bool:
	return key("mall_light_%d" % mall_floor()) in state.loot

func inspect_mall_service_panel() -> void:
	open_inspection({"kind": "paper", "title": "Painel de manutenção", "header": "GALERIAS DA AVENIDA",
		"detail": "O terminal perdeu a ligação. Os comandos das luzes estão junto às escadas.", "stamp": "SEM LIGAÇÃO"})

func sync_mall_lights() -> void :
	var on: = mall_floor() >= 0 and mall_lit()
	$Terrain.mall_power = on
	$Terrain.queue_redraw()
	for fixture in mall_lights:
		fixture.energy = 0.85 if on else 0.0

func toggle_mall_lights() -> void :
	if mall_floor() < 0: return
	var circuit: = key("mall_light_%d" % mall_floor())
	if mall_lit(): state.loot.erase(circuit)
	else: state.loot.append(circuit)
	sound.interaction_cue()
	sync_mall_lights()
	save_game()

func visit_mall(level: int, at: Vector2) -> void :
	state.mall_floor = level
	for entry in points:
		if entry.id == "mall_cache":
			var item: = entry.item as ItemArt
			item.kind = art_for_point("mall_cache")
			item.queue_redraw()
	$Terrain.set_region(2, 0, 0, level)
	sync_mall_lights()
	refresh_floor_actors()
	player.position = at
	if is_instance_valid(dog): dog.position = at;dog.target = null;dog.refresh = 0
	player.velocity = Vector2.ZERO
	player.impact_velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	$Terrain.follow_player(at, true)
	camera.position = at
	camera.reset_smoothing()
	nearest = {}
	caption = objective()
	caption_time = 2.0
	save_game()

func read_district_log() -> void :
	var district: Array = Terrain.DISTRICTS[state.region]
	remember_detail("district_survey")
	open_inspection({"kind": "paper", "title": "Folha de serviço", "header": district[1], 
		"detail": district[5], "stamp": "REGISTO LOCAL"})


func add_car(id: String, title: String, body: Rect2, garage: bool) -> void :
	point(id, Vector2(body.get_center().x, body.end.y + 4), "Examinar · " + title, func(): search_container(id, title), 
		func(): return mall_floor() == (0 if garage else -1) and hospital_floor() == 0 and apartment_floor() == 0, false)
	points.back()["car_body"] = body

const VAN_RECEIPT: = "Parque das Galerias · 18h52. Matrícula 38-LM-17. Miguel Valadas assinou como passageiro à saída."
const VAN_RECORD: = "Farmácia · 18h40. A carrinha 38-LM-17 saiu com destino ao hospital. O manifesto lista seis passageiros."
const VAN_CONCLUSION: = "Miguel estava na carrinha da farmácia doze minutos depois da partida para o hospital. O nome dele ficou de fora do manifesto."

func compare_van() -> void :
	if "1/dispatch_time" not in state.loot or "2/van_receipt" not in state.loot: return
	if state.region == 2 and state.stage == 2 and mall_floor() == 0:
		state.loot.append(key("garage_route"))
		complete_investigation("Transferência reconstruída", 
			"DIOGO — A matrícula coincide. O Miguel assinou no parque depois da hora da partida, mas ficou fora do manifesto. Vou levar esta pista para Souto.")
	remember_detail("van_compared")
	open_inspection({"kind": "paper", "title": "A sétima pessoa", "header": "CADERNO DE DIOGO · 38-LM-17", "detail": VAN_RECORD + " " + VAN_RECEIPT + " " + VAN_CONCLUSION, "stamp": "MATRÍCULA CONFIRMADA"})

func cabin_note(id: String) -> String:
	if id == "mall_car_2": return VAN_RECEIPT
	if id == "parked_boot": return "Na pala está preso o último giro do carteiro. A morada de Miguel ficou por riscar."
	if id == "hospital_ambulance": return "A folha do turno acaba a meio de uma morada. No verso, alguém escreveu: «Voltamos pelos outros.»"
	if id.begins_with("mall_car"): return "O bilhete do parque ficou na pala. A máquina registou a entrada. A saída está em branco."
	return "Há uma fotografia atrás do espelho. No verso lê-se: «Primeira viagem até ao mar.»"

func search_container(id: String, title: String) -> void :
	if id != "mall_case" and key(id) in state.loot:
		open_container_interior(id, title)
		return
	if key(id) in state.loot:
		say("DIOGO — Já procurei aqui. Ficou vazio.")
		return
	if id == "mall_car_0" or key(id + "_open") in state.loot:
		open_container_interior(id, title)
		return
	var tough: = id.begins_with("mall_car") or id == "hospital_ambulance"
	var targets: Array[float] = []
	var angle: = randf_range(0.7, TAU - 0.7)
	for i in range(5 if tough else 4):
		targets.append(angle)
		angle = fposmod(angle + randf_range(1.3, 4.7), TAU)
	open_inspection({"kind": "salvage", "id": id, "title": title, "targets": targets, "step": 0, 
		"origin": randf_range(0.0, TAU), "feedback": "", "last_press": -10.0})

func pick_angle() -> float:
	# O ponteiro roda sozinho. O jogador só tem de confirmar quando entra na marca.
	return fposmod(float(inspected_item.origin) + elapsed * pick_speed(), TAU)

func pick_speed() -> float:
	# O primeiro encaixe ensina o ritmo; cada etapa acelera ligeiramente o ponteiro.
	# A progressão é exigente, mas mantém uma janela justa até ao último encaixe.
	var step: int = clampi(int(inspected_item.get("step", 0)), 0, 6)
	return 1.65 + float(step) * 0.30

func pick_margin() -> float:
	return 0.34 - 0.03 * int(inspected_item.step)

func pick_action(turn: int) -> void :
	if inspected_item.get("kind") != "salvage": return
	var angle: = pick_angle()
	if turn != 0: return
	if elapsed - float(inspected_item.last_press) < 0.24: return
	inspected_item.last_press = elapsed
	var target: float = inspected_item.targets[inspected_item.step]
	if absf(angle_difference(angle, target)) > pick_margin():
		inspected_item.feedback = "Falhaste o instante. Espera pela marca."
		sound.lockpick_cue(0)
		return
	inspected_item.step += 1
	if inspected_item.step < inspected_item.targets.size():
		sound.lockpick_cue(1)
		inspected_item.feedback = "Encaixou"
		return
	sound.lockpick_cue(2)
	var id: String = inspected_item.id
	var title: String = inspected_item.title
	remember_detail(id + "_open")
	open_container_interior(id, title)

func open_container_interior(id: String, title: String) -> void :
	open_inspection({"kind": "salvage_inside", "id": id, "title": title, "slot": 1, "opened": {}, "message": "", "drawer_time": -10.0})

func update_cabin_view() -> bool:
	if inspected_item.get("kind") != "salvage_inside" or inspected_item.get("slot", 5) >= 5:
		return false
	var vehicle: Dictionary = {}
	for entry in points:
		if entry.id == inspected_item.id and entry.has("car_body") and entry.enabled.call():
			vehicle = entry
			break
	if vehicle.is_empty():
		return false
	var body: Rect2 = vehicle.car_body
	cabin_origin = Vector2(body.end.x, body.get_center().y)
	return true



const CABIN_SLOTS: = ["Pala", "Porta-luvas", "Consola", "Bolsa da porta", "Sob o banco", "Saco de viagem", "Ferramentas", "Sob o tapete"]

func cabin_loot_key(id: String, slot: int) -> String:
	return key(id + "_pocket_%d" % slot)

func cabin_empty(id: String, slot: int) -> bool:
	if id == "street_car_0" and slot != 0: return true
	if id == "mall_car_2" and slot == 0 and "2/van_receipt" not in state.loot: return false
	return cabin_loot_key(id, slot) in state.loot or (slot == 1 and key(id) in state.loot)

func select_cabin_slot(slot: int) -> bool:
	inspected_item.slot = slot
	if slot >= 5 and inspected_item.id == state.get("dog_car", "") and not state.get("dog_adopted", false):
		open_inspection({"kind": "dog_found", "id": inspected_item.id})
		return true
	return false

func switch_cabin_view() -> void :
	inspected_item.message = ""
	select_cabin_slot(1 if inspected_item.slot >= 5 else 5)
	sound.interaction_cue()

func cabin_contents(id: String, slot: int) -> String:
	if cabin_empty(id, slot): return "Vazio."
	if slot == 0: return cabin_note(id)
	match slot:
		1: return "Estojo com duas peças." if id == "mall_car" else "Um penso e uma peça."
		2: return "Uma peça solta na bandeja."
		3: return "Um penso ainda embalado."
		5: return "Um penso e uma porção de ração no saco."
		6: return "Duas peças na caixa de ferramentas."
		7: return "Uma peça junto à roda suplente."
	return "Uma peça debaixo do tapete."

func search_cabin_slot(slot: int) -> void :
	var item: = inspected_item
	if item.get("kind") != "salvage_inside" or item.id == "mall_case" or slot not in range(CABIN_SLOTS.size()): return
	if select_cabin_slot(slot): return
	if not item.opened.has(slot):
		item.opened[slot] = true
		if slot == 1: item.drawer_time = elapsed
		sound.interaction_cue()
		item.message = cabin_contents(item.id, slot)
		return
	collect_visible_find(0)

func pocket_items(item: Dictionary) -> Array:
	if item.id == "mall_case": return ["paper", "bandage", "bandage"]
	match int(item.slot):
		0: return ["paper"] if item.id in ["parked_boot", "hospital_ambulance"] or str(item.id).begins_with("mall_car") else ["photo"]
		1: return ["parts", "parts"] if item.id == "mall_car" else ["bandage", "parts"]
		2, 4, 7: return ["parts"]
		3: return ["bandage"]
		5: return ["bandage", "ration"]
		6: return ["parts", "parts"]
	return []

func visible_finds() -> Array:
	var result: = []
	var item: = inspected_item
	if item.get("kind") != "salvage_inside": return result
	if item.id == "mall_case":
		if key(item.id) in state.loot: return result
	elif not item.opened.has(item.slot) or cabin_empty(item.id, item.slot): return result
	var contents: = pocket_items(item)
	for i in range(contents.size()):
		var token: = cabin_loot_key(item.id, item.slot) + "_find_%d" % i
		if item.id == "mall_car_2" and item.slot == 0: token += "_receipt"
		if token not in state.loot: result.append({"kind": contents[i], "token": token, "place": i})
	return result

func collect_visible_find(index: int) -> void :
	var finds: = visible_finds()
	if index < 0 or index >= finds.size(): return
	var item: = inspected_item
	if item.id != "mall_case" and item.slot == 1 and not reduced_motion and elapsed - float(item.drawer_time) < 0.32: return
	var found: Dictionary = finds[index]
	state.loot.append(found.token)
	match found.kind:
		"parts": state.parts += 1
		"bandage": state.bandages += 1
		"ration": state.dog_food = int(state.get("dog_food", 0)) + 1
		"paper", "photo":
			var detail: = "Espero por ti no piso −1, junto ao carro da manta azul. Deixei na pala o talão da carrinha." if item.id == "mall_case" else cabin_note(item.id)
			if item.id == "mall_car_2" and "2/van_receipt" not in state.loot: state.loot.append("2/van_receipt")
			if not state.has("salvage_documents"): state.salvage_documents = []
			state.salvage_documents.append({"kind": found.kind, "title": "Recado da mala" if item.id == "mall_case" else "Talão do parque" if item.id == "mall_car_2" else "Lembrança · " + str(item.title), "detail": detail, "header": item.title, "stamp": "ENCONTRADO"})
	if visible_finds().is_empty():
		if item.id == "mall_case": state.loot.append(key(item.id))
		else:
			state.loot.append(cabin_loot_key(item.id, item.slot))
			var complete: = true
			for pocket in range(1, CABIN_SLOTS.size()):
				if not cabin_empty(item.id, pocket): complete = false
			if complete and key(item.id) not in state.loot: state.loot.append(key(item.id))
	save_game()
	refresh_collection()
	sound.interaction_cue()
	if found.kind in ["paper", "photo"]:
		var page: Dictionary = state.salvage_documents.back().duplicate()
		page["return_pocket"] = item.duplicate(true)
		open_inspection(page)

func take_salvage() -> void :
	if inspected_item.get("kind") != "salvage_inside": return
	if inspected_item.id == "mall_case": collect_visible_find(0)
	else: search_cabin_slot(inspected_item.slot)

func collect_mall_cache() -> void :
	var level: = mall_floor()
	var id: = key("mall_%d" % level)
	if level < 0 or id in state.loot: return
	state.loot.append(id)
	if level == 0: state.parts += 2
	elif level == 1: state.bandages += 1
	else: state.hp = mini(100, state.hp + 25)
	player.hp = state.hp
	say(["DIOGO — Duas peças na mala de ferramentas do carro.", "DIOGO — Um penso fechado na caixa de primeiros socorros da loja.", "DIOGO — Uma conserva intacta. Ainda dá para comer."][level])
	save_game()

func hospital_floor() -> int:
	return clampi(int(state.get("hospital_floor", 0)), 0, 2) if state.region == 2 else 0

func apartment_floor() -> int:
	return clampi(int(state.get("apartment_floor", 0)), 0, 1) if state.region == 0 else 0

func set_apartment_floor(floor_index: int, at: Vector2) -> void :
	state.apartment_floor = floor_index
	$Terrain.set_region(0, 0, floor_index)
	refresh_floor_actors()
	player.position = at
	if is_instance_valid(dog): dog.position = at;dog.target = null;dog.refresh = 0
	player.drive = Vector2.ZERO
	player.velocity = Vector2.ZERO
	player.impact_velocity = Vector2.ZERO
	player.gait = 0.0
	player.body_lean = Vector2.ZERO
	player.face = Vector2.DOWN
	player.pose(0.0, false)
	player.reset_physics_interpolation()
	$Terrain.follow_player(at, true)
	camera.position = at
	camera.reset_smoothing()
	camera.reset_physics_interpolation()
	caption = "Prédio do Miguel · %s" % ("1.º andar" if floor_index == 1 else "Rés do chão")
	caption_time = 1.8
	update_interaction()
	save_game()

func start_apartment_lift() -> void :
	lift_phase = 0
	lift_timer = 0.0
	lift_open = 0.0
	subtitle_time = 0.0
	voice.cancel()
	open_inspection({"kind": "apartment_lift"})
	sound.lift_cue(0)

func pry_apartment_lift() -> void :
	if lift_phase == 1:
		lift_phase = 2
		lift_timer = 0.0
		sound.lift_cue(2)

func update_apartment_lift(dt: float) -> void :
	lift_timer += dt
	if lift_phase == 0 and lift_timer >= 0.85:
		lift_phase = 1
		lift_timer = 0.0
		sound.lift_cue(1)
	elif lift_phase == 2:
		lift_open = smoothstep(0.1, 1.25, lift_timer)
		if lift_timer >= 1.6:
			inspected_item.clear()
			set_apartment_floor(1, Terrain.MIGUEL_LANDING)
			disappear()

func change_hospital_floor(floor_index: int) -> void :
	if state.region != 2 or floor_index not in [0, 1, 2] or floor_index == hospital_floor():
		return
	var climbing: = floor_index > hospital_floor()
	state.hospital_floor = floor_index
	for hazard in hazards:
		if is_instance_valid(hazard.outline):
			hazard.outline.queue_free()
	hazards.clear()
	$Terrain.set_region(2, floor_index)
	position_hospital_fixtures()
	refresh_floor_actors()
	player.position = (Terrain.STAIRS_DOWN if climbing else Terrain.STAIRS) + Vector2(0, -27)
	if is_instance_valid(dog): dog.position = player.position;dog.target = null;dog.refresh = 0
	player.drive = Vector2.ZERO
	player.velocity = Vector2.ZERO
	player.impact_velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	$Terrain.follow_player(player.position, true)
	player.z_index = $Terrain.player_draw_order(player.position)
	camera.position = player.position
	camera.reset_smoothing()
	camera.reset_physics_interpolation()
	caption = ["Piso 0 · Receção e triagem", "Piso 1 · Diagnóstico e cirurgia", "Piso 2 · Internamento"][floor_index]
	caption_time = 1.7
	nearest = {}
	update_atmosphere()
	save_game()

func position_hospital_fixtures() -> void :
	var floor_index: = hospital_floor()
	for i in range(hospital_lights.size()):
		hospital_lights[i].position = HOSPITAL_FIXTURES[floor_index][i]
		hospital_lights[i].color = Color("#c5ebe1") if i % 2 == 0 else Color("#b0d7fa")

func refresh_floor_actors() -> void :
	if state.region not in [0, 2]:
		return
	for child in $Actors.get_children():
		if child == player:
			continue
		var mall_actor: bool = child.get_meta("mall_actor", false)
		var active: bool = (state.region == 2 and mall_floor() == 1 and mall_actor) or (mall_floor() < 0 and hospital_floor() == 0 and apartment_floor() == 0 and ( not child is Actor or child.hp > 0))
		child.visible = active
		child.set_deferred("collision_layer", (2 if child is Actor else 4) if active else 0)
		child.set_deferred("collision_mask", 1 | 2 | 4 if active else 0)
		if child is RigidBody2D:
			child.set_deferred("freeze", not active)
	if state.region == 2 and mall_floor() == 1:
		var keeper: Actor = null
		for child in $Actors.get_children():
			if child is Actor and child.get_meta("mall_actor", false):
				keeper = child
				break
		if keeper == null:
			keeper = spawn({"id": "O_Tecnico_de_Manutencao", "name": "Marta, gerente das Galerias", "role": "Civilian", "hp": 45}, Vector2(1332, 704))
			keeper.set_meta("mall_actor", true)
			keeper.stroll_origin = keeper.position
			keeper.stroll_destination = Vector2(1210, 704)
			keeper.stroll_wait = 1.0
			actors.append(keeper)
			point("mall_keeper", keeper.position, "Falar com Marta", talk_to_mall_keeper, func(): return mall_floor() == 1 and keeper.hp > 0, false)
			points.back()["speaker"] = keeper

func talk_to_mall_keeper() -> void :
	if key("mall_keeper") not in state.loot:
		state.parts += 1
		remember_detail("mall_keeper")
		say("MARTA — A galeria não está vazia. Há pessoas a seguir as luzes de emergência. Leva esta peça; a porta de serviço abre depois do painel.")
	else:
		say("MARTA — Se as luzes piscarem duas vezes, fica longe das montras. É quando a Bruma entra.")

func change_zoom(amount: float) -> void :
	inspect_zoom = clampf(inspect_zoom + amount, 1.0, 3.0)

func toggle_inspection_side() -> void :
	inspected_item.transcript = not inspected_item.get("transcript", false)


func refresh_collection() -> void :
	collection.clear()
	collection.append({"kind": "bandage", "title": "Pensos", "detail": "Consumível de recuperação. Cada penso recupera até 40 pontos de vitalidade."})
	if "0/photo" in state.loot:
		collection.append({"kind": "photo", "title": "Fotografia dos irmãos", "detail": "Diogo e Miguel em Arouca, antes do acidente."})
	var progress: Dictionary = state.get("travel_frontier", state)
	for index in range(int(progress.region) + 1):
		if index == int(progress.region) and progress.stage < 3 and index not in state.docs:
			continue
		var entry: Dictionary = campaign[index]
		var hint: = str(entry.document)
		collection.append({"kind": evidence_art(index), "title": entry.evidence, "detail": hint})
	for index in range(TRAVEL_FINDS.size()):
		if "%d/travel_find" % index in state.loot:
			collection.append(travel_page(index))
	for channel in state.get("radio_log", {}):
		var message: Dictionary = state.radio_log[channel]
		collection.append({"kind": "paper", "title": "Rádio · " + str(message.speaker), "header": message.place, "detail": message.line, "stamp": message.time})
	for echo in state.get("bruma_echoes", []):
		var echo_region: int = int(echo.get("region", -1))
		if echo_region >= 0 and echo_region < campaign.size():
			collection.append({"kind": "radio", "title": "Eco da Bruma · %02d" % (int(echo.get("index", 0)) + 1),
				"header": campaign[echo_region].name, "detail": str(echo.get("text", "")), "stamp": "OUVIDO NA NEBLINA"})
	collection.append_array(state.get("salvage_documents", []))
	collection_page = mini(collection_page, collection.size() - 1)


func last_journal_page() -> int:
	var progress: Dictionary = state.get("travel_frontier", state)
	var index: = int(progress.region)
	return maxi(0, index if progress.stage >= 3 or not field_record(index).is_empty() else index - 1)

func journal_record(index: int) -> Dictionary:
	var progress: Dictionary = state.get("travel_frontier", state)
	if index == progress.region and progress.stage < 3 and index not in state.docs:
		return field_record(index)
	var note: Dictionary = campaign[index]
	if index == 2 and "2/garage_route" in state.loot:
		return {"kind": "paper", "header": "GALERIAS · ESTACIONAMENTO", "title": "Talão da carrinha", "detail": VAN_CONCLUSION, "stamp": "MATRÍCULA CONFIRMADA"}
	return {"kind": "paper", "header": note.name, "title": note.evidence, "detail": note.document, 
		"stamp": "TRANSCRITO" if index in state.docs else "PISTA REGISTADA"}

func can_compare_evidence() -> bool:
	return journal_page in [1, 2] and "1/dispatch_time" in state.loot and "2/arrival_time" in state.loot

func open_evidence_comparison() -> void :
	if can_compare_evidence():
		open_inspection({"kind": "comparison", "xray": "2/xray" in state.loot})

func select_timeline_record(index: int) -> void :
	if inspected_item.get("kind") != "comparison" or "2/timeline_checked" in state.loot:
		return
	if index == 0:
		inspected_item.feedback = "Confere os dois relógios e escolhe o registo mais cedo."
		return
	state.loot.append("2/timeline_checked")
	sound.interaction_cue()
	save_game()

func field_record(index: int) -> Dictionary:
	var title: = ""
	var header: = ""
	var detail: = ""
	var stamp: = ""
	match index:
		0:
			if "signal" in state.get("achievements", []):
				title = "Dois toques"
				header = "Rádio de Arouca"
				detail = "O recetor reproduziu uma mensagem de Miguel e respondeu com uma segunda voz. Miguel pediu-me que mostrasse o caderno ao Joaquim. A segunda voz chamou-se ECO."
				stamp = "NOTA DE CAMPO"
		1:
			if "1/dispatch_time" in state.loot:
				title = "Quadro de expedição"
				header = "VÉRTICE · Transporte"
				detail = "Lote EF-17. Saída às 18h40. Matrícula 38-LM-17 · destino: hospital. Tiago Sousa e mais cinco nomes."
				stamp = "LOTE EF-17"
		2:
			if "2/arrival_time" in state.loot:
				title = "Livro de admissões"
				header = "Hospital · Receção"
				detail = "Nome: Tiago Sousa. Hora de admissão: 18h25. Observação: a hora foi acrescentada com tinta diferente."
				stamp = "RECEÇÃO"
		6:
			if "6/platform_signal" in state.loot:
				title = "Sinal a leste"
				header = "Estação 17"
				detail = "Três notas vindas do lado leste da plataforma. Miguel usava este motivo para eu reconhecer a frequência."
				stamp = "NOTA DE CAMPO"
	if title.is_empty():
		return {}
	return {"kind": "paper", "title": title, "header": header, "detail": detail, "stamp": stamp}

func key(id: String) -> String:
	return "%s/%s" % [state.region, id]

func objective() -> String:
	if defence_step >= 0:
		var phase: = "Treino" if defence_step < 2 else "Prática"
		var action: String = DEFENCE_SEQUENCE[defence_step]
		return "%s · %s %s no fim do aviso" % [phase, controls.prompt(action), "apara" if action == "guard" else "esquiva"]
	if exploring_previous_regions() and at_travel_floor():
		return "Exploração livre · segue para leste para regressar à missão"
	if central_pending(): return "Encontra a linha em direto ou repõe os relés"
	if school_pending(): return "Escolhe o rádio ou o estafeta para avisar a escola" if school_routes_open() else "Lê o verso da ficha de Teresa"
	if lab_pending(): return "Identifica a ordem assinada por Miguel" if lab_orders_available() else "Consulta o livro de entradas do laboratório"
	if workshop_pending(): return "Examina a bobina ou segue ao registo no pátio sul"
	if quay_pending(): return "Volta ao abrigo e responde pelo rádio"
	if line_pending(): return "Seleciona a linha ligada ao cabo da plataforma"
	if mall_floor() >= 0:
		if key("garage_route") in state.loot and not exploring_previous_regions():
			return "Sobe ao piso da entrada" if mall_floor() == 0 else "Desce ao piso da entrada" if mall_floor() == 2 else "Sai das Galerias e segue para Souto"
		if garage_investigation_pending():
			match mall_floor():
				0: return "Cruza os registos no balcão do parque" if key("van_receipt") in state.loot else "Procura o talão no carro da manta azul"
				1: return "Desce ao parque · piso −1"
				2: return "Desce ao piso da entrada"
		if mall_receipt_pending():
			return "Procura o talão no carro da manta azul" if mall_floor() == 0 else "Desce pelas escadas a leste · parque, piso −1"
		return "Galerias da Avenida · " + str(Terrain.MALL_LEVELS[mall_floor()])
	if opening_memory_pending():
		return "Sintoniza o rádio com Miguel"
	if pap_showcase:
		return "Vê o que aconteceu no abrigo do cais"
	if state.region == 11 and state.stage == 2 and not clue_ready():
		return "Compara as três fontes de ECO"
	if radio_check_pending():
		return "Lê a mensagem de Miguel"
	if station_searching():
		return "Segue o cabo até ao repetidor" if key("answered_voice") in state.loot else "Investiga a voz a oeste ou o cabo a leste"
	if hospital_floor() > 0:
		match hospital_floor_target():
			OPERATING_ROOM: return "Inspeciona a sala de operações"
			XRAY_ROOM: return "Procura os exames de raio X"
			Terrain.STAIRS: return "Sobe ao piso 2 · Internamento"
			WARD_RECORDS: return "Consulta os registos da enfermaria"
		return "Desce para regressar à receção"
	if state.region == 2 and state.stage == 2 and not hospital_powered():
		return "Leva o bidão ao gerador ou investiga a garagem" if (key("fuel") in state.loot or key("primed") in state.loot) else "Repõe a energia ou segue a pista da garagem"
	match int(state.stage):
		0:
			if state.region == 0:
				return "Vai ter com o Manel"
			if state.region == 2:
				return "Investiga a entrada do hospital"
			if state.region == 3:
				return "Fala com Henrique · segue a estrada até ao posto"
			if state.region == 4:
				return "Procura Tomé junto à fogueira do acampamento"
			return ["", "Procura a Inês junto à farmácia", "", "", "Procura Tomé no acampamento", "Fala com Lopes na oficina", "Investiga a entrada do túnel", "Escuta a frequência da serra", "Procura a equipa de triagem", "Fala com Leonor no laboratório", "Visita a ala da Experiência 07", "Procura o terminal de memórias", "Encontra Duarte na sede", "Procura Miguel na central", "Investiga a antena do cais"][int(state.region)]
		1:
			if clothesline_pending():
				return "Recolhe a chave junto ao estendal"
			return "Procura o caderno do Miguel" if apartment_floor() == 1 else "Sobe ao primeiro andar"
		2:
			if return_pending():
				return "Ouve o recetor de Miguel"
			if state.region == 1:
				return "Procura a guia nas reservas" if key("dispatch_time") in state.loot else "Lê o quadro de expedição"
			if state.region == 3:
				return "Consulta o Livro de ordens ou recupera a transmissão nos Moinhos"
			if state.region == 6 and key("repeater") not in state.loot:
				return "Escuta o sinal na plataforma"
			return "Consulta o livro na receção" if state.region == 2 else localized_words("Procura: %s") % localized_words(region.evidence)
	if state.region == 2 and state.decisions.has("2") and key("radio_receipt") not in state.loot:
		return "Lê a resposta da Catarina na receção"
	if souto_choice_pending():
		return "Opcional · fala com Henrique sobre o transporte"
	if camp_choice_pending():
		return "Opcional · fala com Tomé sobre os mantimentos"
	if rui_pending():
		return "Desce para falar com o Joaquim" if apartment_floor() == 1 else "Mostra o caderno ao Joaquim"
	if apartment_floor() == 1:
		return "Desce as escadas"
	var gate_boss: = blocking_boss()
	if gate_boss != null:
		return "Enfrenta %s para abrir a passagem" % gate_boss.title
	return "Chega à antena" if state.region == 14 else "Procura a saída a leste"

func rui_pending() -> bool:
	return state.region == 0 and state.stage == 3 and not state.decisions.has("0") and key(RUI_ID) not in state.dead

func souto_choice_pending() -> bool:
	return state.region == 3 and state.stage == 3 and not state.decisions.has("3")

func camp_choice_pending() -> bool:
	return state.region == 4 and state.stage == 3 and not state.decisions.has("4")

func lead_position() -> Vector2:
	match int(state.region):
		1: return Vector2(927, 432)
		2: return Terrain.ENTRANCES[1] + Vector2.DOWN * 16
		3: return Terrain.GUARD_DECISION
		4: return Terrain.TOME_CAMP
		6: return Terrain.TUNNEL_SERVICE + Vector2(51, 0) if "6/service_arrival" in state.loot else Terrain.LEAD
		_: return Terrain.LEAD

func lead() -> void :
	state.stage = 1 if state.region == 0 else 2
	if clothesline_pending():
		diogo_waypoint = 0
		diogo_departure = 1.0
	if state.region == 3 and "2/garage_route" in state.loot:
		say("DIOGO — A matrícula põe o Miguel na carrinha, mas o nome dele ficou de fora do manifesto. Quero saber quem mandou fechar o corredor. Vou cruzar a ordem com a hora que ficou no talão.", 10.0)
	elif state.region == 2:
		say("O hospital está sem luz. O gerador fica nas traseiras. A guia também menciona a garagem das Galerias. Procura o carro da manta azul e leva o talão ao balcão do parque.", 11.0)
	else:
		say(region.lead + (" Deixei a lista dos evacuados na mesa, mesmo ao lado da fogueira." if state.region == 4 else ""), 8.5)
	save_game()

func radio_check_pending() -> bool:
	return state.region == 0 and state.stage == 0 and not opening_memory_pending() and "0/radio_test" not in state.loot

func opening_memory_pending() -> bool:
	return state.region == 0 and state.stage == 0 and state.get("memory_prologue", false)

func open_opening_memory() -> void :
	open_inspection({"kind": "opening_memory", "page": 0})
	speak_opening_memory(0)


func speak_opening_memory(page: int) -> void :
	var row: Array = OPENING_VOICE_ROWS[page]
	voice.speak("", [{"name": row[0], "words": row[1]}], 0.0, LANGUAGE_CODES[voice_language])

func advance_memory() -> void :
	if inspected_item.kind == "archive_memory":
		inspected_item.page = posmod(int(inspected_item.page) + 1, MEMORY_SOURCES.size())
		return
	var page: int = inspected_item.page
	if page == 1:
		sound.station_cadence(-9.0)
	else:
		sound.interaction_cue()
	if page < 2:
		inspected_item.page = page + 1
		speak_opening_memory(page + 1)
		return
	inspected_item.clear()
	state.erase("memory_prologue")
	if is_instance_valid(opening_miguel):
		actors.erase(opening_miguel)
		opening_miguel.queue_free()
	state.loot.append(key("opening_cadence"))
	remember_detail("shared_memory")
	opening_title_time = 4.0
	sound.transition_cue()
	say(OPENING, 9.0)

func open_archive_memory() -> void :
	open_inspection({"kind": "archive_memory", "page": 0, "solved": key("memory_verified") in state.loot})

func resolve_archive_memory(joined: bool) -> void :
	if inspected_item.get("solved", false):
		return
	if not joined:
		inspected_item.feedback = "Confere a hora na fotografia e no caderno."
		return
	remember_detail("memory_verified")
	inspected_item.solved = true
	inspected_item.feedback = "ECO — Juntei duas tardes. Queres que guarde esta versão?"

func read_brothers_note() -> void :
	open_inspection({"kind": "paper", "title": "Bilhete junto à chávena", "header": "CASA DOS VALADAS", 
		"detail": "Deixei pão no forno. Passei no teu quarto para te chamar, mas estavas a dormir. Quando voltar, leva o rádio para a varanda. Quero ouvir contigo se a antena nova funciona. — Miguel", 
		"stamp": "MIGUEL · ANTES DO APAGÃO"})

func check_opening_radio() -> void :
	remember_detail("radio_test")
	open_inspection({"kind": "phone", "title": "Mensagem de Miguel"})
	say("DIOGO — O Miguel devia ter voltado. O Manel deve saber onde ele deixou a chave.", 7.0)

func opening_diogo(actor: Actor) -> bool:
	return state.region == 0 and actor.id == "O_Tecnico"

func walk_diogo(actor: Actor, dt: float) -> void :
	diogo_departure = maxf(0.0, diogo_departure - dt)
	if diogo_departure > 0.0:
		actor.pose(dt, false)
		return
	var offset: Vector2 = DIOGO_WALK[diogo_waypoint] - actor.position
	if offset.length_squared() <= 25.0:
		diogo_waypoint += 1
		if diogo_waypoint == DIOGO_WALK.size():
			diogo_waypoint = -1
		actor.step(Vector2.ZERO, 0.0, dt)
		return
	actor.step(offset.normalized(), 77.0, dt)

func disappear() -> void :
	state.stage = 2
	if state.minute >= DAWN_START and state.minute < NIGHT_START:
		advance_clock(maxf(state.minute + 120.0, 1255.0) - state.minute)
	state.loot.append(key("return_pending"))
	caption = "Arouca · Falha de eletricidade"
	caption_time = 3.5
	fade = 0.5 if not reduced_motion else 0.0
	for actor in actors:
		if actor.id == "O_Tecnico":
			actor.hp = 0
			actor.hide()
			actor.set_deferred("collision_layer", 0)
			actor.set_deferred("collision_mask", 0)
	refresh_home()
	update_atmosphere()
	sound.radio_failure()
	say("DIOGO — As luzes da rua apagaram-se. O recetor ainda tem pilhas. Miguel, estás a ouvir?", 6)
	save_game()

func clothesline_pending() -> bool:
	return state.region == 0 and state.stage == 1 and key("chore") not in state.loot

func return_pending() -> bool:
	return state.region == 0 and state.stage == 2 and key("return_pending") in state.loot

func refresh_home() -> void :
	$Terrain.set_home_state(state.region == 0 and state.stage >= 2, key("chore") in state.loot)
	sound.opening_quiet = state.region == 0 and state.stage >= 2

func repair_clothesline() -> void :
	award_achievement("copper")
	collect("chore", "MANEL — A chave está junto à corda. A porta fica do outro lado da rua. Se não encontrares o Miguel, traz o caderno.")
	refresh_home()
	$Terrain.animate_clothesline()

func listen_at_home() -> void :
	open_radio_channel("receiver")

func open_radio_channel(channel: String) -> void :
	if not RadioDialogue.CONTACTS.has(channel):
		return
	radio_channel = channel
	radio_pending = 0
	voice.cancel()
	subtitle_time = 0.0
	deciding = false
	var contact: Array = RadioDialogue.CONTACTS[channel]
	if not radio_history.has(channel):
		radio_history[channel] = [{"speaker": contact[0], "line": contact[1]}]
	open_inspection({"kind": "typed_radio"})
	radio_panel.set_text_size(subtitle_scale)
	radio_panel.open(contact, radio_history[channel])
	radio_panel.set_suggestions(RadioDialogue.suggestions(channel, radio_pending, state), false)
	sound.signal_cue(-7.0)
	speak_radio_line(contact[1])


func speak_radio_line(line: String) -> void :
	var speaker: String = {"receiver": "ECO", "station": "Operador", "pharmacy": "Inês", "hospital": "Inês", 
		"archive": "ECO", "port": "ECO"}.get(radio_channel, "")
	var rows: Array[Dictionary] = [{"name": speaker, "words": line, "radio": true}]
	if radio_channel == "receiver" and line.begins_with("Gravação de Miguel: «"):
		var recording: = line.get_slice("«", 1).get_slice("»", 0)
		var reply: = "Mensagem preservada. Remetente ausente." if line.contains("Mensagem preservada") else "ECO está em escuta."
		rows = [{"name": "Miguel", "words": recording, "radio": true}, {"name": "ECO", "words": reply, "radio": true}]
	voice.speak("", rows, 0.0, LANGUAGE_CODES[voice_language])


func close_radio_channel() -> void :
	if radio_channel.is_empty():
		return
	voice.cancel()
	radio_channel = ""
	radio_pending = 0
	inspected_item.clear()
	radio_panel.disconnected()

func transmit_radio(message: String) -> void :
	var clean: = message.strip_edges().left(220)
	if radio_channel.is_empty() or clean.is_empty():
		return
	var answer: = RadioDialogue.reply(radio_channel, clean, state, radio_pending, radio_history[radio_channel].back().line, objective())
	radio_pending = answer.pending
	if answer.unlock == "signal" and return_pending():
		award_achievement("signal")
		state.loot.erase(key("return_pending"))
		save_game()
	if answer.decision > 0 and state.region == 2 and not state.decisions.has("2"):
		choose(answer.decision, false)
	var speaker: String = RadioDialogue.CONTACTS[radio_channel][0]
	var conversation: Array = radio_history[radio_channel]
	conversation.append_array([{"speaker": "Diogo", "line": clean}, {"speaker": speaker, "line": answer.line}])
	if conversation.size() > 41:
		conversation = [conversation[0]] + conversation.slice(-40)
		radio_history[radio_channel] = conversation
		radio_panel.open(RadioDialogue.CONTACTS[radio_channel], conversation)
	else:
		radio_panel.add_line("Diogo", clean, true)
		radio_panel.add_line(speaker, answer.line, false)
	if not state.has("radio_log"):
		state.radio_log = {}
	state.radio_log[radio_channel] = {"speaker": speaker, "line": answer.line, "place": region.name, 
		"time": "DIA %02d · %02d:%02d" % [state.day, int(state.minute) / 60, int(state.minute) % 60]}
	refresh_collection()
	save_game()
	radio_panel.set_suggestions(RadioDialogue.suggestions(radio_channel, radio_pending, state), radio_pending != 0)
	sound.radio_transmit_cue()
	var spoken: String = answer.get("spoken", answer.line)
	if spoken == "Consulta o objetivo atual no ecrã.":
		var explicit: = radio_mission_instruction()
		if not explicit.is_empty():
			spoken = explicit
	speak_radio_line(spoken)

func radio_mission_instruction() -> String:
	if radio_channel == "hospital" and state.region == 2 and state.stage == 2:
		if hospital_powered():
			return "Consulta o livro na receção."
		return "Leva o bidão ao gerador." if key("fuel") in state.loot else "Procura gasolina no posto."
	if radio_channel == "station" and state.region == 6 and state.stage == 2 and key("platform_signal") not in state.loot:
		return "Escuta o sinal na plataforma."
	if radio_channel == "archive" and state.region == 11 and state.stage == 2 and not clue_ready():
		return "Confronta a memória de ECO."
	return ""


func listen_at_shelter() -> void :
	remember_detail("shelter")
	say(FIELD_NOTES[state.region])

func reunite() -> void :
	remember_detail("reunion")
	say("DIOGO — Em que momento decidiste por mim? MIGUEL — Quando o médico me disse que talvez nunca voltasses a reconhecer a nossa casa. Assinei por ti. A ordem seguinte permitiu copiar as tuas memórias. Tentei travá-la tarde demais. DIOGO — Ainda me lembro do pão que deixaste no forno. Tenho medo de um dia só me lembrar da tua voz numa fita. Desta vez, perguntamos a quem está atrás da porta.", 15)
	if "2/arrival_time" in state.loot:
		reunion_followup = "MIGUEL — O processo do Tiago foi alterado no terminal de Duarte. Os horários que encontraste provam que ele já constava do sistema antes de chegar."
	elif "0/photo" in state.loot:
		reunion_followup = "MIGUEL — Ainda tens a fotografia? Eu lembrava-me de chover nesse dia. Talvez tenha sido a outra tarde que o ECO me devolveu."

func travel_page(index: int) -> Dictionary:
	var find: Array = TRAVEL_FINDS[index]
	return {"kind": "paper", "title": find[0], "detail": find[1], "header": campaign[index].name, "stamp": "RECOLHIDO NO LOCAL"}

func inspect_travel_find() -> void :
	if key("travel_find") not in state.loot:
		state.loot.append(key("travel_find"))
		if "field/archive_complete" not in state.loot:
			var recovered: = 0
			for zone in range(TRAVEL_FINDS.size()):
				if "%d/travel_find" % zone in state.loot:
					recovered += 1
			if recovered >= 5:
				state.loot.append("field/archive_complete")
				state.parts += 2
				caption = "Arquivo de viagem · 5 testemunhos · +2 peças"
				caption_time = 3.5
		save_game()
	refresh_collection()
	open_inspection(travel_page(state.region))

func inspect_cups() -> void :
	remember_detail("cups")
	say("DIOGO — A azul era minha. Tem uma lasca mesmo onde encosto a boca. O Miguel ainda a punha na mesa.")

func read_saucer() -> void :
	remember_detail("saucer")
	open_inspection({"kind": "paper", "title": "Verso do pires", "header": "FARMÁCIA · ESPLANADA", "detail": "Rosa, esperei até fecharem. Se vieres depois de mim, procura a manta aos quadrados no abrigo. — Artur", "stamp": "A LÁPIS"})

func donate_dressing() -> void :
	if state.bandages <= 0 or key("donated") in state.loot: return
	state.bandages -= 1
	remember_detail("donated")
	say("DIOGO — Deixo o penso por cima da caixa. Assim vê-se logo da porta.")

func read_whale_mark() -> void :
	remember_detail("whale_mark")
	open_inspection({"kind": "paper", "title": "A baleia de Beatriz", "header": "OLIVEIRA · MURO DO ABRIGO", "detail": "Falta um pedaço à barbatana. Por baixo, alguém escreveu: «Pai, se nos perdermos, procura esta baleia no cais. Fiz-lhe a cauda virada para o sítio onde deixei o recado.»", "stamp": "COPIADO NO CADERNO"})

func read_whale_locker() -> void :
	remember_detail("whale_locker")
	var message: = "As caixas chegaram. Deixei aqui a chave suplente da cabine. Desta vez conduzo eu até casa." if int(state.decisions.get("4", 0)) == 1 else "Deixei a chave suplente da cabine. Segui com a equipa do rio antes de fecharem o abrigo. Se chegares depois de mim, espera na curva."
	open_inspection({"kind": "paper", "illustration": "beatriz_key", "title": "A chave dentro da lata", "header": "DOURO · DEBAIXO DO CABEÇO DE AMARRAÇÃO", "detail": "A cauda aponta para uma lata embrulhada em oleado. Há uma chave e um bilhete: «Pai, " + message + "» — Beatriz", "stamp": "MARCA CONFIRMADA"})

func read_refuge_note() -> void :
	var note: = "Somos dois outra vez. A manta aos quadrados está livre para quem chegar depois. — Rosa e Artur"
	if "1/saucer" in state.loot:
		note += " Diogo reconhece a letra de Artur por baixo da assinatura de Rosa."
	if "2/donated" in state.loot:
		note += " Na margem, Rosa acrescentou: «A quem deixou o penso na galeria: o pé aguentou até aqui. Obrigada.»"
	remember_detail("reunion")
	open_inspection({"kind": "paper", "title": "Duas assinaturas", "header": "ABRIGO · LIVRO DAS CHEGADAS", "detail": note, "stamp": "TURNO DA MANHÃ"})

func answer_ward_phone() -> void :
	if key("phone_heard") in state.loot:
		say("DIOGO — Só o sinal de linha. A mensagem já terminou.")
		return
	remember_detail("phone_heard")
	say("GRAVAÇÃO — Tiago, é o pai. Vou esperar à entrada nascente. Se mudares de cama, deixa o número no balcão.")

func read_branch_register() -> void :
	var branch: Array = Terrain.BRANCHES[state.region]
	remember_detail("branch_register")
	if state.region == 3:
		say("LIVRO DE RONDA — Frequência 72,8. Segue o cabo até ao repetidor, junto ao muro sul. A caixa de primeiros socorros está no abrigo. Código da caixa: 27.", 10.0)
		return
	say("LIVRO DE RONDA — O caminho divide-se junto aos muros. A caixa de primeiros socorros ficou em %s, no pátio entre os dois trilhos. O código é o número da página: 27. A passagem a nascente volta à rota de evacuação." % branch[1], 9.0)


func recover_mill_dispatch() -> void :
	if state.region != 3 or state.stage != 2 or not at_travel_floor():
		return
	if key("branch_register") not in state.loot:
		say("O repetidor pede a frequência de ronda. O livro de ronda está à entrada poente dos Moinhos.")
		return
	state.loot.append(key("mill_dispatch"))
	complete_investigation("Transmissão dos Moinhos", 
		"RÁDIO — Ordem de Duarte Seabra: fechar o corredor e dar prioridade aos servidores de ECO. Tomé, se ouvires isto, a reserva segue para a mesa do acampamento.", 12.0)


func collect_mill_parcel() -> void :
	if state.region != 4 or "3/mill_dispatch" not in state.loot or key("mill_parcel") in state.loot:
		return
	state.parts += 2
	remember_detail("mill_parcel")
	show_pickup("paper", "Reserva recuperada · 2 peças")
	say("TOMÉ — O repetidor ainda funciona? Ouvi a gravação. Deixei-te duas peças da reserva para a viagem.")


func open_branch_cache() -> void :
	if key("branch_cache") in state.loot:
		return
	if key("branch_register") not in state.loot:
		say("A caixa tem um fecho de combinação. O número deve estar no livro de ronda, junto à entrada poente do trilho.")
		return
	state.bandages += 1
	remember_detail("branch_cache")
	say("Usaste o código do livro de ronda. Encontraste um penso na caixa e abriste acesso à passagem de serviço.")


func remember_detail(id: String) -> void :
	if key(id) not in state.loot:
		state.loot.append(key(id))
		save_game()

func examine_camp_footprints() -> void :
	remember_detail("camp_footprints")
	say("DIOGO — Há cinza nas solas. As pegadas vão da cancela para o fogo e voltam à mesa. É lá que os voluntários deixam a lista.", 8.0)


func hospital_powered() -> bool:
	return "2/power" in state.loot

func can_read_hospital_records() -> bool:
	return state.region != 2 or hospital_powered() or (state.stage >= 3 and key("garage_route") not in state.loot)

func find_hospital_fuel() -> void :
	if key("fuel") in state.loot or hospital_powered():
		return
	open_fuel_scene("pump")

func finish_filling_can() -> void :
	state.loot.append(key("fuel"))
	$Terrain.fuel_taken = true
	$Terrain.queue_redraw()
	say("DIOGO — Ainda há um bidão cheio no posto. Levo-o para junto da entrada do hospital.")
	save_game()

func start_hospital_generator() -> void :
	if hospital_powered():
		return
	if key("primed") in state.loot:
		open_fuel_scene("starter")
		return
	if key("fuel") not in state.loot:
		say("DIOGO — O depósito está vazio. Vi um posto de combustível do outro lado da estrada.")
		return
	open_fuel_scene("generator")

func open_fuel_scene(mode: String) -> void :
	if fuel_animation != null and fuel_animation.is_valid():
		fuel_animation.kill()
	fuel_steps = 0
	fuel_visual = 0.0
	fuel_hold_inputs.clear()
	open_inspection({"kind": "fuel_scene", "mode": mode})

func handle_fuel_hold(event: InputEvent) -> bool:
	if paused or inspected_item.get("kind") != "fuel_scene" or inspected_item.get("mode") == "starter":
		return false
	var source: = ""
	if event is InputEventKey and event.physical_keycode == controls.key_for("interact") and not event.echo:
		source = "keyboard"
	elif event is InputEventJoypadButton and event.button_index == controls.pad["interact"]:
		source = "pad_%d" % event.device
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed or hud.fuel_button_rect().has_point(event.position):
			source = "mouse"
	if source.is_empty():
		return false
	if event.is_pressed():
		if fuel_hold_inputs.is_empty():
			sound.interaction_cue()
		fuel_hold_inputs[source] = true
	else:
		fuel_hold_inputs.erase(source)
	return true

func update_fuel_fill(dt: float) -> void :
	if fuel_hold_inputs.is_empty() or inspected_item.get("mode") not in ["pump", "generator"]:
		return
	fuel_visual = move_toward(fuel_visual, 1.0, dt / FUEL_FILL_SECONDS)
	if fuel_visual < 1.0:
		return
	var mode: String = inspected_item.mode
	fuel_hold_inputs.clear()
	if mode == "pump":
		inspected_item.clear()
		finish_filling_can()
	else:
		state.loot.erase(key("fuel"))
		state.loot.append(key("primed"))
		save_game()
		open_fuel_scene("starter")

func advance_fuel_scene() -> void :
	if inspected_item.get("kind") != "fuel_scene" or inspected_item.get("mode") != "starter":
		return
	if fuel_animation != null and fuel_animation.is_running(): return
	fuel_steps += 1
	sound.interaction_cue()
	fuel_animation = create_tween()
	fuel_animation.tween_property(self, "fuel_visual", 1.0, 0.17).set_trans(Tween.TRANS_SINE)
	fuel_animation.tween_property(self, "fuel_visual", 0.0, 0.26)
	if fuel_steps >= 3:
		fuel_animation.tween_callback( func():
			if inspected_item.get("mode") == "starter":
				inspected_item.clear()
				finish_refuelling_generator())

func finish_refuelling_generator() -> void :
	if hospital_powered(): return
	state.loot.erase(key("fuel"))
	state.loot.erase(key("primed"))
	state.loot.append(key("power"))
	hospital_started_at = elapsed
	$Terrain.hospital_power = true
	$Terrain.queue_redraw()
	update_atmosphere()
	sound.generator_cue()
	award_achievement("power")
	say("DIOGO — Arrancou. Agora consigo ler os registos da receção.")
	save_game()

func inspect_hospital_room(id: String, line: String) -> void :
	remember_detail(id)
	if "2/operation" in state.loot and "2/xray" in state.loot and "2/ward" in state.loot:
		award_achievement("hospital")
		save_game()
	say(line)
	if id == "xray":
		open_inspection(HOSPITAL_XRAY)
		return
	var pages: = {
		"operation": ["Folha de serviço", "Bloco operatório", "O último turno ficou por fechar. A folha regista uma transferência para a enfermaria."], 
		"ward": ["Registo de internamento", "Enfermaria · Piso 2", "Tiago Sousa · cama junto à janela. Alguém deixou escrito na margem: «Diz ao meu pai que o Gonçalo ainda há de ver o mar.»"]
	}
	var page: Array = pages[id]
	open_inspection({"kind": "paper", "title": page[0], "header": page[1], "detail": page[2], "stamp": "SERVIÇO CLÍNICO"})

func read_hospital_radio_receipt() -> void :
	var decision: = int(state.decisions.get("2", 0))
	var note: = RadioDialogue.hospital_outcome(decision)
	if not note.is_empty():
		remember_detail("radio_receipt")
		open_inspection({"kind": "paper", "title": "Resposta da Catarina", "header": "HOSPITAL · RECEÇÃO", 
			"detail": note, "stamp": "ENVIO RESERVADO" if decision == 1 else "SEM NOMES"})

func read_consequence_note(index: int) -> void :
	var notes: = {
		2: ["Nota da Catarina", "RECEÇÃO · CÓPIA DE MARIANA", "Recebi a cópia da guia. O Tiago aparece na folha das 18h25. Deixei o lugar assinalado para conseguires conferir as horas. — Catarina"], 
		7: ["Resposta na pedra", "POSTO DE ESCUTA · SERRA DA FREITA", "Seguimos as marcas até aqui. Há botas pequenas impressas na lama, junto com as nossas. Deixámos a porta encostada para os próximos."], 
		14: ["Lista do abrigo", "CAIS · EVACUAÇÃO", "A comida de Oliveira chegou com Tomé. Beatriz separou uma caixa para cada família. Amanhã contamos de novo."]
	}
	var note: Array = notes[index]
	open_inspection({"kind": "paper", "title": note[0], "header": note[1], "detail": note[2], "stamp": "REGISTO DE CAMPO"})

func earned_achievements() -> Array:
	if not state.has("achievements"):
		state.achievements = []
	return state.achievements

func open_menu_achievements() -> void :
	menu_achievements = read_achievement_profile()
	menu_achievement_progress = read_campaign_save(save_path)
	add_achievement_ids(menu_achievements, menu_achievement_progress.get("achievements", []))
	add_achievement_ids(menu_achievements, achievements_from_progress(menu_achievement_progress))
	achievement_page = 0
	achievement_filter = 0
	achievements_open = true

func achievements_from_progress(data: Dictionary) -> Array:
	var loot: Array = data.get("loot", [])
	var docs: Array = data.get("docs", [])
	var dead: Array = data.get("dead", [])
	var recorded_echoes: Array = data.get("bruma_echoes", [])
	var decisions: Dictionary = data.get("decisions", {})
	var ending: = str(data.get("ending", ""))
	var relays: = loot.any( func(item): return str(item).ends_with("/relays"))
	var shelters: = loot.filter( func(item): return str(item).ends_with("/shelter")).size()
	var map_counts: Dictionary = {}
	for item in loot:
		var loot_id: String = str(item)
		if loot_id.contains("/map_") and not loot_id.contains("/map_complete_"):
			var zone_id: String = loot_id.get_slice("/", 0)
			map_counts[zone_id] = int(map_counts.get(zone_id, 0)) + 1
	var mapmaker: bool = false
	for count in map_counts.values():
		if int(count) >= 3:
			mapmaker = true
			break
	var unlocked: = {
		"signal": "0/radio_test" in loot and (int(data.get("region", 0)) > 0 or int(data.get("stage", 0)) >= 3), 
		"copper": "0/chore" in loot, "power": "2/power" in loot, 
		"hospital": "2/operation" in loot and "2/xray" in loot and "2/ward" in loot, 
		"evidence": docs.size() >= 5, "ending": not ending.is_empty(), 
		"antenna": "0/radio_test" in loot, "photo": "0/photo" in loot, 
		"garden": "0/garden" in loot, "post": "0/keys_returned" in loot, 
		"crates": "1/crate_note" in loot, "compare": "1/dispatch_time" in loot and "2/arrival_time" in loot, 
		"xray": "2/xray" in loot, "repeater": "6/repeater" in loot, "relays": relays, 
		"shelters": shelters >= 3, "reunion": "13/reunion" in loot, "porto": "14/goncalo" in loot, 
		"first_enemy": dead.size() >= 1, "five_enemies": dead.size() >= 5, 
		"upgrade": int(data.get("upgrade", 0)) >= 1, "fully_upgraded": int(data.get("upgrade", 0)) >= 3, 
		"choices": decisions.size() >= 3, "archive": docs.size() >= 10, 
		"mapmaker": mapmaker, "echoes": recorded_echoes.size() >= 6, 
		"journey": int(data.get("region", 0)) >= 14, 
		"keys_found": "0/spare_0" in loot and "0/spare_1" in loot and "0/spare_2" in loot, 
		"dispatch": "1/dispatch_time" in loot, "fuel": "2/fuel" in loot or "2/power" in loot, 
		"operation": "2/operation" in loot, "ward": "2/ward" in loot, 
		"platform": "6/platform_signal" in loot
	}
	if not ending.is_empty():
		unlocked["ending_" + ending] = true
	return unlocked.keys().filter( func(id): return ACHIEVEMENTS.has(id) and unlocked[id])

func add_achievement_ids(target: Array, source: Variant) -> void :
	if not source is Array:
		return
	for id in source:
		if ACHIEVEMENTS.has(id) and not id in target:
			target.append(id)

func read_achievement_profile() -> Array:
	var profile: Array = []
	var file: = FileAccess.open(achievement_profile_path, FileAccess.READ)
	if file != null:
		add_achievement_ids(profile, file.get_var())
	return profile

func write_achievement_profile(ids: Array) -> Error:
	var profile: = read_achievement_profile()
	var count: = profile.size()
	add_achievement_ids(profile, ids)
	if profile.size() == count:
		return OK
	var pending_path: = achievement_profile_path + ".tmp"
	var file: = FileAccess.open(pending_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(profile)
	file.close()
	return DirAccess.rename_absolute(pending_path, achievement_profile_path)

func award_achievement(id: String) -> void :
	if pap_rehearsal:
		return
	var earned: = earned_achievements()
	if id in earned:
		return
	earned.append(id)
	achievement_queue.append(id)

func inspect_dispatch() -> void :
	remember_detail("dispatch_time")
	say("DIOGO — A carrinha saiu às 18h40. Aqui diz «devolução». Há seis nomes na coluna e o Tiago é um deles.", 8)
	open_inspection(field_record(1))

func open_pharmacy_crates() -> void :
	open_inspection({"kind": "pharmacy_crates", "feedback": ""})

func select_pharmacy_crate(index: int) -> void :
	index = (index + int(state.get("crate_order", 0))) % PHARMACY_CRATES.size()
	remember_detail("crate_%d" % index)
	if index == 1 and state.stage == 2:
		inspected_item.clear()
		clue()
	if "1/crate_0" in state.loot and "1/crate_1" in state.loot and "1/crate_2" in state.loot:
		remember_detail("crate_note")
		open_inspection({"kind": "paper", "header": "Reservas da farmácia", "title": "Carbono sob as etiquetas", "detail": "As caixas das 18h10 e das 18h40 levam o mesmo lote. Alguém reaproveitou a etiqueta, mas riscou a assinatura na encomenda mais antiga."})
		return
	if inspected_item.is_empty():
		return
	if index != 1:
		inspected_item.feedback = "O lote não coincide com o quadro." if index == 0 else "A hora não coincide com o quadro."
		return
	inspected_item.feedback = "Esta é a encomenda já registada no diário."

func pharmacy_crate_label(index: int) -> String:
	return PHARMACY_CRATES[(index + int(state.get("crate_order", 0))) % PHARMACY_CRATES.size()]

func inspect_triage() -> void :
	remember_detail("arrival_time")
	if "1/dispatch_time" in state.loot:
		say("DIOGO — Aqui estão as duas horas. Qual delas foi alterada? Posso cruzar a guia e o livro no diário.", 11)
	else:
		say("DIOGO — Tiago, 18h25. A tinta da hora é diferente.", 7)
	open_inspection(field_record(2))

func listen_at_platform() -> void :
	player.gesture_left = 1.4
	remember_detail("platform_signal")
	say("MIGUEL, NO RÁDIO — Diogo? Volta à cabine. Estou aqui. DIOGO — A voz vem de oeste. Mas o cabo segue para leste.", 9)
	sound.signal_cue()

func answer_station_voice() -> void :
	remember_detail("answered_voice")
	sound.radio_failure()
	say("DIOGO — Miguel, o que deixaste no forno? MIGUEL, NO RÁDIO — Diogo? Volta à cabine. Estou aqui. DIOGO — Até a respiração se repetiu. Vou seguir o cabo.", 10)

func hospital_proof_available() -> bool:
	return "2/garage_route" in state.loot or "2/admissions_route" in state.loot or "2/arrival_time" in state.loot


func question_henrique() -> void :
	if not hospital_proof_available():
		return
	var garage: bool = "2/garage_route" in state.loot
	remember_detail("henrique_proof")
	say("HENRIQUE — Reconheço a matrícula. Tirei o Miguel da carrinha nas Galerias antes do segundo trajeto. Mandaram-me deixar o nome dele fora da cópia." if garage else
		"HENRIQUE — O processo 17 entrou antes da carrinha. A escolta levou o Tiago pela entrada de serviço. Foi aí que lhe trocaram a ficha.", 11.0)


func read_souto_followup() -> void :
	var garage: bool = "2/garage_route" in state.loot
	remember_detail("transfer_witness" if garage else "case17_copy")
	open_inspection({"kind": "paper", "header": "POSTO DA GUARDA", "title": "Depoimento da condutora" if garage else "Anexo ao processo 17", 
		"detail": "A condutora confirmou a paragem nas Galerias. O Miguel desceu pelo portão de serviço. Foi a última vez que o viu." if garage else "O anexo regista duas horas diferentes. Alguém substituiu a ficha de Tiago depois de ele passar pela entrada de serviço.", 
		"stamp": "CÓPIA DE SOUTO"})


func inspect_station_panel() -> void :
	remember_detail("maintenance_panel")
	open_inspection({"kind": "paper", "header": "ESTAÇÃO 17 · MANUTENÇÃO", "title": "Linha de inspeção", 
		"detail": "A faixa atrás das caixas mantém-te fora da vista do vigia. Espera que ele vire para a plataforma. Os triângulos laranja marcam o cabo do repetidor.", 
		"stamp": "PLANTA DE SERVIÇO"})


func compare_station_tape() -> void :
	if key("platform_signal") not in state.loot:
		listen_at_platform()
	remember_detail("tape_matched")
	say("DIOGO — A mesma respiração, a mesma pausa da bobina. A cabine repete a gravação. Vou seguir o cabo para leste.", 8.0)


func read_souto_return() -> void :
	open_inspection({"kind": "paper", "title": "Resposta de Henrique", "header": "POSTO DA GUARDA", 
		"detail": "Encontrei a folha original. A transferência sem nome seguiu para a estação. Deixei cópias no posto de apoio. — Henrique", 
		"stamp": "DEIXADO PARA DIOGO"})


func read_workshop_register() -> void :
	remember_detail("maintenance_read")
	open_inspection({"kind": "paper", "title": "Registo de manutenção", "header": "OFICINA · PÁTIO SUL", 
		"detail": "A passagem sul liga ao corredor de serviço da estação. O fecho precisa de uma peça. Com o acesso reparado, entra pelo portão sudeste. Podes seguir pela estrada se preferires guardar o material.", 
		"stamp": "ACESSO DE SERVIÇO"})


func repair_workshop_access() -> void :
	if state.region != 5 or key("maintenance_read") not in state.loot or key("service_repaired") in state.loot:
		return
	if state.parts < 1:
		say("Precisas de uma peça para reparar o fecho. A bobina e a entrada principal continuam acessíveis.")
		return
	state.parts -= 1
	remember_detail("service_repaired")
	say("DIOGO — O fecho funciona. A saída sudeste leva diretamente ao corredor de serviço da estação.")


func accept_camp_letter() -> void :
	if state.region != 4 or key("carry_letter") in state.loot:
		return
	remember_detail("carry_letter")
	say("TOMÉ — Levas esta carta à Celeste no cais? Ela deixou-me uma chave quando montámos o abrigo. Diz-lhe que ainda cá estamos.", 9.0)


func deliver_camp_letter() -> void :
	if state.region != 14 or "4/carry_letter" not in state.loot or key("camp_letter_delivered") in state.loot:
		return
	state.bandages += 1
	remember_detail("camp_letter_delivered")
	$Terrain.quay_letter_light = true
	$Terrain.queue_redraw()
	light(Terrain.QUAY_LETTER - Vector2(0, 21), Color("#ffd593"), 0.6, 1.1)
	say("CELESTE — A carta do Tomé! Vou acender a luz do cais para ele nos encontrar. Leva este penso, trouxe um a mais.", 9.0)


func inspect_workshop_tape() -> void :
	remember_detail("tape_splice")
	sound.signal_cue()
	open_inspection({"kind": "paper", "header": "OFICINA · BANCADA DE SOM", "title": "Emenda na fita", 
		"detail": "Ao rodar a bobina à mão, encontras uma emenda branca. Ouve-se uma tosse curta antes do corte. Lopes escreveu na caixa: «A mesma tosse em todas as chamadas. Verificar a linha da serra.»", "stamp": "CÓPIA DE TRABALHO"})

func read_station_log() -> void :
	remember_detail("station_log")
	open_inspection({"kind": "paper", "header": "ESTAÇÃO 17 · MANUTENÇÃO", "title": "Turno da madrugada", 
		"detail": "03h12. Ouvi o Miguel chamar da plataforma. Quando a fita voltou ao princípio, ouvi até a mesma tosse. Segui o cabo laranja para leste. A voz vinha da caixa junto à via. — Chefe de turno", 
		"stamp": "ARQUIVO LOCAL"})

func station_searching() -> bool:
	return state.region == 6 and state.stage == 2 and key("platform_signal") in state.loot and key("repeater") not in state.loot

func inspect_repeater() -> void :
	remember_detail("repeater")
	if "0/opening_cadence" in state.loot:
		remember_detail("cadence_matched")
		sound.station_cadence(-8.0)
		say("DIOGO — Dois toques, uma pausa e outro. Ouvi isto na cozinha com o Miguel. A fita traz a conversa, o ruído do forno e até o sinal. Alguém gravou-nos antes do apagão.", 12.0)
		return
	if "5/tape_splice" in state.loot:
		say("DIOGO — Ouve a tosse antes do corte. É a mesma emenda que encontrei na oficina. Esta caixa repete a fita do Lopes.")
		return
	say("DIOGO — É daqui que sai o sinal. O aparelho tem uma entrada para gravação. Não era o Miguel. Alguém repetiu a voz dele.")

func meet_goncalo_at_port() -> void :
	remember_detail("goncalo")
	say("TOMÉ — A Beatriz estava com a equipa do cais. Disse-lhe que a caixa veio de ti.")

const SCHOOL_DESK: = Vector2(880, 318)

func school_message_sent() -> bool:
	return "8/school_air" in state.loot or "8/school_post" in state.loot

func school_pending() -> bool:
	return state.region == 8 and state.stage == 2 and not school_message_sent()

func school_routes_open() -> bool:
	return school_pending() and "8/school_card" in state.loot

func read_school_card() -> void :
	remember_detail("school_card")
	open_inspection({"kind": "paper", "title": "Verso da ficha de Teresa", "header": "POSTO DE CONTROLO · SALA DE ESPERA", "detail": "Na frente alguém escreveu «Pergunta sempre pela escola». No verso, a letra é outra: «Sou a porteira. Antes de fecharem o portão azul, vejam a estufa. O Afonso costuma lá esconder-se. Podem passar o recado sem dizer o nome dele no rádio.»", "stamp": "POR ENTREGAR"})

func send_school_message(by_radio: bool) -> void :
	if not school_routes_open(): return
	remember_detail("school_air" if by_radio else "school_post")
	if by_radio:
		sound.signal_cue()
		say("DIOGO — Escola, escutam? Verifiquem a estufa antes de fechar. INÊS — Ouvi o portão parar. Vou ficar aqui com a Teresa até responderem.")
	else:
		say("INÊS — Dobrei o bilhete para dentro. O estafeta conhece o portão azul. TERESA — Diga-lhe que empurre com o ombro. A fechadura prende no inverno.")

func read_school_reply() -> void :
	var reply: = "Ouvimos a chamada quando já estávamos a correr o ferrolho. O rapaz saiu da estufa com um vaso de manjerico debaixo do braço." if "8/school_air" in state.loot else "O estafeta trouxe o bilhete dobrado. Empurrei o portão com o ombro, como a Teresa escreveu. O Afonso tinha adormecido na estufa."
	open_inspection({"kind": "paper", "title": "Postal do portão azul", "header": "ESCOLA · PARA A TERESA", "detail": reply + " Amanhã ele próprio lhe leva o vaso. — Celeste", "stamp": "ENTREGUE NO CAIS"})

func clue_ready() -> bool:
	if school_pending(): return false
	if state.region == 11 and key("memory_verified") not in state.loot:
		return false
	if return_pending() or not can_read_hospital_records():
		return false
	if state.region == 1:
		return key("dispatch_time") in state.loot
	if state.region == 6:
		return key("repeater") in state.loot
	return true

func investigation_note(index: int) -> String:
	match index:
		1: return "O quadro de expedição marca a saída às 18h40." if "1/dispatch_time" in state.loot else ""
		2:
			if "2/arrival_time" in state.loot:
				return "Tiago entrou às 18h25, antes da saída indicada na guia." if "1/dispatch_time" in state.loot else "Tiago deu entrada às 18h25."
		6: return "O sinal aponta para o túnel a leste." if "6/platform_signal" in state.loot else ""
	return ""

func journal_connections(index: int) -> Array[String]:
	var result: Array[String] = []
	if index == 6 and "5/travel_find" in state.loot and "6/travel_find" in state.loot:
		result.append("O molde da estrela e o bilhete do revisor ficaram no percurso da evacuação. Os dois registam a passagem de crianças que ficaram fora das listas.")
	if index == 11 and "10/travel_find" in state.loot and "11/travel_find" in state.loot:
		result.append("A ficha da enfermeira devolvia nomes. O pedido no arquivo mostra que, na cópia, até a voz se perdeu.")
	if index == 14 and "13/travel_find" in state.loot and "14/travel_find" in state.loot:
		result.append("A prova de emissão pede uma pausa. O postal vazio deixa uma escolha semelhante: esperar até alguém poder responder.")
	if index == 0 and "field/archive_complete" in state.loot:
		result.append("Reuni cinco testemunhos das localidades por onde passei. Usei as peças guardadas com o arquivo.")
	if index == 3 and "3/transfer_witness" in state.loot:
		result.append("A condutora confirmou que Miguel saiu nas Galerias.")
	if index == 3 and "3/case17_copy" in state.loot:
		result.append("O anexo do processo 17 confirma a troca da ficha de Tiago.")
	if index == 6 and "6/tape_matched" in state.loot:
		result.append("A bobina permitiu identificar a gravação sem responder à cabine.")
	if index == 3 and "3/henrique_proof" in state.loot:
		result.append("Henrique confirmou a transferência. A prova começou no hospital; o destino foi a estação.")
	if index == 5 and "5/maintenance_read" in state.loot:
		result.append("O registo aponta para o corredor de serviço da estação. " + ("O acesso sudeste ficou reparado." if "5/service_repaired" in state.loot else "Falta uma peça no fecho."))
	if index == 4 and "4/carry_letter" in state.loot:
		result.append("A carta da fogueira é para Celeste, no cais." if "14/camp_letter_delivered" not in state.loot else "Celeste recebeu a carta e acendeu a luz do cais.")
	if index == 0 and "0/opening_cadence" in state.loot:
		result.append("Na cozinha, o rádio fez dois toques curtos, uma pausa e um terceiro. O Miguel disse que estava desligado.")
	if index == 4 and "4/camp_footprints" in state.loot:
		result.append("As pegadas da cancela voltam para a fogueira. A lista está na mesa junto ao fogo.")
	if index == 6 and "6/cadence_matched" in state.loot:
		result.append("O repetidor toca o mesmo sinal da cozinha por cima da conversa gravada antes do apagão.")
	if index == 3 and "3/mill_dispatch" in state.loot:
		result.append("Recuperei a ordem de Seabra pela frequência 72,8. A equipa dos Moinhos enviou uma reserva para o acampamento.")
	if index == 4 and "3/mill_dispatch" in state.loot:
		result.append("Recolhi as duas peças da reserva dos Moinhos." if "4/mill_parcel" in state.loot else "A reserva dos Moinhos ficou junto à mesa do acampamento.")
	if index == 4 and "4/whale_mark" in state.loot:
		result.append("Beatriz desenhou uma baleia de barbatana cortada. No cais, a cauda aponta para o recado.")
	if index == 14 and "14/whale_locker" in state.loot:
		result.append("A lata guardava a chave da cabine e um bilhete para Tomé.")
	if index == 13 and "13/live_channel" in state.loot:
		result.append("72,8: três pessoas responderam em direto, atrás da porta de serviço.")
	if index == 8 and school_message_sent():
		result.append("Avisei a escola pelo rádio, sem identificar o rapaz." if "8/school_air" in state.loot else "O estafeta levou a mensagem de Teresa em mão.")
	if index == 9 and "9/signed_order" in state.loot:
		result.append("A ordem das 08h10 tem assinatura em papel químico. A recolha contínua foi acrescentada às 18h40.")
	if index == 2:
		if "2/garage_route" in state.loot: result.append("Segui a matrícula até à garagem e confirmei a presença de Miguel sem recorrer ao livro de admissões.")
		if "2/van_compared" in state.loot: result.append(VAN_CONCLUSION)
		elif "2/van_receipt" in state.loot: result.append("Compara a matrícula no balcão do parque, junto ao elevador.")
		elif "2/mall_case_pocket_1_find_0" in state.loot: result.append("Uma manta azul, no piso −1. Talvez se veja pelo vidro.")
	var note: = investigation_note(index)
	if not note.is_empty():
		result.append(note)
	if index == 2 and "2/xray" in state.loot:
		result.append("Raio X: processo 17. A folha de transferência foi retirada.")
	if index == 6 and "6/answered_voice" in state.loot:
		result.append("A voz na cabine repetiu a chamada quando lhe fiz uma pergunta sobre casa.")
	if index == 6 and "6/station_log" in state.loot:
		result.append("O chefe de turno ouviu a mesma tosse duas vezes e seguiu o cabo para leste.")
	if index == 6 and "6/repeater" in state.loot:
		result.append("Repetidor: a voz gravada podia ser retransmitida.")
	return result

func keepsake() -> void :
	state.loot.append(key("photo"))
	show_pickup("photo", "Fotografia dos irmãos")
	say("DIOGO — O Miguel montou a antena na varanda. Jurava que íamos apanhar um navio do outro lado do Atlântico.", 8)
	save_game()

func visit_garden() -> void :
	state.loot.append(key("garden"))
	say("DIOGO — O Miguel plantou sementes de duas embalagens vazias. Disse que fazer isto já era querer ficar.", 7)
	save_game()

func clue() -> void :
	if state.stage != 2 or not clue_ready():
		return
	if state.region == 2:
		state.loot.append(key("admissions_route"))
	complete_investigation(region.evidence, region.document)


func complete_investigation(title: String, message: String, duration: float = 9.0) -> void :
	state.stage = 3
	show_pickup(evidence_art(state.region), title)
	say(message, duration)
	save_game()
	if demo_active and not pap_rehearsal and state.region == 0:
		pap_result = "Encontraste o caderno de Miguel e recebeste a primeira resposta de ECO."

func document() -> void :
	state.docs.append(state.region)
	if state.docs.size() >= 5:
		award_achievement("evidence")
	show_pickup("paper", "Documento transcrito")
	say("ARQUIVO — " + region.document, 9)
	open_inspection(journal_record(state.region))
	save_game()

func collect(id: String, text: String) -> void :
	state.loot.append(key(id))
	state.parts += 1 if id == "chore" else 2
	if id in ["box", "triage"]:
		state.bandages += 1
		show_pickup("bandage", "Penso e peças")
	say(text)
	save_game()

func meet(person: Actor) -> void :
	person.gesture_left = 1.4
	if person.role == "Trader":
		var price: = 2 if int(state.reputation.get(region.faction, 0)) >= 4 else 3
		if state.upgrade < 3 and state.parts >= price:
			open_inspection({"kind": "workshop_offer", "price": price, "speaker": person.title})
		elif state.upgrade >= 3:
			say(person.title + " — A ferramenta aguenta. Guarda essas peças para a viagem.")
		else:
			say(person.title + " — Para reforçar isto preciso de %d peças. Tens %d." % [price, state.parts])
	elif person.id == RUI_ID and state.region == 0:
		if rui_pending():
			open_choice()
		elif state.stage < 2:
			say("JOAQUIM — O teu irmão passou aqui a correr. Deixou um aviso para a enfermeira e esqueceu-se do café.")
		elif state.stage == 2:
			say("JOAQUIM — A luz apagou-se toda de uma vez. Se encontrares o caderno do Miguel, traze-o para eu ver.")
		else:
			say("JOAQUIM — A farmácia fica à entrada de São João da Madeira. Se o canal calar, vai na mesma.")
	elif person.id == "O_Guarda_Municipal_Policia":
		say("CATARINA — O Joaquim avisou a Inês. Se vires Tiago nos papéis, diz-me. É o meu irmão." if int(state.decisions.get("0", 0)) == 1 else "CATARINA — O Tiago levava o casaco do meu pai. Se vires um casaco azul com um remendo branco, procura por perto.")
	else:
		say(FIELD_NOTES.get(state.region, region.lead))

func buy_workshop_upgrade() -> void :
	if inspected_item.get("kind") != "workshop_offer": return
	var price: = int(inspected_item.price)
	var speaker: = str(inspected_item.speaker)
	inspected_item.clear()
	if state.parts < price or state.upgrade >= 3: return
	state.parts -= price
	state.upgrade += 1
	sound.interaction_cue()
	say(speaker + " — Experimenta agora. Já não há folga no cabo.")
	save_game()

func open_choice() -> void :
	deciding = true
	var context: String = {
		3: "HENRIQUE — Ainda tenho famílias à espera do transporte no posto. Se a ordem sair agora, a escolta dispersa. Se me deres tempo, tiro-os daqui primeiro.", 
		4: "TOMÉ — A Beatriz seguiu para o cais. Se partilharmos a caixa, levo-a à equipa que lá espera. Se a guardarmos, sigo pela estrada velha.", 
		9: "LEONOR — O caderno traz a prova que precisamos. Ainda ouço gente atrás da porta de serviço. Podemos parar para abrir a saída ou levar o caderno já.", 
	}.get(state.region, "")
	say(context if not context.is_empty() else region.choice, 10.0)

const DECISION_REPLIES: = [
	["JOAQUIM — Inês, ouves-me? Ele vai a caminho. Deixa a porta do lado aberta.", "JOAQUIM — Está bem. Escrevo-lhe num envelope. Ainda me lembro do caminho."], 
	["INÊS — Fico com a cópia. Se perderes a tua, ainda temos por onde começar.", "INÊS — Guarda-a por dentro do casaco. A tinta já começa a abrir com a chuva."], 
	["CATARINA — Espera. Quero apontar cada nome antes de continuares.", "CATARINA — Só as horas, então. Vou ouvir a condutora sem mostrar a lista."], 
	["CATARINA — Dá-me um minuto para lhe dizer eu. Era o irmão dela.", "CATARINA — Já acenderam o rádio na praça. Agora vão ouvir todos ao mesmo tempo."], 
	["TOMÉ — Põe a caixa no banco do lado. A Beatriz ralhava comigo se a deixasse ir aos trambolhões.", "TOMÉ — Vou pela estrada velha. Se a vires antes de mim, diz-lhe que ainda tenho a chave da cabine."], 
	["LOPES — Ponho a bobina a correr. Quem reconhecer a tosse que anote a hora.", "LOPES — Desligo o emissor. A fita fica aqui comigo."], 
	["DIOGO — Deixo a primeira marca onde a linha desaparece na sombra.", "DIOGO — Apaguei a seta. Quem vier atrás vai ter de conhecer o caminho."], 
	["ECO — Consigo guardar a voz sem o nome. Se alguém perguntar de quem era, o que digo?", "ECO — Vou ler os nomes devagar. Interrompe-me se reconheceres alguém."], 
	["INÊS — Entrego a lista em mão. Quero ver quem fica com ela.", "INÊS — Aceito a escolta. A Teresa segue comigo."], 
	["LEONOR — Ouço o puxador do outro lado. Alguém ainda estava à espera.", "LEONOR — O caderno vem debaixo do meu casaco. Se nos separarmos, procura a capa verde."], 
	["DIOGO — Deixa a fita correr. Eu baixo o som quando disserem os nomes.", "DIOGO — A fita segue inteira. Quero estar presente quando a ouvirem."], 
	["ECO — Preciso que alguém me diga quando devo parar de guardar.", "INÊS — Já há gente na carrinha. Contamos outra vez antes de fechar."], 
	["DIOGO — Ponham o documento à janela. Quero que consigam lê-lo dos dois lados.", "DIOGO — Entrego a pasta. Fico com o recibo e com o nome de quem a recebeu."], 
	["MIGUEL — Ouviste? Bateram de volta. Espera comigo até passarem todos.", "MIGUEL — Estou aqui. Dá-me a mão até sairmos do alcance da antena."]
]

func choose(option: int, narrate: bool = true) -> void :
	if state.decisions.has(str(state.region)):
		return
	var who: String = {0: "Joaquim", 7: "ECO", 10: "Experiência 07", 12: "Henrique", 13: "Miguel"}.get(int(state.region), region.faction)
	state.decisions[str(state.region)] = option
	if state.region == 2:
		$Terrain.hospital_radio_decision = option
		$Terrain.queue_redraw()
	if state.region == 3:
		$Terrain.transport_outcome = option
		$Terrain.queue_redraw()
	state.honour = clampi(state.honour + (5 if option == 1 else -3), 0, 100)
	state.relations[who] = int(state.relations.get(who, 0)) + (2 if option == 1 else -1)
	var rep: = (3 if option == 2 else -1) if region.faction == "Vértice" else (2 if option == 1 else -1)
	state.reputation[region.faction] = int(state.reputation.get(region.faction, 0)) + rep
	deciding = false
	if narrate:
		say(DECISION_REPLIES[int(state.region)][option - 1] if int(state.region) < DECISION_REPLIES.size() else region.a if option == 1 else region.b)
	if state.region == 12 and option == 1 and 12 in state.docs and int(state.reputation.get("Sobreviventes", 0)) >= 3:
		for actor in actors:
			if actor.id == "O_Guardiao" and actor.hp > 0:
				defeat(actor)
		say("ANTÓNIO — Põe a ordem no ar. Eu explico aos meus homens.")
	save_game()

func line_pending() -> bool:
	return state.region == 6 and state.stage >= 3 and key("east_line") not in state.loot and key("relays") not in state.loot

func select_line(east: bool) -> void :
	if east:
		remember_detail("east_line")
		say("O indicador fica verde. Ouves o trinco da passagem leste abrir.")
	else:
		say("A cabine devolve a mesma tosse. Esta linha só está a reproduzir a gravação.")

func quay_pending() -> bool:
	return state.region == 14 and state.get("quay_pending", false) and state.ending == ""

func finish_quay() -> void :
	if quay_pending():
		state.erase("quay_pending")
		state.ending = ending_for(state)
		award_achievement("ending")
		save_game()

func workshop_pending() -> bool:
	return state.region == 5 and state.stage >= 3 and key("tape_splice") not in state.loot and key("service_repaired") not in state.loot and key("relays") not in state.loot

const LAB_REGISTER: = Vector2(990, 329)

func lab_pending() -> bool:
	return state.region == 9 and state.stage >= 3 and key("signed_order") not in state.loot and key("relays") not in state.loot

func lab_orders_available() -> bool:
	return lab_pending() and key("register") in state.loot

func read_lab_register() -> void :
	remember_detail("register")
	open_inspection({"kind": "paper", "title": "Livro de entradas", "header": "ARQUIVO · SALA DE CONSULTA", "detail": "08h10 — Miguel Valadas. Consulta acompanhada. Assinou à saída.\n18h40 — Atualização remota do processo. O leitor da porta não registou entradas.\nNa margem, Leonor escreveu: «Pedi o original que ele assinou aqui.»", "stamp": "PORTARIA"})

func verify_lab_order(morning: bool) -> void :
	if not lab_orders_available(): return
	if not morning:
		say("LEONOR — Esta diz «recolha contínua». Onde devia estar a assinatura há um carimbo do servidor. Vê quem entrou na sala a essa hora.")
		return
	remember_detail("signed_order")
	say("DIOGO — A assinatura atravessou o papel químico. Ele autorizou uma sessão. Quem acrescentou as outras? LEONOR — Guarda as duas folhas. Vamos perguntar ao Duarte.")

const CENTRAL_RECEIVER: = Vector2(1268, 340)
const CENTRAL_CHANNELS: = ["71,2", "72,8", "74,6"]
const CENTRAL_ANSWERS: = [
	"Miguel: «Diogo? Volta à cabine.» Ouves a mesma tosse da estação.", 
	"Uma mulher responde: «Ouvi-te. Há três pessoas deste lado. A porta tem um vidro partido.»", 
	"Uma voz anuncia: «Ligação operacional.» A frase recomeça a meio da tua pergunta."
]

func central_pending() -> bool:
	return state.region == 13 and state.stage >= 3 and key("live_channel") not in state.loot and key("relays") not in state.loot

func open_central_receiver() -> void :
	open_inspection({"kind": "central_receiver", "channel": 0, "heard": [], "feedback": "Miguel deixou uma nota: «Pergunta o que veem do outro lado da porta.»"})

func radio_dial(action: int) -> void :
	if inspected_item.get("kind") != "central_receiver": return
	var item: = inspected_item
	var channel: = int(item.channel)
	if action in [0, 1]:
		item.channel = posmod(channel + (-1 if action == 0 else 1), 3)
		item.feedback = CENTRAL_ANSWERS[item.channel] if item.channel in item.heard else "Só se ouve a portadora. Chama este canal."
	elif action == 2:
		if channel not in item.heard: item.heard.append(channel)
		item.feedback = CENTRAL_ANSWERS[channel]
		sound.signal_cue()
	elif action == 3:
		if channel not in item.heard:
			item.feedback = "Primeiro chama o canal. Espera por uma resposta à tua pergunta."
		elif channel != 1:
			item.feedback = "A porta continua fechada. A resposta é sempre igual, mesmo quando mudas a pergunta."
			sound.radio_failure()
		else:
			inspected_item.clear()
			remember_detail("live_channel")
			say("VOZ NA PORTA — Estou a carregar no botão por dentro. Agora! DIOGO — Abriu. Deixem a linha ligada até passar a última pessoa.")

func puzzle_required() -> bool:
	return state.region == 13

func show_puzzle() -> void :
	say("ESQUEMA — Liga os relés %s → %s → %s." % [char(65 + relay_order(0)), char(65 + relay_order(1)), char(65 + relay_order(2))])

func relay_order(step: int) -> int:
	return (step * 2 + int(state.region) % 3) % 3

func relay(index: int) -> void :
	if index != relay_order(puzzle):
		puzzle = 0
		say("O disjuntor disparou. Consulta o esquema.")
		return
	puzzle += 1
	sound.relay_cue(puzzle)
	if puzzle >= 3:
		state.loot.append(key("relays"))
		say("Os relés abriram a passagem.")
		save_game()
	else:
		say("Relé %s ligado." % char(65 + index))

func exit_region() -> void :
	if pap_showcase:
		return_to_menu()
		return
	if exploring_previous_regions():
		begin_zone_transition(1)
		return
	if lab_pending():
		say("LEONOR — Preciso de provar qual destas ordens o Miguel assinou. O livro de entradas ainda está na sala.")
		return
	if workshop_pending():
		say("LOPES — Leva a bobina à bancada. Roda-a devagar até sentires a junção da fita.")
		return
	if line_pending():
		say("O portão espera a seleção de uma linha. Segue a cor do cabo na plataforma.")
		return
	if central_pending():
		say("A porta tem abertura dos dois lados. Usa o intercomunicador ou repõe a energia nos relés.")
		return
	var gate_boss: = blocking_boss()
	if gate_boss != null:
		say(gate_boss.title + " ainda controla a saída.")
		return
	if state.region == campaign.size() - 1:
		state.quay_pending = true
		say("DIOGO — A antena está a emitir. Falta responder no rádio do abrigo.")
		save_game()
	else:
		begin_zone_transition(1)

func can_advance_on_foot() -> bool:
	return state.region < campaign.size() - 1 and (exploring_previous_regions() or state.stage >= 3)

func blocking_boss() -> Actor:
	for actor in actors:
		if actor.boss() and actor.hp > 0:
			return actor
	return null

func update_travel_gate(before: Vector2) -> void :
	if leaving or state.hp <= 0 or not at_travel_floor():
		return
	if can_backtrack() and Terrain.WEST_TRAVEL_GATE.has_point(player.position) and not Terrain.WEST_TRAVEL_GATE.has_point(before):
		begin_zone_transition(-1)
	elif can_advance_on_foot():
		var primary: = entered_gate(Terrain.EAST_TRAVEL_GATE, before)
		var trail: = branch_exit_available() and entered_gate(Terrain.BRANCH_EXIT, before)
		var service_lane: = Terrain.DISTRICTS.has(state.region) and entered_gate(Terrain.DISTRICT_EXIT, before)
		if primary or trail or service_lane:
			exit_region()


func entered_gate(gate: Rect2, before: Vector2) -> bool:
	return gate.has_point(player.position) and not gate.has_point(before)


func branch_exit_available() -> bool:
	return Terrain.BRANCHES.has(state.region) and (key("branch_cache") in state.loot or key("mill_dispatch") in state.loot or key("service_repaired") in state.loot)

func begin_zone_transition(direction: int) -> void :
	travel_direction = direction
	leaving = true
	fade = 0.0
	sound.transition_cue()

func update_zone_transition(dt: float) -> void :
	if not reduced_motion:
		fade = move_toward(fade, 0.9, dt * 4.5)
		if fade < 0.9:
			return
	leaving = false
	if travel_direction < 0:
		previous_region()
	elif travel_direction == 0:
		if exploring_previous_regions():
			revisit_region(int(state.travel_frontier.region) - int(state.region))
	else:
		next_region()
	fade = 0.0 if reduced_motion else 0.9

func ending_aftermath() -> String:
	if state.ending.is_empty():
		return ""
	var parts: PackedStringArray = []
	if "3/transfer_witness" in state.loot:
		parts.append("A condutora testemunhou que Miguel saiu nas Galerias.")
	elif "3/case17_copy" in state.loot:
		parts.append("A folha do processo 17 permitiu confirmar a troca da ficha de Tiago.")
	if "6/tape_matched" in state.loot:
		parts.append("A bobina de Lopes ajudou a identificar a falsa chamada na estação.")
	if "3/henrique_proof" in state.loot:
		parts.append("Henrique entregou a folha original ao posto de apoio.")
	if "6/service_arrival" in state.loot:
		parts.append("A passagem de manutenção voltou a ligar a estação à oficina.")
	if "14/camp_letter_delivered" in state.loot:
		parts.append("Celeste acendeu a luz do cais para guiar Tomé.")
	if "5/tape_splice" in state.loot and "6/station_log" in state.loot:
		parts.append("Na estação, Lopes guarda a bobina junto ao livro do chefe de turno. As famílias podem ouvir onde começa a cópia.")
	match int(state.decisions.get("2", 0)):
		1: parts.append("Catarina reúne depoimentos das famílias do transporte do Tiago.")
		2: parts.append("Catarina guarda o depoimento da condutora sem publicar nomes.")
	match int(state.decisions.get("4", 0)):
		1: parts.append("Beatriz e Tomé distribuem as reservas pelo cais.")
		2: parts.append("Tomé continua a procurar Beatriz depois do encerramento do abrigo.")
	var visible_parts := parts.slice(0, 3)
	for i in visible_parts.size():
		visible_parts[i] = localized_words(visible_parts[i])
	return " ".join(visible_parts)

static func ending_for(data: Dictionary) -> String:
	if data.honour >= 72 and int(data.decisions.get("10", 0)) == 1 and int(data.decisions.get("13", 0)) == 1:
		var all: = true
		for record in [2, 9, 10, 11, 12, 13]:
			all = all and record in data.docs
		if all: return "secreto"
	if int(data.reputation.get("Vértice", 0)) >= 5 and int(data.decisions.get("12", 0)) == 2:
		return "organização"
	if int(data.decisions.get("13", 0)) == 2 and (13 in data.docs or int(data.decisions.get("5", 0)) == 1 or int(data.decisions.get("4", 0)) == 1):
		return "sobrevivência"
	if data.honour >= 64 and int(data.relations.get("Miguel", 0)) >= 2:
		return "redenção"
	return "divisão"

func next_region() -> void :
	leaving = false
	if exploring_previous_regions():
		revisit_region(1)
		return
	var via_service: bool = state.region == 5 and key("service_repaired") in state.loot and Terrain.BRANCH_EXIT.has_point(player.position)
	var via_lane: bool = Terrain.DISTRICTS.has(state.region) and Terrain.DISTRICT_EXIT.has_point(player.position)
	state.region += 1
	state.erase("hospital_floor")
	state.erase("mall_floor")
	state.erase("apartment_floor")
	state.stage = 0
	state.x = START.x
	state.y = 233.0 if via_lane else clampf(player.position.y, 454.0, 535.0)
	if via_service:
		state.loot.append(key("service_arrival"))
		state.x = Terrain.TUNNEL_SERVICE.x
		state.y = Terrain.TUNNEL_SERVICE.y
	if state.region == 1:
		state.day += 3
		state.minute = 466.0
	else:
		advance_clock(12.0)
	load_region()
	player.face = Vector2.RIGHT
	if via_service:
		say("DIOGO — Entrei pelo corredor da manutenção. A plataforma está a norte. Primeiro vou verificar este painel.", 9.0)
	elif state.region in [2, 4, 5, 8, 11]:
		caption_time = 3.8
		arrival_line = region.lead
		arrival_line_at = elapsed + 2.5
	else:
		say(region.lead, 8.5)
	save_game()

func at_travel_floor() -> bool:
	return mall_floor() < 0 and apartment_floor() == 0 and hospital_floor() == 0

func can_backtrack() -> bool:
	return state.region > 0 and ( not demo_active or pap_rehearsal) and not pap_showcase and at_travel_floor()

func exploring_previous_regions() -> bool:
	return state.has("travel_frontier")

func mission_region() -> String:
	var index: int = state.travel_frontier.region if exploring_previous_regions() else state.region
	return str(campaign[index].name)

func can_resume_mission() -> bool:
	return exploring_previous_regions() and at_travel_floor() and safe_to_autosave() and not leaving

func resume_mission_from_pause() -> void :
	if not paused or not can_resume_mission():
		return
	paused = false
	begin_zone_transition(0)

func previous_region() -> void :
	if not can_backtrack():
		return
	if not exploring_previous_regions():
		var anchor: = player.position
		if Terrain.WEST_TRAVEL_GATE.has_point(anchor):
			anchor.x = Terrain.WEST_TRAVEL_GATE.end.x + Actor.RADIUS
		state.travel_frontier = {"region": state.region, "stage": state.stage, "at": anchor}
	revisit_region(-1)

func revisit_region(direction: int) -> void :
	state.region += direction
	state.erase("hospital_floor")
	state.erase("mall_floor")
	state.erase("apartment_floor")
	var arrival: = START if direction > 0 else Terrain.EXIT - Vector2(75, 0)
	state.stage = 3
	if state.region == state.travel_frontier.region:
		state.stage = state.travel_frontier.stage
		arrival = state.travel_frontier.at
		state.erase("travel_frontier")
	state.x = arrival.x
	state.y = arrival.y
	load_region()
	player.face = Vector2.RIGHT if direction > 0 else Vector2.LEFT
	caption = str(region.name)
	caption_time = 3.0
	save_game()

func update_pharmacy_dialogue() -> void :
	for actor in actors:
		if actor.hp > 0 and not actor.friendly() and actor.role != "Routine" and actor.awareness >= 0.4 and player.position.distance_to(actor.position) < 225:
			if subtitle_time > 0 and subtitle.begins_with("INÊS"):
				ines_deferred = subtitle
				subtitle_time = 0
				voice.cancel()
			return
	if subtitle_time <= 0 and not ines_deferred.is_empty():
		var line: = ines_deferred
		ines_deferred = ""
		say(line)

func say(text: String, length: float = 6.5) -> void :
	arrival_line = ""
	if is_instance_valid(sound) and text.contains("RÁDIO"):
		sound.signal_cue()
	subtitle = text
	speech_rows.clear()
	for part in speaker_regex.search_all(text):
		var source_name := part.get_string(1).strip_edges()
		var name := source_name if source_name in ["07", "ECO", "MNEMOS"] else source_name.capitalize()
		speech_rows.append({"name": name, "words": part.get_string(2).strip_edges()})
	if speech_rows.is_empty():
		speech_rows.append({"name": "", "words": text})
	voice.active = not menu and not sound.muted and DisplayServer.get_name() != "headless"
	var pan: = clampf((dialogue_focus.x - player.position.x) / 160.0, -0.5, 0.5) if focus_time > 0 else 0.0
	spoken_duration = voice.speak(text, speech_rows, pan, LANGUAGE_CODES[voice_language])
	for row in speech_rows:
		row.source = row.words
		row.words = localized_words(row.source)
	speech_cues.clear()
	var reading_time: = 0.0
	for row in speech_rows:
		speech_cues.append(reading_time)
		reading_time += clampf(float(row.words.length()) / 19.0, 1.5, 8.0)
	subtitle_duration = maxf(length, spoken_duration + 0.4) if spoken_duration > 0.0 else maxf(length, reading_time)
	if reading_time > 0.0:
		for i in range(speech_cues.size()):
			speech_cues[i] = speech_cues[i] * subtitle_duration / reading_time
	subtitle_time = subtitle_duration

func localized_words(source: String) -> String:
	if subtitle_language == 0: return source
	var code: String = LANGUAGE_CODES[subtitle_language]
	var dialogue: Dictionary = dialogue_catalog.get(source, {})
	var options_for_text: Dictionary = text_catalog.get(source, {})
	var translation: String = options_for_text.get(code, "")
	if translation.strip_edges().is_empty():
		translation = dialogue.get(code, "")
	if not translation.strip_edges().is_empty():
		return translation
	for prefix in ["Falar com ", "Examinar · ", "Ler · "]:
		if source.begins_with(prefix):
			var label := source.trim_prefix(prefix)
			return localized_words(prefix + "%s") % localized_words(label)
	return source

func change_dialogue_language(audio: bool) -> void :
	if audio:
		voice_language = (voice_language + 1) % LANGUAGE_CODES.size()
		voice.cancel()
	else:
		subtitle_language = (subtitle_language + 1) % LANGUAGE_CODES.size()
		$Terrain.queue_redraw()
		$Terrain.refresh_facade_signs()
		for row in speech_rows:
			row.words = localized_words(row.get("source", row.words))
		if not radio_channel.is_empty():
			radio_panel.open(RadioDialogue.CONTACTS[radio_channel], radio_history[radio_channel])
			radio_panel.set_suggestions(RadioDialogue.suggestions(radio_channel, radio_pending, state), radio_pending != 0)
		hud.queue_redraw()
	save_presentation()

func visible_speech_row() -> Dictionary:
	if speech_rows.is_empty():
		return {}
	if voice.current_row >= 0:
		return speech_rows[mini(voice.current_row, speech_rows.size() - 1)]
	var elapsed_line: = subtitle_duration - subtitle_time
	if spoken_duration > 0.0 and elapsed_line >= spoken_duration - 0.1:
		return speech_rows.back()
	for index in range(speech_cues.size() - 1, -1, -1):
		if elapsed_line >= speech_cues[index]:
			return speech_rows[index]
	return speech_rows[0]

func current_save_path() -> String:
	return demo_save_path if demo_active else save_path

func read_campaign_save(path: String) -> Dictionary:
	var primary: = read_save_slot(path)
	return read_save_slot(path + ".bak") if primary.is_empty() else primary

func read_save_slot(path: String) -> Dictionary:
	var file: = FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 4:
		return {}
	var encoded_size: = file.get_32()
	if encoded_size == 0 or encoded_size != file.get_length() - 4:
		return {}
	file.seek(0)
	var data: Variant = file.get_var()
	if not data is Dictionary or not data.get("region") is int or int(data.region) not in range(campaign.size()):
		return {}
	if not data.get("stage") is int or int(data.stage) not in range(4):
		return {}
	if not data.get("loot") is Array or not data.get("docs") is Array or not data.get("dead") is Array or not data.get("decisions") is Dictionary:
		return {}
	return data if save_fields_valid(data) else {}

func save_fields_valid(data: Dictionary) -> bool:
	if not data.get("saved_at_local", "") is String:
		return false
	if data.has("travel_frontier"):
		var frontier: Variant = data.travel_frontier
		if not frontier is Dictionary or not frontier.get("region") is int or not frontier.get("stage") is int:
			return false
		if frontier.region <= data.region or frontier.region >= campaign.size() or frontier.stage not in range(4):
			return false
		if not frontier.get("at") is Vector2 or not frontier.at.is_finite() or not Terrain.BOUNDS.grow(0.1).has_point(frontier.at):
			return false
	var logs: Variant = data.get("radio_log", {})
	if not logs is Dictionary: return false
	for channel in logs:
		if not logs[channel] is Dictionary: return false
		for field in ["speaker", "place", "time", "line"]:
			if not logs[channel].get(field) is String: return false
	for key in INITIAL:
		if not data.has(key):
			continue
		var expected: = typeof(INITIAL[key])
		var actual: = typeof(data[key])
		if expected == TYPE_FLOAT:
			if actual not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(data[key])):
				return false
		elif expected != actual:
			return false
	for field in ["hospital_floor", "apartment_floor", "crate_order"]:
		if data.has(field) and not data[field] is int:
			return false
	if int(data.get("crate_order", 0)) not in range(PHARMACY_CRATES.size()):
		return false
	if data.has("achievements") and not data.achievements is Array:
		return false
	return int(data.get("hp", 100)) in range(1, 101) and int(data.get("weapon", 0)) in [0, 1]

func find_spare_key(id: String) -> void :
	remember_detail(id)
	say("Encontraste uma chave do posto. Entrega as três na portinhola do correio.")

func spare_keys_ready() -> bool:
	return "0/spare_0" in state.loot and "0/spare_1" in state.loot and "0/spare_2" in state.loot and "0/keys_returned" not in state.loot

func return_spare_keys() -> void :
	remember_detail("keys_returned")
	open_inspection({"kind": "paper", "header": "Posto de Arouca", "title": "Recado de Joaquim", 
		"detail": "Obrigado pelas chaves. A Inês costumava guardar a terceira para quem chegava depois da hora. Vou continuar a deixá-la aqui.", "stamp": "CORREIO"})

func begin_full(resume: bool) -> void :
	var previous_mode: = demo_active
	demo_active = false
	if not begin(resume):
		demo_active = previous_mode

func begin_demo(index: int, resume: bool = false) -> void :
	var previous_mode: = demo_active
	demo_active = true
	if not begin(resume, index):
		demo_active = previous_mode

func begin_pap_showcase(decision: int) -> void :
	begin_demo(13 + decision)
	if pap_showcase:
		say("PAP — Escolha predefinida: %s. Segue para o abrigo." % ("partilhar mantimentos" if decision == 1 else "guardar mantimentos"))

func begin_rehearsal(scene: String = "") -> void :
	var sample: Dictionary
	match scene:
		"tutorial":
			sample = {"region": 0, "stage": 0, "x": Terrain.DEFENCE_START.x - 56.0, "y": Terrain.DEFENCE_START.y, "bandages": 2}
		"tome":
			sample = {"region": 4, "stage": 0, "x": Terrain.TOME_CAMP.x - 39.0, "y": Terrain.TOME_CAMP.y + 5.0}
		"pump":
			sample = {"region": 2, "stage": 2, "x": Terrain.FUEL_STOP.x, "y": Terrain.FUEL_STOP.y + 32.0}
		"generator":
			sample = {"region": 2, "stage": 2, "x": Terrain.GENERATOR.x, "y": Terrain.GENERATOR.y + 23.0, "loot": ["2/fuel"]}
		"travel":
			sample = {"region": 3, "stage": 3, "x": Terrain.WEST_TRAVEL_GATE.end.x + 42.0, "y": Terrain.WEST_TRAVEL_GATE.get_center().y, "decisions": {"3": 1}}
		"training":
			sample = {"region": 0, "stage": 2, "x": Terrain.DEFENCE_START.x - 24.0, "y": Terrain.DEFENCE_START.y}
		"boss":
			sample = {"region": 5, "stage": 3, "x": 1600.0, "y": 550.0, "bandages": 4, 
				"loot": ["5/tape_splice", "5/relays"], "dead": ["5/O_Engenheiro_Corrompido", "5/O_Bruto_de_Corrente"]}
		"mall":
			sample = {"region": 2, "stage": 2, "mall_floor": 1, "x": MALL_CASE_AT.x - 52.0, "y": MALL_CASE_AT.y,
				"loot": ["1/dispatch_time"]}
		"lockpick":
			sample = {"region": 2, "stage": 2, "mall_floor": 1, "x": MALL_CASE_AT.x - 18.0, "y": MALL_CASE_AT.y,
				"loot": ["1/dispatch_time"]}
		"":
			sample = rehearsal_checkpoint
		_:
			return
	if sample.is_empty():
		return
	if not scene.is_empty():
		rehearsal_scene = scene
	demo_active = true
	begin(false, -1, sample)

func request_new_demo(index: int) -> void :
	if read_campaign_save(demo_save_path).is_empty():
		begin_demo(index)
	else:
		demo_to_replace = index
		confirm = true

func cancel_start_confirmation() -> void :
	confirm = false
	demo_to_replace = -1

func accept_start_confirmation() -> void :
	if demo_to_replace >= 0:
		begin_demo(demo_to_replace)
	else:
		begin_full(false)

func open_island_campaign(prologue_only: bool = false) -> void :
	var island: = preload("res://scripts/island_campaign.gd").new()
	island.controls = controls
	island.testing = testing
	island.prologue_only = prologue_only
	island.z_index = 100
	var overlay: = CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	overlay.add_child(island)
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var restore_campaign: = func():
		overlay.queue_free()
		process_mode = Node.PROCESS_MODE_INHERIT
		show()
		hud.layout = ""
	island.returned_to_menu.connect(restore_campaign)
	island.prologue_finished.connect( func():
		restore_campaign.call()
		begin_full(false)
	)


func return_to_menu() -> void :
	close_radio_channel()
	save_game()
	resume_play()
	controls_guide = false
	testing_gamepad = false
	demo_menu = false
	rehearsal_menu = false
	cancel_start_confirmation()
	map_open = false
	bag = false
	journal = false
	subtitle_time = 0.0
	voice.cancel()
	inspected_item.clear()
	pap_showcase = false
	pap_rehearsal = false
	pap_result = ""
	menu = true

func begin(resume: bool, demo_region: int = -1, rehearsal_state: Dictionary = {}) -> bool:
	var recovered: = false

	if not resume and not demo_active and not testing:
		var data: = read_campaign_save(save_path)
		var old_ids: Array = []
		add_achievement_ids(old_ids, data.get("achievements", []))
		add_achievement_ids(old_ids, achievements_from_progress(data))
		if write_achievement_profile(old_ids) != OK:
			return false
	if resume:
		var loaded: = read_save_slot(current_save_path())
		if loaded.is_empty():
			loaded = read_save_slot(current_save_path() + ".bak")
			recovered = not loaded.is_empty()
		if loaded.is_empty():
			return false
		state = INITIAL.duplicate(true)
		state.merge(loaded, true)
		advance_clock(0.0)
	else:
		state = INITIAL.duplicate(true)
		if not testing:
			state.crate_order = randi_range(0, PHARMACY_CRATES.size() - 1)
		if not rehearsal_state.is_empty():
			state.merge(rehearsal_state.duplicate(true), true)
		elif demo_region in [-1, 0]:
			state.memory_prologue = true
			state.x = 244.0
			state.y = 324.0
		if demo_region == 13:
			state.region = 13
			state.stage = 3
			state.x = CENTRAL_RECEIVER.x
			state.y = CENTRAL_RECEIVER.y + 25
		if demo_region == 6:
			state.region = 6
			state.stage = 2
			state.x = METRO_SIGNAL.x - 72
			state.y = METRO_SIGNAL.y
		if demo_region == 2:
			state.region = 2
			state.stage = 2
			state.x = 475.0
			state.y = 621.0
			state.loot = ["1/dispatch_time"]
		elif demo_region in [14, 15]:
			state.region = 14
			state.stage = 3
			state.x = 1140.0
			state.y = 699.0
			state.decisions["4"] = demo_region - 13
	pap_showcase = not resume and demo_region in [14, 15]
	pap_rehearsal = not rehearsal_state.is_empty()
	radio_history.clear()
	pap_result = ""
	menu = false
	demo_menu = false
	rehearsal_menu = false
	saved_notice_until = 0.0
	save_error_until = 0.0
	achievements_open = false
	achievement_notice = ""
	achievement_queue.clear()
	resume_play()
	controls_guide = false
	cancel_start_confirmation()
	bag = false
	sprint_latched = false
	stamina = 100.0
	bruma_exposure = 0.0
	swing = 0.0
	torch = false
	leaving = false
	journal = false
	map_open = false
	subtitle_time = 0.0
	voice.cancel()
	load_region()
	if resume and state.get("dog_adopted", false) and not state.get("companion_hint_seen", false):
		caption = companion_access_hint()
		caption_time = 9.0
		state.companion_hint_seen = true
	if resume and demo_active and state.region == 0 and state.stage >= 3:
		pap_result = "Encontraste o caderno de Miguel e recebeste a primeira resposta de ECO."
	if not resume and state.region == 0 and not pap_rehearsal:
		sound.transition_cue()
		say("MIGUEL — Diogo, pus o pão no forno. Se cheirar a queimado, desta vez a culpa é minha. Chega aqui à mesa, quero mostrar-te uma coisa.")
	save_game()
	if recovered:
		caption = "Progresso recuperado da cópia de segurança"
		caption_time = 5.0
	return true

func save_game() -> Error:
	save_timer = 0
	if pap_showcase:
		return OK
	if pap_rehearsal:
		if menu or state.hp <= 0:
			return ERR_UNAVAILABLE
		state.x = player.position.x
		state.y = player.position.y
		saved_notice_until = elapsed + 2.0
		save_error_until = 0.0
		rehearsal_checkpoint = state.duplicate(true)
		return OK
	for id in achievements_from_progress(state):
		award_achievement(id)
	if testing: return OK
	if menu or state.hp <= 0: return ERR_UNAVAILABLE
	if not save_fields_valid(state):
		save_error_until = elapsed + 3.0
		return ERR_INVALID_DATA
	var saved_x: = player.position.x
	if leaving:
		saved_x = clampf(saved_x, Terrain.WEST_TRAVEL_GATE.end.x + Actor.RADIUS, Terrain.EAST_TRAVEL_GATE.position.x - Actor.RADIUS)
	state.x = saved_x
	state.y = player.position.y
	var previous_stamp: String = state.get("saved_at_local", "")
	state.saved_at_local = Time.get_datetime_string_from_system(false, true)
	var path: = current_save_path()
	var result: = write_saved_variant(path, state)
	if result == OK:
		saved_notice_until = elapsed + 2.0
		save_error_until = 0.0
		var backup_result: = write_saved_variant(path + ".bak", state)
		if backup_result != OK:
			push_warning("Não foi possível atualizar a cópia da gravação: %s" % error_string(backup_result))
	if result == OK and not demo_active:
		var profile_result: = write_achievement_profile(earned_achievements())
		if profile_result != OK:
			push_warning("Não foi possível guardar o perfil de conquistas: %s" % error_string(profile_result))
	if result != OK:
		state.saved_at_local = previous_stamp
		save_error_until = elapsed + 3.0
	return result

func write_saved_variant(path: String, data: Variant) -> Error:
	var file: = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(data)
	file.flush()
	var result: = file.get_error()
	file.close()
	return DirAccess.rename_absolute(path + ".tmp", path) if result == OK else result

func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		fuel_hold_inputs.clear()
		if is_instance_valid(player) and not menu and not paused and not leaving and state.hp > 0 and state.ending.is_empty() and pap_result.is_empty() and radio_channel.is_empty() and inspected_item.is_empty() and not (map_open or bag or journal or achievements_open):
			stop_player_input()
			paused_for_focus = true
			paused = true
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(player):
		save_game()

func map_floor_id() -> int:
	return 3 + mall_floor() if mall_floor() >= 0 else hospital_floor() + apartment_floor()

func local_map_discoveries() -> Dictionary:
	var cache_key: = Vector2i(int(state.region), map_floor_id())
	if cache_key != discovery_refresh_key:
		discovery_locations = build_local_map_discoveries()
		discovery_refresh_key = cache_key
	return discovery_locations


func build_local_map_discoveries() -> Dictionary:
	if mall_floor() >= 0:
		return {
			"lift": [Terrain.MALL_LIFT, "Elevador"], 
			"stairs": [Terrain.MALL_UP, "Escadas"], 
			"garage_desk": [GARAGE_COMPARE, "Balcão do parque"], 
		} if mall_floor() == 0 else {"stairs": [Terrain.MALL_UP, "Escadas"]}
	if not at_travel_floor():
		return {}
	var index: = int(state.region)
	var position: Vector2 = {
		3: Terrain.GUARD_POST, 4: Terrain.TOME_CAMP, 5: Terrain.WORKSHOP_BENCH, 6: METRO_SIGNAL, 
	}.get(index, Terrain.REGION_ART_FEET[index])
	var discoveries: = {"landmark": [position, Terrain.REGION_LANDMARK_NAMES[index]]}
	if $Terrain.has_district():
		var district: Array = Terrain.DISTRICTS[index]
		for slot in range(2):
			discoveries["district_%d" % slot] = [$Terrain.district_door(slot), district[slot]]
	if Terrain.BRANCHES.has(index):
		discoveries["trail"] = [$Terrain.branch_register(), Terrain.BRANCHES[index][0]]
	if index == 2:
		discoveries["entrance"] = [Terrain.ENTRANCES[1], "Receção do hospital"]
		discoveries["fuel"] = [Terrain.FUEL_STOP, "Posto de combustível"]
	if index == 5:
		discoveries["workshop_yard"] = [Terrain.WORKSHOP_ENCOUNTER, "Pátio de carga"]
	if index == 6:
		discoveries["cabine"] = [Vector2(755, 485), "Cabine"]
		discoveries["relay"] = [STATION_REPEATER, "Repetidor"]
		if "5/service_repaired" in state.loot:
			discoveries["service"] = [Terrain.TUNNEL_SERVICE, "Corredor de serviço"]
	return discoveries


func discovery_key(id: String) -> String:
	return key("map_%d_%s" % [map_floor_id(), id])


func update_map_discoveries() -> void :
	if elapsed < discovery_check_at or pap_showcase:
		return
	discovery_check_at = elapsed + 0.25
	var locations: = local_map_discoveries()
	var discovered_any: = false
	for id: String in locations:
		var marker: Array = locations[id]
		var at: Vector2 = marker[0]
		var token: = discovery_key(id)
		if token not in state.loot and player.position.distance_squared_to(at) <= 90.0 * 90.0 and not has_cover(player.position, at.move_toward(player.position, 16.0), 1):
			state.loot.append(token)
			discovered_any = true
			caption = "Descoberta · " + str(marker[1])
			caption_time = 2.2
			sound.interaction_cue()
	if not discovered_any:
		return
	var complete_token: = key("map_complete_%d" % map_floor_id())
	var complete: = true
	for id: String in locations:
		if discovery_key(id) not in state.loot:
			complete = false
			break
	if complete and complete_token not in state.loot:
		state.loot.append(complete_token)
		state.parts += 2
		caption = "Zona mapeada · +2 peças"
		caption_time = 3.2
		award_achievement("mapmaker")
	save_game()


func map_pin() -> Variant:
	var mark: Variant = state.get("map_marker")
	if mark is Dictionary and mark.get("region") == state.region and mark.get("floor") == map_floor_id():
		var at: Variant = mark.get("position")
		if at is Vector2 and at.is_finite() and $Terrain.playable_bounds().has_point(at):
			return at
	return null

func place_map_pin(at: Vector2) -> void :
	if $Terrain.playable_bounds().has_point(at):
		state.map_marker = {"region": state.region, "floor": map_floor_id(), "position": at}
		save_game()

func clear_map_pin() -> void :
	if map_pin() != null:
		state.erase("map_marker")
		save_game()

func navigation_target() -> Vector2:
	if defence_step >= 0:
		return Terrain.DEFENCE_DUMMY
	if exploring_previous_regions() and at_travel_floor():
		return forward_route_target()
	if school_pending():
		if not school_routes_open(): return SCHOOL_DESK
		var desk_radio: = SCHOOL_DESK + Vector2(90, 0)
		var courier: = SCHOOL_DESK + Vector2(0, 82)
		return desk_radio if player.position.distance_squared_to(desk_radio) <= player.position.distance_squared_to(courier) else courier
	if lab_pending(): return LAB_REGISTER + Vector2(105, 0) if lab_orders_available() else LAB_REGISTER
	if workshop_pending():
		if player.position.y >= Terrain.ORIGINAL_SOUTH or player.position.distance_to(Terrain.WORKSHOP_REGISTER) < player.position.distance_to(Terrain.WORKSHOP_BENCH):
			if key("maintenance_read") not in state.loot: return Terrain.WORKSHOP_REGISTER
			if state.parts > 0: return Terrain.WORKSHOP_REGISTER + Vector2(50, 0)
		return Terrain.WORKSHOP_BENCH
	if quay_pending(): return QUAY_RADIO
	if line_pending(): return Vector2(1520, 500)
	if mall_floor() >= 0:
		if key("garage_route") in state.loot and not exploring_previous_regions():
			return Terrain.MALL_UP if mall_floor() == 0 else Terrain.MALL_DOWN if mall_floor() == 2 else Vector2(1050, 590)
		if garage_investigation_pending():
			if mall_floor() == 0:
				return GARAGE_COMPARE if key("van_receipt") in state.loot else GARAGE_CAR_AT
			return Terrain.MALL_DOWN
		if mall_receipt_pending():
			return Vector2(1260, 706) if mall_floor() == 0 else Terrain.MALL_DOWN
		return Terrain.MALL_CACHE if key("mall_%d" % mall_floor()) not in state.loot else Vector2(1050, 626) if mall_floor() == 1 else Terrain.MALL_UP if mall_floor() == 0 else Terrain.MALL_DOWN
	if opening_memory_pending():
		return MEMORY_AT
	if pap_showcase:
		return Vector2(1210, 665)
	if state.region == 11 and state.stage == 2 and not clue_ready():
		return ARCHIVE_MEMORY_AT
	if radio_check_pending():
		return Terrain.RADIO
	if state.region == 1 and state.stage == 2:
		return PHARMACY_GUIDE if key("dispatch_time") in state.loot else DISPATCH_BOARD
	if state.region == 6 and state.stage == 2 and key("repeater") not in state.loot:
		return STATION_REPEATER if station_searching() else METRO_SIGNAL
	if hospital_floor() > 0:
		return hospital_floor_target()
	if apartment_floor() == 1 and state.stage >= 3:
		return Terrain.MIGUEL_STAIRS
	if state.region == 2 and state.decisions.has("2") and key("radio_receipt") not in state.loot:
		return HOSPITAL_RECEIPT
	if state.region == 2 and state.stage == 2 and not hospital_powered():
		var fuel_target := Terrain.GENERATOR if key("fuel") in state.loot or key("primed") in state.loot else Terrain.FUEL_STOP
		if garage_investigation_pending() and player.position.distance_squared_to(MALL_ENTRY) < player.position.distance_squared_to(fuel_target):
			return MALL_ENTRY
		return fuel_target
	match int(state.stage):
		0: return lead_position()
		1: return Terrain.OPTIONAL if clothesline_pending() else MIGUEL_NOTE if apartment_floor() == 1 else Terrain.MIGUEL_LIFT
		2:
			if state.region == 3 and key("branch_register") in state.loot and player.position.y > Terrain.ORIGINAL_SOUTH:
				return Terrain.MILL_RELAY
			if state.region == 4:
				return Terrain.REFUGE_LIST
			return (MIGUEL_NOTE if apartment_floor() == 1 else Terrain.MIGUEL_STAIRS) if state.region == 0 else Terrain.CLUE
	if central_pending():
		return CENTRAL_RECEIVER
	if rui_pending():
		return RUI_POST
	if souto_choice_pending():
		return Terrain.GUARD_DECISION
	if camp_choice_pending():
		return Terrain.TOME_CAMP
	var gate_boss: = blocking_boss()
	if gate_boss != null:
		return gate_boss.position
	return Terrain.EXIT if state.region == campaign.size() - 1 else forward_route_target()


func hospital_floor_target() -> Vector2:
	if hospital_floor() == 1:
		if "2/operation" not in state.loot: return OPERATING_ROOM
		if "2/xray" not in state.loot: return XRAY_ROOM
		if "2/ward" not in state.loot: return Terrain.STAIRS
	elif "2/ward" not in state.loot:
		return WARD_RECORDS
	return Terrain.STAIRS_DOWN


func forward_route_target() -> Vector2:
	if Terrain.DISTRICTS.has(state.region) and player.position.y < 294:
		return Terrain.DISTRICT_EXIT.get_center()
	if branch_exit_available() and player.position.y > Terrain.ORIGINAL_SOUTH + 32:
		return Terrain.BRANCH_EXIT.get_center()
	return Terrain.EAST_TRAVEL_GATE.get_center()

func garage_investigation_pending() -> bool:
	return state.region == 2 and state.stage == 2 and "1/dispatch_time" in state.loot


func mall_receipt_pending() -> bool:
	return "2/mall_case_pocket_1_find_0" in state.loot and "2/van_receipt" not in state.loot

func reveals_map_markers() -> bool:
	return guided_exploration or demo_active or pap_showcase or defence_step >= 0


func shows_objective_route() -> bool:
	return reveals_map_markers() or exploring_previous_regions() or can_advance_on_foot()


func exploration_clue() -> String:
	if garage_investigation_pending():
		match mall_floor():
			0:
				if key("van_receipt") in state.loot: return "O balcão do parque fica junto ao elevador. Leva para lá o talão."
				return "Procura a manta azul no lugar 03. O talão está na pala do carro."
			1, 2:
				return "Segue a indicação do parque nas escadas a leste."
		if not hospital_powered():
			return "Segue a placa do combustível ou entra nas Galerias e procura as escadas para o parque."
	if state.region == 6 and station_searching():
		return "Segue o cabo laranja junto à plataforma. O sinal de três toques fica mais alto à medida que te aproximas."
	if state.region == 3 and state.stage == 2:
		if key("branch_register") in state.loot and player.position.y > 785.0:
			return "Segue o cabo até ao repetidor dos Moinhos, junto ao muro sul."
		return "O livro está no posto a norte. Para tentar pelo rádio, procura o livro de ronda na entrada poente dos Moinhos."
	if state.region == 3 and state.stage == 0:
		return "Vê a placa azul do posto no lado norte da estrada. Segue a faixa de pedra até à porta."
	if state.region == 4 and state.stage == 0:
		return "Segue o trilho para sul até veres a fogueira do Tomé."
	if state.region == 4 and state.stage == 2:
		return "A lista dos evacuados está na mesa junto à fogueira, na clareira a norte do muro."
	var goal: = navigation_target()
	if player.position.distance_to(goal) < 125.0:
		return "Estás perto. Procura uma entrada ou algo que possas examinar."
	if not at_travel_floor():
		return "Procura na planta deste piso e confirma os nomes nas portas."
	var side := "do lado norte da estrada" if goal.y < 404.0 else "do lado sul da estrada" if goal.y > 544.0 else "junto à estrada"
	var stretch: = "na parte poente" if goal.x < 635.0 else "na parte central" if goal.x < 1265.0 else "na parte nascente"
	return localized_words("Procura %s, %s desta zona.") % [localized_words(side), localized_words(stretch)]


func guidance_target() -> Vector2:
	var destination: = navigation_target()
	var floor_id: = map_floor_id()
	if destination == guidance_goal and floor_id == guidance_floor and elapsed < guidance_until:
		return guidance_step
	guidance_until = elapsed + 0.2
	guidance_goal = destination
	guidance_floor = floor_id
	guidance_step = destination
	var origin: = player.position
	if clear_guidance_segment(origin, destination):
		guidance_path = PackedVector2Array([origin, destination])
		return destination
	var path: PackedVector2Array = $Terrain.route(origin, destination)
	guidance_path = path
	for step: Vector2 in path:
		if not clear_guidance_segment(origin, step):
			break
		guidance_step = step
		if origin.distance_squared_to(step) > 100.0 * 100.0:
			break
	if guidance_step.distance_squared_to(origin) < 4.0 and path.size() > 1:
		guidance_step = path[1]
	return guidance_step

func clear_guidance_segment(origin: Vector2, target: Vector2) -> bool:
	return $Terrain.guidance_segment_clear(origin, target)

func request_defence(action: String) -> void :
	queued_defence = ""
	if try_defence(action):
		return
	if stamina >= (18.0 if action == "guard" else 24.0):
		queued_defence = action
		queued_defence_until = elapsed + 0.15

func try_defence(action: String) -> bool:
	return start_guard() if action == "guard" else start_dodge()

func start_guard() -> bool:
	if guard_cooldown > 0 or swing > 0 or dodge_left > 0 or player.recovery > 0 or attack_preparation > 0 or stamina < 18: return false
	attack_requested = false
	guard_heading = player.face.normalized()
	guard_left = 0.32
	guard_cooldown = 0.85
	stamina -= 18
	return true

func is_pad_back(action: String) -> bool:
	return action == "back" or (controls.pad["back"] < 0 and action == "attack")

func start_dodge() -> bool:
	if dodge_left > 0.0 or swing > 0.0 or player.recovery > 0.0 or attack_preparation > 0.0 or guard_left > 0.0 or stamina < 24.0:
		return false
	var direction: = controls.direction()
	dodge_heading = player.face.normalized() if direction.is_zero_approx() else direction.normalized()
	attack_requested = false
	dodge_left = 0.25
	stamina -= 24.0
	if defence_step >= 0:
		defence_dodged = true
	return true

func begin_defence_training() -> void :
	defence_step = 0
	defence_next = elapsed + 0.65
	say("Olha para o poste. Quando o círculo dourado estiver quase completo, apara. A seguir, experimenta a esquiva.")

func update_defence_training() -> void :
	if defence_step < 0:
		return
	if not Terrain.DEFENCE_AREA.grow(10.0).has_point(player.position):
		defence_step = -1
		for i in range(hazards.size() - 1, -1, -1):
			if hazards[i].has("training_step"):
				hazards[i].outline.queue_free()
				hazards.remove_at(i)
		return
	if elapsed < defence_next:
		return
	var guard: bool = DEFENCE_SEQUENCE[defence_step] == "guard"
	var delay: = 1.05 if defence_step < 2 else 0.78
	var center: = Terrain.DEFENCE_START if guard else player.position
	pulse(center, 34.0 if guard else 28.0, delay, delay + 0.22, 0)
	var hazard: Dictionary = hazards.back()
	hazard["training_step"] = defence_step
	if guard:
		hazard.outline.default_color = Color("#f1cf85")
		hazard.visual.color = Color(0.94, 0.74, 0.32, 0.23)
	defence_dodged = false
	defence_next = INF

func resolve_defence_training(hazard: Dictionary) -> void :
	if defence_step < 0 or int(hazard.training_step) != defence_step:
		return
	var guard: bool = DEFENCE_SEQUENCE[defence_step] == "guard"
	var within: bool = player.position.distance_squared_to(hazard.at) < pow(hazard.radius + Actor.RADIUS, 2)
	var success: bool = within and guard_faces(Terrain.DEFENCE_DUMMY) if guard else defence_dodged and ( not within or dodge_left > 0.05)
	if success:
		defence_step += 1
		sound.interaction_cue()
		if defence_step == DEFENCE_SEQUENCE.size():
			defence_step = -1
			remember_detail("defence_training")
			say("Treino concluído. Podes voltar ao poste sempre que quiseres praticar.")
			return
		if defence_step == 2:
			say("Agora faz os dois movimentos com menos tempo para reagir.")
		else:
			caption = "Movimento certo"
			caption_time = 1.15
	else:
		caption = "Tenta de novo · olha para o poste e espera pelo fim do aviso" if guard else "Tenta de novo · esquiva para fora do círculo"
		caption_time = 1.35
	defence_next = elapsed + 1.2

func guard_faces(at: Vector2) -> bool:
	var incoming: = player.position.direction_to(at)
	return guard_left > 0.0 and (incoming.is_zero_approx() or guard_heading.dot(incoming) >= 0.5)

func parry_melee(hazard: Dictionary) -> bool:
	if guard_left <= 0 or not hazard.get("parryable", false): return false
	var attacker: = hazard.get("attacker") as Actor
	if not is_instance_valid(attacker) or attacker.hp <= 0: return false
	if not guard_faces(attacker.position): return false
	guard_left = 0.0
	attacker.recovery = maxf(attacker.recovery, 0.88)
	attacker.counter_until = elapsed + 0.88
	stamina = minf(100.0, stamina + 10.0)
	for follow_up: Dictionary in hazards:
		if follow_up.get("attacker") == attacker and follow_up.wait > 0.0:
			follow_up.spent = true
			follow_up.life = 0.0
			follow_up.outline.hide()
	sound.impact_cue()
	show_combat_result("Golpe aparado")
	return true

func show_combat_result(message: String) -> void :
	combat_result = message
	combat_result_until = elapsed + 1.45

func attack() -> void :
	var thrust: bool = state.weapon == 1
	var cost: = 22.0 if thrust else 16.0
	if swing > 0 or stamina < cost:
		return
	var reach: = 91.0 if thrust else 65.0
	var angle: = 0.36 if thrust else 0.95
	swing = 0.56 if thrust else 0.31
	stamina -= cost
	player.windup = 0.0
	player.recovery = 0.24 if thrust else 0.13
	player.attack_is_thrust = thrust
	player.attack_release = 0.24 if thrust else 0.18
	var trail: = AttackFX.new()
	trail.position = player.position
	trail.heading = player.face
	trail.reach = reach
	trail.half_angle = angle
	trail.thrust = thrust
	effects.add_child(trail)
	var hit: = false
	for actor in actors:
		var offset: = actor.position - player.position
		if actor.hp <= 0 or actor.friendly() or offset.length_squared() > reach * reach:
			continue
		if offset.length_squared() > 0.01 and player.face.dot(offset.normalized()) < cos(angle):
			continue
		if has_cover(player.position, actor.position):
			show_combat_result("Golpe bloqueado pelo cenário")
			continue
		var damage: = (36 if thrust else 25) + int(state.upgrade) * 7
		var blocked: = actor.role in ["Armoured", "BossShield"] and actor.face.dot( - offset.normalized()) > 0.4 and actor.windup <= 0 and actor.recovery <= 0
		if blocked:
			damage = maxi(6, damage / 3)
			if actor.encounter_id == "workshop_guard":
				show_combat_result("A armadura segura o golpe · procura o flanco")
		elif actor.encounter_id == "workshop_guard":
			show_combat_result("Atingiste uma abertura na armadura")
		if not blocked and actor.counter_until > elapsed:
			actor.counter_until = 0.0
			damage += 8
			show_combat_result("Contra-ataque · abertura aproveitada")
		var interrupted: = thrust and not actor.boss() and actor.windup > 0
		if interrupted:
			cancel_preparation(actor)
		actor.hp -= damage
		actor.hit_flash = 0.14
		var contact_direction := player.face if offset.is_zero_approx() else offset.normalized()
		var force := float(damage) * (0.42 if blocked else 1.2 if thrust else 1.0)
		actor.receive_impact(contact_direction, force)
		var impact: = HitFX.new()
		impact.position = actor.position + Vector2(0, -24)
		impact.damage = damage
		impact.blocked = blocked
		impact.interrupted = interrupted
		impact.still = reduced_motion
		effects.add_child(impact)
		hit = true
		if actor.hp <= 0:
			defeat(actor)
	for child in $Actors.get_children():
		var prop: = child as Prop
		if prop == null:
			continue
		var offset: = prop.position - player.position
		if (offset.length_squared() <= reach * reach and player.face.dot(offset.normalized()) >= cos(angle)
				and not has_cover(player.position, prop.position, 1)):
			prop.strike(offset.normalized(), 145.0 if thrust else 110.0, player.position)
			hit = true
	if hit:
		shake = maxf(shake, 0.42)
		sound.impact_cue()


func cancel_preparation(actor: Actor) -> void :
	actor.windup = 0.0
	actor.recovery = maxf(actor.recovery, 0.42)
	for i in range(hazards.size() - 1, -1, -1):
		var hazard: = hazards[i]
		if hazard.get("attacker") == actor and hazard.wait > 0:
			hazard.outline.queue_free()
			hazards.remove_at(i)

func defeat(actor: Actor) -> void :
	cancel_preparation(actor)
	actor.hp = 0
	actor.hide()
	actor.set_deferred("collision_layer", 0)
	actor.set_deferred("collision_mask", 0)
	state.dead.append(key(actor.encounter_id if not actor.encounter_id.is_empty() else actor.id))
	state.parts += 1
	if actor.boss():
		state.bandages += 1
		say(actor.title + " deixou de bloquear a saída.")
	save_game()

func combat(dt: float, running: bool) -> void :
	if quay_pending(): return
	for actor in actors:
		if actor.hp <= 0: continue
		if actor.role == "Routine":
			var target_x: = 740.0 + 29.0 * sin(elapsed * 1.65)
			var distance_x: = target_x - actor.position.x
			actor.step(Vector2(signf(distance_x), 0.0) if absf(distance_x) > 3.0 else Vector2.ZERO, 35.0, dt)
			continue
		var offset: = player.position - actor.position
		var distance: = offset.length()
		if actor.friendly():
			if diogo_waypoint >= 0 and opening_diogo(actor):
				walk_diogo(actor, dt)
				continue
			if distance > 64.0 and actor.stroll_origin.is_finite() and actor.gesture_left <= 0.0:
				stroll(actor, dt)
				continue
			if distance < 120: actor.face = offset.normalized()
			actor.step(Vector2.ZERO, 0.0, dt)
			continue
		var second: = actor.boss() and actor.hp <= actor.max_hp / 2
		if second and not actor.phase_announced and distance < 330.0:
			actor.phase_announced = true
			show_combat_result(boss_phase_cue(actor.role))
		actor.cooldown = maxf(0, actor.cooldown - dt)
		actor.recovery = maxf(0, actor.recovery - dt)
		if actor.windup > 0:
			actor.windup -= dt
			if actor.windup <= 0:
				actor.recovery = enemy_recovery(actor)
				release(actor, second)
			actor.step(Vector2.ZERO, 0.0, dt)
			continue
		if actor.recovery > 0:
			actor.step(Vector2.ZERO, 0.0, dt)
			continue
		var detect: = 310.0 if actor.boss() or running else 190.0
		if actor.role == "Stalker":
			detect += 90.0 * (1.0 - daylight)
		var alerted: = distance <= detect
		var detected_now: = true
		if not actor.boss():
			var hears: = running and distance < 125.0
			var audible_track: = elapsed < noise_until and actor.position.distance_squared_to(noise_at) < 110.0 * 110.0
			if not actor.encounter_id.is_empty() and audible_track and not has_cover(actor.position, noise_at):
				actor.investigate_until = elapsed + 2.2
				actor.last_contact = noise_at
			var sight_range: = detect * lerpf(1.0, 0.74, bruma_exposure)
			var sees: = distance < sight_range and (distance < 45.0 or actor.face.dot(offset.normalized()) > 0.32)
			var clear: = (hears or sees) and not has_cover(actor.position, player.position)
			detected_now = clear
			if clear:
				actor.last_contact = player.position
				actor.awareness = minf(1.0, actor.awareness + dt * (3.4 if hears or distance < 45.0 else 1.95))
			else:
				actor.awareness = maxf(0.0, actor.awareness - dt * (0.32 if actor.awareness >= 0.55 else 1.2))
			alerted = actor.awareness >= 0.55 and (actor.awareness >= 1.0 or not actor.drive.is_zero_approx())
			if actor.awareness > 0 or actor.awareness_visible:
				actor.awareness_visible = actor.awareness > 0
				actor.queue_redraw()
		if not alerted or distance > detect:
			if not actor.boss() and elapsed < actor.investigate_until and distance < 280.0:
				var investigate: = actor.last_contact - actor.position
				var heading: = pursuit_direction(actor, investigate.normalized(), dt, actor.last_contact) if investigate.length_squared() > 14.0 * 14.0 else Vector2.ZERO
				actor.step(heading, 52.0, dt)
				continue
			if actor.patrol_home != Vector2.ZERO and actor.awareness <= 0 and distance < 480:
				var waypoint: = actor.patrol_home + actor.patrol_offset * actor.patrol_side
				if actor.position.distance_to(waypoint) < 6:
					actor.patrol_pause += dt
					actor.step(Vector2.ZERO, 0, dt)
					if actor.patrol_pause >= 1.4:
						actor.patrol_side *= -1
						actor.patrol_pause = 0.0
				else:
					var heading: = pursuit_direction(actor, actor.position.direction_to(waypoint), dt, waypoint)
					actor.step(heading, 42, dt)
				continue
			if not actor.drive.is_zero_approx() or not actor.impact_velocity.is_zero_approx() or actor.gait > 0.0:
				actor.step(Vector2.ZERO, 0.0, dt)
			elif distance < 420.0:
				actor.pose(dt, false)
			continue
		var destination: = player.position if detected_now else actor.last_contact
		var direction: = actor.position.direction_to(destination)
		if not detected_now and actor.position.distance_to(destination) < 10:
			actor.step(Vector2.ZERO, 0.0, dt)
			continue
		if actor.encounter_id != "workshop_guard" or actor.cooldown <= 0.0:
			actor.face = direction
		var ranged: = actor.role in ["BossSniper", "Spitter", "Trapper", "BossPulse", "Summoner"]
		var reach: = 178.0 if ranged else 97.0 if actor.role == "BossCharge" else 33.0
		if detected_now and distance <= reach and actor.cooldown <= 0 and not has_cover(actor.position, player.position):
			var tunnel_sweep: = actor.encounter_id == "tunnel_guard" and actor.encounter_strikes % 2 == 1 and not story_mode
			var can_parry: = not ranged and not actor.boss() and not tunnel_sweep
			var other_warning: = hazards.any( func(active):
				return active.wait > 0.0 and active.damage > 0 and player.position.distance_squared_to(active.at) <= pow(float(active.radius) + 32.0, 2))
			if other_warning and ( not actor.boss() or not second):
				actor.step(Vector2.ZERO, 0.0, dt)
				continue
			actor.encounter_strikes += 1
			actor.sweep_preparation = tunnel_sweep
			actor.windup = 0.47 if second else 0.55 if actor.role == "Rusher" else 0.92 if actor.role == "Armoured" else 0.75
			if tunnel_sweep:
				actor.windup = 1.1
			if story_mode:
				actor.windup += 0.2
			actor.windup_duration = actor.windup
			actor.queue_redraw()
			actor.cooldown = 1.5 if second else 2.4
			actor.target = player.position
			var at: = actor.position + direction * 28.0 if not ranged else actor.target
			var radius: = 41.0 if actor.role == "Armoured" else 32.0 if not ranged else 47.0 if second else 34.0
			if tunnel_sweep:
				radius = 54.0
			pulse(at, radius, actor.windup, actor.windup + 0.23, 24 if actor.boss() else 14, 2.0 if actor.role in ["Spitter", "Trapper"] else 0.0, true)
			hazards.back()["attacker"] = actor
			hazards.back()["parryable"] = can_parry
			if actor.encounter_id == "tunnel_guard":
				show_combat_result("Vigia · sai da área ou esquiva" if tunnel_sweep else "Vigia · vira-te e apara no fim do aviso")
				sound.attack_warning(tunnel_sweep)
				if tunnel_sweep:
					var warning: Line2D = hazards.back().outline
					warning.default_color = Color("#d293fc")
					warning.width = 3.6
					hazards.back().countdown.default_color = Color("#efd3ff")
					add_sweep_ticks(warning, radius)
			if can_parry:
				style_parry_warning(hazards.back())
			if actor.role == "Duelist" and not story_mode:
				var follow_up: = at + direction * 13.0
				pulse(follow_up, 42.0, actor.windup + 0.59, actor.windup + 0.82, 16, 0.0, true)
				hazards.back()["attacker"] = actor
				hazards.back()["parryable"] = true
				style_parry_warning(hazards.back(), Color("#efaa70"))
			actor.step(Vector2.ZERO, 0.0, dt)
			continue
		if actor.role in ["Spitter", "BossSniper"] and distance < 114:
			direction = - direction
		elif actor.role == "Duelist" and distance < 105 and actor.cooldown > 0:
			var strafe: = direction.orthogonal()
			if has_cover(actor.position, actor.position + strafe * 33.0):
				strafe = - strafe
			direction = strafe if not has_cover(actor.position, actor.position + strafe * 33.0) else Vector2.ZERO
		elif actor.role == "Stalker" and not story_mode and distance > 37 and distance < 108 and actor.cooldown > 0.45:
			var side: = direction.orthogonal() * actor.patrol_side
			var flank: = (direction * 0.42 + side).normalized()
			if has_cover(actor.position, actor.position + flank * 34.0):
				actor.patrol_side *= -1
			else:
				direction = flank
		elif distance < 23:
			direction = Vector2.ZERO
		else:
			direction = pursuit_direction(actor, direction, dt, destination)
		if not direction.is_zero_approx():
			direction = (direction + separation_for(actor) * physics_tuning.separation).limit_length()
		var speed: = 127.0 if actor.role in ["Stalker", "Rusher"] else 59.0 if actor.role in ["Armoured", "BossShield"] else 96.0
		actor.step(direction, speed * (1.3 if second else 1.0), dt)
	for i in range(hazards.size() - 1, -1, -1):
		var hazard: = hazards[i]
		hazard.wait -= dt
		hazard.life -= dt
		if hazard.wait > 0:
			var charge: = clampf(1.0 - hazard.wait / hazard.delay, 0.0, 1.0)
			hazard.visual.scale = Vector2.ONE * lerpf(0.35, 1.0, charge)
			var arc: = PackedVector2Array()
			var sections: = maxi(2, ceili(charge * 28.0))
			for section in range(sections + 1):
				var angle: = - PI * 0.5 + TAU * charge * float(section) / sections
				arc.append(Vector2.from_angle(angle) * hazard.radius)
			hazard.countdown.points = arc
			if hazard_contrast and hazard.damage > 0.0:
				hazard.outline.width = maxf(hazard.outline.width, 4.5)
				hazard.countdown.width = 5.5
				hazard.countdown.default_color = Color("#fffff4")
		else:
			hazard.visual.scale = Vector2.ONE
			hazard.visual.color = Color(0.94, 0.46, 0.41, 0.48)
			hazard.outline.default_color = Color("#ff8979")
			hazard.countdown.hide()
			if hazard.has("training_step") and not hazard.spent:
				hazard.spent = true
				resolve_defence_training(hazard)
			if hazard.damage > 0 and not hazard.spent:
				hazard.spent = true
				resolve_combat_impact(hazard)
		if hazard.life <= 0:
			hazard.outline.queue_free()
			hazards.remove_at(i)

func add_sweep_ticks(warning: Line2D, radius: float) -> void :
	for index in range(8):
		var direction: = Vector2.RIGHT.rotated(TAU * index / 8.0)
		var tick: = Line2D.new()
		tick.width = 2.0
		tick.default_color = Color("#efd3ff")
		tick.points = PackedVector2Array([direction * (radius - 7.0), direction * radius])
		warning.add_child(tick)


func stroll(actor: Actor, dt: float) -> void:
	actor.stroll_wait = maxf(0.0, actor.stroll_wait - dt)
	var destination := actor.stroll_destination if actor.stroll_to_destination else actor.stroll_origin
	var offset := destination - actor.position
	if actor.stroll_wait <= 0.0 and offset.length_squared() <= 16.0:
		actor.stroll_wait = 1.4
		actor.stroll_to_destination = not actor.stroll_to_destination
	var walking := actor.stroll_wait <= 0.0
	var separation := Vector2.ZERO
	for other: Actor in actors:
		if other == actor or not is_instance_valid(other) or other.hp <= 0:
			continue
		var away := actor.position - other.position
		var distance := away.length()
		if distance > 0.1 and distance < 30.0:
			separation += away.normalized() * (30.0 - distance) / 30.0
	if walking and separation.length_squared() > 0.01:
		offset += separation * 24.0
	var before := actor.position
	actor.step(offset.normalized() if walking else Vector2.ZERO, 42.0, dt)
	if walking and before.distance_squared_to(actor.position) < 0.01 and actor.get_slide_collision_count() > 0:
		actor.stroll_wait = 1.4
		actor.stroll_to_destination = not actor.stroll_to_destination

func enemy_recovery(actor: Actor) -> float:
	if actor.encounter_id == "workshop_guard":
		return 1.28
	if actor.encounter_id == "tunnel_guard":
		return 0.92 if actor.encounter_strikes % 2 == 0 else 0.54
	if actor.role == "Armoured":
		return 0.74
	if actor.role == "Duelist" and not story_mode:
		return 0.89
	return 0.31 if actor.role == "Rusher" else 0.25


func style_parry_warning(hazard: Dictionary, tint: Color = Color("#f1cf85")) -> void :
	hazard.outline.default_color = tint
	hazard.visual.color = Color(tint, 0.23)


func resolve_combat_impact(hazard: Dictionary) -> void :
	if hurt > 0.0 or player.position.distance_squared_to(hazard.at) >= pow(hazard.radius + Actor.RADIUS, 2) or has_cover(player.position, hazard.at):
		return
	if dodge_left > 0.05:
		var attacker: = hazard.get("attacker") as Actor
		if is_instance_valid(attacker) and not attacker.boss() and not hazard.get("parryable", false):
			attacker.counter_until = elapsed + 0.62
			show_combat_result("Esquiva certa · podes contra-atacar")
		else:
			show_combat_result("Esquiva no momento certo")
		return
	if parry_melee(hazard):
		return
	var cue: = "Saíste tarde da área de impacto"
	var source: = hazard.get("attacker") as Actor
	if is_instance_valid(source) and source.encounter_id == "tunnel_guard" and not hazard.get("parryable", false):
		cue = "Varrida · recua ou esquiva"
	if hazard.get("parryable", false):
		cue = "Vira-te para o inimigo ao aparar" if guard_left > 0.0 else "Apara quando o círculo estiver a fechar"
	show_combat_result("−%d · %s" % [hazard.damage, cue])
	state.hp = maxi(0, state.hp - hazard.damage)
	player.hit_flash = 0.17
	var recoil: Vector2 = player.position - hazard.at
	player.receive_impact(recoil.normalized() if not recoil.is_zero_approx() else - player.face, hazard.damage)
	shake = maxf(shake, 0.82)
	sound.impact_cue()
	slow = maxf(slow, hazard.slow)
	hurt = 0.7

func pursuit_direction(actor: Actor, direct: Vector2, dt: float, destination: Vector2) -> Vector2:
	actor.path_timer -= dt
	if not has_cover(actor.position, destination, 1):
		actor.path = PackedVector2Array()
		actor.path_timer = 0.0
		return direct
	if actor.path_timer <= 0.0 or actor.path_destination.distance_squared_to(destination) > 85.0 * 85.0:
		actor.path_destination = destination
		actor.path = $Terrain.route(actor.position, destination)
		actor.path_index = 0
		actor.path_timer = 0.35
	while actor.path_index < actor.path.size():
		var offset: = actor.path[actor.path_index] - actor.position
		if offset.length_squared() > 25.0:
			return offset.normalized()
		actor.path_index += 1
	return Vector2.ZERO

func separation_for(actor: Actor) -> Vector2:
	var steering: = Vector2.ZERO
	for other in actors:
		if other == actor or other.hp <= 0:
			continue
		var offset: = actor.position - other.position
		var distance_squared: = offset.length_squared()
		if distance_squared > 0.01 and distance_squared < 34.0 * 34.0:
			var distance: = sqrt(distance_squared)
			steering += offset / distance * (1.0 - distance / 34.0)
	return steering.limit_length()

func boss_phase_cue(role: String) -> String:
	return {
		"BossCharge": "Segunda fase · sai da linha da investida", 
		"BossPulse": "Segunda fase · procura o intervalo entre círculos", 
		"BossShield": "Segunda fase · recua depois de flanquear", 
		"BossSniper": "Segunda fase · muda de cobertura", 
		"Summoner": "Segunda fase · separa os inimigos", 
	}.get(role, "Segunda fase · observa o próximo ataque")


func release(actor: Actor, second: bool) -> void :
	match actor.role:
		"BossCharge":
			for i in range(1, 6 if second else 4):
				var offset: = actor.face * i * 28
				if has_cover(actor.position, actor.position + offset): break
				pulse(actor.position + offset, 25, 0.24 + i * 0.11, 0.42 + i * 0.11, 21)
		"BossPulse":
			var count: = 6 if second else 3
			for i in range(count):
				var offset: = Vector2.RIGHT.rotated(TAU * i / count) * 96
				pulse(actor.position + offset, 27, 0.48, 0.7, 20)
		"BossShield":
			if second: pulse(actor.position - actor.face * 48, 43, 0.46, 0.72, 26)
		"BossSniper":
			for i in range(1, 5 if second else 3):
				pulse(actor.position.lerp(actor.target, float(i) / 4), 26, 0.28 + i * 0.11, 0.52 + i * 0.11, 23)
		"Summoner":
			for other in actors:
				if other != actor and not other.friendly(): other.cooldown = 0.0

func pulse(at: Vector2, radius: float, delay: float, duration: float, damage: int, slow_time: float = 0.0, follows_windup: bool = false) -> void :
	if story_mode and damage > 0:
		damage = maxi(1, roundi(float(damage) * 0.64))
		if not follows_windup:
			duration += 0.2
			delay += 0.2
	var shape: = Polygon2D.new()
	var vertices: = PackedVector2Array()
	for i in range(28):
		vertices.append(Vector2.RIGHT.rotated(TAU * i / 28.0) * radius)
	shape.polygon = vertices
	shape.color = Color(0.95, 0.25, 0.18, 0.29)
	var outline: = Line2D.new()
	outline.points = vertices
	outline.closed = true
	outline.width = 2.4
	outline.antialiased = true
	outline.default_color = Color("#ff8979")
	outline.position = at
	outline.add_child(shape)
	var countdown: = Line2D.new()
	countdown.width = 3.8
	countdown.antialiased = true
	countdown.default_color = Color("#fff4d3")
	outline.add_child(countdown)
	effects.add_child(outline)
	hazards.append({"at": at, "radius": radius, "wait": delay, "delay": delay, "life": duration, "damage": damage, 
		"slow": slow_time, "visual": shape, "outline": outline, "countdown": countdown, "spent": false})
