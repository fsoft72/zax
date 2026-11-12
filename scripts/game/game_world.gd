class_name GameWorld
extends Node3D
## Root of a game session: owns the world, the ship, the camera and the game rules.

var distance := 0.0
var scroll_speed := Difficulty.scroll_speed(0)

var camera: CameraRig
var floor_strip: FloorStrip
var starfield: Starfield
var ship: PlayerShip
var entities: Node3D
var shots: Node3D
var debug: DebugCapture


## Builds the session.
func _ready() -> void:
	EnvironmentSetup.create(self)
	camera = CameraRig.new()
	add_child(camera)
	starfield = Starfield.new()
	add_child(starfield)
	floor_strip = FloorStrip.new()
	add_child(floor_strip)
	floor_strip.set_ranges([Vector2(0.0, 100000.0)])
	entities = Node3D.new()
	entities.name = "Entities"
	add_child(entities)
	shots = Node3D.new()
	shots.name = "Shots"
	add_child(shots)
	ship = PlayerShip.new()
	ship.shots_parent = shots
	add_child(ship)
	debug = DebugCapture.new()
	add_child(debug)
	Sfx.set_engine(true, 0.4)


## Advances the scroll and keeps everything in sync.
func _physics_process(delta: float) -> void:
	distance += scroll_speed * delta
	ship.scroll_speed = scroll_speed
	ship.position.z = -distance
	if debug.autopilot: _autopilot()
	camera.follow(distance, delta)
	floor_strip.update(distance)
	starfield.update(distance)
	ship.floor_present = floor_strip.has_floor_at(distance)


## Simple weaving flight for automated captures.
func _autopilot() -> void:
	var t := Time.get_ticks_msec() * 0.001
	ship.motion.position = Vector2(sin(t * 0.7) * 4.0, 3.5 + sin(t * 0.45) * 2.8)
	Input.action_press("fire")
