extends Node
## Sound bank autoload: one-shot effects pool, engine hum and altitude-match alarm.

const POOL_SIZE := 12
const ALARM_SLOW := 0.35
const ALARM_FAST := 0.06

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _engine: AudioStreamPlayer
var _alarm_strength := 0.0
var _alarm_timer := 0.0


## Synthesizes all sounds and creates the players.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sound_name in SfxSynth.SOUND_NAMES:
		_streams[sound_name] = SfxSynth.build(sound_name)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_engine = AudioStreamPlayer.new()
	_engine.stream = _streams[&"engine"]
	_engine.volume_db = -14.0
	add_child(_engine)


## Plays a one-shot sound by name.
func play(sound_name: StringName, pitch := 1.0, volume_db := 0.0) -> void:
	if not _streams.has(sound_name):
		push_error("Sfx.play: unknown sound '%s'" % sound_name)
		return
	var p := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = _streams[sound_name]
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.play()


## Returns the synthesized stream for a name (used by positional/looping players).
func stream(sound_name: StringName) -> AudioStream:
	return _streams.get(sound_name)


## Starts/stops the engine hum; pitch rises slightly with altitude (0..1).
func set_engine(active: bool, altitude_norm: float) -> void:
	if not active:
		if _engine.playing: _engine.stop()
		return
	if not _engine.playing: _engine.play()
	_engine.pitch_scale = 0.85 + altitude_norm * 0.35


## Sets the altitude-match alarm strength (0 = silent, 1 = fastest, highest).
func set_alarm(strength: float) -> void:
	_alarm_strength = clampf(strength, 0.0, 1.0)


## Sets the master bus volume from a linear value in [0, 1].
func set_master_volume(linear: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(linear, 0.0001)))


## Drives the alarm blip cadence.
func _process(delta: float) -> void:
	if _alarm_strength <= 0.0:
		_alarm_timer = 0.0
		return
	_alarm_timer -= delta
	if _alarm_timer > 0.0: return
	_alarm_timer = lerpf(ALARM_SLOW, ALARM_FAST, _alarm_strength)
	play(&"alarm_blip", 1.0 + _alarm_strength * 0.6, -6.0)
