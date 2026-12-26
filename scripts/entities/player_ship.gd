class_name PlayerShip
extends Node3D
## The player's fighter: movement, twin laser, altitude readability aids
## (blob shadow decal, altitude line, low-altitude tint) and crash detection.

signal crashed
signal fired
signal picked(capsule: Capsule)

const HITBOX_SIZE := Vector3(2.2, 0.45, 2.2)
const LINE_DASH := 0.35
## Ground ring colors at low, medium and high altitude.
const MARKER_LOW := Color(1.0, 0.3, 0.08)
const MARKER_MID := Color(1.0, 0.8, 0.15)
const MARKER_HIGH := Color(0.25, 0.85, 1.0)
## Duration (s) of the invulnerability cheat.
const INVULN_CHEAT_TIME := 5.0

var motion := ShipMotion.new()
var can_control := true
var invulnerable := false
var floor_present := true
## Height of the surface under the ship (0 for the floor, wall top when over a wall).
var surface_height := 0.0
var shots_parent: Node3D
var scroll_speed := 0.0
## Current WeaponLevel (reset to BASE on death).
var weapon_level := WeaponLevel.BASE

var _visual: Node3D
var _mesh: MeshInstance3D
var _tint: StandardMaterial3D
var _decal: Decal
var _line: MeshInstance3D
var _line_mesh: ImmediateMesh
var _marker: MeshInstance3D
var _fire_cooldown := 0.0
var _blink := 0.0
var _hitbox: Area3D
var _plumes: Array[MeshInstance3D] = []


## Builds the ship node tree.
func _ready() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	_mesh = MeshInstance3D.new()
	_mesh.mesh = MeshCatalog.get_mesh("ship")
	_mesh.layers = Layers.RENDER_SHIP
	_tint = StandardMaterial3D.new()
	_tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_tint.albedo_color = Color(1.0, 0.25, 0.05, 0.0)
	_mesh.material_overlay = _tint
	_visual.add_child(_mesh)
	var engine_light := OmniLight3D.new()
	engine_light.light_color = Palette.PLAYER_ENERGY
	engine_light.light_energy = 0.9
	engine_light.omni_range = 3.6
	engine_light.position = Vector3(0.0, 0.0, 2.2)
	engine_light.shadow_enabled = false
	_visual.add_child(engine_light)
	for spec in [[-0.52, 0.0, 1.26, 0.165, 1.7], [0.52, 0.0, 1.26, 0.165, 1.7], [0.0, 0.05, 1.5, 0.08, 0.8]]:
		var plume := Fx.exhaust(Vector3(spec[0], spec[1], spec[2]), spec[3], spec[4], Palette.PLAYER_ENERGY)
		_visual.add_child(plume)
		_plumes.append(plume)
	_hitbox = Hitbox.box(self, HITBOX_SIZE, Vector3.ZERO, Layers.SHIP, Layers.SOLID | Layers.ENEMY | Layers.ENEMY_SHOT | Layers.PICKUP)
	_hitbox.area_entered.connect(_on_area_entered)
	_build_decal()
	_build_line()
	_build_marker()


## Reads input, moves, fires and refreshes altitude aids.
func _physics_process(delta: float) -> void:
	var input := _read_input() if can_control else Vector2.ZERO
	motion.step(input, delta)
	position.x = motion.position.x
	position.y = motion.position.y
	_visual.rotation.z = -motion.velocity.x * 0.045
	_visual.rotation.x = motion.velocity.y * 0.035
	for plume in _plumes:
		plume.set_instance_shader_parameter("power", clampf(1.0 + motion.velocity.y * 0.06 + absf(motion.velocity.x) * 0.02, 0.6, 1.5))
	_fire_cooldown -= delta
	if can_control and Input.is_action_pressed("fire") and _fire_cooldown <= 0.0:
		_fire()
	_update_aids(delta)


## Returns (lateral, climb) input in [-1, 1]; flight-stick style unless inverted.
func _read_input() -> Vector2:
	var x := Input.get_axis("move_left", "move_right")
	var climb := Input.get_axis("stick_up", "stick_down")
	if GameState.options["invert_altitude"]: climb = -climb
	return Vector2(x, climb)


## Spawns the current weapon pattern at the ship's exact altitude.
func _fire() -> void:
	if shots_parent == null: return
	_fire_cooldown = WeaponLevel.fire_interval(weapon_level)
	for bolt in WeaponLevel.pattern(weapon_level):
		var shot := PlayerShot.new()
		shot.setup(scroll_speed, bolt["yaw"])
		shots_parent.add_child(shot)
		shot.global_position = global_position + Vector3(bolt["x"], 0.0, -1.2)
		Fx.flash(self, Vector3(bolt["x"], 0.0, -0.75), Palette.PLAYER_ENERGY, 0.42, 0.04)
	Sfx.play(&"laser", randf_range(0.95, 1.05), -8.0)
	fired.emit()


## Places the ship at a respawn point and grants temporary invulnerability.
func respawn(x: float, altitude: float, invuln_time: float) -> void:
	motion.position = Vector2(x, altitude)
	motion.velocity = Vector2.ZERO
	_blink = invuln_time
	invulnerable = invuln_time > 0.0
	visible = true
	can_control = true


## Makes the ship invulnerable (blinking) for at least `seconds`.
func grant_invulnerability(seconds: float) -> void:
	_blink = maxf(_blink, seconds)
	invulnerable = true


## Seconds of invulnerability left.
func invulnerability_left() -> float:
	return maxf(_blink, 0.0)


## Hides the ship and disables control (on crash).
func explode() -> void:
	can_control = false
	visible = false


## Updates shadow decal, altitude line, low tint and invulnerability blink.
func _update_aids(delta: float) -> void:
	var alt := motion.position.y
	var low := AltitudeMath.is_low(alt)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.018)
	_tint.albedo_color.a = (0.35 + 0.35 * pulse) if low else 0.0
	_decal.visible = floor_present and visible
	var gap := maxf(alt - surface_height, 0.0)
	_decal.global_position = Vector3(global_position.x, surface_height + 0.5 - 6.0, global_position.z)
	_decal.modulate.a = clampf(1.1 - gap * 0.05, 0.65, 1.0)
	_draw_line(gap)
	_update_marker(gap)
	if _blink > 0.0:
		_blink -= delta
		_visual.visible = int(_blink * 12.0) % 2 == 0
		if _blink <= 0.0:
			invulnerable = false
			_visual.visible = true


## Draws the dashed vertical line from the ship to the surface below.
func _draw_line(gap: float) -> void:
	_line_mesh.clear_surfaces()
	_line.visible = floor_present and visible and GameState.options["altitude_line"] and gap > 0.5
	if not _line.visible: return
	_line.global_position = Vector3(global_position.x, surface_height, global_position.z)
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	var y := 0.05
	while y < gap - 0.4:
		_line_mesh.surface_add_vertex(Vector3(0.0, y, 0.0))
		_line_mesh.surface_add_vertex(Vector3(0.0, minf(y + LINE_DASH * 0.55, gap - 0.4), 0.0))
		y += LINE_DASH
	_line_mesh.surface_end()


## Places the ground ring under the ship; its color tells low (red) from high (cyan).
func _update_marker(gap: float) -> void:
	_marker.visible = floor_present and visible and GameState.options["altitude_line"]
	if not _marker.visible: return
	_marker.global_position = Vector3(global_position.x, surface_height + 0.06, global_position.z)
	var height := clampf(gap / (AltitudeMath.ALT_MAX - AltitudeMath.ALT_MIN), 0.0, 1.0)
	_marker.set_instance_shader_parameter("color", _marker_color(height))
	_marker.scale = Vector3.ONE * lerpf(1.75, 1.2, height)


## Ring color for a normalized height: red, then amber, then cyan.
static func _marker_color(height: float) -> Color:
	if height < 0.2: return MARKER_LOW.lerp(MARKER_MID, height / 0.2)
	return MARKER_MID.lerp(MARKER_HIGH, clampf((height - 0.35) / 0.12, 0.0, 1.0))


## Creates the ground ring.
func _build_marker() -> void:
	_marker = MeshInstance3D.new()
	_marker.top_level = true
	_marker.mesh = Fx.quad()
	_marker.material_override = Fx.material("marker")
	_marker.rotation.x = -PI * 0.5
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_marker)


## Capsule pickup or crash detection.
func _on_area_entered(area: Area3D) -> void:
	if not can_control: return
	if area.collision_layer & Layers.PICKUP:
		var capsule := Hitbox.entity_of(area) as Capsule
		if capsule != null and capsule.collect(): picked.emit(capsule)
		return
	if invulnerable: return
	crashed.emit()


## Creates the always-crisp blob shadow decal projected straight down.
func _build_decal() -> void:
	_decal = Decal.new()
	_decal.top_level = true
	_decal.size = Vector3(2.6, 12.0, 2.8)
	_decal.cull_mask = Layers.RENDER_WORLD
	var grad := Gradient.new()
	grad.set_color(0, Color(0.0, 0.0, 0.0, 0.85))
	grad.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
	grad.add_point(0.55, Color(0.0, 0.0, 0.0, 0.6))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	_decal.texture_albedo = tex
	_decal.albedo_mix = 1.0
	_decal.upper_fade = 0.05
	_decal.lower_fade = 0.05
	add_child(_decal)


## Creates the dashed altitude line mesh.
func _build_line() -> void:
	_line_mesh = ImmediateMesh.new()
	_line = MeshInstance3D.new()
	_line.top_level = true
	_line.mesh = _line_mesh
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.5, 1.6, 2.0)
	_line.material_override = mat
	add_child(_line)
