class_name ScreenTransitions
extends CanvasLayer

const FADE_DURATION: float = 3.0
const COMPLETE_LABEL_DELAY: float = 0.5
const LEVEL_LABEL_DELAY: float = 1.0
const TRANSITION_TIME_SCALE: float = 1.5

var kame_playing: MainKame
@onready var level_title_label: Label = $LevelCompleteContainer/HBoxContainer/LevelTitleLabel
var _saved_state_machine_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _saved_sprite_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _has_saved_player_modes: bool = false
var _showing_completion: bool = false


func _ready() -> void:
	visible = false
	connect_signals()
	kame_playing = await get_kame_playing()


## Covers the screen while the first level is loaded.
func prepare_initial_level(level: int, player: MainKame) -> void:
	kame_playing = player
	if kame_playing != null:
		_save_player_process_modes()
		kame_playing.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		kame_playing.animated_sprite.process_mode = Node.PROCESS_MODE_DISABLED

	AudioBus.background_music.stop()
	not_complete()
	set_labels(level)
	_set_transition_alpha(1.0)
	visible = true
	get_tree().paused = true


## Fades to black and shows the destination level card.
func fade_in(level: int) -> void:
	visible = true
	AudioBus.background_music.stop()
	kame_playing = await get_kame_playing()

	if kame_playing != null:
		_save_player_process_modes()
		kame_playing.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		kame_playing.animated_sprite.process_mode = Node.PROCESS_MODE_DISABLED

	_set_transition_alpha(0.0)
	set_labels(level)
	get_tree().paused = true

	var tween := _new_transition_tween()
	tween.tween_property(%FadeRect, "modulate:a", 1.0, FADE_DURATION)
	tween.parallel().tween_property(
		%LevelCompleteContainer,
		"modulate:a",
		1.0,
		2.5
	).set_delay(COMPLETE_LABEL_DELAY)
	tween.parallel().tween_property(
		%LevelLabelsContainer,
		"modulate:a",
		1.0,
		1.0
	).set_delay(LEVEL_LABEL_DELAY)
	await tween.finished


## Fades from the level card back to gameplay.
func fade_out() -> void:
	visible = true
	_set_transition_alpha(1.0)
	if _showing_completion:
		%LevelCompleteContainer.visible = false
		%LevelLabelsContainer.visible = true
		%LevelLabel.text = "TRAVELING TO LEVEL"
		%LevelNameLabel.visible = true

	var tween := _new_transition_tween()
	tween.tween_property(
		%LevelLabelsContainer,
		"modulate:a",
		0.0,
		FADE_DURATION
	)
	tween.parallel().tween_property(
		%LevelCompleteContainer,
		"modulate:a",
		0.0,
		FADE_DURATION
	).set_delay(COMPLETE_LABEL_DELAY)
	tween.parallel().tween_property(
		%FadeRect,
		"modulate:a",
		0.0,
		FADE_DURATION
	).set_delay(LEVEL_LABEL_DELAY)
	await tween.finished

	visible = false
	SignalHub.just_started_level.emit()
	get_tree().paused = false
	_restore_player_process_modes()
	AudioBus.play_background()


func _new_transition_tween() -> Tween:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_speed_scale(1.0 / TRANSITION_TIME_SCALE)
	return tween


func _set_transition_alpha(alpha: float) -> void:
	%FadeRect.modulate.a = alpha
	%LevelLabelsContainer.modulate.a = alpha
	%LevelCompleteContainer.modulate.a = alpha


func _save_player_process_modes() -> void:
	_saved_state_machine_mode = kame_playing.state_machine.process_mode
	_saved_sprite_mode = kame_playing.animated_sprite.process_mode
	_has_saved_player_modes = true


func _restore_player_process_modes() -> void:
	if not _has_saved_player_modes or kame_playing == null:
		return
	kame_playing.state_machine.process_mode = _saved_state_machine_mode
	kame_playing.animated_sprite.process_mode = _saved_sprite_mode
	_has_saved_player_modes = false


func get_level_name(level: int) -> String:
	if level in GameState.level_names:
		return GameState.level_names[level]
	return "Unknown Level"


func set_labels(level: int) -> void:
	%LevelNumberLabel.text = str(level)
	%LevelNameLabel.text = get_level_name(level)
	%LastLevelNumberLabel.text = str(GameState.current_level)


func get_kame_playing() -> MainKame:
	await get_tree().process_frame
	var current_scene := get_tree().get_current_scene()
	if current_scene == null:
		push_warning("No current scene found while looking for the player.")
		return null

	var player_node := current_scene.get_node_or_null("PlayerNode")

	if player_node == null or player_node.get_child_count() == 0:
		push_warning("No Kame found in PlayerNode. Please check the Main scene tree.")
		return null

	return player_node.get_child(0) as MainKame


func not_complete() -> void:
	_showing_completion = false
	%LevelCompleteContainer.visible = false
	%LevelLabelsContainer.visible = true
	%LevelLabel.text = "LEVEL"
	%LevelNameLabel.visible = true


func completed() -> void:
	_showing_completion = true
	%LevelCompleteContainer.visible = true
	level_title_label.text = "LEVEL"
	%LevelLabelsContainer.visible = false
	%LevelLabel.text = "TRAVELING TO LEVEL"
	%LevelNameLabel.visible = false


func connect_signals() -> void:
	SignalHub.just_started_level.connect(not_complete)
	SignalHub.level_completed.connect(completed)
