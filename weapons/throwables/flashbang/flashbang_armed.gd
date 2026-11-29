extends Sprite2D
@onready var fragmentation = preload("res://weapons/throwables/flashbang/flash_fragmentation.tscn")

# --- physics variables ---
@export var object_size: float = 0.2
@export var speed: float = 400.0
@export var collision_timeout: float = 0.0
@export var lifetime: float = 20.0
@export var deceleration: float = 3.0  
@export var range: float = 125  
@export var fragments = 12
@export var degree_increment = 30

# --- stats variables ---
@export var explosion_force: float = 1500.0
@export var explosion_radius: float = 200.0
@export var throwable_size: float = 0.5
@export var damage: int = 0 # damage per fragment
@export var currentfuse: float = 3.5

# --- references ---
@onready var user = null
@onready var main = $"../.."
@onready var parent = $".."
@onready var flashbang = $"."
@onready var explosion =  $"../AnimatedSprite2D"
@onready var explosionsfx =  $"../ExplosionSFX"
@onready var collisionsfx =  $"../CollisionSFX"
@onready var blastrange = $"../Range"
@onready var blastradius = $"../BlastRadius"
@onready var fusetime =  $"../FuseTime"


func _ready():
	scale = Vector2(object_size, object_size)
	blastrange.energy = 0
	
	# flashbang direction
	var mouse_pos = get_global_mouse_position()
	var gun_dir = (mouse_pos - global_position).normalized()
	parent.set_collision_mask_value(2, true)
	z_index = 8
	
	# set fuse timer
	fusetime.wait_time = currentfuse
	fusetime.start()
	
	# eject flashbang
	parent.linear_velocity = gun_dir * speed
	
	# small delay for player collision
	await get_tree().create_timer(collision_timeout).timeout
	parent.set_collision_mask_value(2, true)
	z_index = 0
	
	# auto-delete after lifetime
	await get_tree().create_timer(lifetime).timeout
	main.queue_free()


func _physics_process(delta):
	# scale flashbang and reset explosion rotation
	scale = Vector2(object_size, object_size)
	explosion.global_rotation = 0
	
	# slow down with drag
	parent.linear_velocity = parent.linear_velocity.move_toward(Vector2.ZERO, deceleration)
	

func attack_target():
	blastrange.energy = 1
	explosion.play("default")
	explosionsfx.play()
	flashbang.visible = false
	
	var direction_degree = 0
	
	for fragment in range(fragments):
		var fragmentation_instance = fragmentation.instantiate()
		get_tree().current_scene.add_child(fragmentation_instance)
		fragmentation_instance.activate(global_position, direction_degree, range)
		direction_degree += degree_increment
		
	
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
	collisionsfx.play()


func _on_collision_sfx_finished() -> void:
	collisionsfx.pitch_scale =  randf_range(1.0, 1.5)
