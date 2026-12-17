extends Control

signal transmitted(message: String)
signal closed

var panel: PanelContainer
var title: Label
var channel_state: Label
var transcript: RichTextLabel
var choices: VBoxContainer
var font_size: = 15
var localize: Callable
var close_button: Button
func _ready() -> void :
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade: = ColorRect.new()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.color = Color(0.025, 0.045, 0.055, 0.72)
	var center: = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	panel = PanelContainer.new()
	center.add_child(panel)
	var style: = StyleBoxFlat.new()
	style.bg_color = Color("#192931")
	style.border_color = Color("#54818a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, 16)
	panel.add_theme_stylebox_override("panel", style)
	var rows: = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 9)
	panel.add_child(rows)
	var header: = HBoxContainer.new()
	rows.add_child(header)
	title = Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#b5e3dd"))
	header.add_child(title)
	channel_state = Label.new()
	channel_state.add_theme_font_size_override("font_size", 12)
	header.add_child(channel_state)
	transcript = RichTextLabel.new()
	transcript.selection_enabled = true
	transcript.scroll_following = true
	transcript.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transcript.add_theme_constant_override("line_separation", 4)
	rows.add_child(transcript)
	choices = VBoxContainer.new()
	rows.add_child(choices)
	close_button = Button.new()
	close_button.text = "Desligar"
	close_button.pressed.connect( func(): closed.emit())
	rows.add_child(close_button)
	resized.connect(fit_panel)
	fit_panel()
	hide()

func fit_panel() -> void :
	panel.custom_minimum_size = Vector2(clampf(size.x - 42.0, 245.0, 650.0), clampf(size.y - 42.0, 225.0, 455.0))

func open(contact: Array, entries: Array) -> void :
	title.text = words(contact[0])
	close_button.text = words("Desligar")
	transcript.clear()
	for entry: Dictionary in entries:
		add_line(entry.speaker, entry.line, entry.speaker == "Diogo")
	show()

func set_text_size(level: int) -> void :
	font_size = 15 + level * 2
	transcript.add_theme_font_size_override("normal_font_size", font_size)

func set_suggestions(lines: Array, awaiting_confirmation: bool) -> void :
	channel_state.text = words("CONFIRMAR DECISÃO" if awaiting_confirmation else "EM ESCUTA")
	for old in choices.get_children():
		choices.remove_child(old)
		old.queue_free()
	for line: String in lines:
		var button: = Button.new()
		button.text = words(line)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", font_size)
		button.pressed.connect(submit.bind(line))
		choices.add_child(button)
	if not lines.is_empty():
		choices.get_child(-1 if awaiting_confirmation else 0).grab_focus()

func handle_pad(action: String) -> bool:
	if choices.get_child_count() == 0:
		return false
	var focused: = get_viewport().gui_get_focus_owner()
	var index: = focused.get_index() if focused != null and focused.get_parent() == choices else 0
	match action:
		"journal", "prev":
			choices.get_child(posmod(index - 1, choices.get_child_count())).grab_focus()
		"bag", "next":
			choices.get_child(posmod(index + 1, choices.get_child_count())).grab_focus()
		"interact":
			choices.get_child(index).pressed.emit()
		_:
			return false
	return true

func submit(message: String) -> void :
	transmitted.emit(message)

func disconnected() -> void :
	hide()

func add_line(speaker: String, line: String, outgoing: bool) -> void :
	transcript.push_color(Color("#eac18a") if outgoing else Color("#96d9d4"))
	transcript.add_text(words(speaker) + "  ")
	transcript.pop()
	transcript.add_text(words(line))
	transcript.add_text("\n\n")

func words(value: String) -> String:
	return localize.call(value) if localize.is_valid() else value
