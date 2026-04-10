extends Sprite2D

# physics variables
@export var object_size: float = 0.5
@export var speed: float = 400.0
@export var collision_timeout: float = 0.0
@export var lifetime: float = 20.0
@export var deceleration: float = 3.0  

# stats variables

@export var explosion_force: float = 1500.0
@export var explosion_radius: float = 200.0
@export var throwable_size: float = 0.5
@export var damage: int = 10
@export var currentfuse = 3.5

# refferences
@onready var user = null
@onready var parent = $".."
@onready var grenade = $"."
@onready var explosion =  $"../AnimatedSprite2D"
@onready var explosionsfx =  $"../ExplosionSFX"
@onready var blastrange = $"../Range"
@onready var blastradius = $"../BlastRadius"
@onready var fusetime =  $"../FuseTime"
@onready var wallcheck =  $"../WallCheck"


func _ready():
	blastrange.energy = 0
	
	# kunin direction ng baril papunta sa mouse
	var mouse_pos = get_global_mouse_position()
	var gun_dir = (mouse_pos - global_position).normalized()
	parent.set_collision_mask_value(2, true)
	z_index = 8
	
	# set the grenade current fuse time
	fusetime.wait_time = currentfuse
	fusetime.start()
	
	# eject papunta sa directoin
	var eject_dir = gun_dir
	
	# set initial velocity
	parent.linear_velocity = eject_dir * speed
	
	# hintay konti bago iapply yung collision sa player uwu
	await get_tree().create_timer(collision_timeout).timeout
	parent.set_collision_mask_value(2, true)
	z_index = 0
	
	# auto delete
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func _physics_process(_delta):
	scale.x = object_size
	scale.y = object_size
	explosion.global_rotation = 0
	# apply drag slowdown
	parent.linear_velocity = parent.linear_velocity.move_toward(Vector2.ZERO, deceleration)
	


# Attacking Enemy Function
func attack_target() -> void:
	blastrange.energy = 1
	explosion.play("default")
	explosionsfx.play()
	grenade.visible = false
	
	for area in blastradius.get_overlapping_areas():
		# damage nearby targets
		if area.name == "HurtBox":
			var enemy = area.get_parent()
			if enemy != self and enemy.has_method("take_damage"):
				if enemy.name != "Player":
					enemy.take_damage(damage * 5, 0, user)
				else:
					enemy.take_damage(damage, 0, user)
		# simulate shockwave caused by explosion to the nearby physic objects
		if area.name == "PhysicsArea": 
			var parent_body = area.get_parent()
			var dir = (parent_body.global_position - global_position).normalized()
			var dist = global_position.distance_to(parent_body.global_position)
			var force = explosion_force * (1.0 - clamp(dist / explosion_radius, 0.0, 1.0))
			parent_body.apply_impulse(dir * force)
	
	await explosion.animation_finished 
	blastrange.energy = 0
	await explosionsfx.finished
	parent.queue_free()





func _on_fuse_time_timeout() -> void:
	attack_target()
