extends PanelContainer


var new_game: bool = !GameState.picking_level and !GameState.continuing_from_game_over

func _ready() -> void:
	%PurpleKameButton.grab_focus()


func Purple_button_pressed() -> void:
	select_kame("Purple")

func Orange_button_pressed() -> void:
	select_kame("Orange")

func Green_button_pressed() -> void:
	select_kame("Green")


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(GameState.difficulty_screen)

func select_kame(kame_color: String) -> void:
	GameState.selected_kame = kame_color
	if !new_game:
		get_tree().change_scene_to_file(GameState.main_scene)
	else:
		get_tree().change_scene_to_file(GameState.starting_cutscene)