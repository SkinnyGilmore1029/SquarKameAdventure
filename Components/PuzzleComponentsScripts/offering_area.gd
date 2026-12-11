extends Area2D

@export var the_taker: StaticBody2D
var script_name: Script


func _ready() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body is OfferingBody:
		script_name = the_taker.get_script()
		SignalHub.unpin_joint.emit()
		SignalHub.can_not_move.emit(body)

		match script_name:
			DaisyWhale:
				set_deferred("monitoring", false)
				body.set_deferred("freeze", true)
				SignalHub.has_fruit.emit(the_taker)
				#this just adds to the fruit count to show the key.
				SignalHub.giving_offer.emit()
			MamaKame:
				SignalHub.put_egg_in_nest.emit(body)
			_:
				push_warning("%s <-- has no script" % the_taker.name)
				return
