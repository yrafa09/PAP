extends RefCounted

const CONTACTS: = {
	"receiver": ["Recetor do Miguel", "Gravação de Miguel: «Se fores tu, dá dois toques no micro.» ECO está em escuta.", "Identidade · dois toques · caderno"], 
	"pharmacy": ["Inês · Farmácia", "Diogo? Estou na frequência do Joaquim. O que encontraste?", "Caixas · guia · Tiago"], 
	"hospital": ["Inês · Hospital", "Estou a ouvir. Diz-me o que precisas ou o que encontraste.", "Gasolina · gerador · Tiago · partilha de nomes"], 
	"station": ["Posto de escuta · Serra", "Recebemos um sinal a repetir-se. A frequência é tua, Diogo?", "Identidade · repetidor · sinal"], 
	"archive": ["ECO · Arquivo MNEMOS", "Estou em escuta. Podes perguntar pelas memórias ou por quem autorizou o arquivo.", "Memórias · consentimento · Miguel"], 
	"port": ["ECO · Antena do Douro", "A transmissão está pronta. O que devo fazer com os relatos?", "Consentimento · transmissão · Miguel"]
}

static func suggestions(channel: String, pending: int, state: Dictionary) -> Array:
	if pending != 0:
		return ["Confirmo.", "Cancelar."]
	match channel:
		"receiver":
			return ["És mesmo tu, Miguel?", "Dou dois toques no micro.", "Onde está o caderno?"]
		"hospital":
			if int(state.decisions.get("2", 0)) > 0:
				return ["Que resposta deu a Catarina?", "O que sabes do Tiago?", "A luz já voltou?"]
			if int(state.stage) >= 3 and "2/arrival_time" in state.loot and "1/dispatch_time" in state.loot:
				return ["O que sabes do Tiago?", "Transmite só as horas.", "Envia os nomes à Catarina."]
			return ["Onde encontro gasolina?", "O que sabes do Tiago?", "Quando podemos partilhar os nomes?"]
		"pharmacy":
			return ["Onde está a guia?", "O que sabes do Tiago?"]
		"station":
			return ["Onde está o repetidor?", "A voz é do Miguel?"]
		"archive":
			return ["Quem autorizou guardar memórias?", "O Miguel está vivo?"]
		"port":
			return ["Como funciona a transmissão?", "Quem deu consentimento?", "O Miguel está vivo?"]
	return []

static func hospital_outcome(decision: int) -> String:
	match decision:
		1: return "Com os nomes, confirmei com duas famílias que os seus parentes seguiram no mesmo transporte que o Tiago. Guardei a lista numa gaveta fechada. — Catarina"
		2: return "Publiquei as duas horas no posto de triagem. Uma condutora reconheceu o atraso e aceitou falar. Os nomes continuam protegidos. — Catarina"
	return ""

static func words(line: String) -> String:
	var plain: = line.to_lower()
	for pair in ["áa", "àa", "âa", "ãa", "ée", "êe", "èe", "íi", "óo", "ôo", "õo", "úu", "çc"]:
		plain = plain.replace(pair.left(1), pair.right(1))
	var clean: = ""
	for index in plain.length():
		var code: = plain.unicode_at(index)
		clean += plain.substr(index, 1) if (code >= 97 and code <= 122) or (code >= 48 and code <= 57) else " "
	return " " + " ".join(clean.split(" ", false)) + " "

static func has(line: String, forms: Array) -> bool:
	return forms.any( func(form): return (" " + str(form) + " ") in line)

const TOPICS: = {
	"fuel": ["gasolina", "combustivel", "abastecer", "abasteco", "abastecimento", "bidao", "bomba", "gasosa", "jerrican"], 
	"power": ["gerador", "eletricidade", "energia", "luz", "corrente"], 
	"exam": ["radiografia", "raio x", "raios x", "exame"], 
	"book": ["caderno", "bloco de notas"], 
	"brother": ["miguel", "irmao"], 
	"station": ["repetidor", "plataforma", "intercomunicador"], 
	"guide": ["expedicao", "lote", "guia", "caixas"], 
	"memory": ["memoria", "memorias", "mnemos", "consentimento"]
}

static func topic_of(text: String) -> String:
	for topic: String in TOPICS:
		if has(text, TOPICS[topic]):
			return topic

	for token in text.split(" ", false):
		if token.length() < 5:
			continue
		for topic: String in TOPICS:
			for form: String in TOPICS[topic]:
				if form.length() >= 5 and abs(form.length() - token.length()) <= 1 and token.similarity(form) >= 0.64 and form.left(2) == token.left(2):
					return topic
	return ""

static func reply(channel: String, line: String, state: Dictionary, pending: int, previous: String = "", objective: String = "") -> Dictionary:
	var text: = words(line)
	var loot: Array = state.loot
	if pending != 0 and has(text, ["nao confirmo", "nao envies", "espera", "deixa estar", "cancela isso"]):
		return answer("Fico à espera. A mensagem continua por enviar.", 0)
	var topic: = topic_of(text)
	var followup: = has(text, ["quem te disse isso", "como sabes", "e depois", "e agora", "a serio", "qual e a fonte", "onde mesmo", "onde fica isso"])
	if followup and topic.is_empty() and topic_of(words(previous)) == "fuel":
		topic = "fuel"
	if topic == "fuel" or topic == "power":
		var place: = "A bomba de gasolina fica sob o toldo do posto, do outro lado da estrada em frente ao Hospital Regional."
		if "2/power" in loot:
			return answer(place + " O gerador já está a trabalhar.", pending)
		if "2/fuel" in loot:
			return answer(place + " Já tens o bidão cheio. Leva-o ao gerador, à esquerda da entrada principal.", pending)
		if topic == "power":
			return answer("O gerador fica à esquerda da entrada principal do hospital. Precisas de encher o bidão. " + place, pending)
		return answer(place + " É lá que podes encher o bidão.", pending)
	if topic == "book":
		return answer("O caderno do Miguel fica no apartamento dele, no primeiro andar, junto ao recetor.", pending)
	if topic == "exam":
		return answer("O raio X está no primeiro andar do Hospital Regional, na sala 102. Sobe pelas escadas.", pending)
	if topic == "guide" and channel != "pharmacy":
		return answer("Na farmácia, consulta o quadro de expedição perto do balcão. Depois compara a guia com as caixas nas reservas.", pending)
	if topic == "station" and channel != "station":
		return answer("Na Estação 17, a linha segue da plataforma para leste. Podes acompanhar o cabo até à caixa.", pending)
	if topic == "brother" and has(text, ["onde", "cade", "localizar", "encontrar"]) and "13/reunion" not in loot:
		return with_audio_hint(answer("Ainda não tenho uma localização confirmada para o Miguel. " + objective, pending), "Ainda não tenho uma localização confirmada para o Miguel. Consulta o objetivo atual.")
	if topic.is_empty() and not objective.is_empty() and has(text, ["objetivo", "missao", "que faco", "que eu faco", "que fazer", "onde vou", "ajuda me", "tou perdido", "estou perdido"]):
		return with_audio_hint(answer(objective + ".", pending), "Consulta o objetivo atual no ecrã.")
	if followup and topic.is_empty():
		var last: = words(previous)
		if has(last, ["bomba", "bidao", "gasolina"]):
			return answer("Vi a bomba ao atravessar a estrada. Depois de encheres o bidão, leva-o ao gerador junto à entrada.", pending)
		if has(last, ["admissoes", "processo", "horas", "expedicao"]):
			return answer("Confere a assinatura e a hora no registo. Uma entrada escrita mostra o que alguém declarou naquele dia.", pending)
		if has(last, ["gravacao", "recetor", "repetidor"]):
			return answer("A fonte é a gravação recebida. Ouvir aquela voz apenas confirma que a mensagem chegou.", pending)
		return answer("A que parte da mensagem te referes? Diz-me o assunto para eu procurar a fonte.", pending)
	if pending != 0 and has(text, ["nao confirmo", "nao envies", "cancelar", "cancela", "desisto"]):
		return answer("Entendido. Fica tudo aqui até decidires.", 0)
	if pending != 0 and text in [" confirmo ", " sim confirmo "]:
		return answer("Recebido. Vou cumprir o combinado.", 0, pending)
	match channel:
		"receiver":
			if not has(text, ["nao", "sem"]) and has(text, ["dois toques", "2 toques", "dois sinais", "bato duas vezes", "toque duas vezes", "dou dois toques", "toquei duas vezes"]):
				return answer("Gravação de Miguel: «Leva o caderno ao Joaquim.» ECO: «Mensagem preservada. Remetente ausente.»", 0, 0, "signal")
			if has(text, ["es mesmo tu", "miguel", "quem es", "eco", "vivo"]):
				return answer("Sou ECO. A voz de Miguel vem de uma gravação. Para a abrir, responde com o sinal combinado.")
			if has(text, ["caderno", "um toque", "dois toques", "2 toques"]):
				return answer("O recetor pede o sinal que combinaste com Miguel. Como responderias aos dois toques?")
		"pharmacy":
			if has(text, ["caixa", "caixas", "lote", "guia", "expedicao", "tiago"]):
				return answer("Já tens a hora da saída. Compara o lote e a hora nas caixas das reservas." if "1/dispatch_time" in loot else "Lê primeiro o quadro de expedição perto do balcão. Depois procura o lote nas reservas.")
		"hospital":
			if has(text, ["resposta", "resultado", "que aconteceu"]) and int(state.decisions.get("2", 0)) > 0:
				return answer("A Catarina deixou-te um recado no balcão da receção. Podes lê-lo antes de saíres.")
			if has(text, ["nomes", "anonimo", "anonimos", "so as horas", "apenas as horas", "catarina", "autorizo"]):
				var choice: = int(state.decisions.get("2", 0))
				if choice > 0:
					return answer("Já combinámos enviar os nomes à Catarina." if choice == 1 else "Já combinámos transmitir só as horas.")
				if int(state.stage) < 3 or "2/arrival_time" not in loot or "1/dispatch_time" not in loot:
					return answer("Antes de partilharmos dados, confirma a guia e o livro de admissões e recolhe a prova na receção.")
				if has(text, ["nao", "so as horas", "apenas as horas", "anonimo", "anonimos", "sem nomes"]):
					return answer("Posso transmitir só as horas, sem identificar ninguém. Queres confirmar?", 2)
				if has(text, ["partilha", "partilhar", "envia", "enviar", "autorizo", "avisa", "manda"]):
					return answer("Posso enviar os nomes à Catarina em privado. Queres confirmar?", 1)
				return answer("Podemos enviar os nomes à Catarina ou só as horas. Diz-me o que preferes.")
			if has(text, ["gerador", "gasolina", "combustivel", "bidao", "energia", "luz", "posto"]):
				if "2/power" in loot:
					return answer("O gerador já está a trabalhar. O corredor da receção tem luz. Confere o livro de admissões.")
				return answer("Leva o bidão ao gerador, à esquerda da entrada principal." if "2/fuel" in loot else "Procura a bomba sob o toldo, do outro lado da estrada. Enche lá o bidão.")
			if has(text, ["tiago", "raio x", "radiografia", "horas", "livro", "documento", "admissao"]):
				if "2/xray" in loot and "2/arrival_time" in loot and "1/dispatch_time" in loot:
					return answer("O Processo 17 liga o exame do Tiago à transferência. A hora de admissão é anterior à partida. Cruza os registos no diário.")
				if "2/arrival_time" in loot:
					return answer("Já viste o livro. Anota a hora da admissão e procura o exame no primeiro andar.")
				return answer("Ainda precisamos de confirmar o nome no livro de admissões, na receção.")
		"station":
			if has(text, ["repetidor", "sinal", "miguel", "voz", "es mesmo tu"]):
				if "6/repeater" in loot:
					return answer("Confirmaste o repetidor na Estação 17. Uma voz gravada pode atravessar a serra sem que o remetente esteja aqui.")
				return answer("Escuta na plataforma. A direção do sinal é mais fiável do que o nome que diz ao microfone.")
		"archive", "port":
			if has(text, ["autorizacao", "autorizou", "consentimento", "permissao", "direito", "alterar", "apagar", "guardar", "memoria", "memorias"]):
				if "11/memory_verified" in loot:
					return answer("Confundia copiar com preservar. Quando juntaste a fotografia ao caderno, vi que eram duas tardes. Posso perguntar a cada pessoa o que quer guardar.")
				return answer("O arquivo inclui ordens de recolha. Ainda não confirmaste a origem da lembrança do rádio. Cruza a fotografia, a gravação e o caderno no MNEMOS.")
			if has(text, ["miguel", "irmao", "vivo", "identidade"]):
				return answer("Já falaste com Miguel na central. Ele próprio te explicou o que assinou." if "13/reunion" in loot else "Tenho gravações de Miguel. Uma gravação, por si só, não me diz onde ele está agora.")
			if has(text, ["antena", "transmissao", "provas", "testemunhos", "enviar"]):
				return answer("Revê os testemunhos e as autorizações. A decisão final é tomada junto da antena." if channel == "port" else "Abre as três fontes junto ao terminal e confirma a diferença entre as duas tardes.")
	if has(text, ["ola", "boas", "estas ai", "ouves", "responde"]):
		return answer("Estou em escuta. Diz-me o que procuras.", pending)
	return with_audio_hint(answer("Não percebi a mensagem. Tenta uma frase mais curta. Podes perguntar sobre: " + CONTACTS[channel][2] + ".", pending), "Não percebi a mensagem. Vê os assuntos sugeridos no ecrã.")

static func answer(line: String, pending: int = 0, decision: int = 0, unlock: String = "") -> Dictionary:
	return {"line": line, "pending": pending, "decision": decision, "unlock": unlock}


static func with_audio_hint(response: Dictionary, spoken: String) -> Dictionary:
	response["spoken"] = spoken
	return response
