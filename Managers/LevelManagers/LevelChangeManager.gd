class_name LevelChangeManager
extends Node


var level_scenes: Dictionary[int, Dictionary] = {
	1: {"scene": "uid://cwfs2ns82em0t", "spawn": Vector2(560, 768), "hot": false},
	2: {"scene": "uid://cv3d6174wv0hf", "spawn": Vector2(92, 715), "hot": false},
	3: {"scene": "uid://c77ifyeeukjyu", "spawn": Vector2(126, -589), "hot": false},
	4: {"scene": "uid://vfwiikimqml7", "spawn": Vector2(704, 63), "hot": true},
	5: {"scene": "uid://bwkcegbs3yfqd", "spawn": Vector2(146, 2056), "hot": true},
	6: {"scene": "uid://b3pv0p5ojwuoo", "spawn": Vector2(561, -290), "hot": false},
}


func change_level(new_level: int, is_starting_level: bool = false) -> void:
	#check the dictionary first.
	#don't waste time making variables if invalid entry.
	if new_level not in level_scenes:
		push_warning("Level %d not in level_scenes dictionary in LevelChangeManger.gd." % new_level)
		SaveLoad.save_game()
		AudioBus.background_music.stop()
		get_tree().change_scene_to_file(GameState.title_screen)
		return
	var level_info: Dictionary = level_scenes[new_level]

	var screen_transitions: ScreenTransitions = get_node(
	"/root/MainGame/ScreenTranstion"
)
	# Level selection and game-over continuation start a level; they are not completions.
	# Set this before fade_in so the completion banner cannot appear during the transition.
	if is_starting_level:
		SignalHub.just_started_level.emit()
	#Make the screen black before we change the level.
	#gets stuck here?
	await screen_transitions.fade_in(new_level)

	#pause here
	#Get the Level Parent Node
	var levels_node = get_node("/root/MainGame/Levels")
	#Delete current level node
	if levels_node.get_child_count() > 0:
		levels_node.get_child(0).queue_free()

	#Instantiate the New Level.
	var next_level: PackedScene = load(level_info["scene"])
	var next_level_instance = next_level.instantiate()

	#Put the new level in the Levels Node in MainGame.
	levels_node.add_child(next_level_instance)

	#change the players spawn postion
	PlayerGlobals.spawn_position = level_info["spawn"]
	SignalHub.change_level_number.emit(new_level)
	GameState.current_level = new_level
	GameState.hot_level = level_info["hot"]

	#Tell everything connected to the signal we changed the level.
	SignalHub.changed_levels.emit(next_level_instance.name)
	#makes the screen fade back in after we change the level.
	#unpause here?
	await screen_transitions.fade_out()
