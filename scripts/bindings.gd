extends RefCounted

const FILE: = "user://colossal-controls.cfg"
const DEFAULTS: = {
	"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D, 
	"run": KEY_SHIFT, "guard": KEY_G, "dodge": KEY_C, "attack": KEY_SPACE, "interact": KEY_E, 
	"weapon": KEY_Q, "torch": KEY_F, "heal": KEY_H, "bag": KEY_I, "map": KEY_M, "journal": KEY_J, 
	"choice_a": KEY_1, "choice_b": KEY_2, "save": KEY_F5, "prev": KEY_PAGEUP, "next": KEY_PAGEDOWN, "inspect": KEY_V, "achievements": KEY_F8
}
const LABELS: = {
	"up": "Mover para cima", "down": "Mover para baixo", "left": "Mover para a esquerda", "right": "Mover para a direita", 
	"run": "Correr", "guard": "Aparar golpe", "dodge": "Esquivar", "attack": "Atacar", "interact": "Interagir", "weapon": "Trocar arma", "torch": "Lanterna", 
	"heal": "Usar penso", "bag": "Mochila", "map": "Mapa", "journal": "Diário", 
	"choice_a": "Resposta 1", "choice_b": "Resposta 2", "save": "Guardar", 
	"prev": "Página anterior", "next": "Página seguinte", "inspect": "Inspecionar objeto", "achievements": "Conquistas"
}
const PAD_DEFAULTS: = {
	"interact": JOY_BUTTON_A, "back": -1, "attack": JOY_BUTTON_B, "dodge": JOY_BUTTON_X, "inspect": JOY_BUTTON_Y, 
	"weapon": JOY_BUTTON_LEFT_STICK, "torch": JOY_BUTTON_RIGHT_SHOULDER, 
	"map": JOY_BUTTON_BACK, "pause": JOY_BUTTON_START, "journal": JOY_BUTTON_DPAD_DOWN, "bag": JOY_BUTTON_DPAD_UP, 
	"prev": JOY_BUTTON_DPAD_LEFT, "next": JOY_BUTTON_DPAD_RIGHT, 
	"run": JOY_BUTTON_LEFT_SHOULDER, "guard": JOY_BUTTON_RIGHT_STICK, "heal": -1, "save": -1, "achievements": -1, 
}
const PAD_LABELS: = {"back": "Voltar", "pause": "Pausa"}
const PAD_NAMES: = ["A", "B", "X", "Y", "View", "Guia", "Menu", "L3", "R3", "LB", "RB", "↑", "↓", "←", "→"]
var keys: Dictionary = DEFAULTS.duplicate()
var pad: Dictionary = PAD_DEFAULTS.duplicate()
var pad_active: = false
var pad_device: = -1
var config_path: String

func _init(path: String = FILE) -> void :
	config_path = path
	var config: = ConfigFile.new()
	if config.load(config_path) != OK:
		return
	var loaded_pad: = PAD_DEFAULTS.duplicate()
	var used: Array[int] = []
	for action in PAD_DEFAULTS:
		var button: Variant = config.get_value("comando", action, PAD_DEFAULTS[action])
		if not button is int or button < -1 or button >= JOY_BUTTON_MAX or (button >= 0 and button in used):
			loaded_pad = PAD_DEFAULTS.duplicate()
			break
		loaded_pad[action] = button
		if button >= 0:
			used.append(button)
	pad = loaded_pad
	for action in DEFAULTS:
		var key: int = config.get_value("teclas", action, DEFAULTS[action])
		if allowed(key):
			keys[action] = key
	if not config.has_section_key("teclas", "inspect"):
		keys.erase("inspect")
		for candidate in [KEY_V, KEY_B, KEY_G, KEY_INSERT, KEY_F6, KEY_F7]:
			if candidate not in keys.values():
				keys["inspect"] = candidate
				break
	if not config.has_section_key("teclas", "achievements"):
		keys.erase("achievements")
		for candidate in [KEY_F8, KEY_F9, KEY_F10, KEY_F11]:
			if candidate not in keys.values():
				keys["achievements"] = candidate
				break
		if not keys.has("achievements"):
			keys["achievements"] = KEY_F12
	if not config.has_section_key("teclas", "guard"):
		keys.erase("guard")
		for candidate in [KEY_G, KEY_C, KEY_R, KEY_B, KEY_INSERT, KEY_F6, KEY_F7] + range(KEY_A, KEY_Z + 1):
			if candidate not in keys.values():
				keys["guard"] = candidate
				break
	if not config.has_section_key("teclas", "dodge"):
		keys.erase("dodge")
		for candidate in [KEY_C, KEY_CTRL, KEY_ALT] + range(KEY_A, KEY_Z + 1):
			if candidate not in keys.values():
				keys["dodge"] = candidate
				break

func key_for(action: String) -> int:
	return keys[action]

func label(action: String) -> String:
	var shown: = OS.get_keycode_string(key_for(action))
	return "Espaço" if shown == "Space" else shown

func track_input(event: InputEvent) -> void :
	if (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.32):
		pad_active = true
		pad_device = event.device
	elif (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventMouseMotion and event.relative.length_squared() > 9.0):
		pad_active = false

func pad_label(action: String) -> String:
	return pad_button_label(pad.get(action, -1))

func movement_prompt() -> String:
	if pad_active:
		return "Analógico esquerdo"
	return "%s %s %s %s / Setas" % [label("up"), label("left"), label("down"), label("right")]

func pad_button_label(button: int) -> String:
	if button < 0:
		return "Sem botão"
	var name: = Input.get_joy_name(pad_device).to_lower()
	if "playstation" in name or "dualshock" in name or "dualsense" in name or "ps4" in name or "ps5" in name:
		var ps: = {JOY_BUTTON_A: "✕", JOY_BUTTON_B: "○", JOY_BUTTON_X: "□", JOY_BUTTON_Y: "△", JOY_BUTTON_BACK: "Share", JOY_BUTTON_START: "Options", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1"}
		if ps.has(button):
			return ps[button]
	if "nintendo" in name or "switch" in name or "joy-con" in name:
		var nintendo: = {JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X", JOY_BUTTON_BACK: "−", JOY_BUTTON_START: "+", JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R"}
		if nintendo.has(button):
			return nintendo[button]
	return PAD_NAMES[button] if button < PAD_NAMES.size() else "Botão %d" % (button + 1)

func prompt(action: String, pad_action: String = "") -> String:
	if pad_active:
		if action == "back" and pad_action.is_empty() and pad["back"] < 0:
			return pad_label("attack")
		return pad_label(action if pad_action.is_empty() else pad_action)
	return "Esc" if action in ["back", "pause"] else label(action)

func pad_action(button: int) -> String:
	return str(pad.find_key(button)) if button in pad.values() else ""

func bind_pad(action: String, button: int) -> Error:
	if not pad.has(action) or button < 0 or button >= JOY_BUTTON_MAX:
		return ERR_INVALID_PARAMETER
	var previous: = pad.duplicate()
	var other: = pad_action(button)
	if not other.is_empty():
		pad[other] = pad[action]
	pad[action] = button
	var result: = store()
	if result != OK:
		pad = previous
	return result

func reset_pad() -> Error:
	var previous: = pad
	pad = PAD_DEFAULTS.duplicate()
	var result: = store()
	if result != OK:
		pad = previous
	return result

func pressed(action: String) -> bool:
	return Input.is_physical_key_pressed(key_for(action))

func gamepad_run_pressed() -> bool:
	var button: int = pad["run"]
	if button < 0:
		return false
	for device in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(device, button):
			return true
	return false

func direction() -> Vector2:
	var x: = int(pressed("right") or Input.is_action_pressed("ui_right")) - int(pressed("left") or Input.is_action_pressed("ui_left"))
	var y: = int(pressed("down") or Input.is_action_pressed("ui_down")) - int(pressed("up") or Input.is_action_pressed("ui_up"))
	var keyboard: = Vector2(x, y)
	if not keyboard.is_zero_approx():
		return keyboard.limit_length()
	for device in Input.get_connected_joypads():
		var stick: = Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y))
		var magnitude: = stick.length()
		if magnitude > 0.2:
			return stick.normalized() * clampf((magnitude - 0.2) / 0.8, 0.0, 1.0)
	return Vector2.ZERO

func allowed(key: int) -> bool:
	return key != 0 and key not in [KEY_ESCAPE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_TAB]

func bind(action: String, key: int) -> Error:
	if not keys.has(action) or not allowed(key):
		return ERR_INVALID_PARAMETER
	var before: int = keys[action]
	for other in keys:
		if keys[other] == key:
			keys[other] = before
			break
	keys[action] = key
	return store()

func reset() -> Error:
	keys = DEFAULTS.duplicate()
	return store()

func store() -> Error:
	var config: = ConfigFile.new()
	for action in keys:
		config.set_value("teclas", action, keys[action])
	for action in pad:
		config.set_value("comando", action, pad[action])
	return config.save(config_path)
