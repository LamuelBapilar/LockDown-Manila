extends Node2D


@onready var bullet_splash = preload("res://projectiles/splash/Bullet_Splash.tscn")
@onready var hitbox = $Hitbox
@onready var collision = $Hitbox/CollisionShape2D
var character_origin = null
var bullet_velocity = 1500
var start_position: Vector2
var distance_traveled := 0.0
var effective_range = 125
var damage = 300
var damage_reduced = false
var damage_negated = false
var penetration_chance = 100
var points_gain = 0.0


func  _ready() -> void:
	randomize()


func _physics_process(delta: float) -> void:
	position += transform.x * bullet_velocity * delta
	distance_traveled = start_position.distance_to(global_position)
	damage_drop()

func check_range():
	pass

func activate(position: Vector2, direction: float, dmg: int, pene: int, range: float, user: CharacterBody2D):
	global_position = position
	rotation = direction
	start_position = position
	character_origin = user
	damage = dmg
	penetration_chance = pene
	effective_range = 125
	distance_traveled = 0
	points_gain = 5.0



func damage_drop() -> void:
	if distance_traveled > effective_range:
		queue_free()
	
	if distance_traveled > (effective_range * 0.5) and !damage_reduced:
		damage = damage * 0.9
		points_gain = 3.0
		damage_reduced = true
	elif distance_traveled > (effective_range * 0.9) and damage_reduced and !damage_negated:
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
			queue_free()
			


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Wall":
		queue_free()
		
		var bullet_splash = bullet_splash.instantiate()
		bullet_splash.global_position = global_position
		bullet_splash.rotation = rotation
		get_tree().current_scene.add_child(bullet_splash)
		
