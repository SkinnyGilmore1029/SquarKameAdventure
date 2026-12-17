extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body is MainKame:
		%SignText.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is MainKame:
		%SignText.visible = false
