class_name TacticalAudioManager
extends Node

## Procedural tactical audio synthesizer ported from src/game/audio.ts
## Generates AudioStreamWAV buffers in memory so desktop & WebGL builds need zero external audio files.

const SAMPLE_RATE: int = 22050
const POOL_SIZE: int = 16

var muted: bool = false
var _ad_muted: bool = false
var _players: Array[AudioStreamPlayer] = []
var _voice_player: AudioStreamPlayer = null
var _cursor: int = 0
var _streams: Dictionary = {}
var _rng := RandomNumberGenerator.new()

const VOICE_KEYS: Array[String] = [
	"lets_go",
	"double_kill",
	"triple_kill",
	"multi_kill",
	"ultra_kill",
	"unstoppable",
]

func _ready() -> void:
	_rng.seed = 99123
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		add_child(p)
		_players.append(p)
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoiceAnnouncerPlayer"
	add_child(_voice_player)
	_build_all_streams()

func set_muted(val: bool) -> void:
	muted = val
	if muted:
		for p in _players:
			p.stop()
		if _voice_player != null:
			_voice_player.stop()

func set_ad_mute(val: bool) -> void:
	_ad_muted = val
	if _ad_muted:
		for p in _players:
			p.stop()
		if _voice_player != null:
			_voice_player.stop()

func _play_stream(key: String, volume_linear: float = 1.0, pitch_scale: float = 1.0) -> void:
	if muted or _ad_muted or not _streams.has(key):
		return
	var p: AudioStreamPlayer = _players[_cursor]
	_cursor = (_cursor + 1) % POOL_SIZE
	p.stream = _streams[key]
	p.volume_db = linear_to_db(clampf(volume_linear, 0.01, 1.5))
	p.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	p.play()

func play_gunshot(weapon_id: String, distance_attenuation: float = 1.0) -> void:
	var gain: float = clampf(distance_attenuation, 0.05, 1.0)
	var pitch_var: float = 0.92 + _rng.randf() * 0.16
	if weapon_id == "throw":
		_play_stream("throw", gain, pitch_var)
	elif weapon_id == "m4a1s" or weapon_id == "usps":
		_play_stream("gun_silenced", gain, pitch_var)
	elif weapon_id == "awp":
		_play_stream("gun_awp", gain, pitch_var)
	elif weapon_id == "nova":
		_play_stream("gun_shotgun", gain, pitch_var)
	elif weapon_id == "deagle":
		_play_stream("gun_deagle", gain, pitch_var)
	else:
		_play_stream("gun_rifle", gain, pitch_var)

func play_metallic_click(freq: float = 1100.0) -> void:
	_play_stream("click", 0.75, clampf(freq / 1100.0, 0.5, 1.8))

func play_reload() -> void:
	_play_stream("reload", 0.85, 1.0)

func play_hitmarker(headshot: bool) -> void:
	_play_stream("hit_head" if headshot else "hit_body", 0.9, 1.0)

func play_player_hurt() -> void:
	_play_stream("player_hurt", 0.9, 1.0)

## Trạm nạp đạn: tiếng khác hẳn thay đạn thường
func play_ammo_refill() -> void:
	_play_stream("ammo_refill", 0.95, 1.0)

## Mèo kêu "meo", chó kêu "ẳng ẳng" khi bị thương / bị hạ
func play_pet_cry(is_cat: bool, dying: bool, volume: float = 1.0) -> void:
	var key: String = ("meow" if is_cat else "yelp") + ("_die" if dying else "_hurt")
	_play_stream(key, 0.95 * volume, 0.92 + _rng.randf() * 0.18)

func play_footstep() -> void:
	_play_stream("footstep", 0.7, 0.9 + _rng.randf() * 0.2)

func play_grenade_bounce() -> void:
	_play_stream("click", 0.55, 0.56 + _rng.randf() * 0.14)

func play_explosion(is_flash: bool) -> void:
	_play_stream("flash_bang" if is_flash else "he_boom", 1.0, 1.0)

func play_round_sting(victory: bool) -> void:
	_play_stream("sting_win" if victory else "sting_lose", 0.85, 1.0)

func play_bomb_beep(urgency: float = 0.0) -> void:
	_play_stream("bomb_beep", 0.55 + clampf(urgency, 0.0, 1.0) * 0.35, 1.0 + clampf(urgency, 0.0, 1.0) * 0.32)

func play_bolt_cycle() -> void:
	_play_stream("click", 0.72, 0.78)

func play_weapon_draw(weapon_id: String, is_rack_phase: bool = false) -> void:
	if weapon_id == "he_grenade" or weapon_id == "flashbang":
		if not is_rack_phase:
			_play_stream("click", 0.45, 0.92)
		return
	if not is_rack_phase:
		# Initial holster/sling rustle + light latch click
		var base_pitch: float = 0.72 if weapon_id == "awp" else (0.86 if weapon_id in ["ak47", "m4a1s", "nova"] else 1.05)
		_play_stream("footstep", 0.45, base_pitch)
		_play_stream("click", 0.42, base_pitch * 0.95)
	else:
		# Secondary charging-handle / slide / pump clack
		var rack_pitch: float = 0.74 if weapon_id == "awp" else (0.94 if weapon_id in ["ak47", "m4a1s", "nova", "p90"] else 1.24)
		_play_stream("click", 0.68, rack_pitch)

func _play_voice(key: String, volume_linear: float = 1.15, pitch_scale: float = 1.0) -> void:
	if muted or _ad_muted or _voice_player == null or not _streams.has(key):
		return
	_voice_player.stop()
	_voice_player.stream = _streams[key]
	_voice_player.volume_db = linear_to_db(clampf(volume_linear, 0.05, 1.5))
	_voice_player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	_voice_player.play()

func has_voice_stream(key: String) -> bool:
	return _streams.has(key) and _streams[key] != null

func _team_voice_prefix(team: GameTypes.Team) -> String:
	return "voice_ct_" if team == GameTypes.Team.CT else "voice_t_"

func play_countdown_tick(seconds_left: int) -> void:
	var pitch: float = 0.88 if seconds_left >= 3 else (1.0 if seconds_left == 2 else 1.18)
	_play_stream("countdown_tick", 0.72, pitch)

func play_lets_go(team: GameTypes.Team = GameTypes.Team.CT) -> void:
	_play_stream("click", 0.55, 1.35)
	_play_voice(_team_voice_prefix(team) + "lets_go", 1.25, 1.0)

func play_multikill(streak: int, team: GameTypes.Team = GameTypes.Team.CT) -> void:
	# Kill 1 stays completely silent (only standard hitmarker); 2+ plays stinger + faction voice announcer.
	if streak < 2:
		return
	var prefix: String = _team_voice_prefix(team)
	if streak == 2:
		_play_stream("multikill_2", 0.58, 1.0)
		_play_voice(prefix + "double_kill", 1.20, 1.0)
	elif streak == 3:
		_play_stream("multikill_3", 0.62, 1.0)
		_play_voice(prefix + "triple_kill", 1.22, 1.0)
	elif streak == 4:
		_play_stream("multikill_4", 0.65, 1.0)
		_play_voice(prefix + "multi_kill", 1.25, 1.0)
	elif streak == 5:
		_play_stream("multikill_5", 0.68, 1.0)
		_play_voice(prefix + "ultra_kill", 1.28, 1.0)
	else:
		_play_stream("multikill_5", 0.72, 1.08)
		_play_voice(prefix + "unstoppable", 1.30, 1.0)

func _load_voice_wav(res_path: String) -> AudioStream:
	if ResourceLoader.exists(res_path):
		var loaded = load(res_path)
		if loaded is AudioStream:
			return loaded
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var wav := AudioStreamWAV.load_from_file(abs_path)
		if wav != null:
			return wav
	return null

func _build_all_streams() -> void:
	_streams["throw"] = _make_throw_wav()
	# Water Cat Dog: tiếng xịt nước thay cho tiếng súng (pump + xì hơi + giọt nước)
	_streams["gun_rifle"] = _make_spray_wav(0.20, 0.34, 0.42, 0.22, 3, false)
	_streams["gun_silenced"] = _make_spray_wav(0.15, 0.22, 0.30, 0.10, 2, false)
	_streams["gun_awp"] = _make_spray_wav(0.34, 0.42, 0.50, 0.36, 4, true)
	_streams["gun_shotgun"] = _make_spray_wav(0.26, 0.46, 0.62, 0.30, 6, false)
	_streams["gun_deagle"] = _make_spray_wav(0.18, 0.36, 0.46, 0.28, 3, false)
	_streams["click"] = _make_click_wav(1100.0, 0.045)
	_streams["reload"] = _make_reload_wav()
	_streams["hit_body"] = _make_sweep_wav(920.0, 480.0, 0.075, 0.18, false)
	_streams["hit_head"] = _make_sweep_wav(1950.0, 2900.0, 0.075, 0.28, true)
	_streams["player_hurt"] = _make_sweep_wav(140.0, 48.0, 0.16, 0.28, true)
	_streams["meow_hurt"] = _make_pet_cry_wav(true, false)
	_streams["ammo_refill"] = _make_ammo_refill_wav()
	_streams["meow_die"] = _make_pet_cry_wav(true, true)
	_streams["yelp_hurt"] = _make_pet_cry_wav(false, false)
	_streams["yelp_die"] = _make_pet_cry_wav(false, true)
	_streams["footstep"] = _make_footstep_wav()
	_streams["he_boom"] = _make_he_explosion_wav()
	_streams["flash_bang"] = _make_flashbang_wav()
	_streams["sting_win"] = _make_sting_wav([440.0, 554.37, 659.25])
	_streams["sting_lose"] = _make_sting_wav([330.0, 293.66, 220.0])
	_streams["bomb_beep"] = _make_sweep_wav(2450.0, 2450.0, 0.065, 0.24, false)
	_streams["countdown_tick"] = _make_sweep_wav(880.0, 660.0, 0.095, 0.26, false)
	_streams["multikill_2"] = _make_sting_wav([523.25, 659.25])
	_streams["multikill_3"] = _make_sting_wav([523.25, 659.25, 783.99])
	_streams["multikill_4"] = _make_sting_wav([587.33, 739.99, 880.0, 1174.66])
	_streams["multikill_5"] = _make_sting_wav([659.25, 783.99, 987.77, 1318.51])
	for team_tag in ["ct", "t"]:
		for vkey in VOICE_KEYS:
			var stream_key: String = "voice_%s_%s" % [team_tag, vkey]
			var path: String = "res://assets/audio/voices/%s_%s.wav" % [team_tag, vkey]
			var wav: AudioStream = _load_voice_wav(path)
			if wav != null:
				_streams[stream_key] = wav

func _pack_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var s: int = clampi(int(samples[i] * 32767.0), -32768, 32767)
		bytes.encode_s16(i * 2, s)
	wav.data = bytes
	return wav

func _make_throw_wav() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.14)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = exp(-t * 28.0) * 0.35
		var noise: float = _rng.randf_range(-1.0, 1.0)
		var alpha: float = clampf(0.28 - t * 1.4, 0.05, 0.3)
		lp += alpha * (noise - lp)
		buf[i] = lp * env
	return _pack_wav(buf)

## Tiếng xịt nước: tiếng "bơm" trầm ngắn + tiếng xì nước (noise lọc) + vài giọt "tách" cao.
func _make_spray_wav(dur: float, hiss_amp: float, brightness: float, pump_amp: float, drops: int, with_bolt: bool) -> AudioStreamWAV:
	var total_dur: float = 0.56 if with_bolt else dur + 0.05
	var n: int = int(SAMPLE_RATE * total_dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp1: float = 0.0
	var lp2: float = 0.0
	var phase: float = 0.0
	var drop_times: Array[float] = []
	var drop_freqs: Array[float] = []
	for _d in range(drops):
		drop_times.append(_rng.randf_range(0.03, dur))
		drop_freqs.append(_rng.randf_range(900.0, 1900.0))
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var s: float = 0.0
		if t < 0.06:
			var f: float = 150.0 * pow(70.0 / 150.0, t / 0.06)
			phase += TAU * f / float(SAMPLE_RATE)
			s += sin(phase) * pump_amp * exp(-t * 45.0)
		if t < dur:
			var raw: float = _rng.randf_range(-1.0, 1.0)
			lp1 += brightness * (raw - lp1)
			lp2 += 0.08 * (lp1 - lp2)
			var band: float = lp1 - lp2
			var attack: float = clampf(t / 0.012, 0.0, 1.0)
			var tail: float = exp(-maxf(0.0, t - dur * 0.35) * 14.0)
			s += band * hiss_amp * 1.6 * attack * tail
		for k in range(drop_times.size()):
			var dt: float = t - drop_times[k]
			if dt >= 0.0 and dt < 0.04:
				var df: float = drop_freqs[k] * (1.0 + dt * 18.0)
				s += sin(TAU * df * dt) * 0.10 * exp(-dt * 110.0)
		if with_bolt:
			for click_t in [0.32, 0.46]:
				if t >= click_t and t < click_t + 0.05:
					var ct: float = t - click_t
					s += sin(TAU * (220.0 - ct * 1800.0) * ct) * 0.12 * exp(-ct * 60.0)
		buf[i] = clampf(s, -0.95, 0.95)
	return _pack_wav(buf)

func _make_click_wav(freq: float, dur: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var frac: float = t / dur
		var f: float = freq * (1.0 - 0.55 * frac)
		phase += TAU * f / float(SAMPLE_RATE)
		var sq: float = 1.0 if sin(phase) >= 0.0 else -1.0
		buf[i] = sq * 0.14 * exp(-frac * 5.5)
	return _pack_wav(buf)

## Tiếng thay đạn: bấm nhả băng (tách), rút băng (sột), đẩy băng mới vô (cụp + tách),
## kéo khóa nòng (rẹt) rồi thả cho bật về (cạch) — kiểu súng thật, hông còn tiếng bíp.
func _make_reload_wav() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 1.3)
	var buf := PackedFloat32Array()
	buf.resize(n)
	_add_metal_hit(buf, 0.05, [2300.0, 3900.0], 0.22, 0.25, 140.0)   # nhả băng
	_add_noise_swish(buf, 0.10, 0.20, 0.10, 0.55)                    # rút băng
	_add_metal_hit(buf, 0.60, [190.0, 410.0], 0.40, 0.35, 45.0)      # băng mới chạm khe: cụp
	_add_metal_hit(buf, 0.64, [1850.0, 3100.0], 0.30, 0.30, 110.0)   # khóa băng: tách
	_add_noise_swish(buf, 0.95, 0.09, 0.16, 0.8)                     # kéo khóa nòng: rẹt
	_add_metal_hit(buf, 1.02, [1500.0, 2650.0], 0.22, 0.25, 120.0)   # khóa nòng chạm cuối
	_add_metal_hit(buf, 1.13, [120.0, 870.0, 2750.0], 0.42, 0.45, 38.0)  # bật về: cạch
	for i in range(n):
		buf[i] = clampf(buf[i], -0.95, 0.95)
	return _pack_wav(buf)

## Tiếng kim loại va chạm: vài tần số không hài hòa + chút nhiễu, tắt nhanh theo decay.
func _add_metal_hit(buf: PackedFloat32Array, at: float, freqs: Array, amp: float, noise: float, decay: float) -> void:
	var st: int = int(SAMPLE_RATE * at)
	var len_s: int = int(SAMPLE_RATE * 5.0 / decay)
	for i in range(len_s):
		if st + i >= buf.size():
			break
		var t: float = float(i) / float(SAMPLE_RATE)
		var v: float = 0.0
		for k in range(freqs.size()):
			v += sin(TAU * float(freqs[k]) * t) / float(k + 1)
		v += (_rng.randf() * 2.0 - 1.0) * noise * exp(-t * decay * 2.5)
		buf[st + i] += v * amp * exp(-t * decay)

## Tiếng cọ trượt: nhiễu lọc thông thấp, to dần rồi nhỏ dần. brightness 0..1 càng lớn càng chói.
func _add_noise_swish(buf: PackedFloat32Array, at: float, dur: float, amp: float, brightness: float) -> void:
	var st: int = int(SAMPLE_RATE * at)
	var len_s: int = int(SAMPLE_RATE * dur)
	var lp: float = 0.0
	for i in range(len_s):
		if st + i >= buf.size():
			break
		var frac: float = float(i) / float(maxi(1, len_s))
		lp += (_rng.randf() * 2.0 - 1.0 - lp) * brightness
		buf[st + i] += lp * amp * sin(PI * frac)

func _make_sweep_wav(f0: float, f1: float, dur: float, amp: float, sharp: bool) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var frac: float = float(i) / float(maxi(1, n))
		var freq: float = f0 * pow(f1 / f0, frac)
		phase += TAU * freq / float(SAMPLE_RATE)
		var wave: float = (absf(fmod(phase / PI, 2.0) - 1.0) * 2.0 - 1.0) if sharp else sin(phase)
		buf[i] = wave * amp * exp(-frac * 4.8)
	return _pack_wav(buf)

## Tiếng trạm nạp đạn: bật nắp thùng (cạch), đạn rơi lách cách, rồi 3 nốt "ting" đi lên báo đã đầy.
func _make_ammo_refill_wav() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.95)
	var buf := PackedFloat32Array()
	buf.resize(n)
	# Cạch: tiếng gõ kim loại trầm, tắt nhanh
	for i in range(int(SAMPLE_RATE * 0.09)):
		var t: float = float(i) / float(SAMPLE_RATE)
		buf[i] += (sin(TAU * 310.0 * t) * 0.5 + sin(TAU * 1240.0 * t) * 0.3 + (_rng.randf() * 2.0 - 1.0) * 0.35) * exp(-t * 55.0)
	# Đạn đồng rơi lách cách: 7 tiếng leng keng ngắn, cao độ ngẫu nhiên
	for k in range(7):
		var st: int = int(SAMPLE_RATE * (0.10 + 0.045 * float(k) + _rng.randf() * 0.015))
		var f: float = 2600.0 + _rng.randf() * 1500.0
		for i in range(int(SAMPLE_RATE * 0.05)):
			if st + i >= n:
				break
			var t: float = float(i) / float(SAMPLE_RATE)
			buf[st + i] += (sin(TAU * f * t) + 0.5 * sin(TAU * f * 1.52 * t)) * 0.22 * exp(-t * 90.0)
	# Ting ting ting đi lên
	var notes: Array = [[0.46, 1046.5], [0.58, 1318.5], [0.70, 1568.0]]
	for nt in notes:
		var st2: int = int(SAMPLE_RATE * float(nt[0]))
		for i in range(int(SAMPLE_RATE * 0.24)):
			if st2 + i >= n:
				break
			var t: float = float(i) / float(SAMPLE_RATE)
			var f2: float = float(nt[1])
			buf[st2 + i] += (sin(TAU * f2 * t) + 0.25 * sin(TAU * f2 * 2.0 * t)) * 0.30 * exp(-t * 11.0) * minf(1.0, t * 400.0)
	var peak: float = 0.0
	for i in range(n):
		peak = maxf(peak, absf(buf[i]))
	for i in range(n):
		buf[i] = buf[i] / peak * 0.55
	return _pack_wav(buf)

## Tổng hợp tiếng kêu: chuỗi họa âm của cao độ f0, nhấn theo 2 formant (F1, F2) để ra nguyên âm.
## Mèo: 1 tiếng "meo" (i -> a -> o, cao độ lên rồi xuống); chết thì kéo dài "meooo" trầm dần.
## Chó: "ẳng ẳng" = 2 tiếng ngắn, cao, giọng mũi; chết thì thêm 1 tiếng rên dài tụt xuống.
func _make_pet_cry_wav(is_cat: bool, dying: bool) -> AudioStreamWAV:
	# [bắt đầu, độ dài, f0 đầu, f0 đỉnh, f0 cuối]
	var syl: Array = []
	if is_cat:
		syl = [[0.0, 0.70, 560.0, 820.0, 380.0]] if dying else [[0.0, 0.38, 640.0, 900.0, 560.0]]
	else:
		syl = [[0.0, 0.12, 980.0, 1280.0, 720.0], [0.18, 0.13, 940.0, 1240.0, 680.0]]
		if dying:
			syl.append([0.38, 0.46, 1050.0, 1180.0, 430.0])
	var last: Array = syl[syl.size() - 1]
	var n: int = int(SAMPLE_RATE * (float(last[0]) + float(last[1]) + 0.04))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var peak: float = 0.0
	for sy in syl:
		var start: int = int(SAMPLE_RATE * float(sy[0]))
		var len_s: int = int(SAMPLE_RATE * float(sy[1]))
		var phase: float = 0.0
		for i in range(len_s):
			var idx: int = start + i
			if idx >= n:
				break
			var fr: float = float(i) / float(len_s)
			var f0: float
			if fr < 0.3:
				f0 = lerpf(float(sy[2]), float(sy[3]), smoothstep(0.0, 1.0, fr / 0.3))
			else:
				f0 = lerpf(float(sy[3]), float(sy[4]), smoothstep(0.0, 1.0, (fr - 0.3) / 0.7))
			var t: float = float(idx) / float(SAMPLE_RATE)
			var f1: float
			var f2: float
			var env: float
			if is_cat:
				f0 *= 1.0 + 0.012 * sin(TAU * 6.0 * t)
				f1 = lerpf(420.0, 950.0, smoothstep(0.0, 0.35, fr)) - 320.0 * smoothstep(0.55, 1.0, fr)
				f2 = lerpf(2400.0, 1450.0, smoothstep(0.0, 0.4, fr)) - 500.0 * smoothstep(0.5, 1.0, fr)
				env = smoothstep(0.0, 0.08, fr) * (1.0 - smoothstep(0.7, 1.0, fr))
			else:
				f1 = 760.0
				f2 = lerpf(1900.0, 1500.0, fr)
				env = smoothstep(0.0, 0.04, fr) * exp(-fr * 2.6) * (1.0 - smoothstep(0.85, 1.0, fr))
			phase += TAU * f0 / float(SAMPLE_RATE)
			var v: float = 0.0
			for k in range(1, 13):
				var fk: float = f0 * float(k)
				if fk > 5200.0:
					break
				var w: float = exp(-pow((fk - f1) / 220.0, 2.0)) + 0.6 * exp(-pow((fk - f2) / 340.0, 2.0)) + 0.04
				v += sin(phase * float(k)) * w / pow(float(k), 0.5)
			if not is_cat:
				v += (_rng.randf() * 2.0 - 1.0) * 0.08
			buf[idx] += v * env
	for i in range(n):
		peak = maxf(peak, absf(buf[i]))
	if peak > 0.0:
		for i in range(n):
			buf[i] = buf[i] / peak * 0.5
	return _pack_wav(buf)

func _make_footstep_wav() -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * 0.07)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var frac: float = float(i) / float(n)
		lp += 0.12 * (_rng.randf_range(-1.0, 1.0) - lp)
		buf[i] = lp * 0.22 * exp(-frac * 5.5)
	return _pack_wav(buf)

## Bong bóng nước vỡ: tiếng "bụp" trầm + nước văng tung tóe (noise) + nhiều giọt nhỏ.
func _make_he_explosion_wav() -> AudioStreamWAV:
	var dur: float = 0.80
	var n: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	var lp2: float = 0.0
	var drop_times: Array[float] = []
	var drop_freqs: Array[float] = []
	for _d in range(14):
		drop_times.append(_rng.randf_range(0.05, 0.65))
		drop_freqs.append(_rng.randf_range(700.0, 2200.0))
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var f: float = 140.0 * pow(45.0 / 140.0, minf(1.0, t / 0.12))
		phase += TAU * f / float(SAMPLE_RATE)
		var s: float = sin(phase) * 0.55 * exp(-t * 16.0)
		var raw: float = _rng.randf_range(-1.0, 1.0)
		lp += 0.45 * (raw - lp)
		lp2 += 0.05 * (lp - lp2)
		s += (lp - lp2) * 0.55 * exp(-t * 5.5)
		for k in range(drop_times.size()):
			var dt: float = t - drop_times[k]
			if dt >= 0.0 and dt < 0.05:
				s += sin(TAU * drop_freqs[k] * (1.0 + dt * 14.0) * dt) * 0.08 * exp(-dt * 90.0)
		buf[i] = clampf(s, -0.95, 0.95)
	return _pack_wav(buf)

## Bong bóng choáng: tiếng "bóp" bong bóng + tiếng lấp lánh cao kéo dài.
func _make_flashbang_wav() -> AudioStreamWAV:
	var dur: float = 1.10
	var n: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var s: float = 0.0
		if t < 0.09:
			var f: float = 380.0 * pow(1400.0 / 380.0, t / 0.09)
			phase += TAU * f / float(SAMPLE_RATE)
			s += sin(phase) * 0.45 * exp(-t * 28.0)
		s += sin(TAU * 2600.0 * t + sin(TAU * 7.0 * t) * 3.0) * 0.07 * exp(-t * 3.2)
		s += sin(TAU * 3900.0 * t) * 0.04 * exp(-t * 4.5)
		buf[i] = clampf(s, -0.95, 0.95)
	return _pack_wav(buf)

func _make_sting_wav(notes: Array) -> AudioStreamWAV:
	var dur: float = 0.7
	var n: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for idx in range(notes.size()):
		var freq: float = float(notes[idx])
		var start_t: float = float(idx) * 0.11
		var start_s: int = int(start_t * SAMPLE_RATE)
		var note_len: int = int(0.28 * SAMPLE_RATE)
		for j in range(note_len):
			var k: int = start_s + j
			if k >= n:
				break
			var lt: float = float(j) / float(SAMPLE_RATE)
			var phase: float = TAU * freq * lt
			var tri: float = absf(fmod(phase / PI, 2.0) - 1.0) * 2.0 - 1.0
			buf[k] = clampf(buf[k] + tri * 0.18 * exp(-lt * 10.0), -0.95, 0.95)
	return _pack_wav(buf)
