extends Node2D

@onready var hitbox = $Hitbox
@onready var collision = $Hitbox/CollisionShape2D
var character_origin = null
var bullet_velocity = 1500
var start_position: Vector2
var distance_traveled := 0.0
var effective_range = 125


func  _ready() -> void:
	randomize()


func _physics_process(delta: float) -> void:
	position += transform.x * bullet_velocity * delta
	distance_traveled = start_position.distance_to(global_position)
	range_monitor()


func activate(position: Vector2, direction: float, range: float):
	global_position = position
	rotation = direction
	start_position = position
	effective_range = 125
	distance_traveled = 0



func range_monitor() -> void:
	if distance_traveled > effective_range:
		queue_free()



func _on_hitbox_area_entered(hurtbox: Area2D) -> void:
	
	if hurtbox.name == "HurtBox":
		var enemy = hurtbox.get_parent()
		if enemy.has_method("inflict_debuff"):
			enemy.inflict_debuff("flash")



func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Wall":
		queue_free()
