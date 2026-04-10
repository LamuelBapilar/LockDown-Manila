extends Node2D

@onready var stuneffect = $AnimatedSprite2D


func _ready() -> void:
	stuneffect.play("default")

func _on_timer_timeout() -> void:
	queue_free()
