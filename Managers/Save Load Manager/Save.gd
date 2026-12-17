class_name SaveManager
extends Node

var save_data: Dictionary = {}

var save_path: String = "user://savegame.json"

func save_game():
    save_data = {
        "High Score" : Points.high_score
    }

    var file = FileAccess.open(save_path, FileAccess.WRITE)

    if file:
        file.store_string(JSON.stringify(save_data))
        file.close()
    else:
        push_error("Unable to create new save file!")