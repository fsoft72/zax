extends Node
## Application flow: title -> game -> game over -> title.

const GAME_SCENE := preload("res://scenes/game.tscn")

var _current: Node
var _pause: PauseMenu


## Shows the title, or jumps straight into the game with the "play" user arg.
func _ready() -> void:
	add_child(DebugCapture.new())
	if "play" in OS.get_cmdline_user_args():
		_start_game()
		return
	_show_title()


## Replaces the current screen with the title.
func _show_title() -> void:
	_clear()
	get_tree().paused = false
	var title := TitleScreen.new()
	title.start_requested.connect(_start_game, CONNECT_DEFERRED)
	_set_current(title)


## Starts a new game.
func _start_game() -> void:
	_clear()
	GameState.new_game()
	GameState.keeper.lives = int(DebugCapture.arg_value("lives", str(ScoreKeeper.START_LIVES)))
	var game: GameWorld = GAME_SCENE.instantiate()
	game.game_over.connect(_on_game_over, CONNECT_DEFERRED)
	_set_current(game)
	_pause = PauseMenu.new()
	_pause.quit_to_title.connect(_show_title, CONNECT_DEFERRED)
	add_child(_pause)


## Shows the game over overlay on top of the frozen game.
func _on_game_over(_score: int) -> void:
	if _pause: _pause.queue_free()
	_pause = null
	var over := GameOverScreen.new()
	over.finished.connect(_show_title, CONNECT_DEFERRED)
	_current.add_child(over)


## Adds the new current screen.
func _set_current(node: Node) -> void:
	_current = node
	add_child(node)


## Frees the current screen and the pause menu.
func _clear() -> void:
	Sfx.set_alarm(0.0)
	Sfx.set_engine(false, 0.0)
	if _pause:
		_pause.queue_free()
		_pause = null
	if _current:
		_current.queue_free()
		_current = null
