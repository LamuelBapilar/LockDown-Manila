extends CharacterBody2D

# External resource
@onready var Player: CharacterBody2D = get_node("../Player")
@onready var Player_hud: CanvasLayer = get_node("../Player/HUD")
@onready var bloodsplatter: PackedScene = preload("res://effects/blood/blood_splatter.tscn")
@onready var flesh_scene = preload("res://entities/enemies/ghoul/gore/flesh.tscn")
@onready var Map = get_tree().current_scene

# Internal resource
@onready var animation_manager: Node2D = $AnimationManager
@onready var animation: AnimatedSprite2D = $AnimationManager/Animation
@onready var dead_sprite: Sprite2D = $AnimationManager/Dead
@onready var animation_ghoul_shader: ShaderMaterial = animation.material
@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $HitBox
@onready var attacktimer: Timer = $HitBox/AttackTimer
@onready var movetimer: Timer = $MoveTimer
@onready var despawntimer: Timer = $DespawnTimer
@onready var pathfind: NavigationAgent2D = $Pathfinding
@onready var walk_sfx: AudioStreamPlayer2D = $WalkSFX
@onready var hit_sfx: AudioStreamPlayer2D = $HitSFX
@onready var debug_indicator: RichTextLabel = $debug
@onready var debug_indicator_timer: Timer = $debug/Timer


# Editable Data
@export var health: float = 100.0
@export var speed: float = 140
@export var damage: float = 10
@export var attack_distance: float = 25.0
@export var kill_points: float = 20.0
@export var debuff_chance: float = 20.0
@export var debuff: String = "bleed"

# Not Editable Data
var canMove: bool = true
var isAlive: bool = true
var isDead = false
var canAttack: bool = true
var isAttacking: bool = false
var target: Node = null
var attacker: Node = null
var damage_taken: int = 0
var path_update_interval: float = 0.5 * randf_range(1.0, 1.5) # seconds
var path_update_timer: float = 0.0

# Obtainable Debuffs
var flash = false
var onfire = false


func _ready() -> void:
	randomize()
	animation_ghoul_shader = animation.material.duplicate()
	animation.material = animation_ghoul_shader
	animation.play("idle")
	dead_sprite.visible = false
	pathfind.velocity_computed.connect(_on_pathfinding_velocity_computed)


func _physics_process(delta: float) -> void:
	
	if isAlive and Player:
		var distance_to_player = global_position.distance_to(Player.global_position)
		path_update_timer -= delta
	
		if distance_to_player <= attack_distance and canAttack and target != null:
			attack_target()
		else:
			navigate_to_enemy()
	
	move_and_slide()
	flip_animation()


# Navigation Functions
func navigate_to_enemy() -> void:
	
	if flash:
		pathfind.set_velocity(Vector2.ZERO)
		return
	
	if canMove and !flash:
		if path_update_timer <= 0.0:
			if onfire:
				var random_offset = Vector2(randf_range(-100, 100), randf_range(-100, 100))
				pathfind.target_position = global_position + random_offset
			else:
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
			dead_sprite.flip_h = false
		elif velocity.x < 0:
			animation.flip_h = true
			dead_sprite.flip_h = true


func _on_pathfinding_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity


func _on_move_timer_timeout() -> void:
	canMove = true


func _on_walk_sfx_finished() -> void:
	walk_sfx.play()


# Taking Damage Functions 
func take_damage(damage_received, point_received ,user):
	var damage_multiplier = 1
	
	if flash:
		damage_multiplier = 2
	
	health -= damage_received * damage_multiplier
	attacker = user
	
	if user != null and user.has_method("handle_points"):
		user.handle_points(point_received, "increase")
	
	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
		flash_white()
	
		var pitch = randf_range(2, 2.5)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()
		
		if damage_received > 10:
			spawn_flesh()
		
	
	if health <= 0:
		isAlive = false
		verify_dead()
		walk_sfx.stop()
		set_deferred("collision_mask", 0)
		set_deferred("collision_layer", 0)
		pathfind.set_deferred("avoidance_layers", 0)
		pathfind.set_deferred("avoidance_mask", 0)
		hurtbox.set_deferred("monitorable", false)
		hurtbox.set_deferred("collision_layer", 0)
		set_physics_process(false)
		animation.visible = false
		dead_sprite.visible = true
		despawntimer.start()
		
		
		for i in range(3):
			spawn_flesh()
	


func inflict_debuff(debuff: String):
	match debuff:
		
		"flash":
			if !flash and isAlive:
				flash = true
				var flash_scene = preload("res://effects/debuffs/flash/flash_debuff.tscn")
				var flash_instance = flash_scene.instantiate()
				add_child(flash_instance)
				await get_tree().create_timer(6.0).timeout
				flash = false
		"onfire":
			if !onfire:
				onfire = true
				var fire_scene = preload("res://weapons/throwables/molotov/fire_debuff.tscn")
				var fire_instance = fire_scene.instantiate()
				add_child(fire_instance)
				await get_tree().create_timer(12.0).timeout
				onfire = false
		_:
			pass


func verify_dead():
	if !isAlive and !isDead:
		Map.alive_ghouls -= 1
		isDead = true
		print("counted")
		if attacker != null and attacker.has_method("handle_points"):
			attacker.handle_points(kill_points, "increase")
			print("gain points: " + str(kill_points))
	else:
		return


func flash_white():
	animation_ghoul_shader.set_shader_parameter("flash_strength", 1.0)
	await get_tree().create_timer(0.05).timeout
	animation_ghoul_shader.set_shader_parameter("flash_strength", 0.0)


func spawn_flesh():
	var flesh = flesh_scene.instantiate()
	get_tree().current_scene.add_child(flesh)
	flesh.global_position = global_position


func damage_dealt(hit_damage):
	debug_indicator.clear()
	debug_indicator.add_text(hit_damage)
	debug_indicator_timer.start()


func _on_timer_timeout() -> void:
	debug_indicator.clear()


func _on_despawn_timer_timeout() -> void:
	queue_free()


# Attacking Enemy Function
func attack_target() -> void:
	velocity = Vector2.ZERO
	if target.has_method("take_damage"):
		target.take_damage(damage, 0, null) 
		canAttack = false
		canMove = false
		isAttacking = true
		animation.play("attack")
		attacktimer.start()
		movetimer.start()
		var rand_chance = randf_range(0.0, 100.0)
		
		if rand_chance < debuff_chance:
			Player_hud.spawn_debuff_hud(debuff)

func debuff_monitor():
	if flash:
		flash = true
		print("flash")
	else:
		flash = false
	
	if onfire:
		pass
	else:
		pass

func _on_hit_box_area_entered(detected_hurtbox: Area2D) -> void:
	if detected_hurtbox.name == "HurtBox" and isAlive and canAttack:
		target = detected_hurtbox.get_parent()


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
	$HitBox/CollisionShape2D.set_deferred("disabled", false)
	$Collision.set_deferred("disabled", false)


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	path_update_interval = 5.0 * randf_range(1.0, 1.5) # seconds
	animation_manager.visible = false
	$HitBox/CollisionShape2D.set_deferred("disabled", false)
	$Collision.set_deferred("disabled", false)
