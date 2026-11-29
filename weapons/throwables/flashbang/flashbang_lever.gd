extends RigidBody2D

@export var object_size: float = 0.17
@export var speed: float = 800.0
@export var collision_timeout: float = 0.5
@export var lifetime: float = 20.0
@export var deceleration: float = 3.0  


func _ready():
	scale.x = object_size
	scale.y = object_size
	# kunin direction ng baril papunta sa mouse
	var mouse_pos = get_global_mouse_position()
	var gun_dir = (mouse_pos - global_position).normalized()
	set_collision_mask_value(2, false)
	z_index = 8
	
	# eject papunta sa directoin
	var eject_dir = gun_dir
	
	# set initial velocity
	linear_velocity = eject_dir * speed
	
	# hintay konti bago iapply yung collision sa player uwu
	await get_tree().create_timer(collision_timeout).timeout
	set_collision_mask_value(2, true)
	z_index = 0
	
	# auto delete
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(_delta):
	scale.x = object_size
	scale.y = object_size
	# apply drag slowdown
	linear_velocity = linear_velocity.move_toward(Vector2.ZERO, deceleration)
	


func activate():
	pass

func deactivate():
	pass
