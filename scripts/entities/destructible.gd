class_name Destructible
extends Node3D
## Base for anything the player can shoot: hit points, score, hit flash, explosion.

signal destroyed(entity: Destructible, points: int)

const FLASH_TIME := 0.07

static var _flash_material: StandardMaterial3D

var world: GameWorld
var hp := 1
var points := 100
var explosion_size := 1.0
var explosion_color := Palette.ACCENT
var _meshes: Array[MeshInstance3D] = []
var _flash := 0.0
var _dead := false


## Adds a mesh instance by catalog name and registers it for hit flashing.
func add_mesh(mesh_name: String, offset := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshCatalog.get_mesh(mesh_name)
	mi.position = offset
	(parent if parent != null else self).add_child(mi)
	_meshes.append(mi)
	return mi


## Applies damage; explodes at 0 hp.
func take_hit(damage: int) -> void:
	if _dead: return
	hp -= damage
	_set_flash(true)
	_flash = FLASH_TIME
	if hp > 0:
		Sfx.play(&"hit", randf_range(0.9, 1.1), -6.0)
		if world: world.effects.spark(global_position + Vector3(0, 0.5, 0))
		return
	die(true)


## Removes the entity; awards points and explodes when `by_player`.
func die(by_player: bool) -> void:
	if _dead: return
	_dead = true
	if world:
		world.effects.explode(global_position + Vector3(0, 0.4, 0), explosion_size, explosion_color)
		world.camera.add_shake(0.12 * explosion_size)
	Sfx.play(&"explode_big" if explosion_size >= 2.5 else &"explode_small", randf_range(0.9, 1.1), -2.0)
	destroyed.emit(self, points if by_player else 0)
	_on_destroyed()
	queue_free()


## Hook for subclasses (fuel refill, radar counter, ...).
func _on_destroyed() -> void:
	pass


## Returns true when the entity has been destroyed.
func is_dead() -> bool:
	return _dead


## Distance ahead of the ship along the scroll axis (positive = in front).
func ahead_of_ship() -> float:
	if world == null: return INF
	return world.ship.global_position.z - global_position.z


## Handles hit flash timing. Subclasses calling _process must call super.
func _process(delta: float) -> void:
	if _flash <= 0.0: return
	_flash -= delta
	if _flash <= 0.0: _set_flash(false)


## Toggles the white hit overlay on registered meshes.
func _set_flash(on: bool) -> void:
	if _flash_material == null:
		_flash_material = StandardMaterial3D.new()
		_flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flash_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flash_material.albedo_color = Color(1.0, 1.0, 1.0)
	for mi in _meshes:
		if is_instance_valid(mi): mi.material_overlay = _flash_material if on else null
