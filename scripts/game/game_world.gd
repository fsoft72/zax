class_name GameWorld
extends Node3D
## Root of a game session: owns the world, the ship, the camera and the game rules
## (scrolling, phases, fuel, deaths, score, loop progression).

signal game_over(final_score: int)
signal banner(title: String, subtitle: String)

enum State { PLAYING, DYING, LOOP_END, OVER }

const DEATH_PAUSE := 1.8
const RESPAWN_INVULN := 2.2
const RESPAWN_ALT := 3.5
const FUEL_BEEP_INTERVAL := 1.2
const ALARM_RANGE := 50.0
const SCROLL_EASE := 2.5
const LOOP_END_PAUSE := 2.5

## Spawn type -> entity script.
static var ENTITY_TYPES := {
	"wall": Wall,
	"barrier": LaserBarrier,
	"tank": FuelTank,
	"turret": Turret,
	"silo": Silo,
	"radar": Radar,
	"tracer": TracerLauncher,
	"fighter": Fighter,
	"asteroid": Asteroid,
	"boss": Boss,
	"capsule": Capsule,
	"raider": Raider,
}

var state := State.PLAYING
var distance := 0.0
var scroll_speed := 0.0
var scroll_target := 0.0
var fuel := Fuel.new()
var phase_name := ""
var phase_kind := "fortress"
var alarm_strength := 0.0
var boss: Boss

var camera: CameraRig
var floor_strip: FloorStrip
var starfield: Starfield
var ship: PlayerShip
var entities: Node3D
var shots: Node3D
var effects: Effects
var runner := LevelRunner.new()
var crash_gate := CrashGate.new()
var debug: DebugCapture
var hud: Hud

var _phases: Array = []
var _state_timer := 0.0
var _fuel_beep := 0.0


## Builds the session and starts loop 0 (or the loop/distance given by debug args).
func _ready() -> void:
	EnvironmentSetup.create(self)
	camera = CameraRig.new()
	add_child(camera)
	starfield = Starfield.new()
	add_child(starfield)
	floor_strip = FloorStrip.new()
	add_child(floor_strip)
	entities = Node3D.new()
	entities.name = "Entities"
	add_child(entities)
	shots = Node3D.new()
	shots.name = "Shots"
	add_child(shots)
	effects = Effects.new()
	add_child(effects)
	ship = PlayerShip.new()
	ship.shots_parent = shots
	ship.crashed.connect(_on_ship_crashed)
	ship.picked.connect(_on_capsule_picked)
	add_child(ship)
	debug = DebugCapture.new()
	debug.screenshots_enabled = get_parent() == get_tree().root
	add_child(debug)
	add_child(Vignette.new())
	hud = Hud.new()
	add_child(hud)
	hud.bind(self)
	runner.spawn_func = _spawn
	runner.spawn_provider = func(i: int) -> Array: return LevelData.phases(GameState.loop_index, GameState.progress.radar_count())[i]["spawns"]
	runner.phase_started.connect(_on_phase_started)
	_start_loop(float(DebugCapture.arg_value("distance", "0")))
	fuel.amount = float(DebugCapture.arg_value("fuel", str(Fuel.FUEL_MAX)))
	ship.weapon_level = clampi(int(DebugCapture.arg_value("gun", "0")), WeaponLevel.BASE, WeaponLevel.FAN)


## Cheats while flying: Q grants an extra life, I gives 5 s of invulnerability.
func _unhandled_input(event: InputEvent) -> void:
	if state != State.PLAYING: return
	if event.is_action_pressed("cheat_life"):
		GameState.keeper.grant_life()
		Sfx.play(&"extra_life")
		show_banner("EXTRA LIFE", "")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cheat_invuln"):
		ship.grant_invulnerability(PlayerShip.INVULN_CHEAT_TIME)
		Sfx.play(&"ui_select")
		show_banner("INVULNERABLE", "%d SECONDS" % int(PlayerShip.INVULN_CHEAT_TIME))
		get_viewport().set_input_as_handled()


## Main update: scroll, streaming, fuel, alarm, readability aids.
func _physics_process(delta: float) -> void:
	if state == State.OVER: return
	scroll_speed = move_toward(scroll_speed, scroll_target, SCROLL_EASE * Difficulty.scroll_speed(0) * delta)
	distance += scroll_speed * delta
	ship.scroll_speed = scroll_speed
	ship.position.z = -distance
	if debug.autopilot: _autopilot()
	camera.follow(distance, delta)
	floor_strip.update(distance)
	starfield.update(distance)
	runner.update(distance)
	ship.floor_present = floor_strip.has_floor_at(distance)
	ship.surface_height = _surface_below()
	effects.floor_present = ship.floor_present
	_cleanup_behind()
	match state:
		State.PLAYING: _update_playing(delta)
		State.DYING: _update_dying(delta)
		State.LOOP_END: _update_loop_end(delta)


## Fuel, alarm and loop completion while flying.
func _update_playing(delta: float) -> void:
	fuel.drain(delta)
	_update_fuel_warning(delta)
	_update_alarm()
	Sfx.set_engine(true, AltitudeMath.normalized(ship.motion.position.y))
	if fuel.is_empty():
		_on_ship_crashed()
		return
	if distance >= runner.total_length: _finish_loop()


## Waits after a crash, then respawns or ends the game.
func _update_dying(delta: float) -> void:
	_state_timer -= delta
	if _state_timer > 0.0: return
	if GameState.keeper.lose_life():
		state = State.OVER
		Sfx.set_engine(false, 0.0)
		Sfx.set_alarm(0.0)
		game_over.emit(GameState.keeper.score)
		return
	_respawn()


## Short pause between loops, then restarts from the first fortress.
func _update_loop_end(delta: float) -> void:
	_state_timer -= delta
	if _state_timer > 0.0: return
	GameState.loop_index += 1
	GameState.progress.reset()
	_start_loop(0.0)
	show_banner("LOOP %d" % (GameState.loop_index + 1), "SPEED UP")


## Sets up the phases for the current loop starting at `start_distance`.
func _start_loop(start_distance: float) -> void:
	_clear_entities()
	_phases = LevelData.phases(GameState.loop_index, GameState.progress.radar_count())
	runner.setup(_phases)
	floor_strip.phase_name_at = func(d: float) -> String: return runner.phase_meta[runner.phase_at(d)]["name"]
	floor_strip.set_ranges(runner.floor_ranges())
	distance = start_distance
	if start_distance > 0.0: runner.rewind(start_distance)
	scroll_target = Difficulty.scroll_speed(GameState.loop_index)
	scroll_speed = scroll_target
	fuel.fill()
	state = State.PLAYING
	crash_gate.rearm()
	ship.respawn(ship.motion.position.x, maxf(ship.motion.position.y, RESPAWN_ALT * 0.8), 0.0)


## Instantiates one spawn spec at its absolute track distance.
func _spawn(spec: Dictionary, abs_at: float) -> void:
	var type: String = spec["type"]
	if not ENTITY_TYPES.has(type):
		push_error("GameWorld: unknown spawn type '%s' at %s" % [type, abs_at])
		return
	if not LoopProgress.should_spawn(type, GameState.progress): return
	var e: Node3D = ENTITY_TYPES[type].new()
	e.set_meta(&"spawn_key", str(abs_at))
	e.position = Vector3(float(spec.get("x", 0.0)), 0.0, -abs_at)
	if "world" in e: e.world = self
	e.configure(spec)
	if e is Destructible: e.destroyed.connect(on_entity_destroyed)
	if e is Boss: boss = e
	entities.add_child(e)


## Scores destroyed entities and plays the extra life jingle.
func on_entity_destroyed(_entity: Destructible, points: int) -> void:
	if points <= 0: return
	if GameState.keeper.add(points): Sfx.play(&"extra_life")


## Adds fuel (fuel tanks, boss bonus).
func add_fuel(amount: float) -> void:
	fuel.refill(amount)


## Changes the scroll speed smoothly (boss arena slowdown).
func set_scroll_target(speed: float) -> void:
	scroll_target = speed


## Shows a centered banner on the HUD.
func show_banner(title: String, subtitle := "") -> void:
	banner.emit(title, subtitle)


## Boss destroyed: bonus, fuel refill, normal speed.
func on_boss_defeated(bonus: int) -> void:
	GameState.progress.boss_defeated = true
	on_entity_destroyed(null, bonus)
	fuel.fill()
	set_scroll_target(Difficulty.scroll_speed(GameState.loop_index))
	show_banner("WARDEN DESTROYED", "BONUS %d" % bonus)
	boss = null


## Boss left the arena: no bonus, normal speed.
func on_boss_escaped() -> void:
	set_scroll_target(Difficulty.scroll_speed(GameState.loop_index))
	show_banner("WARDEN ESCAPED", "")
	boss = null


## Applies a collected capsule.
func _on_capsule_picked(capsule: Capsule) -> void:
	effects.pickup(capsule.global_position, CapsuleKind.color(capsule.kind))
	Sfx.play(&"ui_select", 1.3)
	match capsule.kind:
		"life":
			GameState.keeper.grant_life()
			Sfx.play(&"extra_life")
			show_banner("EXTRA LIFE", "")
		"fuel":
			fuel.refill(CapsuleKind.FUEL_AMOUNT)
			show_banner("FUEL", "+%d" % int(CapsuleKind.FUEL_AMOUNT))
		"invuln":
			ship.grant_invulnerability(CapsuleKind.INVULN_TIME)
			show_banner("INVULNERABLE", "%d SECONDS" % int(CapsuleKind.INVULN_TIME))
		"power":
			if WeaponLevel.is_max(ship.weapon_level):
				on_entity_destroyed(null, CapsuleKind.MAX_POWER_POINTS)
				show_banner("MAX POWER", "+%d" % CapsuleKind.MAX_POWER_POINTS)
			else:
				ship.weapon_level = WeaponLevel.upgrade(ship.weapon_level)
				show_banner("POWER UP", WeaponLevel.display_name(ship.weapon_level))


## Index of the current phase and its name for the HUD.
func _on_phase_started(_index: int, p_name: String, kind: String) -> void:
	phase_name = p_name
	phase_kind = kind
	if kind != "boss": show_banner(p_name, "")


## Ends the current loop.
func _finish_loop() -> void:
	state = State.LOOP_END
	_state_timer = LOOP_END_PAUSE
	show_banner("LOOP COMPLETE", "")


## Handles a crash (collision or empty fuel).
func _on_ship_crashed() -> void:
	if state != State.PLAYING or not crash_gate.try_crash(): return
	state = State.DYING
	_state_timer = DEATH_PAUSE
	effects.explode(ship.global_position, 3.0, Palette.FIRE)
	camera.add_shake(0.8)
	ship.explode()
	Sfx.play(&"death")
	Sfx.set_engine(false, 0.0)
	Sfx.set_alarm(0.0)
	alarm_strength = 0.0


## Rewinds to the checkpoint and respawns the ship.
func _respawn() -> void:
	var checkpoint := runner.checkpoint_for(distance)
	if boss != null or runner.phase_meta[runner.phase_at(distance)]["kind"] == "boss":
		checkpoint = runner.offsets[runner.phase_at(distance)]
	_clear_entities()
	distance = checkpoint
	runner.rewind(checkpoint)
	scroll_target = Difficulty.scroll_speed(GameState.loop_index)
	scroll_speed = scroll_target
	fuel.fill()
	ship.respawn(0.0, RESPAWN_ALT, RESPAWN_INVULN)
	ship.weapon_level = WeaponLevel.BASE
	state = State.PLAYING
	crash_gate.rearm()


## Frees all entities and bolts.
func _clear_entities() -> void:
	boss = null
	for c in entities.get_children():
		c.queue_free()
	for c in shots.get_children():
		c.queue_free()


## Frees entities left far behind the ship.
func _cleanup_behind() -> void:
	var limit := -distance + 25.0
	for c in entities.get_children():
		if c is Boss: continue
		if (c as Node3D).global_position.z > limit: c.queue_free()


## Low fuel beeps.
func _update_fuel_warning(delta: float) -> void:
	if not fuel.is_low():
		_fuel_beep = 0.0
		return
	_fuel_beep -= delta
	if _fuel_beep > 0.0: return
	_fuel_beep = FUEL_BEEP_INTERVAL
	Sfx.play(&"fuel_low", 1.0, -4.0)


## Altitude-match alarm: strongest alignment among airborne threats ahead.
func _update_alarm() -> void:
	var best := 0.0
	var ship_alt := ship.motion.position.y
	for c in entities.get_children():
		if not (c is Fighter or c is Raider or c is BossMissile): continue
		if (c as Destructible).is_dead(): continue
		var ahead: float = ship.global_position.z - (c as Node3D).global_position.z
		if ahead < 0.0 or ahead > ALARM_RANGE: continue
		best = maxf(best, AltitudeMath.alignment_strength(ship_alt, (c as Node3D).global_position.y, AltitudeMath.ALIGN_TOLERANCE))
	alarm_strength = best
	Sfx.set_alarm(best)


## Height of the solid surface right under the ship (floor = 0).
func _surface_below() -> float:
	var from := ship.global_position - Vector3(0.0, 0.3, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, Vector3(from.x, -0.5, from.z), Layers.SOLID | Layers.ENEMY)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty(): return 0.0
	return maxf(hit["position"].y, 0.0)


## Weaving flight for automated captures.
func _autopilot() -> void:
	var t := Time.get_ticks_msec() * 0.001
	var gap := runner.next_wall_gap(distance, 25.0)
	var alt := 1.0 + absf(sin(t * 0.5)) * 2.0
	var x := sin(t * 0.7) * 4.0
	if gap.size != Vector2.ZERO:
		alt = clampf(gap.get_center().y, AltitudeMath.ALT_MIN, AltitudeMath.ALT_MAX)
		x = clampf(gap.get_center().x, -ShipMotion.HALF_WIDTH, ShipMotion.HALF_WIDTH)
	ship.motion.position = ship.motion.position.lerp(Vector2(x, alt), 0.08)
	ship.invulnerable = true
	Input.action_press("fire")
