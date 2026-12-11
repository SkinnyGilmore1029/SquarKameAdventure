class_name MamaKame
extends StaticBody2D

@onready var mama_text: Label = $MamaText/MamaLabel

func _ready() -> void:
	_connect_signals()

func _connect_signals() -> void:
	SignalHub.give_key_1.connect(got_2_eggs)
	SignalHub.give_key_2.connect(got_4_eggs)
	SignalHub.remove_win_bush.connect(have_all_eggs)

#body_enetered signal
func open_text_box(body: Node2D) -> void:
	if body is MainKame:
		%MamaText.visible = true


#body exited signal
func close_text_box(body: Node2D) -> void:
	if body is MainKame:
		%MamaText.visible = false

func got_2_eggs() -> void:
	mama_text.text = "Thats 2 of my eggs!\nI found something for you!\nGo check the dig area!\n"

func got_4_eggs() -> void:
	mama_text.text = "Thats 4 of my eggs!\nI found something for you!\nGo check the dig area!\n"


func have_all_eggs() -> void:
	mama_text.text = "Thats all of my eggs!\nI have removed the Bush blocking your way!\nYou can continue your journey now!\n"