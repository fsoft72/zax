class_name Boss
extends Node3D
## The WARDEN: armored walker guarding the final yard. Its shoulder missile pod is
## the weak point (6 hits, carried over between cycles). Cycle:
## ALIGN -> TELEGRAPH -> LAUNCH -> RELOAD. Retreats when the time limit expires.

enum State { WAIT, ALIGN, TELEGRAPH, RELOAD, DYING, RETREAT }

const POD_HP := 6
## Dark armour, so the bright pod stands out as the target.
const ARMOR_TINT := Vector3(0.42, 0.38, 0.42)
const ENGAGE_AHEAD := 30.0
## Max speed (units/s) at which the boss closes to KEEP_AHEAD (no teleport).
const APPROACH_SPEED := 12.0
const KEEP_AHEAD := 15.0
const ARENA_SPEED := 1.5
const ALIGN_TIME := 1.8
const TELEGRAPH_TIME := 1.5
const RELOAD_TIME := 2.0
const SLIDE_SPEED := 4.0
const HIP_HEIGHT := 3.0
const POD_OFFSET := Vector3(2.5, 2.7, 0.3)
const BASE_POINTS := 1000
const LOOP_POINTS := 500

var world: GameWorld
var state := State.WAIT
var pod_hits := 0
var _timer := 0.0
var _elapsed := 0.0
var _body: Node3D
var _pod: MeshInstance3D
var _legs: Array[Node3D] = []
var _walk := 0.0
var _pod_glow: StandardMaterial3D


## No spawn parameters.
func configure(_spec: Dictionary) -> void:
	pass


## Builds body, legs, pod and hitboxes.
func _ready() -> void:
	_body = Node3D.new()
	_body.position.y = HIP_HEIGHT
	add_child(_body)
	var hull := MeshInstance3D.new()
	hull.mesh = MeshCatalog.get_mesh("boss_body")
	hull.set_instance_shader_parameter("tint", ARMOR_TINT)
	_body.add_child(hull)
	for side in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.position = Vector3(1.3 * side, HIP_HEIGHT, 0.0)
		var mi := MeshInstance3D.new()
		mi.mesh = MeshCatalog.get_mesh("boss_leg")
		mi.set_instance_shader_parameter("tint", ARMOR_TINT)
		leg.add_child(mi)
		add_child(leg)
		_legs.append(leg)
	_pod = MeshInstance3D.new()
	_pod.mesh = MeshCatalog.get_mesh("boss_pod")
	_pod.position = POD_OFFSET
	_body.add_child(_pod)
	_pod_glow = StandardMaterial3D.new()
	_pod_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pod_glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_pod_glow.albedo_color = Color(1.0, 0.3, 0.1)
	Hitbox.box(self, Vector3(3.6, 3.6, 2.6), Vector3(0.0, HIP_HEIGHT + 1.6, 0.0), Layers.SOLID, 0)
	Hitbox.box(self, Vector3(1.0, 3.0, 1.2), Vector3(-1.3, 1.5, 0.0), Layers.SOLID, 0)
	Hitbox.box(self, Vector3(1.0, 3.0, 1.2), Vector3(1.3, 1.5, 0.0), Layers.SOLID, 0)
	var pod_box := Hitbox.box(_body, Vector3(1.7, 1.4, 2.0), POD_OFFSET, Layers.ENEMY, 0)
	pod_box.set_meta(Hitbox.ENTITY_META, self)


## Runs the fight state machine.
func _physics_process(delta: float) -> void:
	if world == null or not should_act(world.state): return
	var ahead := world.ship.global_position.z - global_position.z
	match state:
		State.WAIT:
			if ahead <= ENGAGE_AHEAD:
				world.set_scroll_target(ARENA_SPEED)
				world.show_banner("WARDEN", "DESTROY THE MISSILE POD")
				_enter(State.ALIGN, ALIGN_TIME)
			return
		State.RETREAT:
			position.z -= 14.0 * delta
			_animate_walk(delta, 2.0)
			return
		State.DYING:
			return
	position.z = approach_z(position.z, world.ship.global_position.z - KEEP_AHEAD, delta)
	_elapsed += delta
	_pod.set_instance_shader_parameter("glow_boost", 1.6 + 0.9 * sin(_elapsed * 5.0))
	if _elapsed >= Difficulty.boss_time_limit(GameState.loop_index):
		_retreat()
		return
	_timer -= delta
	match state:
		State.ALIGN:
			var target_x := clampf(world.ship.global_position.x - POD_OFFSET.x, -ShipMotion.HALF_WIDTH - POD_OFFSET.x, ShipMotion.HALF_WIDTH - POD_OFFSET.x)
			var before := position.x
			position.x = move_toward(position.x, target_x, SLIDE_SPEED * delta)
			_animate_walk(delta, absf(position.x - before) / maxf(delta, 0.001))
			if _timer <= 0.0: _enter(State.TELEGRAPH, TELEGRAPH_TIME)
		State.TELEGRAPH:
			_pod.material_overlay = _pod_glow if int(_timer * 10.0) % 2 == 0 else null
			if _timer <= 0.0:
				_pod.material_overlay = null
				_launch()
				_enter(State.RELOAD, RELOAD_TIME)
		State.RELOAD:
			if _timer <= 0.0: _enter(State.ALIGN, ALIGN_TIME)


## Moves `current_z` toward `target_z` at most APPROACH_SPEED * delta.
static func approach_z(current_z: float, target_z: float, delta: float) -> float:
	return move_toward(current_z, target_z, APPROACH_SPEED * delta)


## True while the game is running (the boss idles after game over).
static func should_act(world_state: int) -> bool:
	return world_state != GameWorld.State.OVER


## Weak point hit (called through the pod hitbox).
func take_hit(_damage: int) -> void:
	if state == State.DYING or state == State.RETREAT or state == State.WAIT: return
	pod_hits += 1
	world.effects.spark(_pod.global_position)
	Sfx.play(&"hit", 0.8, -3.0)
	if pod_hits >= POD_HP: _die()


## Remaining weak point hits.
func pod_hp_left() -> int:
	return POD_HP - pod_hits


## Changes state and arms the timer.
func _enter(new_state: State, time: float) -> void:
	state = new_state
	_timer = time


## Fires the homing missile from the pod.
func _launch() -> void:
	var m := BossMissile.new()
	m.world = world
	m.destroyed.connect(world.on_entity_destroyed)
	world.entities.add_child(m)
	m.global_position = _pod.global_position + Vector3(0.0, 0.0, 1.4)
	Sfx.play(&"missile_launch", 0.8, 0.0)
	world.effects.launch_blast(m.global_position)


## Explodes in stages and awards the kill bonus.
func _die() -> void:
	state = State.DYING
	for c in world.entities.get_children():
		if c is BossMissile and not c.is_dead(): c.die(false)
	var bonus := BASE_POINTS + LOOP_POINTS * GameState.loop_index
	Sfx.play(&"boss_down")
	for i in 6:
		var t := get_tree().create_timer(0.18 * i)
		t.timeout.connect(func():
			world.effects.explode(global_position + Vector3(randf_range(-2.0, 2.0), randf_range(1.0, 6.0), randf_range(-1.0, 1.0)), 2.5, Palette.FIRE)
			world.camera.add_shake(0.3))
	get_tree().create_timer(1.2).timeout.connect(func():
		world.on_boss_defeated(bonus)
		queue_free())


## Leaves the arena without granting the bonus.
func _retreat() -> void:
	state = State.RETREAT
	world.on_boss_escaped()


## Simple leg swing.
func _animate_walk(delta: float, speed: float) -> void:
	_walk += delta * clampf(speed, 0.0, 4.0) * 2.0
	_legs[0].rotation.x = sin(_walk) * 0.35
	_legs[1].rotation.x = -sin(_walk) * 0.35
	_body.position.y = HIP_HEIGHT + absf(sin(_walk)) * 0.12
