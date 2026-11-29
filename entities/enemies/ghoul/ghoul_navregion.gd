extends CharacterBody2D

# External resources
@onready var Player: CharacterBody2D = get_node("../Player")
@onready var bloodsplatter: PackedScene = preload("res://effects/blood/blood_splatter.tscn")
@onready var Map = get_tree().current_scene

# Internal resources
@onready var animation_manager: Node2D = $AnimationManager
@onready var animation: AnimatedSprite2D = $AnimationManager/Animation
@onready var dead_sprite: Sprite2D = $AnimationManager/Dead
@onready var animation_ghoul_shader: ShaderMaterial = animation.material
@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $HitBox
@onready var attacktimer: Timer = $HitBox/AttackTimer
@onready var movetimer: Timer = $MoveTimer
@onready var despawntimer: Timer = $DespawnTimer
@onready var walk_sfx: AudioStreamPlayer2D = $WalkSFX
@onready var hit_sfx: AudioStreamPlayer2D = $HitSFX
@onready var debug_indicator: RichTextLabel = $debug
@onready var debug_indicator_timer: Timer = $debug/Timer

# Editable Data
@export var health: float = 100.0
@export var speed: float = 140.0
@export var damage: float = 10.0
@export var attack_distance: float = 25.0

# Not Editable Data
var canMove: bool = true
var isAlive: bool = true
var canAttack: bool = true
var isAttacking: bool = false
var target: Node = null
var damage_taken: int = 0

# Navigation
var nav_map: RID = RID()
var path: Array = []
var path_index: int = 0
var path_update_interval: float = 0.5
var path_update_timer: float = 0.0

func _ready() -> void:
	randomize()
	animation_ghoul_shader = animation.material.duplicate()
	animation.material = animation_ghoul_shader
	animation.play("idle")
	dead_sprite.visible = false

	# ✅ Get Navigation2D map
	var nav2d = get_tree().current_scene.get_node("Navigation2D")
	if nav2d:
		nav_map = nav2d.map

func _physics_process(delta: float) -> void:
	if isAlive and Player:
		var distance_to_player = global_position.distance_to(Player.global_position)
		path_update_timer -= delta

		if distance_to_player <= attack_distance and canAttack and target != null:
			attack_target()
		else:
			navigate_to_enemy(delta)

	move_and_slide() # Godot 4 uses self.velocity automatically
	flip_animation()

# ========================
# Navigation Functions
# ========================
func navigate_to_enemy(delta: float) -> void:
	if not canMove:
		velocity = Vector2.ZERO
		return

	if path_update_timer <= 0.0 and nav_map.is_valid():
		# Get path from current position to player
		path = NavigationServer2D.map_get_path(nav_map, global_position, Player.global_position, false)
		path_index = 0
		path_update_timer = path_update_interval

	if path.size() > 0 and path_index < path.size():
		var target_point: Vector2 = path[path_index]
		var dir: Vector2 = (target_point - global_position).normalized()
		velocity = dir * speed

		# Go to next waypoint if close
		if global_position.distance_to(target_point) < 8.0 and path_index < path.size() - 1:
			path_index += 1

		if isAttacking:
			animation.play("attack")
		else:
			animation.play("run")
	else:
		velocity = Vector2.ZERO

func flip_animation() -> void:
	if velocity.x > 0:
		animation.flip_h = false
		dead_sprite.flip_h = false
	elif velocity.x < 0:
		animation.flip_h = true
		dead_sprite.flip_h = true

# ========================
# Taking Damage
# ========================
func take_damage(damage_received: float) -> void:
	health -= damage_received

	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
		flash_white()

		var pitch = randf_range(2.0, 2.5)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()

	if health <= 0:
		if Map.has_method("alive_ghouls"):
			Map.alive_ghouls -= 1
		isAlive = false
		walk_sfx.stop()
		self.collision_mask = 0
		hurtbox.set_deferred("monitorable", false)
		hurtbox.collision_layer = 0
		set_physics_process(false)
		animation.visible = false
		dead_sprite.visible = true
		despawntimer.start()

func flash_white():
	animation_ghoul_shader.set_shader_parameter("flash_strength", 1.0)
	await get_tree().create_timer(0.05).timeout
	animation_ghoul_shader.set_shader_parameter("flash_strength", 0.0)

func damage_dealt(hit_damage: int):
	debug_indicator.clear()
	debug_indicator.add_text(str(hit_damage))
	debug_indicator_timer.start()

func _on_timer_timeout() -> void:
	debug_indicator.clear()

func _on_despawn_timer_timeout() -> void:
	queue_free()

# ========================
# Attacking
# ========================
func attack_target() -> void:
	velocity = Vector2.ZERO
	if target and target.has_method("take_damage"):
		target.take_damage(damage)
		canAttack = false
		canMove = false
		isAttacking = true
		animation.play("attack")
		attacktimer.start()
		movetimer.start()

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
	canMove = true

# ========================
# Visibility
# ========================
func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	path_update_interval = 0.5 * randf_range(1.0, 1.5)
	animation_manager.visible = true
	$HitBox/CollisionShape2D.disabled = false
	$Collision.disabled = false

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	path_update_interval = 5.0 * randf_range(1.0, 1.5)
	animation_manager.visible = false
	$HitBox/CollisionShape2D.disabled = true
	$Collision.disabled = true
