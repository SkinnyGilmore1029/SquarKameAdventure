extends RigidBody2D

@onready var node_pin: PinJoint2D = $GirlPin
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _on_pin_area_body_entered(body: Node2D) -> void:
	node_pin.node_a = body.get_path() #Crab
	node_pin.node_b = get_path() #The Girl Kame
	#animated_sprite.play("Down")