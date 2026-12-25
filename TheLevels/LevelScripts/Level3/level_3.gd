extends Node2D

@export var level_data: LevelDataManager
@onready var bad_guys_node = $Level3_BadGuys/Respawning
@onready var hint_frog_text := $Helpful/Hints/HintFrog/HintPanel/Label
@onready var hint_frog2_text := $Helpful/Hints/HintFrog2/HintPanel/Label
@onready var hint_frog3_text := $Helpful/Hints/HintFrog3/HintPanel/Label
@onready var bush: StaticBody2D = $Locks/MagicBush


var strawberries_offered: int = 0

func _ready() -> void:
	_set_level_data()
	_set_hint_text()
	SignalHub.giving_offer.connect(take_offering)
	EnemySpawner.which_enemy_types(level_data.enemy_types)
	EnemySpawner.spawn_enemy(level_data.spawn_positions, level_data.speed_choices, bad_guys_node)

func _set_level_data() -> void:
	level_data.enemy_types= ["Car", "Car2", "Truck", "DoubleBus"]
	level_data.spawn_positions = {
		"Car" : [Vector2(-135,-275)],
		"Car2" : [Vector2(-135,-275)],
		"Truck" : [Vector2(2140,72)],
		"DoubleBus" : [Vector2(2140,72)],
	}
	level_data.speed_choices = {
		"Car" : [250, 300, 350],
		"Car2" : [250, 300, 350],
		"Truck" : [200, 230, 250],
		"DoubleBus" : [180, 210, 230],
	}


func _set_hint_text() -> void:
	hint_frog_text.text = "Welcome to the Bettle Forest.\nBoss Crab gave them a key!"
	hint_frog2_text.text = "Don't get splatted!\nThere is lots of Road Work in the way."
	hint_frog3_text.text = "There are some hungry Whales in this lake.\n Feed them to continue!"


func take_offering() -> void:
	strawberries_offered += 1
	if strawberries_offered == 3:
		bush.bush_done()

