extends Node

## 音频管理器 — 程序化生成音效，无需外部音频文件

var _master: AudioStreamPlayer2D
var _sounds: Dictionary = {}

const SAMPLE_RATE := 22050  # 低采样率节省内存，音效够用

func _ready() -> void:
	_master = AudioStreamPlayer2D.new()
	add_child(_master)
	_generate_sounds()

func _generate_sounds() -> void:
	_sounds["click"]    = _make_tone(800, 0.04, 0.3)
	_sounds["select"]   = _make_tone(1000, 0.06, 0.25)
	_sounds["deselect"] = _make_tone(600, 0.05, 0.2)
	_sounds["play"]     = _make_sweep(500, 900, 0.12, 0.3)
	_sounds["discard"]  = _make_tone(350, 0.1, 0.25)
	_sounds["score"]    = _make_chord([523, 659, 784], 0.15, 0.3)
	_sounds["shop"]     = _make_chord([784, 988, 1175], 0.25, 0.3)
	_sounds["fail"]     = _make_tone(200, 0.4, 0.35)
	_sounds["win"]      = _make_chord([1047, 1319, 1568], 0.5, 0.4)

## 纯音
static func _make_tone(freq: float, duration: float, volume: float) -> AudioStreamWAV:
	var n = int(SAMPLE_RATE * duration)
	var data = PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t = float(i) / SAMPLE_RATE
		# 正弦波 + 淡出包络
		var env = 1.0 - float(i) / n
		var s = sin(2.0 * PI * freq * t) * volume * env
		data.encode_s16(i * 2, int(clamp(s * 28000, -32768, 32767)))
	return _build_wav(data)

## 扫频（从 freq1 到 freq2）
static func _make_sweep(freq1: float, freq2: float, duration: float, volume: float) -> AudioStreamWAV:
	var n = int(SAMPLE_RATE * duration)
	var data = PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t = float(i) / SAMPLE_RATE
		var progress = float(i) / n
		var freq = lerpf(freq1, freq2, progress)
		var env = 1.0 - progress * 0.7
		var s = sin(2.0 * PI * freq * t) * volume * env
		data.encode_s16(i * 2, int(clamp(s * 28000, -32768, 32767)))
	return _build_wav(data)

## 和弦（多个频率叠加）
static func _make_chord(freqs: Array, duration: float, volume: float) -> AudioStreamWAV:
	var n = int(SAMPLE_RATE * duration)
	var data = PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t = float(i) / SAMPLE_RATE
		var env = 1.0 - float(i) / n
		var s: float = 0.0
		for f in freqs:
			s += sin(2.0 * PI * f * t)
		s /= freqs.size()
		s *= volume * env
		data.encode_s16(i * 2, int(clamp(s * 28000, -32768, 32767)))
	return _build_wav(data)

static func _build_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav

## 播放音效
func play_sfx(sfx_name: String) -> void:
	if _master == null:
		return
	var stream = _sounds.get(sfx_name)
	if stream == null:
		push_warning("未找到音效: ", sfx_name)
		return
	_master.stream = stream
	_master.play()
