extends TestCase
## Tests for procedural sound synthesis.


## Every named sound is synthesized with non-empty 16-bit data.
func test_all_sounds_exist() -> void:
	for sound_name in SfxSynth.SOUND_NAMES:
		var stream := SfxSynth.build(sound_name)
		assert_true(stream != null, "missing %s" % sound_name)
		if stream == null: continue
		assert_true(stream.data.size() > 100, "%s is empty" % sound_name)
		assert_eq(stream.format, AudioStreamWAV.FORMAT_16_BITS)


## The engine hum loops.
func test_engine_loops() -> void:
	var stream := SfxSynth.build(&"engine")
	assert_eq(stream.loop_mode, AudioStreamWAV.LOOP_FORWARD)


## Unknown names fail fast with null.
func test_unknown_sound() -> void:
	assert_true(SfxSynth.build(&"nope") == null, "unknown should be null")
