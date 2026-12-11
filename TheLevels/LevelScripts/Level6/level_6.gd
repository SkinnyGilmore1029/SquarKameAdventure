extends Node2D

@export var level_data: LevelDataManager

@onready var bad_guys_node := $Level6_BadGuys/Respawning
@onready var hint_frog_text := $Helpful/Hints/HintFrog/HintPanel/Label
@onready var key_1 := $Keys/Key
@onready var key_2 := $Keys/Key2
@onready var bush := $Locks/MagicBush


@onready var big_beetle_spawns: Array[Vector2] = [
	%BigBeetleSpawn2.position,
	%BigBeetleSpawn5.position,
	%BigBeetleSpawn6.position,
	%BigBeetleSpawn7.position,
	%BigBeetleSpawn8.position,
]


var eggs_in_nest: Array[RigidBody2D] = []

func _ready() -> void:
	_set_level_data()
	_set_hint_text()
	_connect_signals()
	_set_key_visibility()
	EnemySpawner.which_enemy_types(level_data.enemy_types)
	EnemySpawner.spawn_enemy(level_data.spawn_positions, level_data.speed_choices, bad_guys_node)


func _connect_signals() -> void:
	SignalHub.put_egg_in_nest.connect(_add_egg_count)

func _set_level_data() -> void:
	level_data.enemy_types = ["BigBeetle"]
	level_data.spawn_positions = {
		"BigBeetle" : big_beetle_spawns,
	}
	level_data.speed_choices = {
		"BigBeetle"  : [120, 140, 160]
	}

func _set_key_visibility() -> void:
	key_1.visible = false
	key_1.get_node("Collectable/CollisionShape2D").set_deferred("disabled", true)
	key_2.visible = false
	key_2.get_node("Collectable/CollisionShape2D").set_deferred("disabled", true)

func _set_hint_text() -> void:
	hint_frog_text.text = "There is a Mama Kame in need of help.\nMaybe You should help her out!\n"


func _handle_egg_actions() -> void:
	match eggs_in_nest.size():
		2:
			SignalHub.give_key_1.emit()
			key_1.visible = true
			key_1.get_node("Collectable/CollisionShape2D").set_deferred("disabled", false)
		4:
			SignalHub.give_key_2.emit()
			key_2.visible = true
			key_2.get_node("Collectable/CollisionShape2D").set_deferred("disabled", false)
		5:
			bush.bush_done()
			SignalHub.remove_win_bush.emit()

func _add_egg_count(the_egg: RigidBody2D) -> void:
	if the_egg not in eggs_in_nest:
		eggs_in_nest.append(the_egg)
		_handle_egg_actions()
