extends Sprite2D
@onready var fragmentation = preload("res://weapons/throwables/molotov/molotov_fragments.tscn")

# --- references ---
@onready var user = null
@onready var main = $"../.."
@onready var parent = $".." # rigid body
@onready var grenade = $"."
@onready var explosion =  $"../AnimatedSprite2D"
@onready var explosionsfx =  $"../ExplosionSFX"
@onready var collisionsfx =  $"../CollisionSFX"
@onready var fireidlesfx = $"../FireIdleSFX"
@onready var blastrange = $"../Range"
@onready var blastradius = $"../BlastRadius"
@onready var fusetime =  $"../FuseTime"

# --- physics variables ---
@export var object_size: float = 0.25
@export var fireparticlefx_size: float = 2
@export var speed: float = 600.0
@export var collision_timeout: float = 0.3
@export var lifetime: float = 20.0
@export var deceleration: float = 3.0  
@export var range: float = 1000  
@export var fragments = 25

# --- stats variables ---
@export var exploded: bool = false
@export var target_position = get_global_mouse_position()
@export var explosion_force: float = 500.0
@export var explosion_radius: float = 200.0
@export var damage: int = 1 # damage per fragment
@export var currentfuse: float = 2.5



func _ready():
	target_position = get_global_mouse_position()
	print(fusetime.time_left)
	blastrange.energy = 0
	scale = Vector2(object_size, object_size)
	fireidlesfx.play()
	
	# grenade direction
	var mouse_pos = get_global_mouse_position()
	var gun_dir = (mouse_pos - global_position).normalized()
	parent.set_collision_mask_value(2, false)
	z_index = 8
	
	# set fuse timer
	fusetime.wait_time = currentfuse
	fusetime.start()
	
	# eject grenade
	parent.linear_velocity = gun_dir * speed
	
	# small delay for player collision
	await get_tree().create_timer(collision_timeout).timeout
	parent.set_collision_mask_value(2, true)
	z_index = 0
	
	# auto-delete after lifetime
	await get_tree().create_timer(lifetime).timeout
	main.queue_free()


func _physics_process(delta):
	# scale grenade and reset explosion rotation
	explosion.global_rotation = 0
	
	# slow down with drag
	parent.linear_velocity = parent.linear_velocity.move_toward(Vector2.ZERO, deceleration)
	target_monitor(target_position)


func target_monitor(yourTarget):
	var distance = global_position.distance_to(target_position)
	
	if !exploded and distance < 20: # adjust mo lang (leeway)
		exploded = true
		fusetime.stop()
		attack_target()

func attack_target():
	parent.collision_layer = 0
	parent.collision_mask = 0
	blastrange.energy = 1
	explosion.play("default")
	fireidlesfx.stop()
	explosionsfx.play()
	grenade.visible = false
	
	
	
	for fragment in range(fragments):
		var fragmentation_instance = fragmentation.instantiate()
		get_tree().current_scene.add_child(fragmentation_instance)
		
		var direction_degree = randi_range(0, 360)
		var fragment_speed = randi_range(50, 200)
		
		fragmentation_instance.activate(global_position, direction_degree, fragment_speed, damage, 100, range, user)
		
	
	for area in blastradius.get_overlapping_areas():
		if area.name == "PhysicsArea": 
			var parent_body = area.get_parent()
			var dir = (parent_body.global_position - global_position).normalized()
			var dist = global_position.distance_to(parent_body.global_position)
			var force = explosion_force * (1.0 - clamp(dist / explosion_radius, 0.0, 1.0))
			parent_body.apply_impulse(dir * force)
	
	await explosion.animation_finished 
	blastrange.energy = 0
	await explosionsfx.finished
	main.queue_free()

func _on_fuse_time_timeout() -> void:
	attack_target()


func _on_rigid_body_2d_body_entered(body: Node) -> void:
	fusetime.stop()
	attack_target()


func _on_collision_sfx_finished() -> void:
	collisionsfx.pitch_scale =  randf_range(1.0, 1.5)


func _on_fire_idle_sfx_finished() -> void:
	fireidlesfx.play()
