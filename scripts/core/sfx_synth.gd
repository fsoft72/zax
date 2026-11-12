class_name SfxSynth
extends RefCounted
## Procedural synthesis of every game sound as 16-bit mono AudioStreamWAV.

const MIX_RATE := 22050
const SOUND_NAMES: Array[StringName] = [&"laser", &"hit", &"explode_small", &"explode_big", &"fuel_low",
	&"extra_life", &"missile_launch", &"boss_down", &"alarm_blip", &"ui_move", &"ui_select", &"death", &"engine", &"barrier_hum"]


## Builds the named sound; returns null (with an error) for unknown names.
static func build(sound_name: StringName) -> AudioStreamWAV:
	match sound_name:
		&"laser": return _to_wav(_sweep(0.12, 1800.0, 380.0, 0.5, 1))
		&"hit": return _to_wav(_mix(_noise(0.06, 0.5, 0.0), _sweep(0.06, 900.0, 700.0, 0.4, 1)))
		&"explode_small": return _to_wav(_noise(0.45, 0.8, 0.85))
		&"explode_big": return _to_wav(_mix(_noise(1.3, 0.9, 0.93), _sweep(1.3, 70.0, 30.0, 0.6, 0)))
		&"fuel_low": return _to_wav(_concat([_tone(0.09, 880.0, 0.4, 1), _silence(0.06), _tone(0.09, 880.0, 0.4, 1)]))
		&"extra_life": return _to_wav(_concat([_tone(0.08, 523.0, 0.4, 1), _tone(0.08, 659.0, 0.4, 1), _tone(0.08, 784.0, 0.4, 1), _tone(0.2, 1046.0, 0.4, 1)]))
		&"missile_launch": return _to_wav(_mix(_noise(0.7, 0.5, 0.6), _sweep(0.7, 180.0, 620.0, 0.4, 2)))
		&"boss_down": return _to_wav(_concat([_sweep(0.6, 900.0, 120.0, 0.5, 2), _mix(_noise(1.6, 0.9, 0.95), _sweep(1.6, 60.0, 25.0, 0.6, 0))]))
		&"alarm_blip": return _to_wav(_tone(0.045, 1400.0, 0.35, 1))
		&"ui_move": return _to_wav(_tone(0.04, 620.0, 0.3, 1))
		&"ui_select": return _to_wav(_sweep(0.12, 800.0, 1300.0, 0.35, 1))
		&"death": return _to_wav(_mix(_sweep(0.9, 800.0, 70.0, 0.5, 2), _noise(0.9, 0.6, 0.9)))
		&"engine": return _to_wav(_engine_loop(), true)
		&"barrier_hum": return _to_wav(_barrier_loop(), true)
	push_error("SfxSynth: unknown sound '%s'" % sound_name)
	return null


## Oscillator sample for waveform 0 = sine, 1 = square, 2 = saw at phase in cycles.
static func _osc(phase: float, wave: int) -> float:
	var p := fposmod(phase, 1.0)
	match wave:
		1: return 1.0 if p < 0.5 else -1.0
		2: return p * 2.0 - 1.0
	return sin(p * TAU)


## Frequency sweep with exponential decay envelope.
static func _sweep(duration: float, f0: float, f1: float, volume: float, wave: int) -> PackedFloat32Array:
	var n := int(duration * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / float(n)
		phase += lerpf(f0, f1, k) / MIX_RATE
		out[i] = _osc(phase, wave) * volume * pow(1.0 - k, 1.5)
	return out


## Constant tone with short attack/release.
static func _tone(duration: float, freq: float, volume: float, wave: int) -> PackedFloat32Array:
	var n := int(duration * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var env := minf(1.0, minf(float(i) / 200.0, float(n - i) / 400.0))
		out[i] = _osc(freq * float(i) / MIX_RATE, wave) * volume * env
	return out


## Low-passed noise with decay; `smooth` in [0, 1) controls the low-pass amount.
static func _noise(duration: float, volume: float, smooth: float) -> PackedFloat32Array:
	var n := int(duration * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var last := 0.0
	for i in n:
		var k := float(i) / float(n)
		last = lerpf(rng.randf_range(-1.0, 1.0), last, smooth)
		out[i] = last * volume * pow(1.0 - k, 2.0) * (1.0 / (1.0 - smooth * 0.7))
	return out


## Silence of the given duration.
static func _silence(duration: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(duration * MIX_RATE))
	return out


## Sums two buffers (length of the longest).
static func _mix(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate() if a.size() >= b.size() else b.duplicate()
	var other := b if a.size() >= b.size() else a
	for i in other.size():
		out[i] += other[i]
	return out


## Concatenates buffers.
static func _concat(parts: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p in parts:
		out.append_array(p)
	return out


## One-second seamless engine hum (integer cycles per buffer).
static func _engine_loop() -> PackedFloat32Array:
	var n := MIX_RATE
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / MIX_RATE
		out[i] = (_osc(55.0 * t, 2) * 0.18 + _osc(110.0 * t, 0) * 0.14 + _osc(167.0 * t, 0) * 0.05) * (0.85 + 0.15 * sin(TAU * 6.0 * t))
	return out


## One-second seamless electric hum for laser barriers.
static func _barrier_loop() -> PackedFloat32Array:
	var n := MIX_RATE
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / MIX_RATE
		out[i] = (_osc(120.0 * t, 1) * 0.06 + _osc(240.0 * t, 0) * 0.08) * (0.7 + 0.3 * sin(TAU * 30.0 * t))
	return out


## Converts float samples to a 16-bit mono stream.
static func _to_wav(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav
