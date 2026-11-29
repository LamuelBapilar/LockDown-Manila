extends Node2D

@onready var hitbox = $Hitbox
@onready var collision = $Hitbox/CollisionShape2D
@onready var burntimer = $BurnTimer
@onready var Duration = $Duration
@onready var firefx = $CPUParticles2D
@onready var fireidlesfx = $FireIdleSFX

var character_origin = null
var bullet_velocity = 150
var start_position: Vector2
var distance_traveled := 0.0
var effective_range = 125
var damage = 1
var burning_damage = 3
var damage_reduced = false
var damage_negated = false
var penetration_chance = 100
var points_gain = 0.0

var entered = []

func  _ready() -> void:
	fireidlesfx.play()
	randomize()
	
	var randburntime = randf_range(0.5, 1.2)
	burntimer.wait_time = randburntime
	burntimer.start()


func _physics_process(delta: float) -> void:
	if bullet_velocity >= 0:
		bullet_velocity -= 2
	
	position += transform.x * bullet_velocity * delta
	distance_traveled = start_position.distance_to(global_position)


func activate(position: Vector2, direction: float, speed: int, dmg: int, pene: int, range: float, user: CharacterBody2D):
	global_position = position
	rotation = direction
	bullet_velocity = speed
	start_position = position
	character_origin = user
	damage = dmg
	penetration_chance = pene
	effective_range = 125
	distance_traveled = 0
	points_gain = 5.0



func take_burn_damage():
		for area in hitbox.get_overlapping_areas():
			if area.name == "HurtBox": 
				var enemy = area.get_parent()
				if enemy and enemy.has_method("take_damage"):
					if enemy.name == "Player":
						enemy.take_damage(burning_damage, points_gain ,character_origin) 
					else:
						enemy.take_damage((burning_damage * 5), points_gain ,character_origin)
						
				if enemy.has_method("inflict_debuff"):
					var chance = randf_range(0, 100)
					if chance >= 50.0:
						enemy.inflict_debuff("onfire")


func _on_hitbox_area_entered(hurtbox: Area2D) -> void:
		if hurtbox.name == "HurtBox":
			var enemy = hurtbox.get_parent()
			entered.append(enemy)
			
			if enemy.has_method("inflict_debuff") and bullet_velocity >= 0:
				enemy.inflict_debuff("onfire")


func _on_hitbox_area_exited(hurtbox: Area2D) -> void:
	var enemy = hurtbox.get_parent()
	entered.erase(enemy)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Wall":
		bullet_velocity = 0


func _on_timer_timeout() -> void:
	if entered.is_empty():
		return
	
	take_burn_damage()


func _on_duration_timeout() -> void:
	firefx.emitting = false
	await get_tree().create_timer(0.3).timeout
	queue_free()


func _on_fire_idle_sfx_finished() -> void:
	fireidlesfx.play()
