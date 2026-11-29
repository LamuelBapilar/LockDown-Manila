extends CharacterBody2D

# External resource
@onready var Player: CharacterBody2D = get_node("../Player")
@onready var bloodsplatter: PackedScene = preload("res://effects/blood/blood_splatter.tscn")
@onready var Map = get_tree().current_scene

# Internal resource
@onready var animation_manager: Node2D = $AnimationManager
@onready var animation: AnimatedSprite2D = $AnimationManager/Animation
@onready var explosion: AnimatedSprite2D = $AnimationManager/Explosion
@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $HitBox
@onready var hitboxrange: PointLight2D = $HitBox/Range
@onready var attacktimer: Timer = $HitBox/AttackTimer
@onready var movetimer: Timer = $MoveTimer
@onready var despawntimer: Timer = $DespawnTimer
@onready var pathfind: NavigationAgent2D = $Pathfinding
@onready var walk_sfx: AudioStreamPlayer2D = $WalkSFX
@onready var hit_sfx: AudioStreamPlayer2D = $HitSFX
@onready var laugh_sfx: AudioStreamPlayer2D = $LaughSFX
@onready var pop_sfx: AudioStreamPlayer2D = $PopSFX
#@onready var debug_indicator: RichTextLabel = $debug
#@onready var debug_indicator_timer: Timer = $debug/Timer


# Editable Data
@export var health: float = 10.0
@export var speed: float = 250
@export var damage: float = 20
@export var attack_distance: float = 35.0
@export var explosion_force: float = 1500.0
@export var explosion_radius: float = 200.0
@export var kill_points: float = 10.0

# Not Editable Data
var canMove: bool = true
var isAlive: bool = true
var isDead = false
var canAttack: bool = true
var isexploding: bool = false
var isAttacking: bool = false
var target: Node = null
var damage_taken: int = 0
var path_update_interval: float = 0.5 * randf_range(1.0, 1.5) # seconds
var path_update_timer: float = 0.0


func _ready() -> void:
	randomize()
	animation.play("idle")
	hitboxrange.energy = 0
	pathfind.velocity_computed.connect(_on_pathfinding_velocity_computed)


func _physics_process(delta: float) -> void:
	
	if isAlive and Player:
		var distance_to_player = global_position.distance_to(Player.global_position)
		path_update_timer -= delta
	
		if distance_to_player <= attack_distance and canAttack:
			attack_target()
		else:
			navigate_to_enemy()
	
	move_and_slide()
	flip_animation()


# Navigation Functions
func navigate_to_enemy() -> void:
	if canMove:
		if path_update_timer <= 0.0:
			pathfind.target_position = Player.global_position
			path_update_timer = path_update_interval
		
		if not pathfind.is_navigation_finished():
			var next_pos = pathfind.get_next_path_position()
			var direction = (next_pos - global_position).normalized()
			pathfind.set_velocity(direction * speed)
			
			if isAttacking:
				animation.play("attack")
			else:
				animation.play("run")
				
			
		else:
			pathfind.set_velocity(Vector2.ZERO)
	else:
		pathfind.set_velocity(Vector2.ZERO)

func flip_animation() -> void:
	# Flip visual
		if velocity.x > 0:
			animation.flip_h = false
		elif velocity.x < 0:
			animation.flip_h = true

func _on_pathfinding_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity

func _on_move_timer_timeout() -> void:
	canMove = true

func _on_walk_sfx_finished() -> void:
	pass


# Taking Damage Functions 
func take_damage(damage_received, point_received ,user):
	health -= damage_received
	
	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
	
		var pitch = randf_range(2, 2.5)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()
		 
	
	if health <= 0:
		isAlive = false
		verify_dead()
		walk_sfx.stop()
		self.collision_mask = 0
		pathfind.avoidance_layers = 0
		pathfind.avoidance_mask = 0
		hurtbox.set_deferred("monitorable", false)
		hurtbox.collision_layer = 0
		set_physics_process(false)
		animation.visible = false
		despawntimer.start()
		
		if is_instance_valid(user) and user.has_method("handle_points"):
			user.handle_points(kill_points, "increase")


func verify_dead():
	if !isAlive and !isDead:
		Map.alive_ghouls -= 1
		isDead = true
		print("counted")
	else:
		return

#func damage_dealt(hit_damage):
#	debug_indicator.clear()
#	debug_indicator.add_text(hit_damage)
#	debug_indicator_timer.start()

#func _on_timer_timeout() -> void:
#	debug_indicator.clear()

func _on_despawn_timer_timeout() -> void:
	queue_free()

# Attacking Enemy Function
func attack_target() -> void:
	velocity = Vector2.ZERO
	set_collision_layer_value(3, false)
	canAttack = false
	canMove = false
	isAttacking = true
	attacktimer.start()
	movetimer.start()
	animation.play("attack")
	hitboxrange.energy = 1
	laugh_sfx.play()
	await animation.animation_finished # wait for animation to be finish
	
	explosion.play("explode")
	pop_sfx.play()
	laugh_sfx.stop()
	
	for area in hitbox.get_overlapping_areas():
		# damage nearby targets
		if area.name == "HurtBox":
			var enemy = area.get_parent()
			if enemy != self and enemy.has_method("take_damage"):
				if enemy.name != "Player":
					enemy.take_damage(damage * 5, 0, null)
				else:
					enemy.take_damage(damage, 0, null)
		# simulate shockwave caused by explosion to the nearby physic objects
		if area.name == "PhysicsArea": 
			var parent_body = area.get_parent()
			var dir = (parent_body.global_position - global_position).normalized()
			var dist = global_position.distance_to(parent_body.global_position)
			var force = explosion_force * (1.0 - clamp(dist / explosion_radius, 0.0, 1.0))
			parent_body.apply_impulse(dir * force)
	
	hitboxrange.energy = 0
	take_damage(damage, 0, null)



func _on_hit_box_area_entered(detected_hurtbox: Area2D) -> void:
	if detected_hurtbox.name == "HurtBox" and isAlive and canAttack:
		target = detected_hurtbox.get_parent()
		if target != self and isexploding:
			target.take_damage(damage, 0, null)


func _on_hit_box_area_exited(detected_hurtbox: Area2D) -> void:
	if detected_hurtbox.name == "HurtBox":
		var current_target = detected_hurtbox.get_parent()
		if current_target == target:
			target = null

func _on_attack_timer_timeout() -> void:
	canAttack = true
	isAttacking = false


func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	path_update_interval = 0.5 * randf_range(1.0, 1.5) # seconds
	animation_manager.visible = true
	$HitBox/CollisionShape2D.disabled = false
	$Collision.disabled = false


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	path_update_interval = 5.0 * randf_range(1.0, 1.5) # seconds
	animation_manager.visible = false
	$HitBox/CollisionShape2D.disabled = true
	$Collision.disabled = true
