extends StaticBody2D


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if body.has_method("talk_generator"):
			body.talk_generator("Too dangerous to wander off..")
