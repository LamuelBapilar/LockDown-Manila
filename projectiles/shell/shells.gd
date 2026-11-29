extends RigidBody2D

@export var speed: float = 350.0
@export var collision_timeout: float = 0.5
@export var lifetime: float = 20.0
@export var deceleration: float = 8.0  


func _ready():
	# kunin direction ng baril papunta sa mouse
	var mouse_pos = get_global_mouse_position()
	var gun_dir = (mouse_pos - global_position).normalized()
	set_collision_mask_value(2, false)
	z_index = 8
	
	# casing direction = gun_dir rotated +90° (or -90° depende saan lalabas)
	var eject_base = gun_dir.rotated(deg_to_rad(90))    
	
	# dagdag konting random angle para natural
	var angle = deg_to_rad(randf_range(-25, 25))
	var eject_dir = eject_base.rotated(angle)
	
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
	# apply drag slowdown
	linear_velocity = linear_velocity.move_toward(Vector2.ZERO, deceleration)

func activate():
	pass

func deactivate():
	pass
