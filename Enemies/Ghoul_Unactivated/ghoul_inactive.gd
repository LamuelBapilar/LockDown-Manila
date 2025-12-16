extends CharacterBody2D

@onready var animation: AnimatedSprite2D = $AnimationManager/Animation
@onready var fliptimer: Timer = $flip_timer

func _ready() -> void:
	animation.play("idle")
	animation.speed_scale = randf_range(1, 2)
	fliptimer.wait_time =  6 * randf_range(1, 2)
	
	if randi() % 2 == 0:
		animation.flip_h = true     
	else:
		animation.flip_h = false 


func _on_flip_timer_timeout() -> void:
	if animation.flip_h == false:
		animation.flip_h = true 
	else:
		animation.flip_h = false 
