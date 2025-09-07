extends Node2D

var radius: float = 0.0
var show_noise: bool = false

func show_radius(size: float) -> void:
	radius = size
	show_noise = true
	queue_redraw() 

func _draw() -> void:
	if show_noise:
		draw_circle(Vector2.ZERO, radius, Color(1, 0, 0, 0.3))
