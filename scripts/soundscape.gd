extends Node

var wind: AudioStreamPlayer
var outgoing_wind: AudioStreamPlayer
var ambience_fade: = 1.0
var dialogue_duck: = 0.0
var cue: AudioStreamPlayer
var steps: AudioStreamPlayer
var narrative: AudioStreamPlayer
var rain_audio: AudioStreamPlayer
var score: Array[AudioStreamPlayer] = []
var score_elapsed: = 0.0
var muted: = false
var opening_quiet: = false
var ambience_trim: = 0.0
var effects_trim: = 0.0
var ambience_db: = -14.0
var step_sounds: Array[AudioStreamWAV] = []
var theme_sound: AudioStreamWAV
var signal_sound: AudioStreamWAV
var station_signal: AudioStreamWAV
var sweep_sound: AudioStreamWAV
var relay_sound: AudioStreamWAV
var impact_sound: AudioStreamWAV
var interaction_sound: AudioStreamWAV
var lockpick_sounds: Array[AudioStreamWAV] = []
var generator_sound: AudioStreamWAV
var static_sound: AudioStreamWAV
var lift_sounds: Array[AudioStreamWAV] = []
var engine_loop: AudioStreamPlayer
var fire_loop: AudioStreamPlayer
var radio_tick: AudioStreamWAV
var rain_db: = -80.0
var rain_shelter: = 0.0
var ambience_profiles: Dictionary = {}

func _ready() -> void :
	if DisplayServer.get_name() == "headless":
		return
	wind = AudioStreamPlayer.new()
	wind.stream = build_wave(5.0, 0)
	ambience_profiles[0] = wind.stream
	wind.volume_db = ambience_db
	add_child(wind)
	wind.play()
	outgoing_wind = AudioStreamPlayer.new()
	outgoing_wind.volume_db = -80.0
	add_child(outgoing_wind)
	rain_audio = AudioStreamPlayer.new()
	rain_audio.stream = build_wave(6.0, 9)
	rain_audio.volume_db = -80.0
	add_child(rain_audio)
	rain_audio.play()
	cue = AudioStreamPlayer.new()
	add_child(cue)
	signal_sound = build_wave(0.51, 1)
	station_signal = build_wave(0.78, 24)
	sweep_sound = build_wave(0.42, 25)
	relay_sound = build_wave(0.37, 26)
	impact_sound = build_wave(0.22, 2)
	interaction_sound = build_wave(0.14, 10)
	lockpick_sounds = [build_wave(0.11, 27), build_wave(0.16, 28), build_wave(0.46, 29)]
	generator_sound = build_wave(1.7, 14)
	static_sound = build_wave(0.65, 15)
	lift_sounds = [build_wave(0.85, 19), build_wave(0.32, 20), build_wave(1.38, 21)]
	engine_loop = AudioStreamPlayer.new()
	engine_loop.stream = build_wave(3.0, 16)
	engine_loop.volume_db = -80.0
	add_child(engine_loop)
	engine_loop.play()
	fire_loop = AudioStreamPlayer.new()
	fire_loop.volume_db = -80.0
	fire_loop.stream = build_wave(3.1, 22)
	add_child(fire_loop)
	fire_loop.play()
	radio_tick = build_wave(0.25, 23)
	steps = AudioStreamPlayer.new()
	add_child(steps)
	narrative = AudioStreamPlayer.new()
	add_child(narrative)
	step_sounds = [build_wave(0.16, 3), build_wave(0.16, 4), build_wave(0.19, 11), build_wave(0.22, 17)]
	theme_sound = build_wave(2.0, 5)
	for kind in [12, 13]:
		var layer: = AudioStreamPlayer.new()
		layer.stream = build_wave(8.0, kind)
		layer.volume_db = -80.0
		add_child(layer)
		layer.play()
		score.append(layer)

func update_score(delta: float, dialogue: bool, danger: bool, sheltered: bool) -> void :
	if score.is_empty():
		return
	dialogue_duck = move_toward(dialogue_duck, 7.0 if dialogue else 0.0, delta * (32.0 if dialogue else 10.0))
	if ambience_fade < 1.0:
		ambience_fade = move_toward(ambience_fade, 1.0, delta * 1.6)
		if ambience_fade == 1.0:
			outgoing_wind.stop()
	update_ambience_gain()
	score_elapsed += delta
	var rest: = fposmod(score_elapsed, 48.0) > 19.0
	var targets: = [-27.0 if sheltered and not danger and not rest else -80.0, -23.0 if danger else -80.0]
	for index in score.size():
		var target: float = targets[index] - (11.0 if dialogue else 0.0) + effects_trim
		score[index].volume_db = move_toward(score[index].volume_db, -80.0 if muted else maxf(-80.0, target), delta * 28.0)

func set_region(index: int) -> void :
	if wind == null:
		return
	var profile: int = {1: 6, 2: 7, 5: 7, 6: 8, 7: 8, 10: 7, 13: 8, 14: 18}.get(index, 0)
	if not ambience_profiles.has(profile):
		ambience_profiles[profile] = build_wave(5.0, profile)
	if wind.stream != ambience_profiles[profile]:
		outgoing_wind.stop()
		outgoing_wind.stream = wind.stream
		outgoing_wind.play(wind.get_playback_position())
		wind.stream = ambience_profiles[profile]
		wind.play()
		ambience_fade = 0.0
		update_ambience_gain()

func set_rain(amount: float, inside: bool = false, dt: float = 0.0) -> void :
	if wind == null:
		return
	var shelter_target: = 1.0 if inside else 0.0
	rain_shelter = move_toward(rain_shelter, shelter_target, dt * 2.8) if dt > 0.0 else shelter_target
	ambience_db = lerpf(-13.0, -17.0, amount) - 8.0 * rain_shelter - (7.0 if opening_quiet else 0.0)
	rain_db = -80.0 if amount < 0.12 else lerpf(-31.0, -14.0, amount) - 13.0 * rain_shelter
	update_ambience_gain()

func update_ambience_gain() -> void :
	var level: = ambience_db + ambience_trim - dialogue_duck
	wind.volume_db = -80.0 if muted else maxf(-80.0, level + linear_to_db(maxf(0.0001, ambience_fade)))
	outgoing_wind.volume_db = -80.0 if muted else maxf(-80.0, level + linear_to_db(maxf(0.0001, 1.0 - ambience_fade)))
	rain_audio.volume_db = -80.0 if muted else maxf(-80.0, rain_db + ambience_trim - dialogue_duck)

func interaction_cue() -> void :
	if cue == null or muted:
		return
	cue.stream = interaction_sound
	cue.pitch_scale = 1.0
	cue.volume_db = -19.0 + effects_trim
	cue.play()

func lockpick_cue(kind: int) -> void :
	if cue == null or muted or lockpick_sounds.is_empty():
		return
	var index: int = clampi(kind, 0, lockpick_sounds.size() - 1)
	cue.stream = lockpick_sounds[index]
	cue.pitch_scale = 0.94 + index * 0.08
	cue.volume_db = (-17.0 if index == 0 else -13.0 if index == 1 else -9.0) + effects_trim
	cue.play()

func lift_cue(phase: int) -> void :
	if cue == null or muted:
		return
	cue.stream = lift_sounds[phase]
	cue.pitch_scale = 1.0
	cue.volume_db = maxf(-80.0, -14.0 + effects_trim)
	cue.play()

func generator_cue() -> void :
	if cue == null or muted:
		return
	cue.stream = generator_sound
	cue.volume_db = -14.0 + effects_trim
	cue.play()

func signal_cue(gain_db: float = 0.0) -> void :
	if cue == null or muted:
		return
	cue.stream = signal_sound
	cue.volume_db = -9.0 + effects_trim + gain_db
	cue.play()

func relay_cue(step: int) -> void :
	if narrative == null or muted:
		return
	narrative.stream = relay_sound
	narrative.pitch_scale = 1.0 + (step - 1) * 0.14
	narrative.volume_db = -14.0 + effects_trim
	narrative.play()


func attack_warning(sweep: bool) -> void :
	if cue == null or muted:
		return
	cue.stream = sweep_sound if sweep else radio_tick
	cue.volume_db = -13.0 + effects_trim
	cue.play()


func station_cadence(gain_db: float) -> void :
	if narrative == null or muted:
		return
	narrative.stream = station_signal
	narrative.pitch_scale = 1.0
	narrative.volume_db = -8.0 + effects_trim + gain_db
	narrative.play()


func radio_failure() -> void :
	if cue == null or muted:
		return
	cue.stream = static_sound
	cue.volume_db = -15.0 + effects_trim
	cue.play()

func radio_transmit_cue() -> void :
	if cue == null or muted:
		return
	cue.stream = radio_tick
	cue.volume_db = -21.0 + effects_trim
	cue.play()

func update_campfire(dt: float, audible: bool, distance: float) -> void :
	if fire_loop == null:
		return
	var near: = 1.0 - clampf(distance / 175.0, 0.0, 1.0)
	var target: = lerpf(-80.0, -20.0, near) + ambience_trim if audible and not muted else -80.0
	fire_loop.volume_db = move_toward(fire_loop.volume_db, target, dt * 48.0)

func update_generator(dt: float, audible: bool, distance: float = 0.0) -> void :
	if engine_loop == null:
		return
	var target: = -80.0
	if audible and not muted:
		target = lerpf(-22.0, -49.0, clampf(distance / 370.0, 0.0, 1.0)) + ambience_trim
	engine_loop.volume_db = move_toward(engine_loop.volume_db, target, dt * 30.0)

func impact_cue() -> void :
	if cue == null or muted:
		return
	cue.stream = impact_sound
	cue.volume_db = -10.0 + effects_trim
	cue.play()

func set_muted(value: bool) -> void :
	muted = value
	if wind == null:
		return
	update_ambience_gain()
	if muted:
		engine_loop.volume_db = -80.0
		fire_loop.volume_db = -80.0
		cue.stop()
		steps.stop()
		narrative.stop()
		for layer in score:
			layer.volume_db = -80.0

func footstep(inside: bool, running: bool, wet: bool = false, tile: bool = false) -> void :
	if steps == null or muted:
		return
	steps.stream = step_sounds[3 if tile else 1 if inside else 2 if wet else 0]
	steps.volume_db = (-15.0 if running else -20.0) + effects_trim
	steps.pitch_scale = randf_range(0.94, 1.07)
	steps.play()

func transition_cue() -> void :
	if narrative == null or muted:
		return
	narrative.stream = theme_sound
	narrative.pitch_scale = 1.0
	narrative.volume_db = -10.0 + effects_trim
	narrative.play()

func build_wave(seconds: float, kind: int) -> AudioStreamWAV:
	const RATE: = 22050
	var rng: = RandomNumberGenerator.new()
	rng.seed = 720 + kind
	var samples: = PackedByteArray()
	var count: = int(seconds * RATE)
	samples.resize(count * 2)
	var filtered: = 0.0
	for i in range(count):
		var t: = float(i) / RATE
		var noise: = rng.randf_range(-1.0, 1.0)
		filtered = lerpf(filtered, noise, 0.021)
		var fade: = minf(t * 12.0, 1.0) * minf((seconds - t) * 12.0, 1.0)
		var value: = 0.0
		match kind:
			0:
				value = (filtered * 1.55 + noise * 0.09) * (0.76 + 0.24 * sin(t * TAU / seconds)) * maxf(0.65, fade)
			1:
				var tone: = 587.33 if t < 0.17 else 783.99 if t < 0.34 else 659.25
				var beat: = fmod(t, 0.17)
				var envelope: = smoothstep(0.0, 0.018, beat) * (1.0 - smoothstep(0.108, 0.16, beat))
				value = sin(beat * TAU * tone) * 0.34 * envelope + noise * 0.06 * fade
			2:
				var onset: = minf(t * 340.0, 1.0)
				value = onset * (sin(t * TAU * (89.0 - t * 108.0)) * 0.48 * exp( - t * 17.0) + noise * 0.34 * exp( - t * 55.0))
			3, 4:
				var base: = 94.0 if kind == 3 else 138.0
				var texture: = noise * (0.34 if kind == 3 else 0.15)
				value = (sin(t * TAU * base) * 0.24 + texture) * minf(t * 230.0, 1.0) * exp( - t * 27.0)
			5:
				value = (sin(t * TAU * 110.0) * 0.24 + sin(t * TAU * 164.8) * 0.13 + sin(t * TAU * 220.5) * 0.08) * fade * exp( - t * 1.12)
			6:
				value = (filtered * 0.95 + noise * 0.12) * (0.66 + 0.34 * sin(t * TAU / seconds))
			7:
				value = filtered * 0.58 + sin(t * TAU * 60.0) * 0.09 + sin(t * TAU * 120.0) * 0.025
			8:
				value = filtered * 1.35 + sin(t * TAU * 34.0) * (0.07 + 0.035 * sin(t * TAU / seconds))
			9:
				var drops: = 0.38 if rng.randf() > 0.975 else 0.0
				value = (filtered * 0.92 + noise * (0.13 + drops)) * (0.82 + 0.18 * cos(t * TAU / seconds))
			10:
				value = (sin(t * TAU * 380.0) * 0.3 + sin(t * TAU * 570.0) * 0.12) * minf(t * 235.0, 1.0) * exp( - t * 27.0)
			11:
				var splash: = noise * (0.32 + 0.14 * sin(t * TAU * 89.0))
				value = (splash + filtered * 0.62 + sin(t * TAU * 110.0) * 0.15) * minf(t * 220.0, 1.0) * exp( - t * 20.0)
			12:
				var beat: = fmod(t, 2.0)
				var notes: = [146.83, 220.0, 261.63, 196.0]
				var note: float = notes[mini(int(t / 2.0), 3)]
				value = (sin(beat * TAU * note) + sin(beat * TAU * note * 2.0) * 0.14) * smoothstep(0.0, 0.14, beat) * exp( - beat * 2.8) * 0.16
			13:
				var pulse: = fmod(t, 0.5)
				value = sin(t * TAU * 55.0) * smoothstep(0.0, 0.025, pulse) * exp( - pulse * 9.0) * 0.34
			14:
				var crank: = fmod(t, 0.18)
				var speed: = 34.0 + 26.0 * smoothstep(0.25, 0.9, t)
				var motor: = sin(t * TAU * speed) * 0.34 + sin(t * TAU * speed * 2.0) * 0.12
				value = (motor + filtered * 0.68 + noise * exp( - crank * 37.0) * 0.18) * fade
			15:
				value = (noise * 0.39 + sin(t * TAU * 480.0) * 0.12) * fade * (0.32 + 0.68 * pow(absf(sin(t * 36.0)), 4.0))
			16:
				value = sin(t * TAU * 58.0) * 0.22 + sin(t * TAU * 116.0) * 0.05 + filtered * 0.72
			17:
				var echo: = maxf(0.0, t - 0.047)
				value = (sin(t * TAU * 197.0) * 0.31 + noise * 0.12) * minf(t * 230.0, 1.0) * exp( - t * 44.0)
				value += sin(echo * TAU * 134.0) * exp( - echo * 28.0) * smoothstep(0.0, 0.015, echo) * 0.08
			18:
				var ebb: = 0.55 + 0.45 * sin(t * TAU / seconds)
				value = (filtered * 0.74 + noise * 0.07) * ebb + sin(t * TAU * 43.0) * 0.035
			19:
				value = (sin(t * TAU * 67.0) * 0.23 + sin(t * TAU * 134.0) * 0.1 + filtered * 0.7) * smoothstep(0.0, 0.12, t)
				value *= 1.0 - smoothstep(0.78, seconds, t)
			20:
				value = (sin(t * TAU * 91.0) * 0.38 + noise * 0.23) * exp( - t * 15.0) * fade
			21:
				value = (sin(t * TAU * (190.0 + t * 71.0)) * 0.15 + noise * 0.21 + filtered * 0.39) * fade
			22:
				var beat: = fposmod(t, 0.19)
				var burst: = exp( - beat * 94.0) * minf(beat * 440.0, 1.0)
				var strength: = 0.1 + 0.24 * absf(sin(floorf(t / 0.19) * 2.73))
				value = filtered * 0.65 + noise * (0.035 + burst * strength)
			23:
				var tail: = maxf(0.0, t - 0.11)
				var press: = minf(t * 420.0, 1.0) * exp( - t * 93.0)
				value = noise * 0.48 * press + (noise * 0.24 + sin(tail * TAU * 720.0) * 0.14) * minf(tail * 230.0, 1.0) * exp( - tail * 42.0)
			24:
				var beat: = t if t < 0.17 else t - 0.17 if t < 0.56 else t - 0.56
				var envelope: = smoothstep(0.0, 0.009, beat) * (1.0 - smoothstep(0.065, 0.105, beat))
				value = envelope * (sin(t * TAU * 637.0) * 0.39 + sin(t * TAU * 914.0) * 0.18 + noise * 0.1)
			25:
				var fall: = 1.0 - smoothstep(0.08, seconds, t)
				value = (sin(t * TAU * (126.0 + 145.0 * t)) * 0.4 + filtered * 0.25) * smoothstep(0.0, 0.025, t) * fall
			26:
				var click: = minf(t * 620.0, 1.0) * exp( - t * 58.0)
				var tail: = sin(t * TAU * 167.0) * exp( - t * 8.0) * smoothstep(0.0, 0.018, t)
				value = click * noise * 0.55 + tail * 0.31
		samples.encode_s16(i * 2, int(clampf(value, -1, 1) * 32767.0))
	var stream: = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	if kind == 0 or kind in [6, 7, 8, 9, 12, 13, 16, 18, 22]:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream

func _exit_tree() -> void :
	for voice in [cue, wind, outgoing_wind, steps, narrative, rain_audio, engine_loop, fire_loop]:
		if voice != null:
			voice.stop()
