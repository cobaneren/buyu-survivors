class_name SoundFX
extends Node

## Harici dosya gerektirmeden AudioStreamWAV ile hafif sentezlenmiş retro/arcade ses efektleri.
## Tüm sesler _ready() içinde tek sefer üretilir (oyun içi sıfır allocation).

const SAMPLE_RATE: int = 22050

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _next_player: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in range(8):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		_players.append(p)

	_streams["hit"] = _make_tone(320.0, 180.0, 0.055, 0.35, false)
	_streams["kill"] = _make_tone(240.0, 75.0, 0.11, 0.45, true)
	_streams["xp"] = _make_tone(620.0, 920.0, 0.065, 0.25, false)
	_streams["level_up"] = _make_chord([440.0, 554.37, 659.25], 0.30, 0.38)
	_streams["hurt"] = _make_tone(150.0, 62.0, 0.16, 0.55, true)
	_streams["explosion"] = _make_tone(160.0, 42.0, 0.22, 0.50, true)
	_streams["zap"] = _make_tone(980.0, 410.0, 0.075, 0.30, true)


func play(sfx_name: String, pitch_jitter: float = 0.08) -> void:
	if not _streams.has(sfx_name) or _players.is_empty():
		return
	var p: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _streams[sfx_name] as AudioStreamWAV
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.play()


func _make_tone(freq_start: float, freq_end: float, duration: float, volume: float, noisy: bool) -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var freq: float = lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env: float = (1.0 - t) * (1.0 - t)
		var sample: float = sin(phase)
		if noisy:
			sample = sample * 0.55 + randf_range(-1.0, 1.0) * 0.45
		var val: int = clampi(int(sample * env * volume * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _make_chord(freqs: Array[float], duration: float, volume: float) -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i: int in range(count):
		var t: float = float(i) / float(maxi(1, count))
		var env: float = sin(minf(1.0, t * 5.0) * PI * 0.5) * (1.0 - t)
		var sum: float = 0.0
		for f: float in freqs:
			sum += sin(TAU * f * float(i) / float(SAMPLE_RATE))
		var sample: float = sum / float(maxi(1, freqs.size()))
		var val: int = clampi(int(sample * env * volume * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav
