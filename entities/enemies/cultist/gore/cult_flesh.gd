extends RigidBody2D

@export var speed: float = 400.0 * randf_range(1.0, 2.5)
@export var collision_timeout: float = 0.5
@export var lifetime: float = 15.0
@export var deceleration: float = 8.0  
@onready var casing_sprite = $Sprite2D

var flesh1 = preload("res://entities/enemies/cultist/assets/gore/Cultist_Flesh_#1.png")
var flesh2 = preload("res://entities/enemies/cultist/assets/gore/Cultist_Flesh_#2.png")
var flesh3 = preload("res://entities/enemies/cultist/assets/gore/Cultist_Flesh_#3.png")

func _ready():
	# pili ng random flesh sprite
	var rand_img = randi_range(1, 3)
	match rand_img:
		1:
			casing_sprite.texture = flesh1
		2:
			casing_sprite.texture = flesh2
		3:
			casing_sprite.texture = flesh3
	
	# random rotation para hindi pare-pareho
	rotation = deg_to_rad(randf_range(0, 360))
	
	
	# random ejection direction anywhere in 360 degrees
	var random_angle = deg_to_rad(randf_range(0, 360))
	var eject_dir = Vector2.RIGHT.rotated(random_angle)
	
	# set initial velocity
	linear_velocity = eject_dir * speed

	# disable collision with player for a short time
	set_collision_mask_value(5, false)
	z_index = 8

	await get_tree().create_timer(collision_timeout).timeout
	set_collision_mask_value(5, true)
	z_index = 0

	# auto delete after lifetime
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func _physics_process(_delta):
	# gradual slowdown
	linear_velocity = linear_velocity.move_toward(Vector2.ZERO, deceleration)
