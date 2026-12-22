class_name MainGame
extends Node2D



@onready var player_node: Node2D = $PlayerNode
@onready var screen_transitions: ScreenTransitions = $ScreenTranstion

var coming_from_game_over: bool
var coming_from_picking_level: bool

func _ready() -> void:
	coming_from_game_over = GameState.continuing_from_game_over
	coming_from_picking_level = GameState.picking_level

	if not coming_from_game_over and not coming_from_picking_level:
		GameState.current_level = 1

	change_kame()
	var kame_playing := player_node.get_child(0) as MainKame
	screen_transitions.prepare_initial_level(GameState.current_level, kame_playing)

	GameState.continuing_from_game_over = false
	GameState.picking_level = false
	LevelChange.call_deferred("change_level", GameState.current_level, true)

func change_kame()-> void:
	var kame_selected = GameState.selected_kame
	#check dictionary first.
	#if kame not in the dictionary default to the green one.
	if kame_selected not in PlayerGlobals.kame_selection:
		kame_selected = "Green"

	#make sure only one Kame is in the Game.
	if player_node.get_child_count() > 0:
		player_node.get_child(0).queue_free()

	var kame_scene := load(PlayerGlobals.kame_selection[kame_selected])
	var kame_instance = kame_scene.instantiate()
	player_node.add_child(kame_instance)
