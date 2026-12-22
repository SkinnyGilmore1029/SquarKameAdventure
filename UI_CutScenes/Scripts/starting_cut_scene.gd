extends Node2D

#we have the starting kame string. need to load the kame scene and instantiate it. Then add it to the player node.

@onready var actor_node: Node2D = $Actors
var the_kame: MainKame
var girl_friend: RigidBody2D
var boss_crab: CharacterBody2D
var player_chasing: bool = false
var bad_guy_start: bool = false
var has_girl_friend: bool = false

var girl_kame_selection: Dictionary[String, String] = {
	"Orange" : "uid://bc8bilwnqhy1h",
	"Green" : "uid://bd1n6wfxc7r4w",
	"Purple" : "uid://cg8qamodvscpk"
}

func _ready() -> void:
	add_selected_kame()
	add_girl_kame()
	add_boss_crab()
	set_data()


func _physics_process(_delta: float) -> void:
	if player_chasing:
		the_kame.move_and_slide()

	if bad_guy_start:
		boss_crab.move_and_slide()

	if has_girl_friend:
		boss_crab.move_and_slide()


func add_selected_kame() -> void:
	var kame_selected = GameState.selected_kame
	#check dictionary first.
	#if kame not in the dictionary default to the green one.
	if kame_selected not in PlayerGlobals.kame_selection:
		kame_selected = "Green"

	var kame_scene: Resource = load(PlayerGlobals.kame_selection[kame_selected])
	var kame_instance = kame_scene.instantiate()
	the_kame = kame_instance
	actor_node.add_child(kame_instance)

func add_girl_kame() -> void:
	var girl_kame_selected = GameState.selected_kame
	#check dictionary first.
	#if kame not in the dictionary default to the green one.
	if girl_kame_selected not in girl_kame_selection:
		girl_kame_selected = "Green"

	var girl_kame_scene: Resource = load(girl_kame_selection[girl_kame_selected])
	var girl_kame_instance = girl_kame_scene.instantiate()
	girl_friend = girl_kame_instance
	actor_node.add_child(girl_kame_instance)

func add_boss_crab() -> void:
	var boss_crab_scene: Resource = load("uid://c8ps0df6y6ypk")
	var boss_crab_instance = boss_crab_scene.instantiate()
	boss_crab = boss_crab_instance
	actor_node.add_child(boss_crab_instance)

func set_data() -> void:
	the_kame.global_position = %PlayerSpawn.position
	girl_friend.global_position = %GirlSpawn.position
	boss_crab.global_position = %BossSpawn.position
	the_kame.current_camera_set = "Starting CutScene"
	the_kame.state_machine.process_mode = Node.PROCESS_MODE_DISABLED

# make these signals
func player_chase() -> void:
	player_chasing = true
	the_kame.velocity = Vector2(0, 1) * 450.0

func bad_guy_grab_kame() -> void:
	bad_guy_start = true
	boss_crab.velocity = Vector2(0, -1) * 150.0

func bad_guy_run() -> void:
	bad_guy_start = false
	has_girl_friend = true
	boss_crab.velocity = Vector2(0, 1) * 450.0

func start_game() -> void:
	the_kame.state_machine.process_mode = Node.PROCESS_MODE_INHERIT
	player_chasing = false
	get_tree().call_deferred("change_scene_to_file", GameState.main_scene)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == the_kame:
		start_game()


#Chase Timer
func _on_timer_timeout() -> void:
	SignalHub.chase_bad_guy.emit()
	player_chase()


func _on_boss_crab_timer_timeout() -> void:
	bad_guy_grab_kame()


func _on_grab_girl_body_entered(body: Node2D) -> void:
	if body == boss_crab:
		bad_guy_run()
		%ChaseTimer.start()


func _on_change_text_1_body_entered(body: Node2D) -> void:
	%ChangeText1.set_deferred("monitoring", false)
	%LoreText.text = "Enjoying their time together, when out of nowhere..."


func _on_change_text_2_body_entered(body: Node2D) -> void:
	%ChangeText2.set_deferred("monitoring", false)
	%LoreText.text = "A giant crab appears and grabs your friend!"


func _on_change_text_3_body_entered(body: Node2D) -> void:
	if body == the_kame:
		%LoreText.text = "Now Begins your adventure to save your friend!!"
