class_name CameraRig
extends Camera3D
## Orthographic isometric camera that follows the track distance only.
## The fixed offset makes forward flight (-Z) read as a diagonal toward the upper-right.

const OFFSET := Vector3(16.0, 19.0, 13.0)
const LOOK_AHEAD := Vector3(0.0, 1.5, -11.0)
const ORTHO_SIZE := 19.0

var _shake := 0.0
var _rng := RandomNumberGenerator.new()


## Configures projection.
func _ready() -> void:
	projection = PROJECTION_ORTHOGONAL
	size = ORTHO_SIZE
	near = 0.5
	far = 200.0
	current = true


## Places the camera for the given track distance.
func follow(distance: float, delta: float) -> void:
	var target := Vector3(0.0, 0.0, -distance) + LOOK_AHEAD
	var shake_offset := Vector3.ZERO
	if _shake > 0.0:
		_shake = maxf(_shake - delta * 2.5, 0.0)
		var s := _shake * _shake * 0.6
		shake_offset = Vector3(_rng.randf_range(-s, s), _rng.randf_range(-s, s), _rng.randf_range(-s, s))
	look_at_from_position(target + OFFSET + shake_offset, target + shake_offset, Vector3.UP)


## Adds screen shake (0..1).
func add_shake(amount: float) -> void:
	_shake = clampf(_shake + amount, 0.0, 1.0)
