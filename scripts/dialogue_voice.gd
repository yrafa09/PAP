extends Node

const VOICES: = "res://assets/voices/"
const DELIVERY: = {
	"inês": Vector2(1.015, 0.5), 
	"joaquim": Vector2(0.965, 0.0), 
	"manel": Vector2(0.985, 0.8), 
	"mariana": Vector2(1.025, -0.5), 
	"gonçalo": Vector2(0.985, -0.3), 
	"diogo": Vector2(1.0, 0.7), 
	"miguel": Vector2(0.985, 0.4), 
	"tomé": Vector2(0.97, 0.7), 
	"leonor": Vector2(1.015, 0.7), 
	"duarte": Vector2(0.98, 0.0), 
	"eco": Vector2(1.0, -0.8)
}
var index: Dictionary = {}
var lines: Dictionary = {}
var player: AudioStreamPlayer
var active: = false
var current_row: = -1
var enabled: = true
var base_gain: = -1.5
var pending: Array[Dictionary] = []
var dialogue_bus: = -1
var panner: AudioEffectPanner
var reply_pause: = 0.0

func _ready() -> void :
	var path: = VOICES + "index.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			index = parsed
	var line_index: Variant = JSON.parse_string(FileAccess.get_file_as_string(VOICES + "lines.json"))
	if line_index is Dictionary:
		lines = line_index
	player = AudioStreamPlayer.new()
	if AudioServer.get_bus_index("Diálogo") < 0:
		AudioServer.add_bus()
		var bus: = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, "Diálogo")
		var compressor: = AudioEffectCompressor.new()
		compressor.threshold = -18.0
		compressor.ratio = 1.8
		compressor.attack_us = 6500.0
		compressor.release_ms = 115.0
		AudioServer.add_bus_effect(bus, compressor)
		var radio: = AudioEffectBandPassFilter.new()
		radio.cutoff_hz = 2200.0
		radio.resonance = 0.55
		AudioServer.add_bus_effect(bus, radio)
		AudioServer.set_bus_effect_enabled(bus, 1, false)
		AudioServer.add_bus_effect(bus, AudioEffectPanner.new())
	dialogue_bus = AudioServer.get_bus_index("Diálogo")
	panner = AudioServer.get_bus_effect(dialogue_bus, 2) as AudioEffectPanner
	player.bus = "Diálogo"
	player.volume_db = base_gain
	player.finished.connect(queue_reply)
	add_child(player)
	set_process(false)

func speak(text: String, subtitles: Array[Dictionary], pan: float, language: String = "pt") -> float:
	cancel()
	if not enabled or not active:
		return 0.0
	var total: = 0.0
	var clips: Array = index.get(text.md5_text(), [])
	for row in range(subtitles.size()):
		var path: = VOICES + language + "/" + str(subtitles[row].words).md5_text() + ".wav"
		var pitch: = 1.0
		var speaker: = str(subtitles[row].name).to_lower()
		var identity: = speaker.get_slice(",", 0).get_slice(" · ", 0).strip_edges()
		if language == "pt":
			var key: = identity + "|" + str(subtitles[row].words).md5_text()
			var clip: Dictionary = lines.get(key, clips[row] if row < clips.size() else {})
			if clip.is_empty(): continue
			path = VOICES + str(clip.file)
			pitch = float(clip.pitch)
		if not ResourceLoader.exists(path):
			continue
		var stream: = load(path) as AudioStream
		if stream == null:
			continue
		var remote: bool = subtitles[row].get("radio", false) or speaker.contains("rádio") or speaker.contains("gravação")
		var delivery: Vector2 = DELIVERY.get(speaker.get_slice(",", 0).get_slice(" ", 0), Vector2(1.0, 0.0))
		if not path.begins_with(VOICES + "cast/"):
			pitch *= delivery.x
		pending.append({"stream": stream, "pitch": pitch, "gain": delivery.y, "row": row, "radio": remote, "pan": 0.0 if remote else pan})
		total += stream.get_length() / pitch
		if pending.size() > 1:
			total += 0.22
	if not pending.is_empty():
		play_next()
	return total

func queue_reply() -> void :
	if pending.is_empty():
		current_row = -1
		return
	reply_pause = 0.22
	set_process(true)


func _process(delta: float) -> void :
	if player.stream_paused:
		return
	reply_pause -= delta
	if reply_pause <= 0.0:
		set_process(false)
		play_next()


func play_next() -> void :
	if pending.is_empty():
		current_row = -1
		return
	var entry: Dictionary = pending.pop_front()
	current_row = entry.row
	AudioServer.set_bus_effect_enabled(dialogue_bus, 1, entry.radio)
	panner.pan = clampf(entry.pan, -0.25, 0.25)
	player.stream = entry.stream
	player.pitch_scale = entry.pitch
	player.volume_db = maxf(-80.0, base_gain + float(entry.gain))
	player.play()

func cancel() -> void :
	set_process(false)
	reply_pause = 0.0
	pending.clear()
	current_row = -1
	if player != null:
		player.stop()

func _exit_tree() -> void :
	cancel()
