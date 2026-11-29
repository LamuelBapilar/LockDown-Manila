extends Node2D

@onready var bullet_splash = preload("res://projectiles/splash/Bullet_Splash.tscn")
@onready var bullet_timer = $BulletTimer
@onready var visibility_timer = $VisibilityTimer
@onready var hitbox = $Hitbox
@onready var collision = $Hitbox/CollisionShape2D
var character_origin = null
var bullet_velocity = 1500
var start_position: Vector2
var distance_traveled := 0.0
var effective_range = 0
var damage = 0
var damage_reduced = false
var damage_negated = false
var penetration_chance = 0
var points_gain = 0.0


func  _ready() -> void:
	randomize()
	visibility_timer.start


func _physics_process(delta: float) -> void:
	position += transform.x * bullet_velocity * delta
	distance_traveled = start_position.distance_to(global_position)
	damage_drop()

func activate(position: Vector2, direction: float, dmg: int, pene: int, range: float, user: CharacterBody2D):
	global_position = position
	rotation = direction
	start_position = position
	character_origin = user
	damage = dmg
	penetration_chance = pene
	effective_range = range
	set_physics_process(true)
	hitbox.monitoring = true
	hitbox.monitorable = true
	damage_reduced = false
	damage_negated = false
	distance_traveled = 0
	visibility_timer.start()
	points_gain = 5.0

func deactivate():
	bullet_timer.stop()
	visibility_timer.stop()
	visible = false
	set_physics_process(false)
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	bullet_timer.start()


func _on_bullet_timer_timeout() -> void:
	deactivate()


func damage_drop() -> void:
	if distance_traveled > effective_range and !damage_reduced:
		damage = damage * 0.75
		points_gain = 3.0
		damage_reduced = true
	elif distance_traveled > (effective_range + effective_range) and damage_reduced and !damage_negated:
		damage = damage * 0.5 
		points_gain = 1.0 
		damage_negated = true


func _on_hitbox_area_entered(hurtbox: Area2D) -> void:
	
	if hurtbox.name == "HurtBox":
		var enemy = hurtbox.get_parent()
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage, points_gain ,character_origin) 
		
		var penetration_generator = randi_range(0, 100)
		
		if penetration_generator >= penetration_chance:
			deactivate()
			


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Wall":
		deactivate()
		
		var bullet_splash = bullet_splash.instantiate()
		bullet_splash.global_position = global_position
		bullet_splash.rotation = rotation
		get_tree().current_scene.add_child(bullet_splash)
		
		# protoype richochet mechanic funny feature
		#bullet_velocity = bullet_velocity * -1# reverse the direction of the bullet
		#global_rotation_degrees = 180 - global_rotation_degrees # make bullet bounce off 
		#hitbox.collision_mask = 2 | 4 | 32 #make the player also the target


func _on_visibility_timer_timeout() -> void:
	visible = true 
